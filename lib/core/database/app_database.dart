import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  // Fallback em memória para execução em Flutter Web (Edge / Chrome)
  final List<Map<String, dynamic>> _webLocalizacoesPendentes = [];
  final List<Map<String, dynamic>> _webOcorrenciasPendentes = [];
  final Map<int, Map<String, dynamic>> _webAtividadesCache = {};
  final Map<int, Map<String, dynamic>> _webPontosCache = {};

  AppDatabase._init();

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDB('saferoute_local.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Tabela para fila de coordenadas GPS gravadas offline (RNF04, RNF05)
    await db.execute('''
      CREATE TABLE localizacoesPendentes (
        idLocal INTEGER PRIMARY KEY AUTOINCREMENT,
        idAtividade INTEGER NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        dataHoraRegistro TEXT NOT NULL,
        statusEnvio TEXT NOT NULL DEFAULT 'PENDENTE'
      )
    ''');

    // 2. Tabela para fila de SOS / ocorrências acionadas offline (RNF04, RNF06)
    await db.execute('''
      CREATE TABLE ocorrenciasPendentes (
        idLocal INTEGER PRIMARY KEY AUTOINCREMENT,
        idAtividade INTEGER NOT NULL,
        latitudeEmergencia REAL NOT NULL,
        longitudeEmergencia REAL NOT NULL,
        observacoes TEXT,
        dataHoraAcionamento TEXT NOT NULL,
        statusEnvio TEXT NOT NULL DEFAULT 'PENDENTE'
      )
    ''');

    // 3. Cache local de atividades ativas e trilha
    await db.execute('''
      CREATE TABLE atividadesCache (
        idAtividade INTEGER PRIMARY KEY,
        trilhaRegiao TEXT NOT NULL,
        horarioInicio TEXT NOT NULL,
        previsaoRetorno TEXT NOT NULL,
        possuiAcampamento INTEGER NOT NULL,
        quantidadeParticipantes INTEGER NOT NULL,
        presencaMenores INTEGER NOT NULL,
        idadesMenores TEXT,
        statusAtividade TEXT NOT NULL
      )
    ''');

    // 4. Cache local de pontos colaborativos para visualização offline
    await db.execute('''
      CREATE TABLE pontosCache (
        idPonto INTEGER PRIMARY KEY,
        tipoPonto TEXT NOT NULL,
        descricao TEXT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        dataRegistro TEXT NOT NULL,
        statusAtivo INTEGER NOT NULL
      )
    ''');
  }

  // ===========================================================================
  // MÉTODOS DE FILA OFFLINE DE GPS
  // ===========================================================================
  Future<int> inserirLocalizacaoPendente(int idAtividade, double latitude, double longitude, DateTime dataHora) async {
    final item = {
      'idLocal': DateTime.now().millisecondsSinceEpoch,
      'idAtividade': idAtividade,
      'latitude': latitude,
      'longitude': longitude,
      'dataHoraRegistro': dataHora.toIso8601String(),
      'statusEnvio': 'PENDENTE',
    };

    if (kIsWeb) {
      _webLocalizacoesPendentes.add(item);
      return item['idLocal'] as int;
    }

    final db = await database;
    return await db!.insert('localizacoesPendentes', {
      'idAtividade': idAtividade,
      'latitude': latitude,
      'longitude': longitude,
      'dataHoraRegistro': dataHora.toIso8601String(),
      'statusEnvio': 'PENDENTE',
    });
  }

  Future<List<Map<String, dynamic>>> listarLocalizacoesPendentes({int? idAtividade}) async {
    if (kIsWeb) {
      return _webLocalizacoesPendentes
          .where((p) =>
              (idAtividade == null || p['idAtividade'] == idAtividade) &&
              p['statusEnvio'] == 'PENDENTE')
          .toList();
    }

    final db = await database;
    return await db!.query(
      'localizacoesPendentes',
      where: idAtividade == null ? 'statusEnvio = ?' : 'idAtividade = ? AND statusEnvio = ?',
      whereArgs: idAtividade == null ? ['PENDENTE'] : [idAtividade, 'PENDENTE'],
      orderBy: 'dataHoraRegistro ASC',
    );
  }

  Future<void> marcarLocalizacoesComoEnviadas(List<int> idsLocais) async {
    if (idsLocais.isEmpty) return;

    if (kIsWeb) {
      _webLocalizacoesPendentes.removeWhere((p) => idsLocais.contains(p['idLocal']));
      return;
    }

    final db = await database;
    await db!.delete(
      'localizacoesPendentes',
      where: 'idLocal IN (${idsLocais.join(',')})',
    );
  }

  // ===========================================================================
  // MÉTODOS DE FILA OFFLINE DE SOS / EMERGÊNCIA
  // ===========================================================================
  Future<int> inserirOcorrenciaPendente(int idAtividade, double lat, double lng, String? obs, DateTime dataHora) async {
    final item = {
      'idLocal': DateTime.now().millisecondsSinceEpoch,
      'idAtividade': idAtividade,
      'latitudeEmergencia': lat,
      'longitudeEmergencia': lng,
      'observacoes': obs,
      'dataHoraAcionamento': dataHora.toIso8601String(),
      'statusEnvio': 'PENDENTE',
    };

    if (kIsWeb) {
      _webOcorrenciasPendentes.add(item);
      return item['idLocal'] as int;
    }

    final db = await database;
    return await db!.insert('ocorrenciasPendentes', {
      'idAtividade': idAtividade,
      'latitudeEmergencia': lat,
      'longitudeEmergencia': lng,
      'observacoes': obs,
      'dataHoraAcionamento': dataHora.toIso8601String(),
      'statusEnvio': 'PENDENTE',
    });
  }

  Future<List<Map<String, dynamic>>> listarOcorrenciasPendentes() async {
    if (kIsWeb) {
      return _webOcorrenciasPendentes
          .where((o) => o['statusEnvio'] == 'PENDENTE')
          .toList();
    }

    final db = await database;
    return await db!.query(
      'ocorrenciasPendentes',
      where: 'statusEnvio = ?',
      whereArgs: ['PENDENTE'],
      orderBy: 'dataHoraAcionamento ASC',
    );
  }

  Future<void> removerOcorrenciaPendente(int idLocal) async {
    if (kIsWeb) {
      _webOcorrenciasPendentes.removeWhere((o) => o['idLocal'] == idLocal);
      return;
    }

    final db = await database;
    await db!.delete(
      'ocorrenciasPendentes',
      where: 'idLocal = ?',
      whereArgs: [idLocal],
    );
  }

  // ===========================================================================
  // CACHE DE ATIVIDADES E PONTOS
  // ===========================================================================
  Future<void> salvarAtividadeCache(Map<String, dynamic> atividadeMap) async {
    if (kIsWeb) {
      final id = atividadeMap['idAtividade'] as int;
      _webAtividadesCache[id] = atividadeMap;
      return;
    }

    final db = await database;
    await db!.insert(
      'atividadesCache',
      atividadeMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> buscarAtividadeCache(int idAtividade) async {
    if (kIsWeb) {
      return _webAtividadesCache[idAtividade];
    }

    final db = await database;
    final res = await db!.query(
      'atividadesCache',
      where: 'idAtividade = ?',
      whereArgs: [idAtividade],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<void> limparBanco() async {
    if (kIsWeb) {
      _webLocalizacoesPendentes.clear();
      _webOcorrenciasPendentes.clear();
      _webAtividadesCache.clear();
      _webPontosCache.clear();
      return;
    }

    final db = await database;
    if (db != null) {
      await db.delete('localizacoesPendentes');
      await db.delete('ocorrenciasPendentes');
      await db.delete('atividadesCache');
      await db.delete('pontosCache');
    }
  }
}
