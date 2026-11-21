import 'package:pakistanone/features/alerts/services/alerts_api.dart';

typedef SafetyData = Map<String, dynamic>;

List<SafetyData> safetyRows(Object? data) =>
    (data as List<dynamic>? ?? const []).cast<SafetyData>();

class SafetyApi {
  const SafetyApi();
  static const _api = AlertsApi();

  Future<SafetyData> get(String path, [Map<String, String> query = const {}]) =>
      _api.request(path, query);

  Future<SafetyData> data(String path) async =>
      (await get(path))['data'] as SafetyData;

  Future<SafetyData> write(
    String path,
    String method,
    SafetyData body, {
    String? key,
  }) async =>
      (await _api.request(
            path,
            {},
            body: body,
            method: method,
            headers: {if (key != null) 'Idempotency-Key': key},
          ))['data']
          as SafetyData;
}
