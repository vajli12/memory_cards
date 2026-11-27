import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/tag_colors.dart';
import 'create_entry_screen.dart';

// What the detail screen tells the home screen when it closes
class DetailResult {
  final Entry? updated;
  final bool deleted;
  const DetailResult({this.updated, this.deleted = false});
}

class EntryDetailScreen extends StatelessWidget {
  final Entry entry;

  const EntryDetailScreen({super.key, required this.entry});

  Future<void> _edit(BuildContext context) async {
    final updated = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => CreateEntryScreen(existing: entry)),
    );
    if (updated != null && context.mounted) {
      Navigator.pop(context, DetailResult(updated: updated));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
        false;
    if (confirmed && context.mounted) {
      Navigator.pop(context, const DetailResult(deleted: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasText = entry.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(entry.imagePath!),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              entry.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(entry.date),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: entry.tags.map((tag) {
                  return Chip(
                    label: Text(tag),
                    backgroundColor: tagColor(tag).withValues(alpha: 0.2),
                    side: BorderSide(color: tagColor(tag)),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              hasText ? entry.text : 'No description',
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: hasText ? null : scheme.onSurfaceVariant,
                fontStyle: hasText ? null : FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      // Bottom bar stays visible, with the actions
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.edit),
              label: const Text('Edit'),
            ),
            TextButton.icon(
              onPressed: () => _delete(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}