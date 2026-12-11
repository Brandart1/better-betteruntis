import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// The app's search field: a filled, rounded bar with a search icon and a
/// clear button, so it stands out from the content (plain underlined fields
/// were easy to miss).
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.autofocus = false,
    this.fieldKey,
  });

  final String hintText;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  /// Key of the inner [TextField] (for tests).
  final Key? fieldKey;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      key: widget.fieldKey,
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: (v) {
        setState(() {});
        widget.onChanged(v);
      },
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: Icon(Icons.search, color: cs.onSurfaceVariant),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: context.l10n.commonClear,
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                  widget.onChanged('');
                },
              ),
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        // High contrast: the fill equals the background, so draw an edge.
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: cs.surfaceContainerHighest == cs.surface
              ? BorderSide(color: cs.onSurface)
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: cs.surfaceContainerHighest == cs.surface
              ? BorderSide(color: cs.onSurface)
              : BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
      ),
    );
  }
}
