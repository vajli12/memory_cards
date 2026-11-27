import 'package:flutter/material.dart';

// Shows [text] and marks every part that matches [query].
class HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();

    // No search, or a rare character that changes length when lowercased:
    // show the plain text instead of risking wrong highlight positions.
    if (lowerQuery.isEmpty || lowerText.length != text.length) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }

    final scheme = Theme.of(context).colorScheme;
    final highlightStyle = TextStyle(
      backgroundColor: scheme.tertiaryContainer,
      color: scheme.onTertiaryContainer,
      fontWeight: FontWeight.bold,
    );

    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(TextSpan(
        text: text.substring(index, index + lowerQuery.length),
        style: highlightStyle,
      ));
      start = index + lowerQuery.length;
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}