import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/network/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../models/contato_emergencia_model.dart';

/// Telefone do contato de emergência: somente dígitos, com DDD, de 10 a 13 dígitos
/// (mesma regra validada na API, Seção 4.4.4 / UC03-E2).
bool telefoneValido(String telefone) =>
    RegExp(r'^\d{10,13}$').hasMatch(telefone.trim());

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
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    if (_contatos.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.contactsLimitReached),
          backgroundColor: scheme.error,
        ),
      );
      return;
    }

    final nomeCtrl = TextEditingController();
    final telCtrl = TextEditingController();

    String? erroTelefone;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.newEmergencyContactTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomeCtrl,
                decoration: InputDecoration(labelText: l10n.contactNameLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: telCtrl,
                keyboardType: TextInputType.phone,
                // Somente dígitos, com DDD (mesma regra da API: 10 a 13 dígitos)
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(13),
                ],
                decoration: InputDecoration(
                  labelText: l10n.phoneWithAreaCodeLabel,
                  errorText: erroTelefone,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancelButton),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nomeCtrl.text.trim().isEmpty || telCtrl.text.trim().isEmpty)
                  return;
                if (!telefoneValido(telCtrl.text)) {
                  setDialogState(() => erroTelefone = l10n.invalidPhoneError);
                  return;
                }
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
                      content: Text(
                          response.mensagemErro ?? l10n.errorSavingContact),
                      backgroundColor: scheme.error,
                    ),
                  );
                }
              },
              child: Text(l10n.saveButton),
            ),
          ],
        ),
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
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.emergencyContactsTitle),
      ),
      floatingActionButton: _contatos.length < 3
          ? FloatingActionButton.extended(
              backgroundColor: scheme.primary,
              icon: Icon(Icons.person_add, color: scheme.onPrimary),
              label: Text(l10n.addContactButton,
                  style: TextStyle(color: scheme.onPrimary)),
              onPressed: _abrirModalNovoContato,
            )
          : null,
      body: _carregando
          ? Center(child: CircularProgressIndicator(color: scheme.primary))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.security, color: scheme.onPrimaryContainer),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.trustedPeopleHint(_contatos.length),
                            style: TextStyle(
                                fontSize: 13, color: scheme.onPrimaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_contatos.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          l10n.noContactsYet,
                          style: TextStyle(color: scheme.onSurfaceVariant),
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
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                child: Icon(Icons.phone_in_talk,
                                    color: scheme.onPrimaryContainer),
                              ),
                              title: Text(c.nomeContato,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(c.telefoneContato),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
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
