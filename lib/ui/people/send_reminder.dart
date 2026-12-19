import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/models.dart';

/// "Send a reminder": a message already written, sent through an app the
/// person already has (WhatsApp, text message, their own email app) or
/// copied. Cash Flow sends nothing itself, so it needs no sign-in and no
/// setup. The message can be changed before it goes. With no [person]
/// (news for a whole group), the app asks who to send it to.
Future<void> showSendReminder(
  BuildContext context, {
  Person? person,
  required String message,
  String subject = 'Payment reminder',
  String? title,
  String? country,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (_) => _SendReminder(
    person: person,
    message: message,
    subject: subject,
    title: title,
    country: country,
  ),
);

/// [phone] as WhatsApp wants it: the country code and digits. Empty when
/// it is written without a country code that this phone cannot supply,
/// and WhatsApp then asks who to send it to.
String whatsappNumber(String phone, {String? country}) {
  final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+')) return digits.substring(1).replaceAll('+', '');
  if (digits.startsWith('00')) return digits.substring(2);
  if (digits.startsWith('0') && country == 'PK') return normalizePhone(digits).substring(1);
  return '';
}

class _SendReminder extends StatefulWidget {
  final Person? person;
  final String message;
  final String subject;
  final String? title;
  final String? country;

  const _SendReminder({this.person, required this.message, required this.subject, this.title, this.country});

  @override
  State<_SendReminder> createState() => _SendReminderState();
}

class _SendReminderState extends State<_SendReminder> {
  late final _text = TextEditingController(text: widget.message);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _open(Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) messenger.showSnackBar(const SnackBar(content: Text('No app here can send that. Copy the message instead.')));
  }

  Future<void> _copy() async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    await Clipboard.setData(ClipboardData(text: _text.text));
    messenger.showSnackBar(const SnackBar(content: Text('Reminder copied')));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = widget.person;
    final number = p?.phone ?? '';
    final email = p?.email ?? '';
    final phone = number.replaceAll(RegExp(r'[^0-9+]'), '');
    final wa = whatsappNumber(number, country: widget.country);
    final mobile = defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;
    // Spaces as %20: a + from the usual query encoding shows as a plus in some apps.
    String body() => Uri.encodeComponent(_text.text);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title ?? 'Remind ${p?.name ?? ''}', style: t.titleLarge),
              const SizedBox(height: 4),
              Text('Sent from your own apps. You can change the message first.', style: t.bodySmall),
              const SizedBox(height: 14),
              TextField(
                controller: _text,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Message'),
              ),
              const SizedBox(height: 8),
              _Way(
                icon: Icons.chat_outlined,
                label: 'WhatsApp',
                detail: wa.isEmpty ? 'Choose who in WhatsApp' : '+$wa',
                onTap: () => _open(Uri.parse('https://wa.me/$wa?text=${body()}')),
              ),
              if (mobile)
                _Way(
                  icon: Icons.sms_outlined,
                  label: 'Text message',
                  detail: phone.isEmpty ? 'Choose who in your messages app' : number,
                  onTap: () => _open(Uri.parse('sms:$phone?body=${body()}')),
                ),
              _Way(
                icon: Icons.mail_outline_rounded,
                label: 'Email',
                detail: email.isEmpty ? 'Opens your email app' : email,
                onTap: () => _open(
                  Uri.parse('mailto:$email?subject=${Uri.encodeComponent(widget.subject)}&body=${body()}'),
                ),
              ),
              _Way(icon: Icons.copy_rounded, label: 'Copy the message', onTap: _copy),
            ],
          ),
        ),
      ),
    );
  }
}

class _Way extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? detail;
  final VoidCallback onTap;

  const _Way({required this.icon, required this.label, this.detail, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CircleAvatar(
        backgroundColor: scheme.primary.withValues(alpha: 0.12),
        foregroundColor: scheme.primary,
        child: Icon(icon, size: 20),
      ),
      title: Text(label),
      subtitle: detail == null ? null : Text(detail!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
