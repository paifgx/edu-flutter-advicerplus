import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../injection.dart';
import 'bloc/form_demo_bloc.dart';
import 'bloc/form_demo_event.dart';
import 'bloc/form_demo_state.dart';

/// Demonstriert reaktive Formulare mit Remote-Berechnungen.
///
/// Ein Waehrungsrechner: Tippe einen Betrag in ein Feld, und die
/// anderen drei Felder aktualisieren sich automatisch ueber einen
/// simulierten Remote-Call — inklusive Debounce und Loading-State.
class FormDemoScreen extends StatelessWidget {
  const FormDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FormDemoBloc>(
      create: (_) => sl<FormDemoBloc>(),
      child: const _FormDemoView(),
    );
  }
}

class _FormDemoView extends StatelessWidget {
  const _FormDemoView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocListener<FormDemoBloc, FormDemoState>(
          listenWhen: (prev, curr) =>
              curr.error != null && prev.error != curr.error,
          listener: (context, state) {
            if (state.error != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.error!)));
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Waehrungsrechner', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'Tippe einen Betrag ein — die anderen Felder '
                  'aktualisieren sich sofort per Remote-Berechnung.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                const _StatusBar(),
                const SizedBox(height: 20),
                for (final code in FormDemoState.currencies) ...[
                  _CurrencyField(currencyCode: code),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 8),
                const _ResetButton(),
                const SizedBox(height: 16),
                const _ExplainerCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status-Leiste: zeigt Lade-Zustand und Zaehler
// ---------------------------------------------------------------------------

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<FormDemoBloc, FormDemoState>(
      builder: (context, state) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: state.isCalculating
                ? scheme.tertiaryContainer
                : scheme.surfaceContainerHighest,
          ),
          child: Row(
            children: [
              // Lade-Indikator oder Haekchen
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: state.isCalculating
                    ? SizedBox(
                        key: const ValueKey('loading'),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.onTertiaryContainer,
                        ),
                      )
                    : Icon(
                        Icons.cloud_done_outlined,
                        key: const ValueKey('done'),
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.isCalculating
                      ? 'Berechne Wechselkurse...'
                      : state.conversionCount > 0
                      ? '${state.conversionCount} Remote-Berechnung${state.conversionCount == 1 ? '' : 'en'} ausgefuehrt'
                      : 'Gib einen Betrag ein, um zu starten',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: state.isCalculating
                        ? scheme.onTertiaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (state.activeCurrency != null && !state.isCalculating)
                Chip(
                  label: Text(
                    'Quelle: ${state.activeCurrency}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Einzelnes Waehrungsfeld
// ---------------------------------------------------------------------------

class _CurrencyField extends StatefulWidget {
  const _CurrencyField({required this.currencyCode});

  final String currencyCode;

  @override
  State<_CurrencyField> createState() => _CurrencyFieldState();
}

class _CurrencyFieldState extends State<_CurrencyField> {
  final _controller = TextEditingController(text: '0');
  final _focusNode = FocusNode();

  /// Merkt sich, ob dieses Feld gerade aktiv getippt wird.
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isEditing = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta = FormDemoState.currencyMeta[widget.currencyCode]!;

    return BlocListener<FormDemoBloc, FormDemoState>(
      listenWhen: (prev, curr) {
        // Controller nur updaten, wenn:
        // 1. Dieses Feld NICHT das aktive (getippte) Feld ist
        // 2. Sich der Betrag tatsaechlich geaendert hat
        final changed =
            prev.amounts[widget.currencyCode] !=
            curr.amounts[widget.currencyCode];
        final isSource = curr.activeCurrency == widget.currencyCode;
        return changed && !isSource;
      },
      listener: (context, state) {
        final newValue = state.amounts[widget.currencyCode] ?? 0;
        final formatted = newValue == 0 ? '0' : newValue.toStringAsFixed(2);
        if (_controller.text != formatted) {
          _controller.text = formatted;
        }
      },
      child: BlocBuilder<FormDemoBloc, FormDemoState>(
        buildWhen: (prev, curr) {
          return prev.isCalculating != curr.isCalculating ||
              prev.activeCurrency != curr.activeCurrency;
        },
        builder: (context, state) {
          final isSource = state.activeCurrency == widget.currencyCode;
          final isTarget = state.activeCurrency != null && !isSource;
          final showLoading = state.isCalculating && isTarget;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSource
                    ? scheme.primary
                    : showLoading
                    ? scheme.tertiary
                    : scheme.outline.withValues(alpha: 0.3),
                width: isSource ? 2 : 1,
              ),
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              decoration: InputDecoration(
                labelText: '${meta.flag} ${meta.label}',
                prefixText: '${meta.symbol} ',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                suffixIcon: showLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : isSource
                    ? Icon(Icons.edit, size: 18, color: scheme.primary)
                    : null,
              ),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: isSource ? FontWeight.bold : FontWeight.normal,
                color: showLoading
                    ? scheme.onSurface.withValues(alpha: 0.5)
                    : null,
              ),
              onChanged: _isEditing ? _onChanged : null,
              onTap: () {
                // Beim ersten Tippen den "0" Text selektieren
                if (_controller.text == '0') {
                  _controller.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: _controller.text.length,
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  void _onChanged(String value) {
    final parsed = double.tryParse(value.replaceAll(',', '.')) ?? 0;
    context.read<FormDemoBloc>().add(
      AmountChanged(currency: widget.currencyCode, amount: parsed),
    );
  }
}

// ---------------------------------------------------------------------------
// Reset-Button
// ---------------------------------------------------------------------------

class _ResetButton extends StatelessWidget {
  const _ResetButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FormDemoBloc, FormDemoState>(
      buildWhen: (prev, curr) => prev.conversionCount != curr.conversionCount,
      builder: (context, state) {
        if (state.conversionCount == 0) return const SizedBox.shrink();

        return OutlinedButton.icon(
          onPressed: () => context.read<FormDemoBloc>().add(const FormReset()),
          icon: const Icon(Icons.refresh),
          label: const Text('Zuruecksetzen'),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Erklaer-Karte
// ---------------------------------------------------------------------------

class _ExplainerCard extends StatelessWidget {
  const _ExplainerCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text('Was passiert hier?', style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Jede Eingabe loest einen simulierten Remote-API-Call aus '
              '(400–800 ms Latenz). Nur das Quellfeld bleibt unveraendert '
              '— alle anderen Felder werden vom Server-Ergebnis '
              'ueberschrieben.\n\n'
              'Debounce (350 ms) verhindert, dass bei schnellem Tippen '
              'zu viele Requests abgefeuert werden. '
              'Die Wechselkurse schwanken leicht bei jedem Call, um '
              'eine echte Markt-API zu simulieren.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
