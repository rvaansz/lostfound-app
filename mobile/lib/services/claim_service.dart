import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/core/paged_result.dart';

class ClaimService {
  ClaimService(this._api);

  final ApiClient _api;

  Future<Claim> submit({
    required int itemId,
    required String proofDescription,
    String? photoPath,
  }) async {
    final json = await _api.postMultipart(
      '/items/$itemId/claims',
      fields: {'proof_description': proofDescription},
      filePaths: {'proof_photo': ?photoPath},
    ) as Map<String, dynamic>;
    return Claim.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<List<Claim>> fetchForItem(int itemId) async {
    final json =
        await _api.get('/items/$itemId/claims') as Map<String, dynamic>;
    return (json['data'] as List)
        .map((e) => Claim.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PagedResult<Claim>> fetchMine({int page = 1}) async {
    final json = await _api.get('/my/claims', query: {'page': '$page'});
    return parsePaged(json, Claim.fromJson);
  }

  Future<Claim> fetch(int id) async {
    final json = await _api.get('/claims/$id') as Map<String, dynamic>;
    return Claim.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<Claim> approve(int id, {String note = ''}) =>
      _decide('/claims/$id/approve', note);

  Future<Claim> reject(int id, {required String note}) =>
      _decide('/claims/$id/reject', note);

  Future<Claim> _decide(String path, String note) async {
    final json = await _api.post(
      path,
      body: {if (note.isNotEmpty) 'verifier_note': note},
    ) as Map<String, dynamic>;
    return Claim.fromJson(json['data'] as Map<String, dynamic>);
  }
}
