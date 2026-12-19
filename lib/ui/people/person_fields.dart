import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import '../../services/contact_picker.dart';

/// A person's initial in a circle, ringed in [ring] when given.
class PersonAvatar extends StatelessWidget {
  final Person person;
  final Color? ring;
  final double radius;

  const PersonAvatar(this.person, {super.key, this.ring, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring ?? Colors.transparent, width: 2),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primary.withValues(alpha: 0.12),
        foregroundColor: scheme.primary,
        child: Text(person.initial, style: TextStyle(fontWeight: FontWeight.w700, fontSize: radius * 0.8)),
      ),
    );
  }
}

/// The name of a person: typed, picked from the people already in the
/// account (shown as you type), or picked from the phone's contacts.
class PersonNameField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<Person> people;
  final ValueChanged<Person> onPicked;
  final ValueChanged<String> onChanged;

  /// Opens the contact picker; the button shows only where there is one.
  final VoidCallback onContacts;
  final String? error;
  final bool autofocus;

  const PersonNameField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.people,
    required this.onPicked,
    required this.onChanged,
    required this.onContacts,
    this.error,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<Person>(
      textEditingController: controller,
      focusNode: focusNode,
      displayStringForOption: (p) => p.name,
      optionsBuilder: (v) {
        final q = v.text.trim().toLowerCase();
        // Only once typing starts: a list on an empty field covers the form.
        if (q.isEmpty) return const [];
        final matches = people.where((p) => p.name.toLowerCase().contains(q));
        // The one typed exactly is already chosen; no list for it.
        if (matches.length == 1 && matches.first.name.toLowerCase() == q) return const [];
        return matches.take(6);
      },
      onSelected: onPicked,
      fieldViewBuilder: (context, ctrl, focus, _) => TextField(
        controller: ctrl,
        focusNode: focus,
        autofocus: autofocus,
        maxLength: 100,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: 'Name',
          counterText: '',
          errorText: error,
          prefixIcon: const Icon(Icons.person_outline_rounded),
          suffixIcon: ContactPicker.supported
              ? IconButton(
                  tooltip: 'Pick from contacts',
                  icon: const Icon(Icons.contacts_outlined),
                  onPressed: onContacts,
                )
              : null,
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 3,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380, maxHeight: 280),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final p in options)
                  ListTile(
                    dense: true,
                    leading: PersonAvatar(p, radius: 14),
                    title: Text(p.name),
                    subtitle: p.email.isEmpty && p.phone.isEmpty ? null : Text(p.phone.isEmpty ? p.email : p.phone),
                    onTap: () => onSelected(p),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Email and phone of a person, both optional. [emailHelp] says what the
/// email is used for in this account type.
class PersonContactFields extends StatelessWidget {
  final TextEditingController email;
  final TextEditingController phone;
  final String? emailError;
  final String? emailHelp;
  final VoidCallback onEmailChanged;

  /// Picks an email from the phone's contacts.
  final VoidCallback onEmailContacts;

  const PersonContactFields({
    super.key,
    required this.email,
    required this.phone,
    required this.onEmailChanged,
    required this.onEmailContacts,
    this.emailError,
    this.emailHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          maxLength: 30,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Phone (optional)',
            counterText: '',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          maxLength: 200,
          onChanged: (_) => onEmailChanged(),
          decoration: InputDecoration(
            labelText: 'Email (optional)',
            counterText: '',
            helperText: emailHelp,
            helperMaxLines: 3,
            errorText: emailError,
            prefixIcon: const Icon(Icons.mail_outline_rounded),
            suffixIcon: ContactPicker.supported
                ? IconButton(
                    tooltip: 'Pick an email from contacts',
                    icon: const Icon(Icons.contacts_outlined),
                    onPressed: onEmailContacts,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Edits a person's name, email and phone. Returns the changed person, or
/// null when cancelled.
Future<Person?> editPerson(BuildContext context, Person person, {String? emailHelp}) =>
    showDialog<Person>(context: context, builder: (_) => _EditPerson(person: person, emailHelp: emailHelp));

class _EditPerson extends StatefulWidget {
  final Person person;
  final String? emailHelp;

  const _EditPerson({required this.person, this.emailHelp});

  @override
  State<_EditPerson> createState() => _EditPersonState();
}

class _EditPersonState extends State<_EditPerson> {
  late final _name = TextEditingController(text: widget.person.name);
  late final _email = TextEditingController(text: widget.person.email);
  late final _phone = TextEditingController(text: widget.person.phone);
  String? _nameError, _emailError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickEmail() async {
    final picked = await ContactPicker.pick(email: true);
    if (picked == null || picked.email.isEmpty || !mounted) return;
    setState(() {
      _email.text = picked.email;
      _emailError = null;
    });
  }

  void _save() {
    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    setState(() {
      _nameError = name.isEmpty ? 'Enter a name' : null;
      _emailError = email.isNotEmpty && !looksLikeEmail(email) ? 'That does not look like an email address' : null;
    });
    if (_nameError != null || _emailError != null) return;
    Navigator.pop(context, widget.person.copyWith(name: name, email: email, phone: _phone.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit person'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Name',
                  counterText: '',
                  errorText: _nameError,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 14),
              PersonContactFields(
                email: _email,
                phone: _phone,
                emailError: _emailError,
                emailHelp: widget.emailHelp,
                onEmailChanged: () => _emailError == null ? null : setState(() => _emailError = null),
                onEmailContacts: _pickEmail,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
