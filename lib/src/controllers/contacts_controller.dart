import 'package:flutter/foundation.dart';

import '../models/contact.dart';
import '../repositories/contact_repository.dart';

class ContactsController extends ChangeNotifier {
  ContactsController(this._repository);

  final ContactRepository _repository;

  List<Contact> _contacts = <Contact>[];
  bool _isLoading = false;
  String _searchQuery = '';
  bool _initialized = false;

  List<Contact> get contacts => List<Contact>.unmodifiable(_contacts);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  int get contactCount => _contacts.length;
  int get favoriteCount =>
      _contacts.where((contact) => contact.isFavorite).length;

  List<Contact> get filteredContacts => _applySearch(_contacts);

  List<Contact> get favoriteContacts =>
      _applySearch(_contacts.where((contact) => contact.isFavorite).toList());

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _initialized = true;
    await loadContacts();
  }

  Future<void> loadContacts() async {
    _setLoading(true);
    try {
      _contacts = await _repository.getContacts();
      _sortContacts();
    } finally {
      _setLoading(false);
    }
  }

  Contact? contactById(int id) {
    for (final contact in _contacts) {
      if (contact.id == id) {
        return contact;
      }
    }
    return null;
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }

    _searchQuery = value;
    notifyListeners();
  }

  Future<Contact> addContact(Contact draft) async {
    final savedContact = await _repository.addContact(draft);
    _contacts = <Contact>[..._contacts, savedContact];
    _sortContacts();
    notifyListeners();
    return savedContact;
  }

  Future<Contact> updateContact(Contact draft) async {
    final savedContact = await _repository.updateContact(draft);
    _contacts = _contacts
        .map(
          (contact) => contact.id == savedContact.id ? savedContact : contact,
        )
        .toList();
    _sortContacts();
    notifyListeners();
    return savedContact;
  }

  Future<Contact> toggleFavorite(Contact contact) async {
    final updated = await _repository.toggleFavorite(contact);
    _contacts = _contacts
        .map((entry) => entry.id == updated.id ? updated : entry)
        .toList();
    _sortContacts();
    notifyListeners();
    return updated;
  }

  Future<void> deleteContact(Contact contact) async {
    final id = contact.id;
    if (id == null) {
      return;
    }

    await _repository.deleteContact(id);
    _contacts = _contacts.where((entry) => entry.id != id).toList();
    notifyListeners();
  }

  List<Contact> _applySearch(List<Contact> source) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return source;
    }

    return source.where((contact) {
      final haystack = <String>[
        contact.name,
        contact.phoneNumber,
        contact.email,
        contact.company,
        contact.address,
      ].join(' ').toLowerCase();

      return haystack.contains(query);
    }).toList();
  }

  void _sortContacts() {
    _contacts.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  void _setLoading(bool value) {
    if (_isLoading == value) {
      return;
    }

    _isLoading = value;
    notifyListeners();
  }
}
