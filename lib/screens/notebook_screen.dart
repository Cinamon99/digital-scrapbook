import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/notebook.dart';
import '../models/page_element.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'editor_screen.dart';

class NotebookScreen extends StatefulWidget {
  final String notebookId;
  const NotebookScreen({super.key, required this.notebookId});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen>
    with TickerProviderStateMixin {
  final _storage = StorageService();
  late Notebook _notebook;
  int _currentPage = 0;

  late AnimationController _flipCtrl;
  late Animation<double> _flipAnim;
  bool _isFlipping = false;
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    _notebook = _storage.getNotebook(widget.notebookId)!;
    _ensureAtLeastOnePage();

    _flipCtrl = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _flipAnim = CurvedAnimation(parent: _flipCtrl, curve: Curves.easeInOut);
  }

  void _ensureAtLeastOnePage() {
    if (_notebook.pages.isEmpty) {
      _notebook.addPage();
      _storage.updateNotebook(_notebook);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    _notebook = _storage.getNotebook(widget.notebookId)!;
    setState(() {});
  }

  void _nextPage() {
    if (_currentPage >= _notebook.pageCount - 1 || _isFlipping) return;
    _forward = true;
    _isFlipping = true;
    _flipCtrl.forward(from: 0).then((_) {
      setState(() => _currentPage++);
      _flipCtrl.reset();
      _isFlipping = false;
    });
  }

  void _prevPage() {
    if (_currentPage <= 0 || _isFlipping) return;
    _forward = false;
    _isFlipping = true;
    _flipCtrl.forward(from: 0).then((_) {
      setState(() => _currentPage--);
      _flipCtrl.reset();
      _isFlipping = false;
    });
  }

  Future<void> _openEditor({String? pageId}) async {
    final r = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            EditorScreen(notebookId: _notebook.id, pageId: pageId),
        transitionsBuilder: (context, a, secondaryAnimation, child) {
          return FadeTransition(opacity: a, child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
    if (r == true) _refresh();
  }

  void _deletePage() {
    if (_notebook.pages.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('删除此页'),
        content: const Text('确定删除当前页面吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              final pid = _notebook.pages[_currentPage].id;
              _notebook.removePage(pid);
              _storage.updateNotebook(_notebook);
              if (_currentPage >= _notebook.pageCount && _currentPage > 0) {
                _currentPage--;
              }
              Navigator.pop(ctx);
              setState(() {});
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
            child: const Text('删除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1210), // Dark desk
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1210),
        foregroundColor: Colors.white70,
        title: Text(_notebook.title,
            style: const TextStyle(fontSize: 18, color: Colors.white)),
        actions: [
          IconButton(
              icon: const Icon(Icons.add_photo_alternate_outlined),
              tooltip: '添加页面',
              onPressed: () => _openEditor()),
          IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: '删除此页',
              onPressed: _deletePage),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _notebook.pages.isEmpty
                ? _buildEmptyBook()
                : _buildOpenBook(),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildEmptyBook() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_stories, size: 72, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          const Text('笔记本是空的',
              style: TextStyle(color: Colors.white38, fontSize: 18)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('创建第一页'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.terracotta,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpenBook() {
    final page = _notebook.pages[_currentPage];

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        if (d.primaryVelocity == null) return;
        if (d.primaryVelocity! < -200) {
          _nextPage();
        } else if (d.primaryVelocity! > 200) {
          _prevPage();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: AnimatedBuilder(
          animation: _flipAnim,
          builder: (context, child) {
            final progress = _flipAnim.value;
            return _buildBookLayout(page, progress);
          },
        ),
      ),
    );
  }

  Widget _buildBookLayout(ScrapbookPage page, double flipProgress) {
    // We render an open book with:
    // - Left "page stack" visual showing book thickness
    // - Right page as the current content
    // - Page curl during flip
    // - Subtle spine shadow in the middle

    return LayoutBuilder(
      builder: (context, constraints) {
        final bookHeight = constraints.maxHeight;
        final spineWidth = 8.0;

        // During flip, the page curls to reveal next/prev page underneath
        final isFlippingNow = flipProgress > 0 && flipProgress < 1;

        return Stack(
          children: [
            // ── Book shadow on desk ──
            Positioned.fill(
              child: CustomPaint(
                painter: _BookShadowPainter(),
              ),
            ),

            // ── Page stack (left side, shows book thickness) ──
            Positioned(
              left: 0,
              top: 6,
              bottom: 6,
              child: _buildPageStack(bookHeight),
            ),

            // ── Left page edge (the paper edge) ──
            Positioned(
              left: 4,
              top: 6,
              bottom: 6,
              child: Container(width: 2, color: const Color(0xFFE8DDD0)),
            ),

            // ── Right page (main content) ──
            Positioned(
              left: 6 + spineWidth,
              right: 0,
              top: 6,
              bottom: 6,
              child: _buildRightPage(page, flipProgress, _forward),
            ),

            // ── Spine shadow ──
            Positioned(
              left: 6,
              top: 6,
              bottom: 6,
              child: Container(
                width: spineWidth,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.08),
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.08),
                    ],
                  ),
                ),
              ),
            ),

            // ── Page curl overlay during flip ──
            if (isFlippingNow)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _PageCurlOverlayPainter(
                      progress: flipProgress,
                      forward: _forward,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPageStack(double height) {
    return SizedBox(
      width: 10,
      child: Column(
        children: List.generate(
          math.min(_notebook.pageCount, 20),
          (i) => Container(
            height: height / math.min(_notebook.pageCount, 20),
            margin: const EdgeInsets.only(bottom: 0.5),
            decoration: BoxDecoration(
              color: const Color(0xFFF5EDE0),
              border: Border(
                bottom: BorderSide(
                  color: Colors.brown.shade100,
                  width: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRightPage(ScrapbookPage page, double flipProgress, bool forward) {
    // Apply page curl transform
    Widget content = Container(
      decoration: BoxDecoration(
        color: AppTheme.hexToColor(page.backgroundColor),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(3),
          bottomRight: Radius.circular(3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(3),
          bottomRight: Radius.circular(3),
        ),
        child: Stack(
          children: [
            // Paper texture
            Positioned.fill(
              child: CustomPaint(
                painter: PaperTexturePainter(
                  paperColor: AppTheme.hexToColor(page.backgroundColor),
                ),
              ),
            ),
            // Elements
            ...page.sortedElements.map((el) => _buildElement(el)),
            // Page number
            Positioned(
              right: 16,
              bottom: 12,
              child: Text(
                '${page.pageNumber + 1}',
                style: TextStyle(
                  color: AppTheme.fadedInk.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Flip animation: rotate page around its left edge
    if (flipProgress > 0) {
      content = Transform(
        alignment: Alignment.centerLeft,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(forward ? -flipProgress * math.pi * 0.5 : flipProgress * math.pi * 0.5),
        child: content,
      );
    }

    return content;
  }

  Widget _buildElement(PageElement el) {
    Widget child;
    switch (el.type) {
      case ElementType.image:
        if (el.imagePath != null && File(el.imagePath!).existsSync()) {
          child = ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              children: [
                Image.file(File(el.imagePath!),
                    width: el.width, height: el.height, fit: BoxFit.cover),
                // Photo border
                Container(
                  width: el.width,
                  height: el.height,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.7), width: 3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Drop shadow on photo
                Container(
                  width: el.width,
                  height: el.height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          child = const SizedBox.shrink();
        }
        break;
      case ElementType.text:
        child = Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 3,
                offset: const Offset(1, 1),
              ),
            ],
          ),
          child: Text(
            el.text ?? '',
            style: TextStyle(
              fontSize: el.textSize,
              color: AppTheme.hexToColor(el.textColor ?? '#333333'),
              fontWeight: el.isBold ? FontWeight.bold : FontWeight.normal,
              fontStyle: el.isItalic ? FontStyle.italic : FontStyle.normal,
              height: 1.5,
            ),
          ),
        );
        break;
      default:
        child = const SizedBox.shrink();
    }

    return Positioned(
      left: el.x,
      top: el.y,
      child: Transform.rotate(
        angle: el.rotation,
        child: SizedBox(
          width: el.type == ElementType.text ? el.width : el.width,
          height: el.type == ElementType.text ? null : el.height,
          child: child,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final total = _notebook.pageCount;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A1F18),
        border: const Border(top: BorderSide(color: Color(0xFF3D3226))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _currentPage > 0 ? _prevPage : null,
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white54, size: 20),
            ),
            Text('${_currentPage + 1} / $total',
                style: const TextStyle(color: Colors.white38, fontSize: 13)),
            IconButton(
              onPressed: _currentPage < total - 1 ? _nextPage : null,
              icon: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 20),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.terracotta.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                onPressed: () => _openEditor(
                    pageId: _notebook.pages[_currentPage].id),
                icon: const Icon(Icons.draw_outlined, color: AppTheme.terracotta, size: 20),
                tooltip: '编辑',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Book shadow ──
class _BookShadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..shader = RadialGradient(
      center: const Alignment(0.3, 0.5),
      radius: 1.2,
      colors: [
        Colors.black.withValues(alpha: 0.15),
        Colors.transparent,
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Page curl overlay (corner shadow during flip) ──
class _PageCurlOverlayPainter extends CustomPainter {
  final double progress;
  final bool forward;

  _PageCurlOverlayPainter({required this.progress, required this.forward});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final paint = Paint();
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    if (forward) {
      // Right edge shadow as page lifts
      final alpha = (progress * 0.3).clamp(0.0, 0.3);
      paint.shader = LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [
          Colors.black.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(rect);
    } else {
      final alpha = (progress * 0.3).clamp(0.0, 0.3);
      paint.shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.black.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(rect);
    }

    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _PageCurlOverlayPainter old) =>
      old.progress != progress || old.forward != forward;
}
