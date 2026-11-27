import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/tag_colors.dart';
import 'highlighted_text.dart';

class EntryCard extends StatelessWidget {
  final Entry entry;
  final VoidCallback? onTap;

  // The current search text. Matches are highlighted.
  final String highlight;

  const EntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.highlight = '',
  });

  // If the match is far into a long text, start the preview just before it
  // so the highlighted part is actually visible.
  String _preview(String text) {
    if (highlight.isEmpty) return text;
    final lower = text.toLowerCase();
    if (lower.length != text.length) return text;
    final i = lower.indexOf(highlight.toLowerCase());
    if (i < 100) return text;
    return '…${text.substring(i - 40)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dateString = DateFormat('EEE, d MMM').format(entry.date);
    final hasText = entry.text.trim().isNotEmpty;

    return Card(
      elevation: 4,
      color: scheme.primaryContainer.withValues(alpha: 0.4),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Photo thumbnail at the top
            if (entry.imagePath != null)
              Image.file(
                File(entry.imagePath!),
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: scheme.primary),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: HighlightedText(
                                  text: entry.title,
                                  query: highlight,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.primary,
                                    fontSize: 20,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.auto_stories,
                                      size: 16,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      dateString,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (hasText)
                            HighlightedText(
                              text: _preview(entry.text),
                              query: highlight,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            )
                          else
                            Text(
                              'No description',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          if (entry.tags.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: entry.tags.map((tag) {
                                return Chip(
                                  label: HighlightedText(
                                    text: tag,
                                    query: highlight,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor:
                                  tagColor(tag).withValues(alpha: 0.2),
                                  side: BorderSide(color: tagColor(tag)),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}