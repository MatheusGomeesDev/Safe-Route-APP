import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _estadoController = TextEditingController();
  final _enderecoController = TextEditingController();

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _cidadeController.dispose();
    _estadoController.dispose();
    _enderecoController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;

    final scheme = Theme.of(context).colorScheme;
    final authProvider = context.read<AuthProvider>();
    final sucesso = await authProvider.cadastrar(
      nome: _nomeController.text,
      email: _emailController.text,
      senha: _senhaController.text,
      cidade: _cidadeController.text,
      estado: _estadoController.text,
      endereco: _enderecoController.text,
      l10n: AppLocalizations.of(context)!,
    );

    if (sucesso && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.accountCreatedSuccess),
          backgroundColor: scheme.primary,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted && authProvider.erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.erro!),
          backgroundColor: scheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createAccountTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.cadastroIntro,
                style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: l10n.fullNameLabel,
                  prefixIcon: Icon(Icons.person_outline, color: scheme.primary),
                ),
                validator: (value) => value == null || value.trim().isEmpty ? l10n.fullNameRequired : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.loginEmailLabel,
                  prefixIcon: Icon(Icons.email_outlined, color: scheme.primary),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return l10n.emailRequired;
                  if (!value.contains('@')) return l10n.emailInvalid;
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _senhaController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: l10n.passwordMinLabel,
                  prefixIcon: Icon(Icons.lock_outline, color: scheme.primary),
                ),
                validator: (value) => value == null || value.length < 6 ? l10n.passwordMinCharsError : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _cidadeController,
                      decoration: InputDecoration(
                        labelText: l10n.cityLabel,
                        prefixIcon: Icon(Icons.location_city_outlined, color: scheme.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _estadoController,
                      decoration: InputDecoration(
                        labelText: l10n.stateLabel,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _enderecoController,
                decoration: InputDecoration(
                  labelText: l10n.addressLabel,
                  prefixIcon: Icon(Icons.home_outlined, color: scheme.primary),
                  helperText: l10n.addressHelper,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: auth.carregando ? null : _cadastrar,
                child: auth.carregando
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: scheme.onPrimary, strokeWidth: 2),
                      )
                    : Text(l10n.registerButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
