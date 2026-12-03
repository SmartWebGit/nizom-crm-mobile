import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Search box that reports the text only after the user stops typing (so a list does not reload on
/// every letter). Same job as the web's `useDebounce` on the search input.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initialValue = '',
    this.debounce = const Duration(
      milliseconds: 400,
    ), // design-ok: таймер debounce, не анимация
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final String initialValue;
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
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onChanged(value.trim()));
    setState(() {}); // shows or hides the clear button
  }

  void _clear() {
    _controller.clear();
    _timer?.cancel();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Face and border come from `inputDecorationTheme`, like every field: a white face with a
    // 1.5 px border stands out on the grey screen.
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(LucideIcons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(icon: const Icon(LucideIcons.x), onPressed: _clear),
      ),
    );
  }
}
