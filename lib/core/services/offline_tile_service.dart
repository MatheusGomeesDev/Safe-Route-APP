import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Cache local de tiles de mapa (OpenStreetMap), para permitir o uso do mapa
/// sem internet durante a trilha (RNF04).
///
/// Duas frentes:
/// - [tileProvider] é usado em todas as telas com [TileLayer]: qualquer tile
///   já visto fica salvo em disco, então o uso normal do mapa "aquece" o
///   cache mesmo sem download explícito.
/// - [baixarRegiao] pré-baixa um raio ao redor de um ponto, chamado ao
///   preparar uma atividade, para garantir cobertura antes de perder sinal.
class OfflineTileService {
  OfflineTileService._();

  static const _urlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _userAgent = 'com.saferoute.app';

  static const zoomMinPadrao = 13;
  static const zoomMaxPadrao = 15;
  static const raioKmPadrao = 4.0;

  /// Limite de segurança para não disparar um número absurdo de requisições
  /// caso o raio/zoom sejam configurados de forma muito ampla.
  static const _maxTilesPorRegiao = 400;

  static Directory? _tilesDirCache;

  static TileProvider tileProvider() => _OfflineTileProvider();

  /// Pré-baixa e armazena em cache local os tiles de mapa num raio ao redor
  /// de [centro], cobrindo os níveis de zoom de [zoomMin] a [zoomMax].
  ///
  /// É melhor-esforço: nunca lança exceção. Tiles que falharem (sem rede,
  /// timeout, etc.) são simplesmente pulados — o que já tiver sido baixado
  /// fica em cache normalmente.
  static Future<void> baixarRegiao({
    required LatLng centro,
    double raioKm = raioKmPadrao,
    int zoomMin = zoomMinPadrao,
    int zoomMax = zoomMaxPadrao,
    void Function(int baixados, int total)? onProgress,
  }) async {
    final tiles = <(int, int, int)>[];

    for (var z = zoomMin; z <= zoomMax && tiles.length < _maxTilesPorRegiao; z++) {
      const kmPorGrauLat = 111.32;
      final kmPorGrauLon = kmPorGrauLat * cos(centro.latitude * pi / 180.0);
      final dLat = raioKm / kmPorGrauLat;
      final dLon = kmPorGrauLon <= 0 ? dLat : raioKm / kmPorGrauLon;

      final xMin = _lonParaTileX(centro.longitude - dLon, z);
      final xMax = _lonParaTileX(centro.longitude + dLon, z);
      final yMin = _latParaTileY(centro.latitude + dLat, z); // norte = menor y
      final yMax = _latParaTileY(centro.latitude - dLat, z);

      for (var x = xMin; x <= xMax && tiles.length < _maxTilesPorRegiao; x++) {
        for (var y = yMin; y <= yMax && tiles.length < _maxTilesPorRegiao; y++) {
          tiles.add((z, x, y));
        }
      }
    }

    final total = tiles.length;
    var baixados = 0;
    onProgress?.call(0, total);
    if (total == 0) return;

    // Baixa em pequenos lotes concorrentes: rápido o bastante sem bombardear
    // o servidor de tiles com centenas de requisições simultâneas.
    const tamanhoLote = 4;
    for (var i = 0; i < tiles.length; i += tamanhoLote) {
      final lote = tiles.skip(i).take(tamanhoLote);
      await Future.wait(lote.map((t) async {
        try {
          await _obterTile(t.$1, t.$2, t.$3);
        } catch (_) {
          // melhor-esforço: um tile que falhar é apenas pulado
        }
        baixados++;
        onProgress?.call(baixados, total);
      }));
    }
  }

  static int _lonParaTileX(double lon, int z) {
    final max = (1 << z) - 1;
    return ((lon + 180.0) / 360.0 * (1 << z)).floor().clamp(0, max).toInt();
  }

  static int _latParaTileY(double lat, int z) {
    final max = (1 << z) - 1;
    final latRad = lat.clamp(-85.05112878, 85.05112878) * pi / 180.0;
    final y = (1.0 - log(tan(latRad) + 1 / cos(latRad)) / pi) / 2.0 * (1 << z);
    return y.floor().clamp(0, max).toInt();
  }

  static String _montarUrl(int z, int x, int y) =>
      _urlTemplate.replaceAll('{z}', '$z').replaceAll('{x}', '$x').replaceAll('{y}', '$y');

  static Future<Directory> _tilesDir() async {
    if (_tilesDirCache != null) return _tilesDirCache!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'map_tiles'));
    if (!await dir.exists()) await dir.create(recursive: true);
    _tilesDirCache = dir;
    return dir;
  }

  static Future<File> _arquivoTile(int z, int x, int y) async {
    final dir = await _tilesDir();
    return File(p.join(dir.path, '$z', '$x', '$y.png'));
  }

  static Future<Uint8List?> _lerCache(int z, int x, int y) async {
    try {
      final arquivo = await _arquivoTile(z, x, y);
      if (await arquivo.exists()) return await arquivo.readAsBytes();
    } catch (_) {
      // cache corrompido/ilegível: trata como se não existisse
    }
    return null;
  }

  static Future<void> _salvarCache(int z, int x, int y, Uint8List bytes) async {
    try {
      final arquivo = await _arquivoTile(z, x, y);
      await arquivo.parent.create(recursive: true);
      await arquivo.writeAsBytes(bytes, flush: true);
    } catch (_) {
      // melhor-esforço: se não conseguir gravar, o tile só não fica em cache
    }
  }

  static Future<Uint8List> _obterTile(int z, int x, int y) async {
    final cache = await _lerCache(z, x, y);
    if (cache != null) return cache;

    final resp = await http
        .get(Uri.parse(_montarUrl(z, x, y)), headers: {'User-Agent': _userAgent})
        .timeout(const Duration(seconds: 10));

    if (resp.statusCode != 200) {
      throw HttpException('Falha ao baixar tile $z/$x/$y (HTTP ${resp.statusCode})');
    }

    unawaited(_salvarCache(z, x, y, resp.bodyBytes));
    return resp.bodyBytes;
  }
}

class _OfflineTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return _CachedTileImage(
      z: coordinates.z.toInt(),
      x: coordinates.x.toInt(),
      y: coordinates.y.toInt(),
    );
  }
}

@immutable
class _CachedTileImage extends ImageProvider<_CachedTileImage> {
  final int z;
  final int x;
  final int y;

  const _CachedTileImage({required this.z, required this.x, required this.y});

  @override
  Future<_CachedTileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_CachedTileImage>(this);

  @override
  ImageStreamCompleter loadImage(_CachedTileImage key, ImageDecoderCallback decode) {
    return MultiFrameImageStreamCompleter(
      codec: _carregar(key, decode),
      scale: 1.0,
      debugLabel: '${key.z}/${key.x}/${key.y}',
    );
  }

  Future<ui.Codec> _carregar(_CachedTileImage key, ImageDecoderCallback decode) async {
    final bytes = await OfflineTileService._obterTile(key.z, key.x, key.y);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is _CachedTileImage && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(z, x, y);
}
