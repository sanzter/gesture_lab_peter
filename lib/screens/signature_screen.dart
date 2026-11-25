import 'dart:ui';
import 'package:flutter/material.dart';

class SignatureScreen extends StatefulWidget {
  const SignatureScreen({super.key});

  @override
  State<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends State<SignatureScreen> {
  final List<Map<String, dynamic>> _strokes = [];
  Color _selectedColor = const Color(0xFF0F172A);

  final List<Color> _penColors = const [
    Color(0xFF0F172A), // Hitam
    Color(0xFF2563EB), // Biru
    Color(0xFFDC2626), // Merah
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen 5: Kanvas Tanda Tangan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Bar Pilihan Warna Pena & Tombol Hapus Kanvas
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Warna:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 10),
                      ..._penColors.map((color) {
                        final isSelected = _selectedColor == color;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColor = color),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF38BDF8)
                                    : Colors.white,
                                width: isSelected ? 3 : 1.5,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                        );
                      }),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.clear()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Hapus Kanvas'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Area Kanvas Tanda Tangan
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF94A3B8), width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    children: [
                      if (_strokes.isEmpty)
                        const Center(
                          child: Text(
                            'Goreskan tanda tangan Anda di area ini',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (details) {
                          setState(() {
                            _strokes.add({
                              'points': <Offset>[details.localPosition],
                              'color': _selectedColor,
                            });
                          });
                        },
                        onPanUpdate: (details) {
                          setState(() {
                            (_strokes.last['points'] as List<Offset>)
                                .add(details.localPosition);
                          });
                        },
                        onPanEnd: (_) => setState(() {}),
                        child: CustomPaint(
                          painter: _SignaturePainter(strokes: _strokes),
                          size: Size.infinite,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Map<String, dynamic>> strokes;

  _SignaturePainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);

    for (final stroke in strokes) {
      final points = stroke['points'] as List<Offset>;
      final color = stroke['color'] as Color;
      if (points.isEmpty) continue;

      final paint = Paint()
        ..color = color
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (points.length == 1) {
        canvas.drawPoints(PointMode.points, points, paint);
      } else {
        for (int i = 0; i < points.length - 1; i++) {
          canvas.drawLine(points[i], points[i + 1], paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}