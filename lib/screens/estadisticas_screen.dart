import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataService>();
    final auth = context.watch<AuthService>();

    final completedTasks = data.tasks.where((t) => t.completed).length;
    final pendingTasks = data.tasks.where((t) => !t.completed).length;
    final totalRecipes = data.recipes.length;
    final totalShop = data.shopping.length;

    // Bills by month for the year
    final billsByMonth = List.generate(12, (i) {
      final month = i + 1;
      return data.bills
          .where((b) => b.date.year == _year && b.date.month == month)
          .fold(0.0, (sum, b) => sum + b.amount);
    });

    // Bills by category
    final billsByCategory = <String, double>{};
    for (final b in data.bills.where((b) => b.date.year == _year)) {
      billsByCategory[b.category] = (billsByCategory[b.category] ?? 0) + b.amount;
    }

    // Tasks by category
    final tasksByCategory = <String, int>{};
    const catLabels = ['Hogar', 'Compra', 'Trabajo', 'Salud', 'Personal', 'Otro'];
    for (final t in data.tasks) {
      final label = catLabels[t.category.index];
      tasksByCategory[label] = (tasksByCategory[label] ?? 0) + 1;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Estadísticas', icon: Icons.bar_chart_rounded),
          const SizedBox(height: 20),

          // Summary cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              StatCard(label: 'Completadas', value: '$completedTasks', icon: Icons.check_circle_rounded, color: AppTheme.success),
              StatCard(label: 'Pendientes', value: '$pendingTasks', icon: Icons.pending_actions_rounded, color: AppTheme.warning),
              StatCard(label: 'Recetas', value: '$totalRecipes', icon: Icons.restaurant_menu_rounded, color: AppTheme.secondary),
              StatCard(label: 'Productos lista', value: '$totalShop', icon: Icons.shopping_cart_outlined, color: AppTheme.accent),
            ],
          ),

          const SizedBox(height: 28),

          // Bills by month chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SectionHeader(title: 'Gastos mensuales', icon: Icons.trending_up_rounded),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _year--),
                    child: const Icon(Icons.chevron_left_rounded, color: AppTheme.textSecondary),
                  ),
                  Text('$_year', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                  GestureDetector(
                    onTap: () => setState(() => _year++),
                    child: const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          _BillsBarChart(billsByMonth: billsByMonth),

          const SizedBox(height: 28),

          // Bills by category (pie)
          if (billsByCategory.isNotEmpty) ...[
            const SectionHeader(title: 'Gastos por categoría', icon: Icons.pie_chart_rounded),
            const SizedBox(height: 14),
            _BillsPieChart(billsByCategory: billsByCategory),
            const SizedBox(height: 28),
          ],

          // Tasks by category (bar)
          if (tasksByCategory.isNotEmpty) ...[
            const SectionHeader(title: 'Tareas por categoría', icon: Icons.assignment_rounded),
            const SizedBox(height: 14),
            _TasksBarChart(tasksByCategory: tasksByCategory),
            const SizedBox(height: 40),
          ],
        ],
      ),
    );
  }
}

// ─── Charts ───────────────────────────────────────────────────────────────

class _BillsBarChart extends StatelessWidget {
  final List<double> billsByMonth;

  const _BillsBarChart({required this.billsByMonth});

  static const _months = ['E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

  @override
  Widget build(BuildContext context) {
    final maxY = billsByMonth.isEmpty ? 100.0 : (billsByMonth.reduce((a, b) => a > b ? a : b) * 1.2);

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: BarChart(
        BarChartData(
          maxY: maxY == 0 ? 100 : maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Text(_months[v.toInt()],
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (v, _) => Text('${v.toInt()}€',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 9)),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(12, (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: billsByMonth[i],
                gradient: LinearGradient(
                  colors: [AppTheme.primary, AppTheme.secondary],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                width: 14,
                borderRadius: BorderRadius.circular(4),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxY == 0 ? 100 : maxY,
                  color: AppTheme.surfaceLight,
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }
}

class _BillsPieChart extends StatelessWidget {
  final Map<String, double> billsByCategory;

  const _BillsPieChart({required this.billsByCategory});

  static const _catColors = [
    AppTheme.primary, AppTheme.secondary, AppTheme.success, AppTheme.warning,
    AppTheme.danger, Color(0xFFec4899), AppTheme.accent, Color(0xFF8b5cf6),
  ];

  @override
  Widget build(BuildContext context) {
    final entries = billsByCategory.entries.toList();
    final total = entries.fold(0.0, (s, e) => s + e.value);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: PieChart(
              PieChartData(
                sections: List.generate(entries.length, (i) {
                  final pct = entries[i].value / total * 100;
                  return PieChartSectionData(
                    value: entries[i].value,
                    color: _catColors[i % _catColors.length],
                    title: '${pct.toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    radius: 65,
                  );
                }),
                centerSpaceRadius: 30,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(entries.length, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(width: 10, height: 10,
                        decoration: BoxDecoration(color: _catColors[i % _catColors.length], shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(entries[i].key,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                          overflow: TextOverflow.ellipsis),
                    ),
                    Text('${entries[i].value.toStringAsFixed(0)}€',
                        style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}

class _TasksBarChart extends StatelessWidget {
  final Map<String, int> tasksByCategory;

  const _TasksBarChart({required this.tasksByCategory});

  @override
  Widget build(BuildContext context) {
    final entries = tasksByCategory.entries.toList();
    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble() * 1.2;

    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: BarChart(
        BarChartData(
          maxY: maxY == 0 ? 10 : maxY,
          gridData: FlGridData(
            show: true, drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  if (v.toInt() >= entries.length) return const Text('');
                  final label = entries[v.toInt()].key;
                  return Text(label.length > 5 ? label.substring(0, 5) : label,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 9));
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true, reservedSize: 28,
                getTitlesWidget: (v, _) => Text('${v.toInt()}',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 9)),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(entries.length, (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: entries[i].value.toDouble(),
                color: AppTheme.secondary,
                width: 18,
                borderRadius: BorderRadius.circular(4),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true, toY: maxY == 0 ? 10 : maxY, color: AppTheme.surfaceLight,
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }
}
