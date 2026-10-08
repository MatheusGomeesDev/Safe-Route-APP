import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/pontos_provider.dart';

class NovoPontoDialog extends StatefulWidget {
  final LatLng posicao;

  const NovoPontoDialog({super.key, required this.posicao});

  @override
  State<NovoPontoDialog> createState() => _NovoPontoDialogState();
}

class _NovoPontoDialogState extends State<NovoPontoDialog> {
  String _tipoSelecionado = 'AGUA';
  final _descricaoController = TextEditingController();

  List<Map<String, String>> _tipos(AppLocalizations l10n) => [
        {'codigo': 'AGUA', 'nome': l10n.pointTypeAguaFull},
        {'codigo': 'CACH', 'nome': l10n.pointTypeCachFull},
        {'codigo': 'ABRG', 'nome': l10n.pointTypeAbrgFull},
        {'codigo': 'PERG', 'nome': l10n.pointTypePergFull},
        {'codigo': 'DESM', 'nome': l10n.pointTypeDesmFull},
        {'codigo': 'BLOQ', 'nome': l10n.pointTypeBloqFull},
        {'codigo': 'ALTC', 'nome': l10n.pointTypeAltcFull},
      ];

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pontosProv = context.watch<PontosProvider>();

    return AlertDialog(
      title: Text(l10n.newCollabPointTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.pointTypeLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _tipoSelecionado,
              items: _tipos(l10n).map((t) {
                return DropdownMenuItem(
                  value: t['codigo'],
                  child: Text(t['nome']!),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _tipoSelecionado = val);
                }
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descricaoController,
              decoration: InputDecoration(
                labelText: l10n.descriptionOrNotesLabel,
                hintText: l10n.descriptionHint,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.coordinatesLabel(
                widget.posicao.latitude.toStringAsFixed(5),
                widget.posicao.longitude.toStringAsFixed(5),
              ),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        ElevatedButton(
          onPressed: pontosProv.carregando
              ? null
              : () async {
                  final nav = Navigator.of(context);
                  final scaffold = ScaffoldMessenger.of(context);
                  final ok = await pontosProv.cadastrarPonto(
                    tipoPonto: _tipoSelecionado,
                    descricao: _descricaoController.text,
                    latitude: widget.posicao.latitude,
                    longitude: widget.posicao.longitude,
                    l10n: l10n,
                  );
                  if (ok && mounted) {
                    nav.pop();
                    scaffold.showSnackBar(
                      SnackBar(content: Text(l10n.pointSavedSuccess)),
                    );
                  }
                },
          child: Text(l10n.saveButton),
        ),
      ],
    );
  }
}
