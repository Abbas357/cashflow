import 'contact_picker_io.dart' if (dart.library.js_interop) 'contact_picker_web.dart' as platform;

/// One person picked from the phone's contacts.
class PickedContact {
  final String name;
  final String phone;
  final String email;

  const PickedContact({this.name = '', this.phone = '', this.email = ''});
}

/// Picks one person from the phone's own contact list.
///
/// The phone (or the browser) shows its list and hands back only the
/// person tapped, so the app never reads the address book and needs no
/// contacts permission. Works on Android and in Chrome on Android;
/// elsewhere [supported] is false and the name is typed.
class ContactPicker {
  ContactPicker._();

  static bool get supported => platform.contactsSupported;

  /// Android lists people by number or by email address, not both at
  /// once: [email] picks which. The browser returns whatever it has.
  static Future<PickedContact?> pick({bool email = false}) => platform.pickContact(email: email);
}
