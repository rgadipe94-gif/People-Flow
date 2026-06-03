import 'package:flutter_test/flutter_test.dart';
import 'package:real_contacts_app/src/models/contact.dart';

void main() {
  test('contact initials use first and last name', () {
    final contact = Contact(name: 'Ava Patel', phoneNumber: '+1 555 0100');

    expect(contact.initials, 'AP');
  });

  test('contact map round-trip preserves favorite state', () {
    final contact = Contact(
      id: 1,
      name: 'Mason Lee',
      phoneNumber: '+1 555 0199',
      email: 'mason@example.com',
      isFavorite: true,
    );

    final restored = Contact.fromMap(contact.toMap());

    expect(restored.name, 'Mason Lee');
    expect(restored.phoneNumber, '+1 555 0199');
    expect(restored.isFavorite, isTrue);
  });
}
