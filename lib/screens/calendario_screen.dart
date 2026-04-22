import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';
import 'tareas_screen.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _format = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final data = context.watch<DataService>();
    final userId = auth.currentUser!.id;

    final selectedEvents = _selectedDay != null ? data.eventsForDay(_selectedDay!) : <CalendarEvent>[];
    final selectedTasks = _selectedDay != null
        ? data.tasks.where((t) =>
            t.dueDate != null &&
            t.dueDate!.year == _selectedDay!.year &&
            t.dueDate!.month == _selectedDay!.month &&
            t.dueDate!.day == _selectedDay!.day).toList()
        : <Task>[];

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Row(
            children: [
              const SectionHeader(title: 'Calendario Familiar', icon: Icons.calendar_month_rounded),
              const Spacer(),
              _AddEventButton(onTap: () => _showAddOptions(context, userId, data, _selectedDay ?? DateTime.now())),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Calendar widget
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: AppTheme.cardDecoration(),
          child: TableCalendar<CalendarEvent>(
            firstDay: DateTime(2020),
            lastDay: DateTime(2030),
            focusedDay: _focusedDay,
            selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
            calendarFormat: _format,
            eventLoader: (day) => data.eventsForDay(day),
            startingDayOfWeek: StartingDayOfWeek.monday,
            locale: 'es_ES',
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onDayLongPressed: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
              _showAddOptions(context, userId, data, selected);
            },
            onFormatChanged: (f) => setState(() => _format = f),
            onPageChanged: (focused) => _focusedDay = focused,
            calendarStyle: CalendarStyle(
              defaultTextStyle: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              weekendTextStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              outsideTextStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14),
              disabledTextStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14),
              todayDecoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.3),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primary, width: 2),
              ),
              todayTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              selectedDecoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              markerDecoration: const BoxDecoration(color: AppTheme.secondary, shape: BoxShape.circle),
              markerSize: 5,
              markerMargin: const EdgeInsets.only(top: 2),
              weekNumberTextStyle: const TextStyle(color: AppTheme.textMuted),
              cellMargin: const EdgeInsets.all(4),
            ),
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: true,
              titleTextStyle: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
              formatButtonTextStyle: TextStyle(color: AppTheme.primary, fontSize: 12),
              formatButtonDecoration: BoxDecoration(
                border: Border.fromBorderSide(BorderSide(color: AppTheme.primary)),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              leftChevronIcon: Icon(Icons.chevron_left_rounded, color: AppTheme.textSecondary),
              rightChevronIcon: Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
            ),
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w500),
              weekendStyle: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Selected day info
        if (_selectedDay != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                  ),
                  child: Text(
                    _formatDay(_selectedDay!),
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${selectedEvents.length} eventos · ${selectedTasks.length} tareas',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                const Spacer(),
                // Quick add
                GestureDetector(
                  onTap: () => _showAddOptions(context, userId, data, _selectedDay!),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                    ),
                    child: const Icon(Icons.add, color: AppTheme.primary, size: 16),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 12),

        // Events & tasks list for selected day
        Expanded(
          child: (selectedEvents.isEmpty && selectedTasks.isEmpty)
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_busy_rounded, color: AppTheme.textMuted, size: 48),
                      const SizedBox(height: 10),
                      Text('Sin eventos este día', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                      const SizedBox(height: 6),
                      Text('Mantén pulsado el día o toca +', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  children: [
                    ...selectedEvents.map((e) => _EventTile(
                          event: e,
                          onEdit: () => _showEventForm(context, userId, data, existing: e),
                          onDelete: () => data.deleteEvent(e.id),
                        )),
                    ...selectedTasks.map((t) => _TaskDueTile(task: t)),
                  ],
                ),
        ),
      ],
    );
  }

  void _showAddOptions(BuildContext context, String userId, DataService data, DateTime day) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('Añadir para el ${day.day}/${day.month}/${day.year}',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _OptionRow(
              icon: Icons.event_rounded,
              color: AppTheme.primary,
              label: 'Nuevo evento',
              subtitle: 'Añadir al calendario',
              onTap: () {
                Navigator.pop(context);
                _showEventForm(context, userId, data, prefillDate: day);
              },
            ),
            const SizedBox(height: 12),
            _OptionRow(
              icon: Icons.check_circle_outline_rounded,
              color: AppTheme.success,
              label: 'Nueva tarea',
              subtitle: 'Con fecha límite en este día',
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => TaskFormSheet(
                    userId: userId,
                    prefilledDate: day,
                    onSave: data.addTask,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showEventForm(BuildContext context, String userId, DataService data, {CalendarEvent? existing, DateTime? prefillDate}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EventFormSheet(
        userId: userId,
        existing: existing,
        prefillDate: prefillDate,
        onSave: (e) => existing != null ? data.updateEvent(e) : data.addEvent(e),
      ),
    );
  }

  String _formatDay(DateTime d) {
    const dias = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
    const meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return '${dias[d.weekday - 1]} ${d.day} ${meses[d.month - 1]} ${d.year}';
  }
}

// ─── Option Row ───────────────────────────────────────────────────────────

class _OptionRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, subtitle;
  final VoidCallback onTap;

  const _OptionRow({required this.icon, required this.color, required this.label, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.cardDecoration(),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
                Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textMuted),
          ],
        ),
      ),
    );
  }
}

