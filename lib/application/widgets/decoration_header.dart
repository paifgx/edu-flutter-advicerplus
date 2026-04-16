import 'package:flutter/material.dart';

/// Dekoratives Header-Asset.
///
/// Nutzt ein in `pubspec.yaml` registriertes Bild und fällt auf
/// ein Icon zurück, falls das Asset fehlt.
class DecorationHeader extends StatelessWidget {
  const DecorationHeader({super.key, this.height = 96});

  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Image.asset(
              'assets/images/decoration.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Icon(Icons.auto_awesome, size: 40, color: scheme.primary),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
