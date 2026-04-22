import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import 'inicio_screen.dart';
import 'tareas_screen.dart';
import 'compra_screen.dart';
import 'recetas_screen.dart';
import 'facturas_screen.dart';
import 'pizarra_screen.dart';
import 'calendario_screen.dart';
import 'estadisticas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Inicio'),
    _NavItem(icon: Icons.check_circle_outline_rounded, label: 'Tareas'),
    _NavItem(icon: Icons.shopping_cart_outlined, label: 'Compra'),
    _NavItem(icon: Icons.restaurant_menu_rounded, label: 'Recetas'),
    _NavItem(icon: Icons.receipt_long_rounded, label: 'Facturas'),
    _NavItem(icon: Icons.draw_rounded, label: 'Pizarra'),
    _NavItem(icon: Icons.calendar_month_rounded, label: 'Calendario'),
    _NavItem(icon: Icons.bar_chart_rounded, label: 'Estadísticas'),
  ];

  final List<Widget> _screens = [
    const InicioScreen(),
    const TareasScreen(),
    const CompraScreen(),
    const RecetasScreen(),
    const FacturasScreen(),
    const PizarraScreen(),
    const CalendarioScreen(),
    const EstadisticasScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    final auth = context.watch<AuthService>();
    final user = auth.currentUser!;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: isWide
            ? Row(
                children: [
                  _SidebarNav(
                    items: _navItems,
                    selectedIndex: _selectedIndex,
                    onTap: (i) => setState(() => _selectedIndex = i),
                    user: user,
                    onLogout: () => auth.logout(),
                  ),
                  Expanded(child: _screens[_selectedIndex]),
                ],
              )
            : Column(
                children: [
                  Expanded(child: _screens[_selectedIndex]),
                  _BottomNav(
                    items: _navItems,
                    selectedIndex: _selectedIndex,
                    onTap: (i) => setState(() => _selectedIndex = i),
                  ),
                ],
              ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _SidebarNav extends StatelessWidget {
  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final UserProfile user;
  final VoidCallback onLogout;

  const _SidebarNav({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: const Border(right: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Column(
        children: [
          // Logo header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.home_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                const Text(
                  'HomeFlow',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 8),

          // Nav items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final selected = i == selectedIndex;
                return _SidebarItem(
                  item: items[i],
                  selected: selected,
                  onTap: () => onTap(i),
                );
              },
            ),
          ),

          const Divider(height: 1, color: AppTheme.border),

          // User profile + logout
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: user.colorValue.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: user.colorValue.withOpacity(0.4), width: 2),
                  ),
                  child: Center(child: Text(user.avatar, style: const TextStyle(fontSize: 20))),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: AppTheme.textMuted, size: 18),
                  tooltip: 'Cerrar sesión',
                  onPressed: onLogout,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({required this.item, required this.selected, required this.onTap});

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppTheme.primary.withOpacity(0.2)
                : _hovered
                    ? AppTheme.surfaceLight.withOpacity(0.5)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: widget.selected
                ? Border.all(color: AppTheme.primary.withOpacity(0.3))
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.item.icon,
                color: widget.selected ? AppTheme.primary : AppTheme.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                widget.item.label,
                style: TextStyle(
                  color: widget.selected ? AppTheme.primary : AppTheme.textSecondary,
                  fontWeight: widget.selected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
              if (widget.selected) ...[
                const Spacer(),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.items, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Show only first 5 items in bottom nav (most common)
    final visibleItems = items.take(5).toList();
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(visibleItems.length, (i) {
            final selected = i == selectedIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        visibleItems[i].icon,
                        color: selected ? AppTheme.primary : AppTheme.textMuted,
                        size: 22,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        visibleItems[i].label,
                        style: TextStyle(
                          color: selected ? AppTheme.primary : AppTheme.textMuted,
                          fontSize: 10,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
