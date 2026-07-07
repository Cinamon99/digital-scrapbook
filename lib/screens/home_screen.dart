import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/notebook.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'notebook_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<Notebook> _notebooks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _notebooks = List.from(_storage.notebooks));

  Future<void> _createNotebook() async {
    final designs = AppTheme.coverDesigns;
    int selIdx = 0;
    String title = '';

    final r = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setD) {
            return Dialog(
              backgroundColor: AppTheme.cream,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('创建新手帐本',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.ink)),
                    const SizedBox(height: 20),
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: '给你的手帐本起个名字...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon:
                            const Icon(Icons.edit_note, color: AppTheme.gold),
                      ),
                      onChanged: (v) => title = v,
                    ),
                    const SizedBox(height: 16),
                    const Text('选择封面设计',
                        style:
                            TextStyle(fontSize: 13, color: AppTheme.fadedInk)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: designs.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final d = designs[i];
                          final selected = i == selIdx;
                          return GestureDetector(
                            onTap: () => setD(() => selIdx = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppTheme.hexToColor(d['color']!),
                                border: selected
                                    ? Border.all(
                                        color: AppTheme.gold, width: 3)
                                    : Border.all(
                                        color: Colors.black12, width: 1),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.gold
                                              .withValues(alpha: 0.4),
                                          blurRadius: 8,
                                        )
                                      ]
                                    : [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.1),
                                          blurRadius: 3,
                                          offset: const Offset(0, 2),
                                        )
                                      ],
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.check_circle
                                          : Icons.book,
                                      color: AppTheme.hexToColor(
                                          d['textColor']!),
                                      size: 22,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      d['name']!,
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: AppTheme.hexToColor(
                                            d['textColor']!),
                                        fontWeight: selected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: title.trim().isNotEmpty
                            ? () => Navigator.pop(ctx, {
                                  'title': title.trim(),
                                  'designIdx': selIdx,
                                })
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.terracotta,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('创建',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (r != null) {
      final nb = await _storage.createNotebook(
        r['title'],
        coverDesignIndex: r['designIdx'],
      );
      _load();
      _openNotebook(nb);
    }
  }

  void _openNotebook(Notebook nb) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NotebookScreen(notebookId: nb.id)),
    ).then((_) => _load());
  }

  Future<void> _deleteNotebook(Notebook nb) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('删除笔记本'),
        content: Text('确定删除「${nb.title}」？不可恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
            child: const Text('删除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _storage.deleteNotebook(nb.id);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 12),
              title: Text(
                '我的手帐本',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                  shadows: [
                    Shadow(
                      color: AppTheme.cream.withValues(alpha: 0.7),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppTheme.cream, AppTheme.warmPaper],
                  ),
                ),
              ),
            ),
          ),
          if (_notebooks.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              sliver: SliverGrid(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _buildNotebookCard(_notebooks[i]),
                  childCount: _notebooks.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNotebook,
        backgroundColor: AppTheme.terracotta,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('新手帐',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_rounded,
              size: 90, color: AppTheme.terracotta.withValues(alpha: 0.3)),
          const SizedBox(height: 20),
          Text('还没有手帐本',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w600,
                  color: AppTheme.fadedInk)),
          const SizedBox(height: 8),
          Text('点击下方按钮创建第一本',
              style: TextStyle(fontSize: 14, color: AppTheme.fadedInk)),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _createNotebook,
            icon: const Icon(Icons.add),
            label: const Text('创建手帐本'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.terracotta,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotebookCard(Notebook nb) {
    final design = AppTheme.coverDesigns[nb.coverDesignIndex.clamp(
        0, AppTheme.coverDesigns.length - 1)];
    final coverColor = AppTheme.hexToColor(design['color']!);
    final accentColor = AppTheme.hexToColor(design['accent']!);
    final textColor = AppTheme.hexToColor(design['textColor']!);
    final pattern = design['pattern']!;
    final dateStr = DateFormat('M月d日').format(nb.updatedAt);

    return GestureDetector(
      onTap: () => _openNotebook(nb),
      onLongPress: () => _deleteNotebook(nb),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: coverColor.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Cover background with texture
              _buildCoverTexture(coverColor, pattern),
              // Spine shadow (left edge)
              Positioned(
                left: 0, top: 0, bottom: 0,
                child: Container(
                  width: 6,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              // Gold foil decorative line
              Positioned(
                left: 0, right: 0, bottom: 60,
                child: Container(
                  height: 1.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        accentColor.withValues(alpha: 0.6),
                        accentColor.withValues(alpha: 0.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Title area
              Positioned(
                left: 16, right: 16, bottom: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nb.title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.auto_stories, size: 12, color: textColor.withValues(alpha: 0.6)),
                        const SizedBox(width: 4),
                        Text(
                          '${nb.pageCount}页 · $dateStr',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.6),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Gold corner ornament
              Positioned(
                right: 12, top: 12,
                child: Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: accentColor.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverTexture(Color color, String pattern) {
    switch (pattern) {
      case 'leather':
        return CustomPaint(
          painter: LeatherTexturePainter(baseColor: color),
          child: const SizedBox.expand(),
        );
      case 'floral':
        return Container(
          color: color,
          child: CustomPaint(
            painter: _FloralPatternPainter(color: color),
            child: const SizedBox.expand(),
          ),
        );
      case 'dots':
        return Container(
          color: color,
          child: CustomPaint(
            painter: _DotPatternPainter(color: color),
            child: const SizedBox.expand(),
          ),
        );
      case 'stripes':
        return Container(
          color: color,
          child: CustomPaint(
            painter: _StripePatternPainter(color: color),
            child: const SizedBox.expand(),
          ),
        );
      case 'gingham':
        return Container(
          color: color,
          child: CustomPaint(
            painter: _GinghamPatternPainter(color: color),
            child: const SizedBox.expand(),
          ),
        );
      default:
        return CustomPaint(
          painter: LinenTexturePainter(baseColor: color),
          child: const SizedBox.expand(),
        );
    }
  }
}

// ── Cover pattern painters ──

class _FloralPatternPainter extends CustomPainter {
  final Color color;
  _FloralPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(3);
    final accent = Colors.white.withValues(alpha: 0.08);

    for (int i = 0; i < 12; i++) {
      final cx = rng.nextDouble() * size.width;
      final cy = rng.nextDouble() * size.height;
      final r = rng.nextDouble() * 30 + 15;

      // Flower: 5 petals
      for (int p = 0; p < 5; p++) {
        final angle = (p / 5) * math.pi * 2;
        final px = cx + math.cos(angle) * r * 0.6;
        final py = cy + math.sin(angle) * r * 0.6;
        canvas.drawCircle(Offset(px, py), r * 0.35, Paint()..color = accent);
      }
      canvas.drawCircle(Offset(cx, cy), r * 0.2,
          Paint()..color = Colors.white.withValues(alpha: 0.12));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _DotPatternPainter extends CustomPainter {
  final Color color;
  _DotPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()..color = Colors.white.withValues(alpha: 0.08);
    const spacing = 18.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _StripePatternPainter extends CustomPainter {
  final Color color;
  _StripePatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()..color = Colors.white.withValues(alpha: 0.05);
    const spacing = 14.0;
    for (double x = 0; x < size.width; x += spacing * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, spacing, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _GinghamPatternPainter extends CustomPainter {
  final Color color;
  _GinghamPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const cellSize = 16.0;
    final colors = [
      Colors.white.withValues(alpha: 0.05),
      Colors.black.withValues(alpha: 0.03),
    ];

    for (double x = 0; x < size.width; x += cellSize) {
      for (double y = 0; y < size.height; y += cellSize) {
        final ci = ((x / cellSize).round() + (y / cellSize).round()) % 2;
        canvas.drawRect(
          Rect.fromLTWH(x, y, cellSize, cellSize),
          Paint()..color = colors[ci],
        );
      }
    }

    // Subtle crossing lines
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;
    for (double y = cellSize; y < size.height; y += cellSize * 2) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    for (double x = cellSize; x < size.width; x += cellSize * 2) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
