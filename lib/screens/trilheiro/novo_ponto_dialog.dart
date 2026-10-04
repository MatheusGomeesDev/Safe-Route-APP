import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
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

  final List<Map<String, String>> _tipos = [
    {'codigo': 'AGUA', 'nome': 'Fonte de Água'},
    {'codigo': 'CACH', 'nome': 'Cachoeira'},
    {'codigo': 'ABRG', 'nome': 'Abrigo'},
    {'codigo': 'PERG', 'nome': 'Perigo na Trilha'},
    {'codigo': 'DESM', 'nome': 'Desmoronamento'},
    {'codigo': 'BLOQ', 'nome': 'Passagem Bloqueada'},
    {'codigo': 'ALTC', 'nome': 'Alteração do Caminho'},
  ];

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pontosProv = context.watch<PontosProvider>();

    return AlertDialog(
      title: const Text('Novo Ponto Colaborativo'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Tipo de Ponto:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _tipoSelecionado,
              items: _tipos.map((t) {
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
              decoration: const InputDecoration(
                labelText: 'Descrição ou Observações',
                hintText: 'Ex: Água potável perto da cachoeira',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            Text(
              'Coordenadas: ${widget.posicao.latitude.toStringAsFixed(5)}, ${widget.posicao.longitude.toStringAsFixed(5)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCELAR'),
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
                  );
                  if (ok && mounted) {
                    nav.pop();
                    scaffold.showSnackBar(
                      const SnackBar(content: Text('Ponto colaborativo salvo com sucesso!')),
                    );
                  }
                },
          child: const Text('SALVAR'),
        ),
      ],
    );
  }
}
