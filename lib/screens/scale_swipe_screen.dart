import 'package:flutter/material.dart';

class ScaleSwipeScreen extends StatefulWidget {
  const ScaleSwipeScreen({super.key});

  @override
  State<ScaleSwipeScreen> createState() => _ScaleSwipeScreenState();
}

class _ScaleSwipeScreenState extends State<ScaleSwipeScreen> {
  int _currentIndex = 0;
  double _currentScale = 1.0;
  double _baseScale = 1.0;
  double _currentRotation = 0.0;
  double _baseRotation = 0.0;

  double _dragOffsetX = 0.0;
  bool _isAnimating = false;
  String _lastDecision = 'Belum ada keputusan';

  static const double _swipeThreshold = 120.0;

  final List<Map<String, Object>> _galleryItems = const [
    {
      'title': 'Eksplorasi Pegunungan',
      'tag': 'KARTU 1 / 3',
      'desc': 'Geser kanan (SETUJU) atau kiri (LEWATI) melewati 120 px.',
      'icon': Icons.terrain,
      'color': Color(0xFF0F766E),
    },
    {
      'title': 'Arsitektur Modern',
      'tag': 'KARTU 2 / 3',
      'desc': 'Gunakan 2 jari untuk pinch-to-zoom atau 1 jari untuk menggeser kartu.',
      'icon': Icons.location_city,
      'color': Color(0xFF1D4ED8),
    },
    {
      'title': 'Observasi Antariksa',
      'tag': 'KARTU 3 / 3',
      'desc': 'Tekan Reset untuk mengembalikan skala dan rotasi kartu ke awal.',
      'icon': Icons.auto_awesome,
      'color': Color(0xFF6D28D9),
    },
  ];

  void _resetTransform() {
    setState(() {
      _currentScale = 1.0;
      _baseScale = 1.0;
      _currentRotation = 0.0;
      _baseRotation = 0.0;
    });
  }

  void _nextCard() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _galleryItems.length;
      _resetTransform();
    });
  }

  void _prevCard() {
    setState(() {
      _currentIndex =
          (_currentIndex - 1 + _galleryItems.length) % _galleryItems.length;
      _resetTransform();
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = _galleryItems[_currentIndex];
    final Color cardColor = item['color'] as Color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen 4: Pinch & Decision Cards'),
        actions: [
          IconButton(
            tooltip: 'Kembali ke Beranda',
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        'Skala: ${_currentScale.toStringAsFixed(2)}x',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Rotasi: ${(_currentRotation * 57.2958).toStringAsFixed(0)}°',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: _resetTransform,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  Text(
                    'Keputusan Terakhir: $_lastDecision',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onScaleStart: (details) {
                    if (_isAnimating) return;
                    _baseScale = _currentScale;
                    _baseRotation = _currentRotation;
                  },
                  onScaleUpdate: (details) {
                    if (_isAnimating) return;
                    setState(() {
                      if (details.pointerCount == 1) {
                        _dragOffsetX += details.focalPointDelta.dx;
                      } else {
                        _currentScale =
                            (_baseScale * details.scale).clamp(0.6, 2.2);
                        _currentRotation = _baseRotation + details.rotation;
                      }
                    });
                  },
                  onScaleEnd: (_) {
                    if (_isAnimating) return;
                    final screenWidth = MediaQuery.of(context).size.width;

                    setState(() {
                      _isAnimating = true;
                      if (_dragOffsetX >= _swipeThreshold) {
                        _dragOffsetX = screenWidth + 150;
                      } else if (_dragOffsetX <= -_swipeThreshold) {
                        _dragOffsetX = -(screenWidth + 150);
                      } else {
                        _dragOffsetX = 0.0;
                      }
                    });
                  },
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: _dragOffsetX),
                    duration: _isAnimating
                        ? const Duration(milliseconds: 250)
                        : Duration.zero,
                    curve: Curves.easeOutCubic,
                    onEnd: () {
                      if (!_isAnimating) return;
                      setState(() {
                        if (_dragOffsetX >= _swipeThreshold) {
                          _lastDecision = 'SETUJU: ${item['title']}';
                          _nextCard();
                        } else if (_dragOffsetX <= -_swipeThreshold) {
                          _lastDecision = 'LEWATI: ${item['title']}';
                          _nextCard();
                        }
                        _isAnimating = false;
                        _dragOffsetX = 0.0;
                      });
                    },
                    builder: (context, offsetX, child) {
                      final approveOpacity =
                          (offsetX / _swipeThreshold).clamp(0.0, 1.0);
                      final skipOpacity =
                          (-offsetX / _swipeThreshold).clamp(0.0, 1.0);
                      final swipeTilt = (offsetX / 320).clamp(-0.35, 0.35);

                      return Transform.translate(
                        offset: Offset(offsetX, 0),
                        child: Transform.rotate(
                          angle: _currentRotation + swipeTilt,
                          child: Transform.scale(
                            scale: _currentScale,
                            child: Stack(
                              children: [
                                Container(
                                  width: 270,
                                  height: 310,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: cardColor.withAlpha(95),
                                        blurRadius: 18,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white24,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          item['tag'] as String,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Icon(
                                        item['icon'] as IconData,
                                        size: 76,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(height: 18),
                                      Text(
                                        item['title'] as String,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item['desc'] as String,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.white70,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (approveOpacity > 0)
                                  Positioned(
                                    top: 22,
                                    left: 20,
                                    child: Opacity(
                                      opacity: approveOpacity,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF059669),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Text(
                                          'SETUJU',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (skipOpacity > 0)
                                  Positioned(
                                    top: 22,
                                    right: 20,
                                    child: Opacity(
                                      opacity: skipOpacity,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDC2626),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Text(
                                          'LEWATI',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity == null) return;
                if (details.primaryVelocity! < -200) {
                  _nextCard();
                } else if (details.primaryVelocity! > 200) {
                  _prevCard();
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_galleryItems.length, (idx) {
                        final isActive = idx == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF1B365D)
                                : const Color(0xFF94A3B8),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '← Geser Kartu Kiri (LEWATI) atau Kanan (SETUJU) →',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1B365D),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}