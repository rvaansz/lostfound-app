class ItemCategory {
  const ItemCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory ItemCategory.fromJson(Map<String, dynamic> json) =>
      ItemCategory(id: json['id'] as int, name: json['name'] as String);
}

class Location {
  const Location({required this.id, required this.name});

  final int id;
  final String name;

  factory Location.fromJson(Map<String, dynamic> json) =>
      Location(id: json['id'] as int, name: json['name'] as String);
}

class Reporter {
  const Reporter({required this.id, required this.name});

  final int id;
  final String name;

  factory Reporter.fromJson(Map<String, dynamic> json) =>
      Reporter(id: json['id'] as int, name: json['name'] as String);
}

class Item {
  const Item({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.eventDate,
    required this.status,
    required this.createdAt,
    this.photoUrl,
    this.eventTime,
    this.category,
    this.location,
    this.reporter,
    this.pendingClaimsCount,
  });

  final int id;
  final String type; // lost | found
  final String name;
  final String description;
  final String? photoUrl;
  final DateTime eventDate;
  final String? eventTime; // HH:mm
  final String status; // open | in_verification | completed
  final ItemCategory? category;
  final Location? location;
  final Reporter? reporter;
  final DateTime createdAt;
  final int? pendingClaimsCount;

  bool get isLost => type == 'lost';
  bool get isFound => type == 'found';

  factory Item.fromJson(Map<String, dynamic> json) {
    // API bisa mengirim "14:30" atau "14:30:00"; ambil jam dan menit saja.
    final time = json['event_time'] as String?;

    return Item(
      id: json['id'] as int,
      type: json['type'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      photoUrl: json['photo_url'] as String?,
      eventDate: DateTime.parse(json['event_date'] as String),
      eventTime: (time != null && time.length >= 5)
          ? time.substring(0, 5)
          : null,
      status: json['status'] as String,
      category: json['category'] != null
          ? ItemCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      location: json['location'] != null
          ? Location.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      reporter: json['reporter'] != null
          ? Reporter.fromJson(json['reporter'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      pendingClaimsCount: json['pending_claims_count'] as int?,
    );
  }
}
