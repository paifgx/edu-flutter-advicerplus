import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/advice_entity.dart';
import '../pages/detail/detail_screen.dart';
import '../widgets/advice_display_card.dart';
import 'favorites_bloc.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

/// Screen, der die gespeicherten Favoriten als scrollbare Liste zeigt.
///
/// Wird als dritter Tab im [AdvicerShell] eingebunden. Reagiert auf
/// [FavoritesBloc]-States: leerer Zustand, Liste, Fehler.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, state) => switch (state) {
        FavoritesInitial() || FavoritesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
        FavoritesError(:final failure) => _ErrorView(message: failure.message),
        FavoritesLoaded(:final favorites) when favorites.isEmpty =>
          const _EmptyView(),
        FavoritesLoaded(:final favorites) => _FavoritesList(
            favorites: favorites,
          ),
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Noch keine Favoriten',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Lade einen Advice auf dem Startscreen und tippe '
              'auf das Herz, um ihn hier zu speichern.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesList extends StatelessWidget {
  const _FavoritesList({required this.favorites});

  final List<AdviceEntity> favorites;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final advice = favorites[index];
        return Dismissible(
          key: ValueKey(advice.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            color: Theme.of(context).colorScheme.errorContainer,
            child: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          confirmDismiss: (_) => _confirmDelete(context, advice.text),
          onDismissed: (_) {
            context
                .read<FavoritesBloc>()
                .add(FavoriteRemoved(id: advice.id));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('„${advice.excerpt()}" entfernt'),
                action: SnackBarAction(
                  label: 'Rückgängig',
                  onPressed: () {
                    context
                        .read<FavoritesBloc>()
                        .add(FavoriteAdded(advice: advice));
                  },
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DetailScreen(advice: advice),
                ),
              ),
              child: AdviceDisplayCard(advice: advice),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _confirmDelete(BuildContext context, String text) async {
    final excerpt = text.length > 50 ? '${text.substring(0, 50)}…' : text;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Favorit entfernen?'),
            content: Text('„$excerpt" wirklich aus den Favoriten löschen?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Abbrechen'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Entfernen'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context
                  .read<FavoritesBloc>()
                  .add(const FavoritesLoadRequested()),
              icon: const Icon(Icons.refresh),
              label: const Text('Erneut versuchen'),
            ),
          ],
        ),
      ),
    );
  }
}
