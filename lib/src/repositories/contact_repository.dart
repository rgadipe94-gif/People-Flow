import '../data/contacts_database.dart';
import '../models/contact.dart';

class ContactRepository {
  ContactRepository({required ContactsDatabase database})
    : _database = database;

  final ContactsDatabase _database;

  Future<List<Contact>> getContacts() => _database.fetchContacts();

  Future<Contact> addContact(Contact contact) async {
    final timestamp = DateTime.now();
    return _database.insertContact(
      contact.copyWith(createdAt: timestamp, updatedAt: timestamp),
    );
  }

  Future<Contact> updateContact(Contact contact) {
    return _database.updateContact(contact.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> deleteContact(int id) => _database.deleteContact(id);

  Future<Contact> toggleFavorite(Contact contact) {
    return updateContact(contact.copyWith(isFavorite: !contact.isFavorite));
  }

  void dispose() {
    _database.close();
  }
}
