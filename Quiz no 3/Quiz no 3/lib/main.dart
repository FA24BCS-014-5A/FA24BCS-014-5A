import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const WaterSortGameApp());
}

/// Main Application Entry Point
class WaterSortGameApp extends StatelessWidget {
  const WaterSortGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Water Sort Puzzle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A0B2E),
        primaryColor: const Color(0xFF6C5CE7),
      ),
      home: const HomeScreen(),
    );
  }
}

// ============================================================================
// DATA MODELS
// ============================================================================

class LiquidTube {
  final int id;
  final int capacity;
  final List<Color> colors;

  LiquidTube({
    required this.id,
    this.capacity = 4,
    required List<Color> colors,
  }) : colors = List.from(colors);

  bool get isEmpty => colors.isEmpty;
  bool get isFull => colors.length == capacity;
  Color? get topColor => colors.isEmpty ? null : colors.last;

  int get topColorCount {
    if (colors.isEmpty) return 0;
    int count = 0;
    for (int i = colors.length - 1; i >= 0; i--) {
      if (colors[i] == colors.last) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  bool get isSolved =>
      isEmpty || (colors.length == capacity && topColorCount == capacity);

  LiquidTube copy() => LiquidTube(id: id, capacity: capacity, colors: colors);
}

// ============================================================================
// HOME SCREEN
// ============================================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A0B2E), Color(0xFF3B1566)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.science, size: 80, color: Color(0xFFA29BFE)),
                const SizedBox(height: 20),
                const Text(
                  'COLOR WATER SORT',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Puzzle Challenge',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 50),
                _buildMenuButton(
                  context,
                  title: 'PLAY GAME',
                  icon: Icons.play_arrow_rounded,
                  color: const Color(0xFF6C5CE7),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GameScreen(level: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
                _buildMenuButton(
                  context,
                  title: 'LEVEL SELECTION',
                  icon: Icons.grid_view_rounded,
                  color: const Color(0xFF00CEC9),
                  onTap: () => _showLevelSelection(context),
                ),
                const SizedBox(height: 15),
                _buildMenuButton(
                  context,
                  title: 'SETTINGS',
                  icon: Icons.settings_rounded,
                  color: const Color(0xFFFD79A8),
                  onTap: () => _showSettingsDialog(context),
                ),
                const SizedBox(height: 15),
                _buildMenuButton(
                  context,
                  title: 'HOW TO PLAY',
                  icon: Icons.help_outline_rounded,
                  color: const Color(0xFFFDCB6E),
                  onTap: () => _showHowToPlayDialog(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 240,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 5,
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLevelSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D144F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Level',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  itemCount: 15,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    int level = index + 1;
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GameScreen(level: level),
                          ),
                        );
                      },
                      child: Text(
                        '$level',
                        style: const TextStyle(fontSize: 18),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D144F),
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Background Music'),
              value: true,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text('Sound Effects'),
              value: true,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text('Vibration'),
              value: true,
              onChanged: (val) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _showHowToPlayDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D144F),
        title: const Text('How to Play'),
        content: const Text(
          '1. Tap any glass tube to select the top liquid.\n\n'
          '2. Tap another tube to pour the liquid.\n\n'
          '3. You can only pour liquid if the destination tube has space and matching top color.\n\n'
          '4. Fill each tube with a single color to win!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('GOT IT'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// GAMEPLAY SCREEN & ENGINE
// ============================================================================

class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<LiquidTube> tubes = [];
  List<List<LiquidTube>> history = [];
  int? selectedTubeIndex;
  int moves = 0;

  final List<Color> palette = [
    const Color(0xFFFF7675), // Red
    const Color(0xFF74B9FF), // Blue
    const Color(0xFF55E6C1), // Green
    const Color(0xFFFDCB6E), // Yellow
    const Color(0xFFA29BFE), // Purple
    const Color(0xFFE17055), // Orange
  ];

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    setState(() {
      moves = 0;
      selectedTubeIndex = null;
      history.clear();
      tubes = _generatePuzzle(widget.level);
    });
  }

  List<LiquidTube> _generatePuzzle(int level) {
    int colorCount = min(3 + (level ~/ 2), palette.length);
    List<Color> liquidPool = [];
    for (int i = 0; i < colorCount; i++) {
      for (int j = 0; j < 4; j++) {
        liquidPool.add(palette[i]);
      }
    }
    liquidPool.shuffle(Random());

    List<LiquidTube> generated = [];
    for (int i = 0; i < colorCount; i++) {
      List<Color> tubeColors = liquidPool.sublist(i * 4, (i + 1) * 4);
      generated.add(LiquidTube(id: i, colors: tubeColors));
    }

    // Add 2 empty storage tubes
    generated.add(LiquidTube(id: colorCount, colors: []));
    generated.add(LiquidTube(id: colorCount + 1, colors: []));

    return generated;
  }

  void _onTubeTapped(int index) {
    if (selectedTubeIndex == null) {
      if (tubes[index].isEmpty) return;
      setState(() {
        selectedTubeIndex = index;
      });
      HapticFeedback.selectionClick();
    } else if (selectedTubeIndex == index) {
      setState(() {
        selectedTubeIndex = null;
      });
    } else {
      _tryPourLiquid(selectedTubeIndex!, index);
    }
  }

  void _tryPourLiquid(int srcIdx, int dstIdx) {
    LiquidTube src = tubes[srcIdx];
    LiquidTube dst = tubes[dstIdx];

    if (dst.isFull) {
      _deselect();
      return;
    }

    if (!dst.isEmpty && dst.topColor != src.topColor) {
      _deselect();
      return;
    }

    // Save history snapshot for Undo
    history.add(tubes.map((t) => t.copy()).toList());

    setState(() {
      Color pouredColor = src.topColor!;
      while (!src.isEmpty &&
          src.topColor == pouredColor &&
          !dst.isFull) {
        dst.colors.add(src.colors.removeLast());
      }
      moves++;
      selectedTubeIndex = null;
    });

    HapticFeedback.mediumImpact();
    _checkVictory();
  }

  void _deselect() {
    setState(() {
      selectedTubeIndex = null;
    });
    HapticFeedback.vibrate();
  }

  void _undoMove() {
    if (history.isNotEmpty) {
      setState(() {
        tubes = history.removeLast();
        moves++;
        selectedTubeIndex = null;
      });
    }
  }

  void _addExtraTube() {
    setState(() {
      tubes.add(LiquidTube(id: tubes.length, colors: []));
    });
  }

  void _checkVictory() {
    bool win = tubes.every((t) => t.isSolved);
    if (win) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF2D144F),
          title: const Text('LEVEL COMPLETED!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars_rounded, size: 70, color: Color(0xFFFDCB6E)),
              const SizedBox(height: 10),
              Text('Total Moves: $moves'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameScreen(level: widget.level + 1),
                  ),
                );
              },
              child: const Text('NEXT LEVEL'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Level ${widget.level}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initLevel,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Moves: $moves', style: const TextStyle(fontSize: 18)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.undo),
                        onPressed: history.isNotEmpty ? _undoMove : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_box),
                        onPressed: _addExtraTube,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Wrap(
                  spacing: 15,
                  runSpacing: 25,
                  alignment: WrapAlignment.center,
                  children: List.generate(tubes.length, (index) {
                    bool isSelected = selectedTubeIndex == index;
                    return GestureDetector(
                      onTap: () => _onTubeTapped(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        transform: Matrix4.translationValues(
                          0,
                          isSelected ? -25 : 0,
                          0,
                        ),
                        child: CustomPaint(
                          size: const Size(60, 220),
                          painter: TubePainter(
                            tube: tubes[index],
                            isSelected: isSelected,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CUSTOM PAINTER FOR GLASS TUBE & LIQUID RENDERING
// ============================================================================

class TubePainter extends CustomPainter {
  final LiquidTube tube;
  final bool isSelected;

  TubePainter({required this.tube, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    final double borderRadius = width / 2;

    // Draw Liquid Segments
    if (tube.colors.isNotEmpty) {
      double segmentHeight = (height - 15) / tube.capacity;
      for (int i = 0; i < tube.colors.length; i++) {
        final paint = Paint()
          ..color = tube.colors[i]
          ..style = PaintingStyle.fill;

        double top = height - (i + 1) * segmentHeight;
        Rect rect = Rect.fromLTWH(4, top, width - 8, segmentHeight + 1);

        if (i == 0) {
          // Bottom segment curve
          RRect bottomRRect = RRect.fromRectAndCorners(
            rect,
            bottomLeft: Radius.circular(borderRadius - 4),
            bottomRight: Radius.circular(borderRadius - 4),
          );
          canvas.drawRRect(bottomRRect, paint);
        } else {
          canvas.drawRect(rect, paint);
        }
      }
    }

    // Draw Glass Outline & Highlight
    final glassPaint = Paint()
      ..color = isSelected ? const Color(0xFF00CEC9) : Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 4.0 : 3.0;

    Path path = Path();
    path.moveTo(0, 0);
    path.lineTo(0, height - borderRadius);
    path.arcToPoint(
      Offset(width, height - borderRadius),
      radius: Radius.circular(borderRadius),
      clockwise: false,
    );
    path.lineTo(width, 0);

    canvas.drawPath(path, glassPaint);

    // Glass Specular Highlight
    final highlightPaint = Paint()
      ..color = const Color.fromRGBO(255, 255, 255, 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(width - 6, 15),
      Offset(width - 6, height - borderRadius - 10),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant TubePainter oldDelegate) {
    return oldDelegate.tube != tube || oldDelegate.isSelected != isSelected;
  }
}
