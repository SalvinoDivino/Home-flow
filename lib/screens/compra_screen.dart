import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';

class CompraScreen extends StatefulWidget {
  const CompraScreen({super.key});

  @override
  State<CompraScreen> createState() => _CompraScreenState();
}

class _CompraScreenState extends State<CompraScreen> {
  String? _categoryFilter;
  final _nameCtrl = TextEditingController();
  String _newCategory = 'General';
  int _newQty = 1;

  static const List<String> _categories = [
    'General', 'Frutas y Verduras', 'Lácteos', 'Carne y Pescado',
    'Panadería', 'Bebidas', 'Limpieza', 'Higiene', 'Congelados', 'Otros',
  ];

  static const Map<String, IconData> _catIcons = {
    'General': Icons.shopping_bag_outlined,
    'Frutas y Verduras': Icons.eco_rounded,
    'Lácteos': Icons.egg_outlined,
    'Carne y Pescado': Icons.set_meal_rounded,
    'Panadería': Icons.bakery_dining_rounded,
    'Bebidas': Icons.local_drink_outlined,
    'Limpieza': Icons.cleaning_services_rounded,
    'Higiene': Icons.soap_rounded,
    'Congelados': Icons.ac_unit_rounded,
    'Otros': Icons.more_horiz_rounded,
  };

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final data = context.watch<DataService>();
    final userId = auth.currentUser!.id;

    var items = data.shopping;
    if (_categoryFilter != null) items = items.where((s) => s.category == _categoryFilter).toList();

    // Group by category
    final grouped = <String, List<ShoppingItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final purchased = data.shopping.where((s) => s.purchased).length;
    final total = data.shopping.length;

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SectionHeader(title: 'Lista de la Compra', icon: Icons.shopping_cart_outlined),
                  const Spacer(),
                  if (purchased > 0)
                    TextButton.icon(
                      icon: const Icon(Icons.delete_sweep_rounded, size: 16),
                      label: const Text('Limpiar', style: TextStyle(fontSize: 13)),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                      onPressed: () => data.clearPurchased(),
                    ),
                ],
              ),
              if (total > 0) ...[
                const SizedBox(height: 10),
                _ProgressBar(purchased: purchased, total: total),
              ],
            ],
          ),
        ),

        // Category scroll
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _CatChip(label: 'Todo', icon: Icons.apps_rounded, selected: _categoryFilter == null,
                  onTap: () => setState(() => _categoryFilter = null)),
              ..._categories.map((c) => _CatChip(
                    label: c,
                    icon: _catIcons[c] ?? Icons.shopping_bag_outlined,
                    selected: _categoryFilter == c,
                    onTap: () => setState(() => _categoryFilter = _categoryFilter == c ? null : c),
                  )),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Item list
        Expanded(
          child: grouped.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_cart_outlined, color: AppTheme.textMuted, size: 64),
                      const SizedBox(height: 16),
                      Text('La lista está vacía', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('Añade productos abajo', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 140),
                  children: grouped.entries.map((entry) => _CategoryGroup(
                        category: entry.key,
                        icon: _catIcons[entry.key] ?? Icons.shopping_bag_outlined,
                        items: entry.value,
                        onToggle: (id) => data.toggleShoppingItem(id),
                        onDelete: (id) => data.deleteShoppingItem(id),
                      )).toList(),
                ),
        ),

        // Add item bottom panel
        _AddItemPanel(
          controller: _nameCtrl,
          category: _newCategory,
          quantity: _newQty,
          categories: _categories,
          onCategoryChange: (c) => setState(() => _newCategory = c),
          onQtyChange: (q) => setState(() => _newQty = q),
          onAdd: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            final userId2 = context.read<AuthService>().currentUser!.id;
            context.read<DataService>().addShoppingItem(ShoppingItem(
              id: 'shop_${DateTime.now().millisecondsSinceEpoch}',
              userId: userId2,
              name: name,
              category: _newCategory,
              quantity: _newQty,
              createdAt: DateTime.now(),
            ));
            _nameCtrl.clear();
            setState(() => _newQty = 1);
          },
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int purchased, total;
  const _ProgressBar({required this.purchased, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : purchased / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$purchased de $total productos',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            Text('${(pct * 100).toInt()}%',
                style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppTheme.surfaceLight,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.success),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

class _CatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CatChip({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.2) : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.primary : AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: selected ? AppTheme.primary : AppTheme.textMuted),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: selected ? AppTheme.primary : AppTheme.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

class _CategoryGroup extends StatelessWidget {
  final String category;
  final IconData icon;
  final List<ShoppingItem> items;
  final void Function(String) onToggle, onDelete;

  const _CategoryGroup({
    required this.category,
    required this.icon,
    required this.items,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.textMuted),
              const SizedBox(width: 6),
              Text(category, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${items.length}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ),
            ],
          ),
        ),
        ...items.map((item) => _ShoppingTile(item: item, onToggle: onToggle, onDelete: onDelete)),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _ShoppingTile extends StatelessWidget {
  final ShoppingItem item;
  final void Function(String) onToggle, onDelete;

  const _ShoppingTile({required this.item, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: item.purchased ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: AppTheme.cardDecoration(),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => onToggle(item.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: item.purchased ? AppTheme.success : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: item.purchased ? AppTheme.success : AppTheme.textMuted, width: 2),
                ),
                child: item.purchased ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: item.purchased ? TextDecoration.lineThrough : null,
                  decorationColor: AppTheme.textMuted,
                ),
              ),
            ),
            if (item.quantity > 1)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('×${item.quantity}',
                    style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => onDelete(item.id),
              child: const Icon(Icons.close, size: 16, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddItemPanel extends StatelessWidget {
  final TextEditingController controller;
  final String category;
  final int quantity;
  final List<String> categories;
  final ValueChanged<String> onCategoryChange;
  final ValueChanged<int> onQtyChange;
  final VoidCallback onAdd;

  const _AddItemPanel({
    required this.controller,
    required this.category,
    required this.quantity,
    required this.categories,
    required this.onCategoryChange,
    required this.onQtyChange,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Añadir producto...',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  onSubmitted: (_) => onAdd(),
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(width: 8),
              // Qty
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => onQtyChange(quantity > 1 ? quantity - 1 : 1),
                      child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.remove, size: 14, color: AppTheme.textSecondary)),
                    ),
                    Text('$quantity', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
                    GestureDetector(
                      onTap: () => onQtyChange(quantity + 1),
                      child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.add, size: 14, color: AppTheme.textSecondary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Category selector
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((c) => GestureDetector(
                onTap: () => onCategoryChange(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: category == c ? AppTheme.secondary.withOpacity(0.15) : AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: category == c ? AppTheme.secondary : AppTheme.border),
                  ),
                  child: Text(c,
                      style: TextStyle(
                          fontSize: 12,
                          color: category == c ? AppTheme.secondary : AppTheme.textSecondary,
                          fontWeight: category == c ? FontWeight.w600 : FontWeight.normal)),
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
