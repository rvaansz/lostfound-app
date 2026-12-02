import 'package:lostfound/models/item.dart';

class ClaimContact {
  const ClaimContact({required this.name, this.phone});

  final String name;
  final String? phone;

  factory ClaimContact.fromJson(Map<String, dynamic> json) => ClaimContact(
    name: json['name'] as String,
    phone: json['phone'] as String?,
  );
}

class Claim {
  const Claim({
    required this.id,
    required this.status,
    required this.proofDescription,
    required this.createdAt,
    this.proofPhotoUrl,
    this.verifierNote,
    this.verifiedAt,
    this.item,
    this.claimant,
    this.contact,
  });

  final int id;
  final String status; // pending | approved | rejected
  final String proofDescription;
  final String? proofPhotoUrl;
  final String? verifierNote;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final Item? item;

  /// Pengaju klaim (hanya id dan nama).
  final Reporter? claimant;

  /// Kontak pihak lawan, hanya ada jika klaim sudah disetujui.
  final ClaimContact? contact;

  factory Claim.fromJson(Map<String, dynamic> json) => Claim(
    id: json['id'] as int,
    status: json['status'] as String,
    proofDescription: json['proof_description'] as String,
    proofPhotoUrl: json['proof_photo_url'] as String?,
    verifierNote: json['verifier_note'] as String?,
    verifiedAt: json['verified_at'] != null
        ? DateTime.parse(json['verified_at'] as String).toLocal()
        : null,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    item: json['item'] != null
        ? Item.fromJson(json['item'] as Map<String, dynamic>)
        : null,
    claimant: json['claimant'] != null
        ? Reporter.fromJson(json['claimant'] as Map<String, dynamic>)
        : null,
    contact: json['contact'] != null
        ? ClaimContact.fromJson(json['contact'] as Map<String, dynamic>)
        : null,
  );
}
