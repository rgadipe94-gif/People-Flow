import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:real_contacts_app/src/controllers/contacts_controller.dart';
import 'package:real_contacts_app/src/data/contacts_database.dart';
import 'package:real_contacts_app/src/models/contact.dart';
import 'package:real_contacts_app/src/repositories/contact_repository.dart';
import 'package:real_contacts_app/src/screens/contact_detail_screen.dart';
import 'package:real_contacts_app/src/screens/contact_form_screen.dart';
import 'package:real_contacts_app/src/screens/home_screen.dart';
import 'package:real_contacts_app/src/widgets/contact_tile.dart';

void main() {
  final longContact = Contact(
    id: 42,
    name: 'Alexandria Catherine Montgomery-Wells',
    phoneNumber: '+1 (555) 010-2233 ext. 88',
    email: 'alexandria.montgomery.wells@exampleenterprise.com',
    company: 'Northwind Global Partnerships',
    address: '221B Long Street, Springfield Heights, California, USA',
    note:
        'Important relationship owner for partnership expansion across multiple regions.',
    isFavorite: true,
  );

  Future<void> setSurfaceSize(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('contact tile adapts on narrow screens without overflow', (
    tester,
  ) async {
    await setSurfaceSize(tester, const Size(320, 700));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: ContactTile(
              contact: longContact,
              onTap: () {},
              onFavoriteToggle: () {},
              onCall: () {},
              onMenuSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Call'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('contact detail stays stable on narrow screens', (tester) async {
    await setSurfaceSize(tester, const Size(360, 800));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ContactDetailContent(
                contact: longContact,
                onCallPressed: () {},
                onEmailPressed: () {},
                onFavoritePressed: () {},
                onEditPressed: () {},
                onDeletePressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Contact details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('contact form builds on narrow screens without overflow', (
    tester,
  ) async {
    await setSurfaceSize(tester, const Size(360, 840));

    await tester.pumpWidget(
      MaterialApp(home: ContactFormScreen(contact: longContact)),
    );

    await tester.pumpAndSettle();

    expect(find.text('Edit Contact'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home page stays stable on short narrow screens', (tester) async {
    await setSurfaceSize(tester, const Size(320, 480));

    final controller = _FakeContactsController(
      seedContacts: List<Contact>.generate(
        4,
        (index) => longContact.copyWith(
          id: index + 1,
          name: '${longContact.name} $index',
        ),
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<ContactsController>.value(
        value: controller,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Search directory'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeContactsController extends ContactsController {
  _FakeContactsController({required this.seedContacts})
    : super(_FakeContactRepository());

  final List<Contact> seedContacts;

  @override
  List<Contact> get contacts => List<Contact>.unmodifiable(seedContacts);

  @override
  int get contactCount => seedContacts.length;

  @override
  int get favoriteCount =>
      seedContacts.where((contact) => contact.isFavorite).length;

  @override
  List<Contact> get filteredContacts =>
      List<Contact>.unmodifiable(seedContacts);

  @override
  List<Contact> get favoriteContacts =>
      seedContacts.where((contact) => contact.isFavorite).toList();

  @override
  Contact? contactById(int id) {
    for (final contact in seedContacts) {
      if (contact.id == id) {
        return contact;
      }
    }
    return null;
  }

  @override
  Future<void> loadContacts() async {}
}

class _FakeContactRepository extends ContactRepository {
  _FakeContactRepository() : super(database: ContactsDatabase.instance);

  @override
  Future<List<Contact>> getContacts() async => <Contact>[];

  @override
  Future<Contact> addContact(Contact contact) async => contact;

  @override
  Future<Contact> updateContact(Contact contact) async => contact;

  @override
  Future<void> deleteContact(int id) async {}

  @override
  Future<Contact> toggleFavorite(Contact contact) async =>
      contact.copyWith(isFavorite: !contact.isFavorite);
}
