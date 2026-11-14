import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class AppBottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const AppBottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Barra de navegação inferior com 5 abas, inspirada no padrão Strava
/// (ícone central de "Gravar" em destaque), na paleta verde/branco/bege do SafeRoute.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  List<AppBottomNavItem> _buildItems(AppLocalizations l10n) => [
        AppBottomNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: l10n.navInicio),
        AppBottomNavItem(icon: Icons.map_outlined, activeIcon: Icons.map, label: l10n.navMapas),
        AppBottomNavItem(icon: Icons.fiber_manual_record_outlined, activeIcon: Icons.fiber_manual_record, label: l10n.navGravar),
        AppBottomNavItem(icon: Icons.groups_outlined, activeIcon: Icons.groups, label: l10n.navGrupos),
        AppBottomNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: l10n.navVoce),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final items = _buildItems(l10n);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        boxShadow: [
          BoxShadow(color: scheme.shadow.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (i) {
              final isGravar = i == 2;
              final isAtivo = currentIndex == i;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: isGravar
                      ? _buildItemGravar(scheme, isAtivo, l10n.navGravar)
                      : _buildItem(scheme, items[i], isAtivo),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(ColorScheme scheme, AppBottomNavItem item, bool isAtivo) {
    final cor = isAtivo ? scheme.primary : scheme.onSurfaceVariant;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: isAtivo ? scheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(isAtivo ? item.activeIcon : item.icon, color: cor, size: 24),
        ),
        const SizedBox(height: 3),
        Text(
          item.label,
          style: TextStyle(fontSize: 11, color: cor, fontWeight: isAtivo ? FontWeight.bold : FontWeight.normal),
        ),
      ],
    );
  }

  Widget _buildItemGravar(ColorScheme scheme, bool isAtivo, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.primaryContainer, width: 2.5),
          ),
          child: Icon(Icons.fiber_manual_record, color: scheme.onPrimary, size: 18),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isAtivo ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isAtivo ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