// ─── Event Tile ───────────────────────────────────────────────────────────

class _EventTile extends StatelessWidget {
  final CalendarEvent event;
  final VoidCallback onEdit, onDelete;

  const _EventTile({required this.event, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: AppTheme.cardDecoration(),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 4, height: 40,
                decoration: BoxDecoration(color: event.colorValue, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 12),
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: event.colorValue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.event_rounded, color: event.colorValue, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
                    if (event.description.isNotEmpty)
                      Text(event.description, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Task Due Tile ────────────────────────────────────────────────────────

class _TaskDueTile extends StatelessWidget {
  final Task task;
  const _TaskDueTile({required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.success.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.success.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            task.completed ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
            color: AppTheme.success,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                decoration: task.completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text('Tarea', style: TextStyle(color: AppTheme.success, fontSize: 10, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── Event Form Sheet ─────────────────────────────────────────────────────

class _EventFormSheet extends StatefulWidget {
  final String userId;
  final CalendarEvent? existing;
  final DateTime? prefillDate;
  final void Function(CalendarEvent) onSave;

  const _EventFormSheet({required this.userId, this.existing, this.prefillDate, required this.onSave});

  @override
  State<_EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<_EventFormSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late DateTime _date;
  String _color = '#3d5af1';

  static const _colorOptions = [
    '#3d5af1', '#6c4ef2', '#22c55e', '#f59e0b',
    '#ef4444', '#ec4899', '#00d4ff', '#8b5cf6',
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _date = widget.existing?.date ?? widget.prefillDate ?? DateTime.now();
    _color = widget.existing?.color ?? '#3d5af1';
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
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text(widget.existing != null ? 'Editar evento' : 'Nuevo evento',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            TextField(controller: _titleCtrl, style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Título del evento *'),
                textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 12),

            TextField(controller: _descCtrl, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                decoration: const InputDecoration(labelText: 'Descripción (opcional)', alignLabelWithHint: true),
                maxLines: 2, textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 16),

            // Date picker
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  builder: (ctx, child) => Theme(
                    data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.primary)),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 10),
                    Text('${_date.day}/${_date.month}/${_date.year}',
                        style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Color picker
            Text('Color del evento', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              children: _colorOptions.map((hex) {
                final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
                return GestureDetector(
                  onTap: () => setState(() => _color = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 10),
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: _color == hex ? Colors.white : Colors.transparent, width: 2.5),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                final title = _titleCtrl.text.trim();
                if (title.isEmpty) return;
                widget.onSave(CalendarEvent(
                  id: widget.existing?.id ?? 'event_${DateTime.now().millisecondsSinceEpoch}',
                  userId: widget.userId,
                  title: title,
                  description: _descCtrl.text.trim(),
                  date: _date,
                  color: _color,
                  createdAt: widget.existing?.createdAt ?? DateTime.now(),
                ));
                Navigator.pop(context);
              },
              child: Text(widget.existing != null ? 'Guardar cambios' : 'Crear evento'),
            ),
          ],
        ),
      ),
    );
  }
}
