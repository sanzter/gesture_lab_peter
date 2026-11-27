import 'package:flutter/material.dart';
import 'drag_canvas_screen.dart';

class TapGestureScreen extends StatefulWidget {
  const TapGestureScreen({super.key});

  @override
  State<TapGestureScreen> createState() => _TapGestureScreenState();
}

class _TapGestureScreenState extends State<TapGestureScreen> {
  int _tapCount = 0;
  bool _isLiked = false;
  int _colorIndex = 0;
  String _lastGesture = 'Belum ada sentuhan';
  final List<String> _logs = [];

  final List<Color> _cardColors = const [
    Color(0xFF2563EB),
    Color(0xFF0D9488),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen 2: Tap & Long Press'),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DragCanvasScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _tapCount++;
                  _colorIndex = (_colorIndex + 1) % _cardColors.length;
                  _lastGesture = 'onTap (Total: $_tapCount)';
                  _logs.insert(0, _lastGesture);
                });
              },
              onDoubleTap: () {
                setState(() {
                  _isLiked = !_isLiked;
                  _lastGesture =
                      _isLiked ? 'onDoubleTap (Liked)' : 'onDoubleTap (Unliked)';
                  _logs.insert(0, _lastGesture);
                });
              },
              onLongPress: () {
                setState(() {
                  _tapCount = 0;
                  _colorIndex = 0;
                  _isLiked = false;
                  _lastGesture = 'onLongPress (Reset)';
                  _logs.insert(0, _lastGesture);
                });
              },
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: _cardColors[_colorIndex],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isLiked ? Icons.favorite : Icons.touch_app,
                      color: _isLiked ? Colors.redAccent : Colors.white,
                      size: 56,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Jumlah Ketukan: $_tapCount',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Status: $_lastGesture',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Sentuhan:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => _logs.clear()),
                  child: const Text('Bersihkan'),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _logs.length,
                itemBuilder: (context, index) => Text(_logs[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}