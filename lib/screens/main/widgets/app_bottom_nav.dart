import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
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
    final items = _buildItems(l10n);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -2)),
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
                      ? _buildItemGravar(isAtivo, l10n.navGravar)
                      : _buildItem(items[i], isAtivo),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(AppBottomNavItem item, bool isAtivo) {
    final cor = isAtivo ? AppTheme.primaryGreen : AppTheme.textMuted;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: isAtivo ? AppTheme.lightGreen : Colors.transparent,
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

  Widget _buildItemGravar(bool isAtivo, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isAtivo ? AppTheme.primaryDark : AppTheme.primaryGreen,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.lightGreen, width: 2.5),
          ),
          child: const Icon(Icons.fiber_manual_record, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isAtivo ? AppTheme.primaryGreen : AppTheme.textMuted,
            fontWeight: isAtivo ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
