import 'package:uuid/uuid.dart';
import 'page_element.dart';

class Notebook {
  final String id;
  String title;
  int coverDesignIndex; // Index into AppTheme.coverDesigns
  String customCoverColor;
  DateTime createdAt;
  DateTime updatedAt;
  List<ScrapbookPage> pages;

  Notebook({
    String? id,
    required this.title,
    this.coverDesignIndex = 0,
    this.customCoverColor = '#8B6F5E',
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ScrapbookPage>? pages,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        pages = pages ?? [];

  /// 添加页面
  ScrapbookPage addPage({String? backgroundColor}) {
    final page = ScrapbookPage(
      pageNumber: pages.length,
      backgroundColor: backgroundColor ?? '#FFFDF5',
    );
    pages.add(page);
    updatedAt = DateTime.now();
    return page;
  }

  void removePage(String pageId) {
    pages.removeWhere((p) => p.id == pageId);
    for (int i = 0; i < pages.length; i++) {
      pages[i].pageNumber = i;
    }
    updatedAt = DateTime.now();
  }

  int get pageCount => pages.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'coverDesignIndex': coverDesignIndex,
        'customCoverColor': customCoverColor,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'pages': pages.map((p) => p.toJson()).toList(),
      };

  factory Notebook.fromJson(Map<String, dynamic> json) {
    return Notebook(
      id: json['id'],
      title: json['title'],
      coverDesignIndex: json['coverDesignIndex'] ?? 0,
      customCoverColor: json['customCoverColor'] ?? '#8B6F5E',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      pages: (json['pages'] as List?)
              ?.map((p) => ScrapbookPage.fromJson(p))
              .toList() ??
          [],
    );
  }
}

class ScrapbookPage {
  final String id;
  String backgroundColor;
  DateTime createdAt;
  int pageNumber;
  List<PageElement> elements;

  ScrapbookPage({
    String? id,
    this.backgroundColor = '#FFFDF5',
    DateTime? createdAt,
    this.pageNumber = 0,
    List<PageElement>? elements,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        elements = elements ?? [];

  void addElement(PageElement element) {
    element.zOrder = elements.length;
    elements.add(element);
  }

  void removeElement(String elementId) {
    elements.removeWhere((e) => e.id == elementId);
  }

  List<PageElement> get sortedElements =>
      List.from(elements)..sort((a, b) => a.zOrder.compareTo(b.zOrder));

  Map<String, dynamic> toJson() => {
        'id': id,
        'backgroundColor': backgroundColor,
        'createdAt': createdAt.toIso8601String(),
        'pageNumber': pageNumber,
        'elements': elements.map((e) => e.toJson()).toList(),
      };

  factory ScrapbookPage.fromJson(Map<String, dynamic> json) {
    return ScrapbookPage(
      id: json['id'],
      backgroundColor: json['backgroundColor'] ?? '#FFFDF5',
      createdAt: DateTime.parse(json['createdAt']),
      pageNumber: json['pageNumber'] ?? 0,
      elements: (json['elements'] as List?)
              ?.map((e) => PageElement.fromJson(e))
              .toList() ??
          [],
    );
  }
}
