import 'package:flutter/material.dart';

class KindlePaginator {
  static List<String> paginate({
    required String html,
    required TextStyle style,
    required double width,
    required double height,
  }) {
    final text = html.replaceAll(RegExp(r'<[^>]*>'), '');
    final words = text.split(RegExp(r'\s+'));

    List<String> pages = [];
    String buffer = "";

    for (final word in words) {
      final test = buffer.isEmpty ? word : "$buffer $word";

      final painter = TextPainter(
        text: TextSpan(text: test, style: style),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: width);

      if (painter.height >= height) {
        pages.add(buffer.trim());
        buffer = word;
      } else {
        buffer = test;
      }
    }

    if (buffer.isNotEmpty) pages.add(buffer.trim());
    return pages;
  }
}
