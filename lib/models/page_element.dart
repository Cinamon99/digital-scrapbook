import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// 页面元素类型
enum ElementType {
  image,
  text,
  sticker,
}

/// 手帐页面中的元素（图片、文本等）
class PageElement {
  final String id;
  ElementType type;
  double x;
  double y;
  double width;
  double height;
  double rotation; // 旋转角度（弧度）
  String? imagePath; // 图片本地路径
  String? text; // 文本内容
  String? textColor; // 文本颜色 hex
  double textSize; // 字号
  String? fontFamily; // 字体
  bool isBold;
  bool isItalic;
  int zOrder; // 层级

  PageElement({
    String? id,
    required this.type,
    this.x = 0,
    this.y = 0,
    this.width = 150,
    this.height = 100,
    this.rotation = 0,
    this.imagePath,
    this.text,
    this.textColor = '#333333',
    this.textSize = 16,
    this.fontFamily,
    this.isBold = false,
    this.isItalic = false,
    this.zOrder = 0,
  }) : id = id ?? const Uuid().v4();

  /// 获取边界矩形
  Rect get bounds => Rect.fromLTWH(x, y, width, height);

  /// 从 JSON 反序列化
  factory PageElement.fromJson(Map<String, dynamic> json) {
    return PageElement(
      id: json['id'],
      type: ElementType.values[json['type'] ?? 0],
      x: (json['x'] ?? 0).toDouble(),
      y: (json['y'] ?? 0).toDouble(),
      width: (json['width'] ?? 150).toDouble(),
      height: (json['height'] ?? 100).toDouble(),
      rotation: (json['rotation'] ?? 0).toDouble(),
      imagePath: json['imagePath'],
      text: json['text'],
      textColor: json['textColor'],
      textSize: (json['textSize'] ?? 16).toDouble(),
      fontFamily: json['fontFamily'],
      isBold: json['isBold'] ?? false,
      isItalic: json['isItalic'] ?? false,
      zOrder: json['zOrder'] ?? 0,
    );
  }

  /// 序列化为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'rotation': rotation,
      'imagePath': imagePath,
      'text': text,
      'textColor': textColor,
      'textSize': textSize,
      'fontFamily': fontFamily,
      'isBold': isBold,
      'isItalic': isItalic,
      'zOrder': zOrder,
    };
  }

  PageElement copy() {
    return PageElement(
      id: id,
      type: type,
      x: x,
      y: y,
      width: width,
      height: height,
      rotation: rotation,
      imagePath: imagePath,
      text: text,
      textColor: textColor,
      textSize: textSize,
      fontFamily: fontFamily,
      isBold: isBold,
      isItalic: isItalic,
      zOrder: zOrder,
    );
  }
}
