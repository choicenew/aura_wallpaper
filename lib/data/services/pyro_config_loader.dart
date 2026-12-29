import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pyro_engine/pyro_engine.dart';

/// Anti-Corruption Layer for loading Pyro Engine configurations.
/// Decouples the Engine from the Network.
class PyroConfigLoader {
  static const Duration _timeout = Duration(seconds: 10);
  final http.Client _client;

  PyroConfigLoader({http.Client? client}) : _client = client ?? http.Client();

  /// Fetch and parse SafetyConfig from URL
  Future<SafetyConfig> fetchSafetyConfig(String url) async {
    if (url.isEmpty) return SafetyConfig.empty;

    try {
      final response = await _client.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) {
          return SafetyConfig.fromJson(json);
        }
      } else {
        print('‚ù?SafetyConfig fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      print('‚ù?SafetyConfig load error: $e');
    }
    // Fallback to safe default (empty blacklist)
    return SafetyConfig.empty;
  }

  /// Fetch and parse ResonanceConfig from URL
  /// Returns null if fetch fails, allowing caller to keep using default.
  Future<ResonanceConfig?> fetchResonanceConfig(String url) async {
    if (url.isEmpty) return null;

    try {
      final response = await _client.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) {
          return ResonanceConfig.fromJson(json);
        }
      } else {
        print('‚ù?ResonanceConfig fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      print('‚ù?ResonanceConfig load error: $e');
    }
    return null;
  }
}
