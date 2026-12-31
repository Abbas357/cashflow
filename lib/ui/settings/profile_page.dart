import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/shared_texts.dart';
import '../../state/settings_controller.dart';
import '../widgets/common.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final SettingsController _s = context.read<SettingsController>();
  late final _name = TextEditingController(text: _s.name);
  late final _address = TextEditingController(text: _s.address);
  late final _phone = TextEditingController(text: _s.phone);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _s.setProfile(name: _name.text, address: _address.text, phone: _phone.text);
    if (!mounted) return;
    toast(context, texts.saved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(texts.profile)),
      body: PageBody(
        maxWidth: 560,
        children: [
          Text(
            texts.profileText,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: texts.welcomeName,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _address,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: texts.address,
              prefixIcon: const Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: texts.phone,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: Text(texts.save)),
        ],
      ),
    );
  }
}
