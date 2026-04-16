import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/advice_entity.dart';
import '../../../injection.dart';
import '../../widgets/advice_display_card.dart';
import '../../widgets/decoration_header.dart';
import 'bloc/detail_bloc.dart';
import 'bloc/detail_event.dart';
import 'bloc/detail_state.dart';

/// Detail-Screen für einen einzelnen Advice.
///
/// Der Eintrag selbst kommt synchron per Konstruktor — er wurde
/// schon in der Bibliothek geladen. Verwandte Einträge holt der
/// [DetailBloc] beim ersten Build asynchron nach.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.advice});

  final AdviceEntity advice;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DetailBloc>(
      create: (_) => sl<DetailBloc>()
        ..add(DetailRelatedLoadRequested(advice)),
      child: _DetailView(advice: advice),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.advice});

  final AdviceEntity advice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Advice im Detail')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DecorationHeader(height: 64),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: () => Navigator.of(context).pop<void>(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Zurück'),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Kategorie',
                style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text(advice.category),
                    avatar: Icon(Icons.label_outline, size: 18, color: scheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Quelle',
                style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 4),
              Text(advice.source, style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),
              AdviceDisplayCard(advice: advice, heroTag: 'advice-${advice.id}'),
              const SizedBox(height: 28),
              const _RelatedSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _RelatedSection extends StatelessWidget {
  const _RelatedSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<DetailBloc, DetailState>(
      builder: (context, state) {
        return switch (state) {
          DetailInitial() || DetailLoading() => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
          DetailError(:final failure) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                failure.message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          DetailLoaded(:final related) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Ähnliche Advices', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Gleiche Kategorie, andere Einträge.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final r in related)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      tileColor: scheme.surfaceContainerHighest,
                      title: Text(
                        r.excerpt(maxLength: 80),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(r.source),
                      onTap: () {
                        Navigator.of(context).pushReplacement<void, void>(
                          MaterialPageRoute<void>(
                            builder: (_) => _DetailScreenWrapper(advice: r),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
        };
      },
    );
  }
}

/// Kleiner Wrapper, damit Navigator.pushReplacement mit einem
/// neuen Bloc-Scope arbeitet.
class _DetailScreenWrapper extends StatelessWidget {
  const _DetailScreenWrapper({required this.advice});

  final AdviceEntity advice;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DetailBloc>(
      create: (_) => sl<DetailBloc>()
        ..add(DetailRelatedLoadRequested(advice)),
      child: _DetailView(advice: advice),
    );
  }
}
