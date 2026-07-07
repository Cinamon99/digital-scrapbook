import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/notebook.dart';
import '../models/page_element.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class EditorScreen extends StatefulWidget {
  final String notebookId;
  final String? pageId;

  const EditorScreen({super.key, required this.notebookId, this.pageId});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _storage = StorageService();
  late Notebook _notebook;
  late ScrapbookPage _page;
  String? _selectedId;
  Size _pageSize = const Size(400, 600);

  @override
  void initState() {
    super.initState();
    _notebook = _storage.getNotebook(widget.notebookId)!;
    _page = widget.pageId != null
        ? _notebook.pages.firstWhere((p) => p.id == widget.pageId)
        : _notebook.addPage();
    _storage.updateNotebook(_notebook);
  }

  void _save() => _storage.updateNotebook(_notebook);

  // ─── Add Image ──────────────────────────────────────
  Future<void> _addImage() async {
    final picker = ImagePicker();
    final src = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text('添加图片',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.sageGreen.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.camera_alt, color: AppTheme.sageGreen),
                ),
                title: const Text('拍照'),
                subtitle: const Text('拍摄票据、小票等'),
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.frenchBlue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.photo_library, color: AppTheme.frenchBlue),
                ),
                title: const Text('从相册选择'),
                subtitle: const Text('选择已有的照片'),
                onTap: () => Navigator.pop(ctx, 'gallery'),
              ),
            ],
          ),
        ),
      ),
    );

    if (src == null) return;
    final XFile? picked = src == 'camera'
        ? await picker.pickImage(source: ImageSource.camera, imageQuality: 90)
        : await picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (picked == null) return;

    final localPath = await _storage.saveImage(File(picked.path));
    final imgFile = File(localPath);
    final decoded = await decodeImageFromList(await imgFile.readAsBytes());
    final ratio = decoded.width / decoded.height;
    double w = 220, h = w / ratio;
    if (h > 320) { h = 320; w = h * ratio; }

    // Random slight rotation for natural feel
    final rot = (math.Random().nextDouble() - 0.5) * 0.08;

    final el = PageElement(
      type: ElementType.image,
      imagePath: localPath,
      x: (_pageSize.width - w) / 2,
      y: (_pageSize.height - h) / 2,
      width: w, height: h,
      rotation: rot,
    );

    setState(() {
      _page.addElement(el);
      _selectedId = el.id;
    });
    _save();
  }

  // ─── Add Text ───────────────────────────────────────
  void _addText() {
    final el = PageElement(
      type: ElementType.text,
      text: '点击编辑文字...',
      textSize: 20,
      width: 200,
      height: 60,
      x: (_pageSize.width - 200) / 2,
      y: (_pageSize.height - 60) / 2,
      rotation: (math.Random().nextDouble() - 0.5) * 0.04,
    );
    setState(() {
      _page.addElement(el);
      _selectedId = el.id;
    });
    _save();
    _editText(el);
  }

  // ─── Add Washi Tape ─────────────────────────────────
  void _addWashi() {
    final w = _pageSize.width * 0.8;
    final h = 28.0;
    final el = PageElement(
      type: ElementType.text,
      text: '━━━━━━━━━━━━━━',
      textSize: h - 6,
      width: w, height: h,
      x: (_pageSize.width - w) / 2,
      y: 40 + math.Random().nextDouble() * ((_pageSize.height - 80) - h),
      rotation: (math.Random().nextDouble() - 0.5) * 0.3,
    );
    setState(() => _page.addElement(el));
    _save();
  }

  // ─── Add Sticker ─────────────────────────────────────
  void _addSticker() {
    final stickers = AppTheme.stickerPresets;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.dividerColor,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              const Text('选择贴纸',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12, runSpacing: 12,
                children: stickers.map((s) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      final el = PageElement(
                        type: ElementType.text,
                        text: String.fromCharCode(s['icon']!.codePoint),
                        textSize: 40,
                        width: 56, height: 56,
                        x: (_pageSize.width - 56) / 2,
                        y: (_pageSize.height - 56) / 2,
                      );
                      setState(() => _page.addElement(el));
                      _save();
                    },
                    child: Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: AppTheme.hexToColor(s['color']!),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.hexToColor(s['color']!).withValues(alpha: 0.3),
                            blurRadius: 6, offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(s['icon']!, color: Colors.white, size: 24),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Edit Text ───────────────────────────────────────
  void _editText(PageElement el) {
    final ctrl = TextEditingController(text: el.text);
    bool bold = el.isBold, italic = el.isItalic;
    double size = el.textSize;
    String color = el.textColor ?? '#333333';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          return Container(
            decoration: const BoxDecoration(
              color: AppTheme.cream,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              left: 20, right: 20, top: 20,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 40, height: 4,
                      decoration: BoxDecoration(
                          color: AppTheme.dividerColor,
                          borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 16),
                  const Text('编辑文字',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    maxLines: 4,
                    style: TextStyle(
                      fontSize: size,
                      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
                      color: AppTheme.hexToColor(color),
                    ),
                    decoration: InputDecoration(
                      hintText: '写下你的想法...',
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Format row
                  Row(children: [
                    _fmtBtn(Icons.format_bold, bold, (v) => setS(() => bold = v)),
                    _fmtBtn(Icons.format_italic, italic, (v) => setS(() => italic = v)),
                    const Spacer(),
                    Text('${size.toInt()}pt', style: const TextStyle(color: AppTheme.softInk, fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: size, min: 10, max: 48, divisions: 38,
                        activeColor: AppTheme.terracotta,
                        onChanged: (v) => setS(() => size = v),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  // Color chips
                  Wrap(spacing: 8, children: [
                    '#333333', '#E57373', '#FF8A65', '#81C784',
                    '#64B5F6', '#BA68C8', '#4DB6AC', '#FFB74D',
                  ].map((c) {
                    final isSel = c == color;
                    return GestureDetector(
                      onTap: () => setS(() => color = c),
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.hexToColor(c),
                          shape: BoxShape.circle,
                          border: isSel ? Border.all(color: AppTheme.ink, width: 2.5) : null,
                          boxShadow: isSel ? [
                            BoxShadow(color: AppTheme.hexToColor(c).withValues(alpha: 0.4), blurRadius: 6),
                          ] : null,
                        ),
                      ),
                    );
                  }).toList()),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          el.text = ctrl.text;
                          el.isBold = bold; el.isItalic = italic;
                          el.textSize = size; el.textColor = color;
                        });
                        _save(); Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.terracotta,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('完成', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _fmtBtn(IconData icon, bool active, Function(bool) onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!active),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: active ? AppTheme.terracotta.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20,
            color: active ? AppTheme.terracotta : AppTheme.softInk),
      ),
    );
  }

  // ─── Delete selected ────────────────────────────────
  void _deleteSelected() {
    if (_selectedId == null) return;
    setState(() {
      _page.removeElement(_selectedId!);
      _selectedId = null;
    });
    _save();
  }

  // ─── Bring to front ─────────────────────────────────
  void _bringToFront() {
    if (_selectedId == null) return;
    final el = _page.elements.firstWhere((e) => e.id == _selectedId);
    setState(() {
      el.zOrder = _page.elements.length + 1;
      final sorted = _page.sortedElements;
      for (int i = 0; i < sorted.length; i++) {
        sorted[i].zOrder = i;
      }
    });
    _save();
  }

  // ─── Background ─────────────────────────────────────
  void _changeBg() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.dividerColor,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              const Text('页面纸张',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              Wrap(spacing: 12, runSpacing: 12,
                  children: AppTheme.pagePapers.map((p) {
                final c = AppTheme.hexToColor(p['color']!);
                final active = _page.backgroundColor == p['color'];
                return GestureDetector(
                  onTap: () {
                    setState(() => _page.backgroundColor = p['color']!);
                    _save(); Navigator.pop(ctx);
                  },
                  child: Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? AppTheme.terracotta : AppTheme.dividerColor,
                        width: active ? 2.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 4, offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(p['name']!, style: TextStyle(
                          fontSize: 10, color: AppTheme.softInk,
                          fontWeight: active ? FontWeight.bold : null)),
                    ),
                  ),
                );
              }).toList()),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Auto layout ─────────────────────────────────────
  void _autoLayout() {
    if (_page.elements.isEmpty) return;
    setState(() {
      final els = _page.elements;
      final n = els.length;
      final pad = 20.0, gap = 12.0;
      final aw = _pageSize.width - pad * 2 - gap;
      final ah = _pageSize.height - pad * 2;

      if (n == 1) {
        els[0].x = (_pageSize.width - els[0].width) / 2;
        els[0].y = (_pageSize.height - els[0].height) / 2;
      } else if (n == 2) {
        final ih = (ah - gap) / 2;
        for (int i = 0; i < 2; i++) {
          els[i].width = aw; els[i].height = ih;
          els[i].x = pad; els[i].y = pad + i * (ih + gap);
        }
      } else {
        final cols = n <= 4 ? 2 : 3;
        final rows = (n + cols - 1) ~/ cols;
        final iw = (aw - gap * (cols - 1)) / cols;
        final ih = (ah - gap * (rows - 1)) / rows;
        for (int i = 0; i < n; i++) {
          final r = i ~/ cols, c = i % cols;
          els[i].width = iw; els[i].height = ih;
          els[i].x = pad + c * (iw + gap);
          els[i].y = pad + r * (ih + gap);
        }
      }
    });
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('已自动排版 ✨'),
        backgroundColor: AppTheme.terracotta,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // ─── Undo ────────────────────────────────────────────
  void _undo() {
    if (_page.elements.isEmpty) return;
    setState(() {
      _page.elements.removeLast();
      _selectedId = null;
    });
    _save();
  }

  // ─── Build ───────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2A2218),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2218),
        foregroundColor: Colors.white70,
        title: const Text('编辑页面', style: TextStyle(color: Colors.white)),
        actions: [
          if (_selectedId != null) ...[
            IconButton(icon: const Icon(Icons.flip_to_front), tooltip: '顶层',
                onPressed: _bringToFront),
            IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade300),
                tooltip: '删除', onPressed: _deleteSelected),
          ],
          IconButton(icon: const Icon(Icons.palette_outlined), tooltip: '纸张',
              onPressed: _changeBg),
          IconButton(icon: const Icon(Icons.check, color: AppTheme.sageGreen),
              tooltip: '完成', onPressed: () {
            _save(); Navigator.pop(context, true);
          }),
        ],
      ),
      body: GestureDetector(
        onTap: () => setState(() => _selectedId = null),
        child: LayoutBuilder(
          builder: (_, constraints) {
            _pageSize = Size(constraints.maxWidth, constraints.maxHeight);
            final bgColor = AppTheme.hexToColor(_page.backgroundColor);

            return Container(
              color: bgColor,
              child: Stack(
                children: [
                  // Paper texture
                  Positioned.fill(
                    child: CustomPaint(
                      painter: PaperTexturePainter(paperColor: bgColor),
                    ),
                  ),
                  // Grid dots (subtle)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _GridDotPainter(),
                    ),
                  ),
                  // Elements
                  ..._page.sortedElements.map((el) => _buildDraggableElement(el)),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2218),
          border: const Border(top: BorderSide(color: Color(0xFF3D3226))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _toolBtn(Icons.image_outlined, '图片', _addImage),
              _toolBtn(Icons.text_fields, '文字', _addText),
              _toolBtn(Icons.content_cut, '胶带', _addWashi),
              _toolBtn(Icons.favorite_border, '贴纸', _addSticker),
              _toolBtn(Icons.grid_view, '排版', _autoLayout),
              _toolBtn(Icons.undo, '撤销', _undo),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolBtn(IconData icon, String label, VoidCallback fn) {
    return GestureDetector(
      onTap: fn,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white70, size: 20),
          ),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }

  // ─── Draggable element ──────────────────────────────
  Widget _buildDraggableElement(PageElement el) {
    final isSelected = el.id == _selectedId;
    final isImage = el.type == ElementType.image;

    Widget content;
    if (isImage && el.imagePath != null && File(el.imagePath!).existsSync()) {
      content = Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: Colors.white, width: 8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(3, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Image.file(
            File(el.imagePath!),
            width: el.width,
            height: el.height,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      content = Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(1, 2),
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
            height: 1.4,
          ),
        ),
      );
    }

    return Positioned(
      left: el.x,
      top: el.y,
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedId = el.id);
          if (!isImage) _editText(el);
        },
        onPanUpdate: (d) {
          setState(() {
            el.x = (el.x + d.delta.dx).clamp(0, _pageSize.width - el.width);
            el.y = (el.y + d.delta.dy).clamp(0, _pageSize.height - el.height);
          });
          _save();
        },
        child: Transform.rotate(
          angle: el.rotation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: isSelected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.terracotta.withValues(alpha: 0.3),
                        blurRadius: 12,
                      ),
                    ],
                  )
                : null,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                content,
                // Resize handle
                if (isSelected && isImage)
                  Positioned(
                    right: -10,
                    bottom: -10,
                    child: GestureDetector(
                      onPanUpdate: (d) {
                        setState(() {
                          el.width = (el.width + d.delta.dx).clamp(60.0, _pageSize.width - el.x);
                          el.height = (el.height + d.delta.dy).clamp(60.0, _pageSize.height - el.y);
                        });
                        _save();
                      },
                      child: Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          color: AppTheme.terracotta,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.terracotta.withValues(alpha: 0.5),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.open_in_full, size: 12, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Grid dots ─────────────────────────────────────────
class _GridDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.dividerColor
      ..style = PaintingStyle.fill;
    const sp = 30.0;
    for (double x = sp; x < size.width; x += sp) {
      for (double y = sp; y < size.height; y += sp) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
