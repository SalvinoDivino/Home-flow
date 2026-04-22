import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';

class TareasScreen extends StatefulWidget {
  const TareasScreen({super.key});

  @override
  State<TareasScreen> createState() => _TareasScreenState();
}

class _TareasScreenState extends State<TareasScreen> {
  String _filter = 'all'; // all, pending, completed
  TaskCategory? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final data = context.watch<DataService>();
    final userId = auth.currentUser!.id;

    var tasks = data.tasks.where((t) => t.userId == userId).toList();

    if (_filter == 'pending') tasks = tasks.where((t) => !t.completed).toList();
    if (_filter == 'completed') tasks = tasks.where((t) => t.completed).toList();
    if (_categoryFilter != null) tasks = tasks.where((t) => t.category == _categoryFilter).toList();

    // Sort: not completed first, then by priority desc
    tasks.sort((a, b) {
      if (a.completed != b.completed) return a.completed ? 1 : -1;
      return b.priority.index.compareTo(a.priority.index);
    });

    return Column(
      children: [
        // Header bar
        _TaskHeader(
          onAdd: () => _showTaskDialog(context, userId, data),
          filter: _filter,
          onFilterChange: (f) => setState(() => _filter = f),
        ),

        // Category filter
        _CategoryFilter(
          selected: _categoryFilter,
          onSelect: (c) => setState(() => _categoryFilter = c),
        ),

        // Task list
        Expanded(
          child: tasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline_rounded, color: AppTheme.textMuted, size: 64),
                      const SizedBox(height: 16),
                      Text('No hay tareas', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('Toca + para añadir una', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: tasks.length,
                  itemBuilder: (ctx, i) => _TaskCard(
                    task: tasks[i],
                    onToggle: () => data.toggleTask(tasks[i].id),
                    onEdit: () => _showTaskDialog(context, userId, data, existing: tasks[i]),
                    onDelete: () => _confirmDelete(context, data, tasks[i].id),
                  ),
                ),
        ),
      ],
    );
  }

  void _showTaskDialog(BuildContext context, String userId, DataService data, {Task? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaskFormSheet(
        userId: userId,
        existing: existing,
        onSave: (task) {
          if (existing != null) {
            data.updateTask(task);
          } else {
            data.addTask(task);
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, DataService data, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Eliminar tarea', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('¿Seguro que quieres eliminarla?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () {
              data.deleteTask(id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _TaskHeader extends StatelessWidget {
  final VoidCallback onAdd;
  final String filter;
  final ValueChanged<String> onFilterChange;

  const _TaskHeader({required this.onAdd, required this.filter, required this.onFilterChange});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SectionHeader(title: 'Tareas', icon: Icons.check_circle_outline_rounded),
              const Spacer(),
              _AddButton(onTap: onAdd),
            ],
          ),
          const SizedBox(height: 16),
          // Filter chips
          Row(
            children: [
              _FilterChip(label: 'Todas', value: 'all', selected: filter == 'all', onTap: onFilterChange),
              const SizedBox(width: 8),
              _FilterChip(label: 'Pendientes', value: 'pending', selected: filter == 'pending', onTap: onFilterChange),
              const SizedBox(width: 8),
              _FilterChip(label: 'Completadas', value: 'completed', selected: filter == 'completed', onTap: onFilterChange),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label, value;
  final bool selected;
  final ValueChanged<String> onTap;

  const _FilterChip({required this.label, required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.primary : AppTheme.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  final TaskCategory? selected;
  final ValueChanged<TaskCategory?> onSelect;

  const _CategoryFilter({this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const cats = TaskCategory.values;
    const labels = ['Hogar', 'Compra', 'Trabajo', 'Salud', 'Personal', 'Otro'];
    const icons = [
      Icons.home_rounded, Icons.shopping_cart_outlined, Icons.work_outline_rounded,
      Icons.favorite_outline_rounded, Icons.person_outline_rounded, Icons.more_horiz_rounded,
    ];

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cats.length + 1,
        itemBuilder: (ctx, i) {
          if (i == 0) {
            return GestureDetector(
              onTap: () => onSelect(null),
              child: _CategoryChip(label: 'Todas', icon: Icons.apps_rounded, selected: selected == null),
            );
          }
          final cat = cats[i - 1];
          return GestureDetector(
            onTap: () => onSelect(selected == cat ? null : cat),
            child: _CategoryChip(label: labels[i - 1], icon: icons[i - 1], selected: selected == cat),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;

  const _CategoryChip({required this.label, required this.icon, required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(right: 8, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppTheme.secondary.withOpacity(0.2) : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? AppTheme.secondary : AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: selected ? AppTheme.secondary : AppTheme.textMuted),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: selected ? AppTheme.secondary : AppTheme.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle, onEdit, onDelete;

  const _TaskCard({required this.task, required this.onToggle, required this.onEdit, required this.onDelete});

  static const _priorityColors = [AppTheme.success, AppTheme.warning, AppTheme.danger];
  static const _priorityLabels = ['Baja', 'Media', 'Alta'];
  static const _categoryLabels = ['Hogar', 'Compra', 'Trabajo', 'Salud', 'Personal', 'Otro'];

  @override
  Widget build(BuildContext context) {
    final pColor = _priorityColors[task.priority.index];
    return AnimatedOpacity(
      opacity: task.completed ? 0.55 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: AppTheme.cardDecoration(),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Priority bar
                Container(
                  width: 3,
                  height: 50,
                  decoration: BoxDecoration(color: pColor, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 14),

                // Checkbox
                GestureDetector(
                  onTap: onToggle,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: task.completed ? AppTheme.success : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: task.completed ? AppTheme.success : AppTheme.textMuted, width: 2),
                    ),
                    child: task.completed
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          decoration: task.completed ? TextDecoration.lineThrough : null,
                          decorationColor: AppTheme.textMuted,
                        ),
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(task.description,
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [
                          _Badge(label: _categoryLabels[task.category.index], color: AppTheme.primary),
                          _Badge(label: _priorityLabels[task.priority.index], color: pColor),
                          if (task.dueDate != null)
                            _Badge(
                              label: '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                              color: AppTheme.accent,
                              icon: Icons.calendar_today_rounded,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Delete
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.delete_outline_rounded, color: AppTheme.textMuted, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Badge({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon!, size: 10, color: color), const SizedBox(width: 3)],
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text('Añadir', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ─── Task Form Sheet ──────────────────────────────────────────────────────

class TaskFormSheet extends StatefulWidget {
  final String userId;
  final Task? existing;
  final void Function(Task) onSave;
  final DateTime? prefilledDate;

  const TaskFormSheet({
    super.key,
    required this.userId,
    this.existing,
    required this.onSave,
    this.prefilledDate,
  });

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TaskPriority _priority;
  late TaskCategory _category;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _priority = widget.existing?.priority ?? TaskPriority.medium;
    _category = widget.existing?.category ?? TaskCategory.home;
    _dueDate = widget.existing?.dueDate ?? widget.prefilledDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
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
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.existing != null ? 'Editar tarea' : 'Nueva tarea',
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Título de la tarea *'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 14),

            // Description
            TextField(
              controller: _descCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),

            // Priority
            Text('Prioridad', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: TaskPriority.values.map((p) {
                const labels = ['Baja', 'Media', 'Alta'];
                const colors = [AppTheme.success, AppTheme.warning, AppTheme.danger];
                final selected = _priority == p;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: EdgeInsets.only(right: p.index < 2 ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? colors[p.index].withOpacity(0.15) : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? colors[p.index] : AppTheme.border, width: 1.5),
                      ),
                      child: Center(
                        child: Text(labels[p.index],
                            style: TextStyle(color: selected ? colors[p.index] : AppTheme.textSecondary,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.normal, fontSize: 13)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Category
            Text('Categoría', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskCategory.values.map((c) {
                const labels = ['Hogar', 'Compra', 'Trabajo', 'Salud', 'Personal', 'Otro'];
                final selected = _category == c;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.primary.withOpacity(0.15) : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: selected ? AppTheme.primary : AppTheme.border),
                    ),
                    child: Text(labels[c.index],
                        style: TextStyle(
                            color: selected ? AppTheme.primary : AppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Due date
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                  builder: (ctx, child) => Theme(
                    data: ThemeData.dark().copyWith(
                      colorScheme: const ColorScheme.dark(primary: AppTheme.primary),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _dueDate != null ? AppTheme.primary : AppTheme.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        color: _dueDate != null ? AppTheme.primary : AppTheme.textMuted, size: 18),
                    const SizedBox(width: 12),
                    Text(
                      _dueDate != null
                          ? 'Vence: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                          : 'Añadir fecha límite (opcional)',
                      style: TextStyle(
                          color: _dueDate != null ? AppTheme.textPrimary : AppTheme.textMuted, fontSize: 14),
                    ),
                    if (_dueDate != null) ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: const Icon(Icons.close, size: 16, color: AppTheme.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _save,
              child: Text(widget.existing != null ? 'Guardar cambios' : 'Crear tarea'),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El título es obligatorio'), backgroundColor: AppTheme.danger),
      );
      return;
    }

    final task = Task(
      id: widget.existing?.id ?? 'task_${DateTime.now().millisecondsSinceEpoch}',
      userId: widget.userId,
      title: title,
      description: _descCtrl.text.trim(),
      completed: widget.existing?.completed ?? false,
      priority: _priority,
      category: _category,
      dueDate: _dueDate,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    widget.onSave(task);
    Navigator.pop(context);
  }
}

// Private alias for internal use
class _TaskFormSheet extends TaskFormSheet {
  const _TaskFormSheet({
    required super.userId,
    super.existing,
    required super.onSave,
    super.prefilledDate,
  });
}
