import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Search box that reports the text only after the user stops typing (so a list does not reload on
/// every letter). Same job as the web's `useDebounce` on the search input.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.onImmediateChanged,
    this.onSubmitted,
    this.initialValue = '',
    this.autofocus = false,
    this.debounce = const Duration(
      milliseconds: 400,
    ), // design-ok: таймер debounce, не анимация
  });

  final String hint;
  final ValueChanged<String> onChanged;

  /// Fired immediately on each keystroke (e.g. local in-memory filtering before debounced API).
  final ValueChanged<String>? onImmediateChanged;

  /// Fired when the keyboard search action is pressed (after flushing [onChanged] immediately).
  final ValueChanged<String>? onSubmitted;
  final String initialValue;

  /// Opens the keyboard at once: for a screen or a sheet opened only to search.
  final bool autofocus;
  final Duration debounce;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onImmediateChanged?.call(value.trim());
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onChanged(value.trim()));
    setState(() {}); // shows or hides the clear button
  }

  void _submit(String value) {
    _timer?.cancel();
    final trimmed = value.trim();
    widget.onImmediateChanged?.call(trimmed);
    widget.onChanged(trimmed);
    widget.onSubmitted?.call(trimmed);
  }

  void _clear() {
    AppHaptics.tick();
    _controller.clear();
    _timer?.cancel();
    widget.onImmediateChanged?.call('');
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      onChanged: _onChanged,
      onSubmitted: _submit,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(LucideIcons.search),
        suffixIconConstraints: const BoxConstraints(),
        suffixIcon: AnimatedSwitcher(
          duration: AppMotion.resolve(context, AppMotion.micro),
          switchInCurve: AppMotion.enter,
          switchOutCurve: AppMotion.exitReverse,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.85, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: hasText
              ? IconButton(
                  key: const ValueKey('clear'),
                  icon: const Icon(LucideIcons.x),
                  tooltip: context.l10n.searchClear,
                  onPressed: _clear,
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ),
    );
  }
}
