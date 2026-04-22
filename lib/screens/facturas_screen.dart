import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../widgets/section_header.dart';

class FacturasScreen extends StatefulWidget {
  const FacturasScreen({super.key});

  @override
  State<FacturasScreen> createState() => _FacturasScreenState();
}

class _FacturasScreenState extends State<FacturasScreen> {
  String _typeFilter = 'all';
  int _monthFilter = DateTime.now().month;
  int _yearFilter = DateTime.now().year;

  static const _types = {
    'all': 'Todos',
    'factura': 'Facturas',
    'gasto': 'Gastos',
    'mensualidad': 'Mensualidades',
  };

  static const _catColors = {
    'Hogar': Color(0xFF3d5af1),
    'Alimentación': Color(0xFF22c55e),
    'Transporte': Color(0xFFf59e0b),
    'Salud': Color(0xFFef4444),
    'Ocio': Color(0xFFec4899),
    'Educación': Color(0xFF8b5cf6),
    'General': Color(0xFF8892b0),
  };

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final data = context.watch<DataService>();
    final userId = auth.currentUser!.id;

    var bills = data.bills.where((b) => b.userId == userId).toList();
    if (_typeFilter != 'all') bills = bills.where((b) => b.type == _typeFilter).toList();
    bills = bills.where((b) => b.date.month == _monthFilter && b.date.year == _yearFilter).toList();
    bills.sort((a, b) => b.date.compareTo(a.date));

