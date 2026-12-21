import '../../core/api/api_client.dart';
import '../models/skd_rules.dart';

/// `GET /skd/rules` (publik). Disimpan di memori setelah pertama dimuat.
class SkdRepository {
  SkdRepository(this._api);

  final ApiClient _api;
  SkdRules? _cache;

  Future<SkdRules> rules({bool refresh = false}) async {
    final cached = _cache;
    if (cached != null && !refresh) return cached;
    final rules = SkdRules.fromJson(unwrapData(await _api.get('/skd/rules')));
    return _cache = rules;
  }
}
