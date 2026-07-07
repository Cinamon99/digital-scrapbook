import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/notebook.dart';

class StorageService {
  static final StorageService _instance = StorageService._();
  factory StorageService() => _instance;
  StorageService._();

  List<Notebook> _notebooks = [];
  bool _init = false;

  List<Notebook> get notebooks => _notebooks;

  Future<File> _dataFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/scrapbook_v2.json');
  }

  Future<Directory> _imagesDir() async {
    final d = Directory('${(await getApplicationDocumentsDirectory()).path}/scrapbook_images');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  Future<void> init() async {
    if (_init) return;
    try {
      final f = await _dataFile();
      if (await f.exists()) {
        final list = jsonDecode(await f.readAsString()) as List;
        _notebooks = list.map((j) => Notebook.fromJson(j)).toList();
      }
    } catch (_) { _notebooks = []; }
    _init = true;
  }

  Future<void> _save() async {
    await (await _dataFile())
        .writeAsString(jsonEncode(_notebooks.map((n) => n.toJson()).toList()));
  }

  Future<Notebook> createNotebook(String title, {int coverDesignIndex = 0}) async {
    final nb = Notebook(title: title, coverDesignIndex: coverDesignIndex);
    _notebooks.insert(0, nb);
    await _save();
    return nb;
  }

  Future<void> deleteNotebook(String id) async {
    _notebooks.removeWhere((n) => n.id == id);
    await _save();
  }

  Future<void> updateNotebook(Notebook nb) async {
    nb.updatedAt = DateTime.now();
    await _save();
  }

  Notebook? getNotebook(String id) {
    try { return _notebooks.firstWhere((n) => n.id == id); }
    catch (_) { return null; }
  }

  Future<String> saveImage(File src) async {
    final dir = await _imagesDir();
    final name = '${DateTime.now().millisecondsSinceEpoch}_${src.hashCode}.jpg';
    await src.copy('${dir.path}/$name');
    return '${dir.path}/$name';
  }
}