    final totalAmount = bills.fold(0.0, (sum, b) => sum + b.amount);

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
                  const SectionHeader(title: 'Facturas y Recibos', icon: Icons.receipt_long_rounded),
                  const Spacer(),
                  _AddButton(onTap: () => _showBillForm(context, userId, data)),
                ],
              ),
              const SizedBox(height: 14),

              // Month/year selector
              Row(
                children: [
                  _MonthSelector(
                    month: _monthFilter,
                    year: _yearFilter,
                    onChange: (m, y) => setState(() { _monthFilter = m; _yearFilter = y; }),
                  ),
                  const Spacer(),
                  // Total badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
                    ),
                    child: Text('${totalAmount.toStringAsFixed(2)} €',
                        style: const TextStyle(color: AppTheme.warning, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Type filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _types.entries.map((e) {
                    final selected = _typeFilter == e.key;
                    return GestureDetector(
                      onTap: () => setState(() => _typeFilter = e.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected ? AppTheme.primary.withOpacity(0.2) : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selected ? AppTheme.primary : AppTheme.border),
                        ),
                        child: Text(e.value,
                            style: TextStyle(
                                color: selected ? AppTheme.primary : AppTheme.textSecondary,
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Bill list
        Expanded(
          child: bills.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_rounded, color: AppTheme.textMuted, size: 64),
                      const SizedBox(height: 16),
                      Text('Sin facturas este mes', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: bills.length,
                  itemBuilder: (ctx, i) => _BillCard(
                    bill: bills[i],
                    catColors: _catColors,
                    onEdit: () => _showBillForm(context, userId, data, existing: bills[i]),
                    onDelete: () => _confirmDelete(context, data, bills[i].id),
                  ),
                ),
        ),
      ],
    );
  }

  void _showBillForm(BuildContext context, String userId, DataService data, {Bill? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BillFormSheet(
        userId: userId,
        existing: existing,
        onSave: (b) => existing != null ? data.updateBill(b) : data.addBill(b),
      ),
    );
  }

  void _confirmDelete(BuildContext context, DataService data, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Eliminar', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('¿Seguro?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () { data.deleteBill(id); Navigator.pop(context); },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  final int month, year;
  final void Function(int month, int year) onChange;

  const _MonthSelector({required this.month, required this.year, required this.onChange});

  static const _months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            final newMonth = month == 1 ? 12 : month - 1;
            final newYear = month == 1 ? year - 1 : year;
            onChange(newMonth, newYear);
          },
          child: const Icon(Icons.chevron_left_rounded, color: AppTheme.textSecondary),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          child: Text('${_months[month - 1]} $year',
              style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
        ),
        GestureDetector(
          onTap: () {
            final newMonth = month == 12 ? 1 : month + 1;
            final newYear = month == 12 ? year + 1 : year;
            onChange(newMonth, newYear);
          },
          child: const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}

class _BillCard extends StatelessWidget {
  final Bill bill;
  final Map<String, Color> catColors;
  final VoidCallback onEdit, onDelete;

  const _BillCard({required this.bill, required this.catColors, required this.onEdit, required this.onDelete});

  static const _typeIcons = {
    'factura': Icons.receipt_rounded,
    'gasto': Icons.payments_outlined,
    'mensualidad': Icons.autorenew_rounded,
  };

  static const _typeColors = {
    'factura': AppTheme.primary,
    'gasto': AppTheme.danger,
    'mensualidad': AppTheme.warning,
  };

  @override
  Widget build(BuildContext context) {
    final typeColor = _typeColors[bill.type] ?? AppTheme.primary;
    final catColor = catColors[bill.category] ?? AppTheme.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppTheme.cardDecoration(),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_typeIcons[bill.type] ?? Icons.receipt_rounded, color: typeColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bill.concept,
                        style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(bill.category, style: TextStyle(color: catColor, fontSize: 10, fontWeight: FontWeight.w500)),
                        ),
                        const SizedBox(width: 6),
                        Text('${bill.date.day}/${bill.date.month}/${bill.date.year}',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                        if (bill.vendor != null) ...[
                          const SizedBox(width: 6),
                          Text('· ${bill.vendor}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${bill.amount.toStringAsFixed(2)} €',
                      style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(10)),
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

// ─── Bill Form Sheet ──────────────────────────────────────────────────────

class _BillFormSheet extends StatefulWidget {
  final String userId;
  final Bill? existing;
  final void Function(Bill) onSave;

  const _BillFormSheet({required this.userId, this.existing, required this.onSave});

  @override
  State<_BillFormSheet> createState() => _BillFormSheetState();
}

class _BillFormSheetState extends State<_BillFormSheet> {
  late TextEditingController _conceptCtrl;
  late TextEditingController _amountCtrl;
  late TextEditingController _vendorCtrl;
  late TextEditingController _notesCtrl;
  String _category = 'General';
  String _type = 'gasto';
  DateTime _date = DateTime.now();

  static const _categories = ['General', 'Hogar', 'Alimentación', 'Transporte', 'Salud', 'Ocio', 'Educación'];
  static const _types = {'gasto': 'Gasto', 'factura': 'Factura', 'mensualidad': 'Mensualidad'};

  @override
  void initState() {
    super.initState();
    _conceptCtrl = TextEditingController(text: widget.existing?.concept ?? '');
    _amountCtrl = TextEditingController(text: widget.existing?.amount.toString() ?? '');
    _vendorCtrl = TextEditingController(text: widget.existing?.vendor ?? '');
    _notesCtrl = TextEditingController(text: widget.existing?.notes ?? '');
    _category = widget.existing?.category ?? 'General';
    _type = widget.existing?.type ?? 'gasto';
    _date = widget.existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _conceptCtrl.dispose();
    _amountCtrl.dispose();
    _vendorCtrl.dispose();
    _notesCtrl.dispose();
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
            Text(widget.existing != null ? 'Editar factura' : 'Nueva factura / gasto',
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Type selector
            Row(
              children: _types.entries.map((e) {
                final selected = _type == e.key;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _type = e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: EdgeInsets.only(right: e.key != _types.keys.last ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary.withOpacity(0.15) : AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? AppTheme.primary : AppTheme.border, width: 1.5),
                      ),
                      child: Center(child: Text(e.value,
                          style: TextStyle(color: selected ? AppTheme.primary : AppTheme.textSecondary,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.normal, fontSize: 13))),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            TextField(controller: _conceptCtrl, style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Concepto *'),
                textCapitalization: TextCapitalization.sentences),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: const InputDecoration(labelText: 'Importe (€) *', prefixIcon: Icon(Icons.euro_rounded, size: 16)),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _category,
                    dropdownColor: AppTheme.surface,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _category = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(controller: _vendorCtrl, style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Proveedor (opcional)'),
                textCapitalization: TextCapitalization.words),
            const SizedBox(height: 12),

            // Date picker
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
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
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.textMuted),
                    const SizedBox(width: 10),
                    Text('${_date.day}/${_date.month}/${_date.year}',
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(controller: _notesCtrl, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                decoration: const InputDecoration(labelText: 'Notas (opcional)', alignLabelWithHint: true),
                maxLines: 2),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                final concept = _conceptCtrl.text.trim();
                final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
                if (concept.isEmpty || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Concepto e importe son obligatorios'), backgroundColor: AppTheme.danger));
                  return;
                }
                final bill = Bill(
                  id: widget.existing?.id ?? 'bill_${DateTime.now().millisecondsSinceEpoch}',
                  userId: widget.userId,
                  concept: concept,
                  amount: amount,
                  category: _category,
                  type: _type,
                  vendor: _vendorCtrl.text.trim().isEmpty ? null : _vendorCtrl.text.trim(),
                  notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
                  date: _date,
                  createdAt: widget.existing?.createdAt ?? DateTime.now(),
                );
                widget.onSave(bill);
                Navigator.pop(context);
              },
              child: Text(widget.existing != null ? 'Guardar cambios' : 'Guardar factura'),
            ),
          ],
        ),
      ),
    );
  }
}
