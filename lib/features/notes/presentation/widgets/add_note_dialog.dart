import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/duration_formatter.dart';

class AddNoteDialog extends StatefulWidget {
  final Duration currentPosition;

  const AddNoteDialog({super.key, required this.currentPosition});

  @override
  State<AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<AddNoteDialog> {
  final _controller = TextEditingController();
  bool _showEmptyError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.pyWhite,
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Add Note',
        style: TextStyle(
          color: AppTheme.pyDark,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: AppTheme.pyGray),
              const SizedBox(width: 4),
              Text(
                'At ${formatDuration(widget.currentPosition)}',
                style: const TextStyle(
                  color: AppTheme.pyGray,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 6,
            minLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_showEmptyError) setState(() => _showEmptyError = false);
            },
            decoration: InputDecoration(
              hintText: 'Write your note here…',
              hintStyle: const TextStyle(color: AppTheme.pyLightGray),
              errorText: _showEmptyError ? 'Please enter a note' : null,
              filled: true,
              fillColor: AppTheme.pyCream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.pyRed),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppTheme.pyGray),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isEmpty) {
              setState(() => _showEmptyError = true);
              return;
            }
            Navigator.of(context).pop(text);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.pyRed,
            foregroundColor: AppTheme.pyWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
