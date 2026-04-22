import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final data = context.watch<DataService>();
    final user = auth.currentUser!;
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12 ? 'Buenos días' : hour < 19 ? 'Buenas tardes' : 'Buenas noches';

    final pendingTasks = data.tasks.where((t) => !t.completed && t.userId == user.id).toList();
    final todayEvents = data.eventsForDay(now);
    final monthBills = data.bills
        .where((b) => b.date.year == now.year && b.date.month == now.month)
        .fold(0.0, (sum, b) => sum + b.amount);
    final pendingShop = data.shopping.where((s) => !s.purchased).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome header
          _WelcomeHeader(greeting: greeting, user: user),
          const SizedBox(height: 28),

          // Stats row
          SectionHeader(title: 'Resumen', icon: Icons.insights_rounded),
          const SizedBox(height: 14),
          _StatsGrid(
            pendingTasks: pendingTasks.length,
            todayEvents: todayEvents.length,
            monthBills: monthBills,
            pendingShop: pendingShop,
          ),
          const SizedBox(height: 28),

          // Pending tasks
          SectionHeader(title: 'Tareas pendientes', icon: Icons.check_circle_outline_rounded),
          const SizedBox(height: 14),
          if (pendingTasks.isEmpty)
            _EmptyState(
              icon: Icons.celebration_rounded,
              message: '¡Todo al día! No tienes tareas pendientes.',
            )
          else
            ...pendingTasks.take(5).map((t) => _TaskPreviewTile(task: t)),

          const SizedBox(height: 28),

          // Today's events
          SectionHeader(title: 'Eventos de hoy', icon: Icons.event_rounded),
          const SizedBox(height: 14),
          if (todayEvents.isEmpty)
            _EmptyState(
              icon: Icons.calendar_today_rounded,
              message: 'No hay eventos para hoy.',
            )
          else
            ...todayEvents.map((e) => _EventPreviewTile(event: e)),

          const SizedBox(height: 28),

          // Shopping preview
          SectionHeader(title: 'Lista de la compra', icon: Icons.shopping_cart_outlined),
          const SizedBox(height: 14),
          if (data.shopping.isEmpty)
            _EmptyState(icon: Icons.shopping_basket_outlined, message: 'La lista de la compra está vacía.')
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.cardDecoration(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: data.shopping
                    .where((s) => !s.purchased)
                    .take(10)
                    .map((s) => Chip(
                          label: Text('${s.name} ×${s.quantity}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary)),
                          backgroundColor: AppTheme.surfaceLight,
                          side: const BorderSide(color: AppTheme.border),
                        ))
                    .toList(),
              ),
            ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  final String greeting;
  final UserProfile user;

  const _WelcomeHeader({required this.greeting, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            user.colorValue.withOpacity(0.15),
            AppTheme.secondary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: user.colorValue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: user.colorValue.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: user.colorValue.withOpacity(0.5), width: 2),
            ),
            child: Center(child: Text(user.avatar, style: const TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting,',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
                Text(
                  user.name,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(DateTime.now()),
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const dias = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
    const meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
        'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
    return '${dias[d.weekday - 1].substring(0, 1).toUpperCase()}${dias[d.weekday - 1].substring(1)}, ${d.day} de ${meses[d.month - 1]} de ${d.year}';
  }
}

class _StatsGrid extends StatelessWidget {
  final int pendingTasks;
  final int todayEvents;
  final double monthBills;
  final int pendingShop;

  const _StatsGrid({
    required this.pendingTasks,
    required this.todayEvents,
    required this.monthBills,
    required this.pendingShop,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        StatCard(
          label: 'Tareas pendientes',
          value: '$pendingTasks',
          icon: Icons.check_circle_outline_rounded,
          color: AppTheme.primary,
        ),
        StatCard(
          label: 'Eventos hoy',
          value: '$todayEvents',
          icon: Icons.event_rounded,
          color: AppTheme.accent,
        ),
        StatCard(
          label: 'Gasto mensual',
          value: '${monthBills.toStringAsFixed(2)}€',
          icon: Icons.receipt_long_rounded,
          color: AppTheme.warning,
        ),
        StatCard(
          label: 'Por comprar',
          value: '$pendingShop',
          icon: Icons.shopping_cart_outlined,
          color: AppTheme.success,
        ),
      ],
    );
  }
}

class _TaskPreviewTile extends StatelessWidget {
  final Task task;
  const _TaskPreviewTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final colors = [AppTheme.danger, AppTheme.warning, AppTheme.success];
    final priorityColor = colors[task.priority.index];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: priorityColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title,
                    style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 14)),
                if (task.dueDate != null)
                  Text('Vence: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Consumer<DataService>(
            builder: (ctx, data, _) => GestureDetector(
              onTap: () => data.toggleTask(task.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: task.completed ? AppTheme.success : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: task.completed ? AppTheme.success : AppTheme.textMuted,
                    width: 2,
                  ),
                ),
                child: task.completed
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventPreviewTile extends StatelessWidget {
  final CalendarEvent event;
  const _EventPreviewTile({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: event.colorValue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: event.colorValue.withOpacity(0.4)),
            ),
            child: Icon(Icons.event_rounded, color: event.colorValue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title,
                    style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 14)),
                if (event.description.isNotEmpty)
                  Text(event.description,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textMuted, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
