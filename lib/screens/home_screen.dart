import 'package:flutter/material.dart';
import '../models/entry.dart';
import '../utils/storage.dart';
import '../widgets/entry_card.dart';
import 'create_entry_screen.dart';
import 'entry_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Entry> _entries = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFromStorage() async {
    final saved = await loadEntries();
    if (!mounted) return;
    setState(() {
      _entries = saved;
      _loading = false;
    });
  }

  // Entries that match the search text (title, text or tags)
  List<Entry> get _filtered {
    if (_query.isEmpty) return _entries;
    return _entries.where((e) {
      return e.title.toLowerCase().contains(_query) ||
          e.text.toLowerCase().contains(_query) ||
          e.tags.any((t) => t.toLowerCase().contains(_query));
    }).toList();
  }

  Future<void> _openCreateScreen() async {
    final newEntry = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEntryScreen()),
    );

    if (newEntry != null) {
      setState(() {
        _entries.insert(0, newEntry);
        _entries.sort((a, b) => b.date.compareTo(a.date));
      });
      saveEntries(_entries);
    }
  }

  Future<void> _openDetail(Entry entry) async {
    final result = await Navigator.push<DetailResult>(
      context,
      MaterialPageRoute(builder: (_) => EntryDetailScreen(entry: entry)),
    );
    if (result == null) return;

    setState(() {
      if (result.deleted) {
        _entries.removeWhere((e) => e.id == entry.id);
      } else if (result.updated != null) {
        final i = _entries.indexWhere((e) => e.id == entry.id);
        if (i != -1) _entries[i] = result.updated!;
        _entries.sort((a, b) => b.date.compareTo(a.date));
      }
    });
    saveEntries(_entries);
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  Widget _emptyState() {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_album_outlined,
                size: 64, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'Your story starts here',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Write down a moment you never want to forget.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _openCreateScreen,
              icon: const Icon(Icons.add),
              label: const Text('Create your first memory'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noResults() {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: color),
          const SizedBox(height: 16),
          Text(
            'No memories match your search.',
            style: TextStyle(fontSize: 18, color: color),
          ),
        ],
      ),
    );
  }

  Widget _list(List<Entry> items) {
    return ListView.builder(
      itemCount: items.length,
      padding: const EdgeInsets.only(bottom: 88), // room for the + button
      itemBuilder: (context, index) {
        final entry = items[index];
        return Dismissible(
          key: ValueKey(entry.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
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
          },
          onDismissed: (direction) {
            setState(() => _entries.removeWhere((e) => e.id == entry.id));
            saveEntries(_entries);
          },
          child: EntryCard(
            entry: entry,
            highlight: _query, // marks the matching text on the card
            onTap: () => _openDetail(entry),
          ),
        );
      },
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_entries.isEmpty) {
      return _emptyState();
    }
    final items = _filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() => _query = value.trim().toLowerCase());
            },
            decoration: InputDecoration(
              hintText: 'Search memories...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty ? _noResults() : _list(items),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _entries.isEmpty
              ? 'Memory Cards'
              : 'Memory Cards (${_entries.length})',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: _body(),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateScreen,
        tooltip: 'Add memory',
        child: const Icon(Icons.add),
      ),
    );
  }
}