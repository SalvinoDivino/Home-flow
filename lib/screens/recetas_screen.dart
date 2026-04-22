import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';

class RecetasScreen extends StatefulWidget {
  const RecetasScreen({super.key});

  @override
  State<RecetasScreen> createState() => _RecetasScreenState();
}

class _RecetasScreenState extends State<RecetasScreen> {
  String? _categoryFilter;
  String _search = '';

  static const List<String> _categories = [
    'General', 'Desayuno', 'Almuerzo', 'Cena', 'Snack', 'Postre',
    'Vegetariano', 'Pasta', 'Carne', 'Pescado', 'Batch Cooking',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final data = context.watch<DataService>();
    final userId = auth.currentUser!.id;

    var recipes = data.recipes;
    if (_categoryFilter != null) recipes = recipes.where((r) => r.category == _categoryFilter).toList();
    if (_search.isNotEmpty) {
      recipes = recipes.where((r) =>
          r.title.toLowerCase().contains(_search.toLowerCase()) ||
          r.ingredients.toLowerCase().contains(_search.toLowerCase())).toList();
    }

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
                  const SectionHeader(title: 'Recetas & Batch Cooking', icon: Icons.restaurant_menu_rounded),
                  const Spacer(),
                  _AddRecipeButton(onTap: () => _showRecipeForm(context, userId, data)),
                ],
              ),
              const SizedBox(height: 14),
              // Search
              TextField(
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Buscar receta...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppTheme.textMuted),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  suffixIcon: _search.isNotEmpty
                      ? GestureDetector(
                          onTap: () => setState(() => _search = ''),
                          child: const Icon(Icons.close, size: 16, color: AppTheme.textMuted))
                      : null,
                ),
              ),
            ],
          ),
        ),

        // Category chips
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _Chip(label: 'Todas', selected: _categoryFilter == null, onTap: () => setState(() => _categoryFilter = null)),
              ..._categories.map((c) => _Chip(
                    label: c,
                    selected: _categoryFilter == c,
                    onTap: () => setState(() => _categoryFilter = _categoryFilter == c ? null : c),
                  )),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Recipe grid
        Expanded(
          child: recipes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.restaurant_menu_rounded, color: AppTheme.textMuted, size: 64),
                      const SizedBox(height: 16),
                      Text('No hay recetas', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('Añade tu primera receta', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 280,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: recipes.length,
                  itemBuilder: (ctx, i) => _RecipeCard(
                    recipe: recipes[i],
                    onTap: () => _showRecipeDetail(context, recipes[i], userId, data),
                    onDelete: () => _confirmDelete(context, data, recipes[i].id),
                  ),
                ),
        ),
      ],
    );
  }

  void _showRecipeForm(BuildContext context, String userId, DataService data, {Recipe? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RecipeFormSheet(
        userId: userId,
        existing: existing,
        onSave: (r) => existing != null ? data.updateRecipe(r) : data.addRecipe(r),
      ),
    );
  }

  void _showRecipeDetail(BuildContext context, Recipe recipe, String userId, DataService data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RecipeDetailSheet(
        recipe: recipe,
        onEdit: () {
          Navigator.pop(context);
          _showRecipeForm(context, userId, data, existing: recipe);
        },
        onDelete: () {
          Navigator.pop(context);
          data.deleteRecipe(recipe.id);
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, DataService data, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Eliminar receta', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('¿Seguro?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () { data.deleteRecipe(id); Navigator.pop(context); },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.secondary.withOpacity(0.15) : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.secondary : AppTheme.border),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                color: selected ? AppTheme.secondary : AppTheme.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap, onDelete;

  const _RecipeCard({required this.recipe, required this.onTap, required this.onDelete});

  static const _catColors = {
    'Desayuno': Color(0xFFf59e0b),
    'Almuerzo': Color(0xFF3d5af1),
    'Cena': Color(0xFF6c4ef2),
    'Postre': Color(0xFFec4899),
    'Batch Cooking': Color(0xFF22c55e),
    'Vegetariano': Color(0xFF22c55e),
  };

  @override
  Widget build(BuildContext context) {
    final catColor = _catColors[recipe.category] ?? AppTheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppTheme.cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image / placeholder
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                height: 120,
                width: double.infinity,
                color: catColor.withOpacity(0.15),
                child: Icon(Icons.restaurant_menu_rounded, color: catColor.withOpacity(0.5), size: 48),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: catColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(recipe.category,
                        style: TextStyle(color: catColor, fontSize: 10, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 6),
                  Text(recipe.title,
                      style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(recipe.ingredients.split('\n').first,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddRecipeButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddRecipeButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text('Nueva', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ─── Recipe Form Sheet ────────────────────────────────────────────────────

class _RecipeFormSheet extends StatefulWidget {
  final String userId;
  final Recipe? existing;
  final void Function(Recipe) onSave;

  const _RecipeFormSheet({required this.userId, this.existing, required this.onSave});

  @override
  State<_RecipeFormSheet> createState() => _RecipeFormSheetState();
}

class _RecipeFormSheetState extends State<_RecipeFormSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _ingredientsCtrl;
  late TextEditingController _stepsCtrl;
  String _category = 'General';

  static const List<String> _categories = [
    'General', 'Desayuno', 'Almuerzo', 'Cena', 'Snack', 'Postre',
    'Vegetariano', 'Pasta', 'Carne', 'Pescado', 'Batch Cooking',
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _ingredientsCtrl = TextEditingController(text: widget.existing?.ingredients ?? '');
    _stepsCtrl = TextEditingController(text: widget.existing?.steps ?? '');
    _category = widget.existing?.category ?? 'General';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _ingredientsCtrl.dispose();
    _stepsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text(widget.existing != null ? 'Editar receta' : 'Nueva receta',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            TextField(controller: _titleCtrl, style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Título de la receta *'),
                textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 14),

            // Category
            DropdownButtonFormField<String>(
              value: _category,
              dropdownColor: AppTheme.surface,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),

            TextField(
              controller: _ingredientsCtrl,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'Ingredientes',
                hintText: 'Uno por línea...',
                alignLabelWithHint: true,
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 14),

            TextField(
              controller: _stepsCtrl,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'Pasos de preparación',
                hintText: 'Describe la preparación...',
                alignLabelWithHint: true,
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                final title = _titleCtrl.text.trim();
                if (title.isEmpty) return;
                final recipe = Recipe(
                  id: widget.existing?.id ?? 'recipe_${DateTime.now().millisecondsSinceEpoch}',
                  userId: widget.userId,
                  title: title,
                  category: _category,
                  ingredients: _ingredientsCtrl.text.trim(),
                  steps: _stepsCtrl.text.trim(),
                  createdAt: widget.existing?.createdAt ?? DateTime.now(),
                );
                widget.onSave(recipe);
                Navigator.pop(context);
              },
              child: Text(widget.existing != null ? 'Guardar cambios' : 'Guardar receta'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Recipe Detail Sheet ──────────────────────────────────────────────────

class _RecipeDetailSheet extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onEdit, onDelete;

  const _RecipeDetailSheet({required this.recipe, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: CustomScrollView(
          controller: ctrl,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Container(width: 40, height: 4,
                        decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
                  )),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(recipe.title,
                              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
                        ),
                        IconButton(icon: const Icon(Icons.edit_rounded, color: AppTheme.primary), onPressed: onEdit),
                        IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger), onPressed: onDelete),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(recipe.category, style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  if (recipe.ingredients.isNotEmpty) ...[
                    const _SectionDivider(label: '🥗 Ingredientes'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(recipe.ingredients, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.7)),
                    ),
                  ],
                  if (recipe.steps.isNotEmpty) ...[
                    const _SectionDivider(label: '👨‍🍳 Preparación'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                      child: Text(recipe.steps, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.7)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  final String label;
  const _SectionDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Text(label,  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}
