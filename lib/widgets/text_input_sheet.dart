import 'package:material_ui/material_ui.dart';

import '../data/phrases.dart';

/// Bottom sheet for typing Urdu text or picking a ready-made phrase.
/// Returns the text, or null if the user closes it.
Future<String?> showTextInputSheet(
  BuildContext context, {
  String initial = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _TextInputSheet(initial: initial),
  );
}

class _TextInputSheet extends StatefulWidget {
  const _TextInputSheet({required this.initial});
  final String initial;

  @override
  State<_TextInputSheet> createState() => _TextInputSheetState();
}

class _TextInputSheetState extends State<_TextInputSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    Navigator.pop(context, text.isEmpty ? null : text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Write in Urdu', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Type with your Urdu keyboard, or tap a phrase below.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: widget.initial.isEmpty,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            minLines: 1,
            maxLines: 4,
            style: const TextStyle(
              fontFamily: 'NotoNastaliqUrdu',
              fontSize: 22,
              height: 1.9,
            ),
            decoration: InputDecoration(
              hintText: 'یہاں لکھیں…',
              hintTextDirection: TextDirection.rtl,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final group in phraseGroups) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Text(group.title, style: theme.textTheme.labelLarge),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    textDirection: TextDirection.rtl,
                    children: [
                      for (final phrase in group.phrases)
                        ActionChip(
                          label: Text(
                            phrase,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: 'NotoNastaliqUrdu',
                              fontSize: 15,
                              height: 1.6,
                            ),
                          ),
                          onPressed: () => setState(() {
                            _controller.text = phrase;
                          }),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Done'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}
