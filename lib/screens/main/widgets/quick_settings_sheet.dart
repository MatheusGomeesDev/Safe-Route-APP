import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/theme_provider.dart';

/// Atalho de idioma/tema acessível direto da tela Início, sem precisar
/// entrar na aba Você — usa os mesmos [LocaleProvider]/[ThemeProvider],
/// então qualquer alteração aqui já reflete lá (e vice-versa).
Future<void> mostrarAjustesRapidos(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => const _QuickSettingsSheet(),
  );
}

class _QuickSettingsSheet extends StatelessWidget {
  const _QuickSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final localeProvider = context.watch<LocaleProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    Widget opcaoIdioma(Locale locale, String label) {
      return RadioListTile<Locale>(
        value: locale,
        // ignore: deprecated_member_use
        groupValue: localeProvider.locale,
        title: Text(label),
        dense: true,
        contentPadding: EdgeInsets.zero,
        activeColor: scheme.primary,
        // ignore: deprecated_member_use
        onChanged: (novoLocale) => localeProvider.definirIdioma(novoLocale),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              l10n.quickSettingsTitle,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: scheme.onSurface),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.languageTileLabel,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant),
            ),
            opcaoIdioma(const Locale('pt'), l10n.languagePortuguese),
            opcaoIdioma(const Locale('en'), l10n.languageEnglish),
            opcaoIdioma(const Locale('es'), l10n.languageSpanish),
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.dark_mode_outlined, color: scheme.primary),
              title: Text(l10n.darkModeTileLabel),
              subtitle: Text(themeProvider.modoEscuro ? l10n.darkModeEnabledLabel : l10n.darkModeDisabledLabel),
              value: themeProvider.modoEscuro,
              activeThumbColor: scheme.primary,
              onChanged: (ativo) => themeProvider.alternarModoEscuro(ativo),
            ),
          ],
        ),
      ),
    );
  }
}
