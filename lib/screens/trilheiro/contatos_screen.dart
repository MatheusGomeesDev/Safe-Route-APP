import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/contato_emergencia_model.dart';

class ContatosScreen extends StatefulWidget {
  const ContatosScreen({super.key});

  @override
  State<ContatosScreen> createState() => _ContatosScreenState();
}

class _ContatosScreenState extends State<ContatosScreen> {
  List<ContatoEmergenciaModel> _contatos = [];
  bool _carregando = false;

  @override
  void initState() {
    super.initState();
    _carregarContatos();
  }

  Future<void> _carregarContatos() async {
    setState(() => _carregando = true);
    final response = await ApiClient.get('/contatos/me');
    setState(() => _carregando = false);

    if (response.sucesso && response.dados is List) {
      setState(() {
        _contatos = (response.dados as List)
            .map((c) => ContatoEmergenciaModel.fromJson(c))
            .toList();
      });
    }
  }

  void _abrirModalNovoContato() {
    if (_contatos.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Limite máximo de 3 contatos de emergência atingido (RN01)'),
          backgroundColor: AppTheme.sosRed,
        ),
      );
      return;
    }

    final nomeCtrl = TextEditingController();
    final telCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Novo Contato de Emergência'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomeCtrl,
              decoration: const InputDecoration(labelText: 'Nome do Contato *'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: telCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefone com DDD *'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nomeCtrl.text.trim().isEmpty || telCtrl.text.trim().isEmpty) return;
              Navigator.of(ctx).pop();

              final response = await ApiClient.post(
                '/contatos',
                body: {
                  'nomeContato': nomeCtrl.text.trim(),
                  'telefoneContato': telCtrl.text.trim(),
                },
              );

              if (response.sucesso) {
                _carregarContatos();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(response.mensagemErro ?? 'Erro ao salvar contato'),
                    backgroundColor: AppTheme.sosRed,
                  ),
                );
              }
            },
            child: const Text('SALVAR'),
          ),
        ],
      ),
    );
  }

  Future<void> _removerContato(int idContato) async {
    final response = await ApiClient.delete('/contatos/$idContato');
    if (response.sucesso) {
      _carregarContatos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contatos de Emergência'),
      ),
      floatingActionButton: _contatos.length < 3
          ? FloatingActionButton.extended(
              backgroundColor: AppTheme.primaryGreen,
              icon: const Icon(Icons.person_add, color: Colors.white),
              label: const Text('Adicionar Contato', style: TextStyle(color: Colors.white)),
              onPressed: _abrirModalNovoContato,
            )
          : null,
      body: _carregando
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.security, color: AppTheme.primaryDark),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Cadastre até 3 pessoas de confiança para serem acionadas em caso de resgate (${_contatos.length}/3 cadastrados - RN01).',
                            style: const TextStyle(fontSize: 13, color: AppTheme.primaryDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_contatos.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Nenhum contato de emergência cadastrado ainda.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _contatos.length,
                        itemBuilder: (ctx, i) {
                          final c = _contatos[i];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppTheme.lightGreen,
                                child: Icon(Icons.phone_in_talk, color: AppTheme.primaryGreen),
                              ),
                              title: Text(c.nomeContato, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(c.telefoneContato),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _removerContato(c.idContato!),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
