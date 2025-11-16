import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_loader.dart';
import '../application/create_group_controller.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _emojiCtrl = TextEditingController(text: '🫖');
  String _currencyCode = 'INR';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createGroupControllerProvider);
    final controller = ref.read(createGroupControllerProvider.notifier);

    final isLoading = state.isLoading;

    return LoadingOverlay(
      isLoading: isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create group'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Group name',
                    hintText: 'Flatmates, Goa Trip, Chai Squad…',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emojiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Emoji',
                    hintText: '🫖',
                  ),
                  maxLength: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _currencyCode,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'INR',
                      child: Text('INR ₹'),
                    ),
                    DropdownMenuItem(
                      value: 'USD',
                      child: Text('USD \$'),
                    ),
                    DropdownMenuItem(
                      value: 'EUR',
                      child: Text('EUR €'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _currencyCode = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }
                            await controller.createGroup(
                              name: _nameCtrl.text.trim(),
                              description: _descriptionCtrl.text.trim().isEmpty
                                  ? null
                                  : _descriptionCtrl.text.trim(),
                              avatarEmoji: _emojiCtrl.text.trim().isEmpty
                                  ? null
                                  : _emojiCtrl.text.trim(),
                              currencyCode: _currencyCode,
                            );
                            if (mounted && !state.hasError) {
                              Navigator.of(context).pop();
                            }
                          },
                    child: const Text('Create'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
