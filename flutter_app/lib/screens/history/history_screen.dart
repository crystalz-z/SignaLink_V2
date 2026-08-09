import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/history_entry.dart';
import '../../providers/history_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/history_tile.dart';
import '../../widgets/pill_segmented_control.dart';

enum _CategoryFilter {
  all,
  letters,
  words,
  sentences;

  String get label => switch (this) {
    _CategoryFilter.all => 'All',
    _CategoryFilter.letters => 'Letters',
    _CategoryFilter.words => 'Words',
    _CategoryFilter.sentences => 'Sentences',
  };

  bool matches(HistoryEntry entry) => switch (this) {
    _CategoryFilter.all => true,
    _CategoryFilter.letters => entry.letter.length == 1,
    _CategoryFilter.words =>
      entry.letter.length > 1 && !entry.letter.contains(' '),
    _CategoryFilter.sentences => entry.letter.contains(' '),
  };
}

enum _SortOrder {
  newest,
  oldest;

  IconData get icon => switch (this) {
    _SortOrder.newest => Icons.arrow_downward_rounded,
    _SortOrder.oldest => Icons.arrow_upward_rounded,
  };

  String get label => switch (this) {
    _SortOrder.newest => 'Newest first',
    _SortOrder.oldest => 'Oldest first',
  };
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  _CategoryFilter _categoryFilter = _CategoryFilter.all;
  _SortOrder _sortOrder = _SortOrder.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSort() {
    setState(() {
      _sortOrder = _sortOrder == _SortOrder.newest
          ? _SortOrder.oldest
          : _SortOrder.newest;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // historyProvider is already newest-first; only reverse for "oldest".
    final history = ref.watch(historyProvider);
    final ordered = _sortOrder == _SortOrder.newest
        ? history
        : history.reversed.toList();
    final filtered = ordered.where(_categoryFilter.matches).where((e) {
      if (_query.isEmpty) return true;
      return e.letter.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            icon: Icon(_sortOrder.icon),
            tooltip: _sortOrder.label,
            onPressed: _toggleSort,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search history…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: theme.cardTheme.color,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Single floating card housing all four category pills —
              // fixed-width segments (see PillSegmentedControl) so toggling
              // between them never shifts the layout.
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: PillSegmentedControl<_CategoryFilter>(
                  values: _CategoryFilter.values,
                  selected: _categoryFilter,
                  labelBuilder: (v) => v.label,
                  onChanged: (v) => setState(() => _categoryFilter = v),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: history.isEmpty
                    ? _EmptyState(theme: theme)
                    : filtered.isEmpty
                    ? Center(
                        child: Text(
                          _query.isEmpty
                              ? 'No entries in this category'
                              : 'No recognitions match "$_query"',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            HistoryTile(entry: filtered[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ThemeData theme;

  const _EmptyState({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_rounded,
              color: theme.colorScheme.primary,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text('No recognitions yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Results you save from Recognition will\nshow up here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
