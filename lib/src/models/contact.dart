class Contact {
  Contact({
    this.id,
    required this.name,
    required this.phoneNumber,
    this.email = '',
    this.company = '',
    this.address = '',
    this.note = '',
    this.avatarUrl = '',
    this.isFavorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final int? id;
  final String name;
  final String phoneNumber;
  final String email;
  final String company;
  final String address;
  final String note;
  final String avatarUrl;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return '#';
    }

    if (parts.length == 1) {
      final single = parts.first;
      return single.substring(0, single.length > 1 ? 2 : 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get heroTag => 'contact-avatar-${id ?? '$name-$phoneNumber'}';

  Contact copyWith({
    int? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? company,
    String? address,
    String? note,
    String? avatarUrl,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      company: company ?? this.company,
      address: address ?? this.address,
      note: note ?? this.note,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'company': company,
      'address': address,
      'note': note,
      'avatarUrl': avatarUrl,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Contact.fromMap(Map<String, Object?> map) {
    return Contact(
      id: map['id'] as int?,
      name: (map['name'] as String? ?? '').trim(),
      phoneNumber: (map['phoneNumber'] as String? ?? '').trim(),
      email: (map['email'] as String? ?? '').trim(),
      company: (map['company'] as String? ?? '').trim(),
      address: (map['address'] as String? ?? '').trim(),
      note: (map['note'] as String? ?? '').trim(),
      avatarUrl: (map['avatarUrl'] as String? ?? '').trim(),
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  factory Contact.fromRandomUser(Map<String, dynamic> json) {
    final nameData = json['name'] as Map<String, dynamic>? ?? const {};
    final locationData = json['location'] as Map<String, dynamic>? ?? const {};
    final streetData =
        locationData['street'] as Map<String, dynamic>? ?? const {};
    final pictureData = json['picture'] as Map<String, dynamic>? ?? const {};
    final registeredData =
        json['registered'] as Map<String, dynamic>? ?? const {};

    final firstName = (nameData['first'] as String? ?? '').trim();
    final lastName = (nameData['last'] as String? ?? '').trim();
    final fullName = '$firstName $lastName'.trim();

    final streetNumber = streetData['number']?.toString().trim() ?? '';
    final streetName = (streetData['name'] as String? ?? '').trim();
    final city = (locationData['city'] as String? ?? '').trim();
    final state = (locationData['state'] as String? ?? '').trim();
    final country = (locationData['country'] as String? ?? '').trim();

    final addressParts = <String>[
      [streetNumber, streetName].where((part) => part.isNotEmpty).join(' '),
      city,
      state,
      country,
    ].where((part) => part.isNotEmpty);

    return Contact(
      name: fullName.isEmpty ? 'Imported Contact' : fullName,
      phoneNumber: (json['cell'] as String? ?? json['phone'] as String? ?? '')
          .trim(),
      email: (json['email'] as String? ?? '').trim(),
      company: country,
      address: addressParts.join(', '),
      note: 'Imported from the RandomUser API.',
      avatarUrl: (pictureData['large'] as String? ?? '').trim(),
      createdAt:
          DateTime.tryParse(registeredData['date'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
