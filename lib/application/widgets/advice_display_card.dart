import 'package:flutter/material.dart';

import '../../domain/entities/advice_entity.dart';

/// Hervorgehobene Karte für einen Advice.
///
/// Konsumiert direkt eine [AdviceEntity] aus der Domain — kein
/// View-Model dazwischen, weil die Anzeige 1:1 auf die Felder mappt.
class AdviceDisplayCard extends StatelessWidget {
  const AdviceDisplayCard({super.key, required this.advice, this.heroTag});

  final AdviceEntity advice;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final scheme = theme.colorScheme;

    final content = Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.format_quote, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    advice.category,
                    style: textTheme.labelLarge?.copyWith(color: scheme.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(advice.text, style: textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(
              advice.source,
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );

    if (heroTag == null) return content;
    return Hero(
      tag: heroTag!,
      child: Material(type: MaterialType.transparency, child: content),
    );
  }
}
