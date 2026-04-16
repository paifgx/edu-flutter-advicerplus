import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/advice_entity.dart';
import '../../../injection.dart';
import '../../widgets/decoration_header.dart';
import '../detail/detail_screen.dart';
import 'bloc/library_bloc.dart';
import 'bloc/library_event.dart';
import 'bloc/library_state.dart';

/// Bibliothek mit Suche.
///
/// Holt sich einen frischen [LibraryBloc] aus dem Service Locator
/// und stößt direkt nach dem Build den initialen Load an.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LibraryBloc>(
      create: (_) => sl<LibraryBloc>()..add(const LibraryLoadAllRequested()),
      child: const _LibraryView(),
    );
  }
}

class _LibraryView extends StatefulWidget {
  const _LibraryView();

  @override
  State<_LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<_LibraryView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(BuildContext context, AdviceEntity advice) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(advice: advice),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DecorationHeader(height: 72),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (q) =>
                    context.read<LibraryBloc>().add(LibraryQueryChanged(q)),
                decoration: InputDecoration(
                  hintText: 'Suche in Text, Quelle oder Kategorie…',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<LibraryBloc, LibraryState>(
                builder: (context, state) {
                  return switch (state) {
                    LibraryInitial() => const _LibraryEmpty(message: 'Lade…'),
                    LibraryLoading() => const Center(child: CircularProgressIndicator()),
                    LibraryError(:final failure) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            failure.message,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
                          ),
                        ),
                      ),
                    LibraryLoaded(:final advices, :final totalCount, :final query) =>
                      _LibraryList(
                        advices: advices,
                        totalCount: totalCount,
                        hasFilter: query.trim().isNotEmpty,
                        onTap: (a) => _openDetail(context, a),
                      ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryEmpty extends StatelessWidget {
  const _LibraryEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _LibraryList extends StatelessWidget {
  const _LibraryList({
    required this.advices,
    required this.totalCount,
    required this.hasFilter,
    required this.onTap,
  });

  final List<AdviceEntity> advices;
  final int totalCount;
  final bool hasFilter;
  final void Function(AdviceEntity advice) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (advices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            hasFilter
                ? 'Keine Treffer für diese Suche.'
                : 'Bibliothek ist leer.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${advices.length} von $totalCount Einträgen',
            style: theme.textTheme.labelLarge,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: advices.length,
            itemBuilder: (context, index) {
              final advice = advices[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: scheme.surfaceContainerLow,
                child: ListTile(
                  title: Text(
                    advice.excerpt(maxLength: 72),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${advice.source} · ${advice.category}'),
                  trailing: Icon(Icons.chevron_right, color: scheme.primary),
                  onTap: () => onTap(advice),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
