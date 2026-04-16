import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/advice_entity.dart';
import '../../../domain/failures/failures.dart';
import '../../../injection.dart';
import '../../favorites/favorites_bloc.dart';
import '../../favorites/favorites_event.dart';
import '../../favorites/favorites_state.dart';
import '../../widgets/advice_display_card.dart';
import '../../widgets/decoration_header.dart';
import 'bloc/advice_bloc.dart';
import 'bloc/advice_event.dart';
import 'bloc/advice_state.dart';

/// Startscreen mit asynchronem Ladefluss und Verlauf.
///
/// Komplett `setState`-frei: jedes Stück Feature-State lebt im
/// [AdviceBloc]. Lokal bleiben nur reine UI-Details (z. B. Animationen).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdviceBloc>(
      create: (_) => sl<AdviceBloc>(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        // Side Effect: Fehler als SnackBar zeigen, ohne dafür ein
        // Widget rebuilden zu müssen. listenWhen filtert auf den
        // Übergang in den Error-State, damit eine SnackBar nicht
        // mehrfach feuert.
        child: BlocListener<AdviceBloc, AdviceState>(
          listenWhen: (previous, current) =>
              current is AdviceError && previous is! AdviceError,
          listener: (context, state) {
            if (state is AdviceError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(state.failure.message)),
                );
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DecorationHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Dein Advice', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        'Asynchron, mit klaren Zuständen und Verlauf — jetzt über BLoC.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _AdvicePanel(),
                      const SizedBox(height: 20),
                      const _LoadButton(),
                      const _RecentSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hauptpanel, das den aktuellen Zustand visualisiert.
///
/// Nutzt einen `switch` über die sealed [AdviceState]-Subtypen —
/// der Compiler zwingt uns, alle Fälle zu behandeln.
class _AdvicePanel extends StatelessWidget {
  const _AdvicePanel();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdviceBloc, AdviceState>(
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: switch (state) {
            AdviceInitial() => const _InitialPanel(key: ValueKey('initial')),
            AdviceLoading() => const _LoadingPanel(key: ValueKey('loading')),
            AdviceLoaded(:final current) => _LoadedPanel(
                key: ValueKey('loaded-${current.id}'),
                advice: current,
              ),
            AdviceError(:final failure) => _ErrorPanel(
                key: const ValueKey('error'),
                failure: failure,
              ),
          },
        );
      },
    );
  }
}

class _InitialPanel extends StatelessWidget {
  const _InitialPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.touch_app, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Noch kein Advice geladen. Tippe auf den Button, um zu starten.',
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _LoadedPanel extends StatelessWidget {
  const _LoadedPanel({super.key, required this.advice});

  final AdviceEntity advice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdviceDisplayCard(advice: advice, heroTag: 'advice-${advice.id}'),
        const SizedBox(height: 8),
        _FavoriteButton(advice: advice),
      ],
    );
  }
}

/// Herz-Button, der den aktuellen Advice als Favorit speichert oder
/// entfernt. Reagiert auf den [FavoritesBloc]-State für das Icon und
/// feuert [FavoriteAdded] / [FavoriteRemoved] Events.
class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.advice});

  final AdviceEntity advice;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FavoritesBloc, FavoritesState>(
      listenWhen: (prev, curr) => curr is FavoriteSaved,
      listener: (context, state) {
        if (state is FavoriteSaved) {
          final msg = state.added
              ? '„${advice.excerpt(maxLength: 40)}" gespeichert'
              : 'Ist bereits in deinen Favoriten';
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(msg)));
        }
      },
      builder: (context, state) {
        final isFav =
            state is FavoritesLoaded && state.contains(advice.id);
        return OutlinedButton.icon(
          onPressed: () {
            if (isFav) {
              context
                  .read<FavoritesBloc>()
                  .add(FavoriteRemoved(id: advice.id));
            } else {
              context
                  .read<FavoritesBloc>()
                  .add(FavoriteAdded(advice: advice));
            }
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(isFav),
              color: isFav
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          ),
          label: Text(isFav ? 'Favorit entfernen' : 'Als Favorit speichern'),
        );
      },
    );
  }
}

/// Failure-Subtypen werden hier unterschiedlich visualisiert
/// (Stretch Goal: failure-spezifische UI-Reaktion).
class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final (icon, headline) = switch (failure) {
      ServerFailure() => (Icons.cloud_off, 'Datenquelle nicht erreichbar'),
      CacheFailure() => (Icons.sd_card_alert, 'Lokaler Cache-Fehler'),
      NotFoundFailure() => (Icons.search_off, 'Nichts gefunden'),
      UnexpectedFailure() => (Icons.error_outline, 'Unerwarteter Fehler'),
    };

    return Card(
      elevation: 0,
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Text(
                  headline,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: scheme.onErrorContainer),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              failure.message,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onErrorContainer),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lade-Button — eigenes Widget, damit nur er auf State-Wechsel
/// rebuildet, nicht der ganze Screen.
class _LoadButton extends StatelessWidget {
  const _LoadButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdviceBloc, AdviceState>(
      // Der Button rebuildet nur, wenn sich der "isLoading"-Status ändert.
      buildWhen: (previous, current) =>
          (previous is AdviceLoading) != (current is AdviceLoading),
      builder: (context, state) {
        final isLoading = state is AdviceLoading;
        return FilledButton.icon(
          onPressed: isLoading
              ? null
              : () =>
                  context.read<AdviceBloc>().add(const AdviceRequested()),
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: Text(isLoading ? 'Lädt…' : 'Neuen Advice laden'),
        );
      },
    );
  }
}

/// Verlaufsliste der zuletzt geladenen Advices.
class _RecentSection extends StatelessWidget {
  const _RecentSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdviceBloc, AdviceState>(
      // Rebuilden nur, wenn sich tatsächlich der Verlauf geändert hat.
      buildWhen: (previous, current) =>
          previous.recent != current.recent,
      builder: (context, state) {
        if (state.recent.isEmpty) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Zuletzt geladen', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final a in state.recent)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: scheme.surfaceContainerHighest,
                    title: Text(
                      a.excerpt(maxLength: 64),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('${a.source} · ${a.category}'),
                    leading: Icon(Icons.history, color: scheme.primary),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
