import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class PizarraScreen extends StatefulWidget {
  const PizarraScreen({super.key});

  @override
  State<PizarraScreen> createState() => _PizarraScreenState();
}

class _PizarraScreenState extends State<PizarraScreen> {
  final List<_Stroke> _strokes = [];
  _Stroke? _currentStroke;
  Color _selectedColor = Colors.white;
  double _strokeWidth = 4.0;
  bool _isEraser = false;
  String _tool = 'pen'; // pen, eraser, text

  final List<Color> _palette = [
    Colors.white,
    const Color(0xFF3d5af1),
    const Color(0xFF6c4ef2),
    const Color(0xFF22c55e),
    const Color(0xFFf59e0b),
    const Color(0xFFef4444),
    const Color(0xFFec4899),
    const Color(0xFF00d4ff),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header with tools
        _PizarraToolbar(
          selectedColor: _selectedColor,
          strokeWidth: _strokeWidth,
          tool: _tool,
          palette: _palette,
          onColorChange: (c) => setState(() {
            _selectedColor = c;
            _isEraser = false;
            _tool = 'pen';
          }),
          onWidthChange: (w) => setState(() => _strokeWidth = w),
          onToolChange: (t) => setState(() {
            _tool = t;
            _isEraser = t == 'eraser';
          }),
          onClear: _confirmClear,
          onUndo: _undo,
          hasStrokes: _strokes.isNotEmpty,
        ),

        // Canvas
        Expanded(
          child: GestureDetector(
            onPanStart: (d) {
              if (_tool == 'text') return;
              setState(() {
                _currentStroke = _Stroke(
                  points: [d.localPosition],
                  color: _isEraser ? const Color(0xFF080c1f) : _selectedColor,
                  width: _isEraser ? _strokeWidth * 3 : _strokeWidth,
                );
              });
            },
            onPanUpdate: (d) {
              if (_tool == 'text' || _currentStroke == null) return;
              setState(() => _currentStroke!.points.add(d.localPosition));
            },
            onPanEnd: (_) {
              if (_currentStroke != null) {
                setState(() {
                  _strokes.add(_currentStroke!);
                  _currentStroke = null;
                });
              }
            },
            onTapUp: (d) {
              if (_tool == 'text') {
                _addTextAt(context, d.localPosition);
              }
            },
            child: Container(
              color: const Color(0xFF080c1f),
              child: CustomPaint(
                painter: _CanvasPainter(
                  strokes: _strokes,
                  currentStroke: _currentStroke,
                ),
                child: Container(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _undo() {
    if (_strokes.isNotEmpty) setState(() => _strokes.removeLast());
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Limpiar pizarra', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('¿Borrar todo el contenido?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () { setState(() => _strokes.clear()); Navigator.pop(context); },
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );
  }

  Future<void> _addTextAt(BuildContext context, Offset position) async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Añadir texto', style: TextStyle(color: AppTheme.textPrimary)),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(hintText: 'Escribe algo...'),
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Añadir')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _strokes.add(_Stroke.text(
        text: result,
        position: position,
        color: _selectedColor,
        fontSize: _strokeWidth * 4 + 8,
      )));
    }
  }
}

// ─── Toolbar ──────────────────────────────────────────────────────────────

class _PizarraToolbar extends StatelessWidget {
  final Color selectedColor;
  final double strokeWidth;
  final String tool;
  final List<Color> palette;
  final ValueChanged<Color> onColorChange;
  final ValueChanged<double> onWidthChange;
  final ValueChanged<String> onToolChange;
  final void Function(BuildContext) onClear;
  final VoidCallback onUndo;
  final bool hasStrokes;

  const _PizarraToolbar({
    required this.selectedColor,
    required this.strokeWidth,
    required this.tool,
    required this.palette,
    required this.onColorChange,
    required this.onWidthChange,
    required this.onToolChange,
    required this.onClear,
    required this.onUndo,
    required this.hasStrokes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SectionHeader(title: 'Pizarra', icon: Icons.draw_rounded),
              const Spacer(),
              // Tool buttons
              _ToolBtn(icon: Icons.edit_rounded, label: 'Lápiz', selected: tool == 'pen', onTap: () => onToolChange('pen')),
              const SizedBox(width: 6),
              _ToolBtn(icon: Icons.text_fields_rounded, label: 'Texto', selected: tool == 'text', onTap: () => onToolChange('text')),
              const SizedBox(width: 6),
              _ToolBtn(icon: Icons.auto_fix_normal_rounded, label: 'Borrar', selected: tool == 'eraser', onTap: () => onToolChange('eraser')),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: hasStrokes ? onUndo : null,
                child: Icon(Icons.undo_rounded, color: hasStrokes ? AppTheme.textSecondary : AppTheme.textMuted, size: 22),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: hasStrokes ? () => onClear(context) : null,
                child: Icon(Icons.delete_sweep_rounded, color: hasStrokes ? AppTheme.danger : AppTheme.textMuted, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Color palette
              ...palette.map((c) => GestureDetector(
                onTap: () => onColorChange(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selectedColor == c ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: selectedColor == c ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 6)] : [],
                  ),
                ),
              )),
              const SizedBox(width: 12),
              const Icon(Icons.line_weight_rounded, size: 16, color: AppTheme.textMuted),
              Expanded(
                child: Slider(
                  value: strokeWidth,
                  min: 1,
                  max: 20,
                  activeColor: AppTheme.primary,
                  inactiveColor: AppTheme.surfaceLight,
                  onChanged: onWidthChange,
                ),
              ),
              Text(strokeWidth.toInt().toString(),
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToolBtn({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.2) : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppTheme.primary : AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? AppTheme.primary : AppTheme.textSecondary),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: selected ? AppTheme.primary : AppTheme.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

// ─── Painting ─────────────────────────────────────────────────────────────

class _Stroke {
  final List<Offset> points;
  final Color color;
  final double width;
  final String? text;
  final Offset? textPosition;
  final double fontSize;

  _Stroke({required this.points, required this.color, required this.width})
      : text = null,
        textPosition = null,
        fontSize = 16;

  _Stroke.text({required String text, required Offset position, required Color color, required double fontSize})
      : points = [],
        color = color,
        width = 0,
        text = text,
        textPosition = position,
        fontSize = fontSize;

  bool get isText => text != null;
}

class _CanvasPainter extends CustomPainter {
  final List<_Stroke> strokes;
  final _Stroke? currentStroke;

  const _CanvasPainter({required this.strokes, this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in [...strokes, if (currentStroke != null) currentStroke!]) {
      if (stroke.isText) {
        _drawText(canvas, stroke);
      } else {
        _drawStroke(canvas, stroke);
      }
    }
  }

  void _drawStroke(Canvas canvas, _Stroke stroke) {
    final paint = Paint()
      ..color = stroke.color
      ..strokeWidth = stroke.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (int i = 0; i < stroke.points.length; i++) {
      if (i == 0) {
        path.moveTo(stroke.points[i].dx, stroke.points[i].dy);
      } else {
        final prev = stroke.points[i - 1];
        final curr = stroke.points[i];
        final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
        path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawText(Canvas canvas, _Stroke stroke) {
    if (stroke.textPosition == null || stroke.text == null) return;
    final tp = TextPainter(
      text: TextSpan(
          text: stroke.text,
          style: TextStyle(color: stroke.color, fontSize: stroke.fontSize, fontWeight: FontWeight.w500)),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, stroke.textPosition!);
  }

  @override
  bool shouldRepaint(_CanvasPainter old) => true;
}
