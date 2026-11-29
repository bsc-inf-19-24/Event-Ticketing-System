import 'package:flutter/material.dart';

import '../core/api_config.dart';

class ServerAddressDialog extends StatefulWidget {
  const ServerAddressDialog({super.key, required this.initialUrl});

  final String initialUrl;

  @override
  State<ServerAddressDialog> createState() => _ServerAddressDialogState();
}

class _ServerAddressDialogState extends State<ServerAddressDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    try {
      await ApiConfig.resetBaseUrl();
      if (!mounted) return;
      _controller.text = ApiConfig.baseUrl;
      setState(() => _errorMessage = null);
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    }
  }

  Future<void> _save() async {
    try {
      await ApiConfig.setBaseUrl(_controller.text);
      if (mounted) Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = error.toString().replaceFirst(
            'FormatException: ',
            '',
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Server address'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Enter the server base URL without an /api suffix.'),
        const SizedBox(height: 8),
        Text(
          'Development setting',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: 'Server address',
            hintText: 'https://example.com',
            errorText: _errorMessage,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: _reset, child: const Text('Reset')),
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
