import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/sync_service.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/atividade_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/grupos_provider.dart';
import 'providers/ocorrencia_provider.dart';
import 'providers/pontos_provider.dart';
import 'providers/resgate_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main/main_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await LocalStorageService.init();
  } catch (e) {
    debugPrint('Erro ao inicializar LocalStorageService: $e');
  }

  try {
    SyncService.instance.iniciarMonitoramento();
  } catch (e) {
    debugPrint('Erro ao iniciar monitoramento SyncService: $e');
  }

  runApp(const SafeRouteApp());
}

class SafeRouteApp extends StatelessWidget {
  const SafeRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..carregarSessao()),
        ChangeNotifierProvider(create: (_) => AtividadeProvider()),
        ChangeNotifierProvider(create: (_) => OcorrenciaProvider()),
        ChangeNotifierProvider(create: (_) => PontosProvider()),
        ChangeNotifierProvider(create: (_) => ResgateProvider()),
        ChangeNotifierProvider(create: (_) => GruposProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final telaInicial = auth.estaAutenticado ? const MainShellScreen() : const LoginScreen();

          return MaterialApp(
            title: 'SafeRoute',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: telaInicial,
          );
        },
      ),
    );
  }
}
