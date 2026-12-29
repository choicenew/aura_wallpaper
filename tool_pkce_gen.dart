import 'dart:convert';
import 'package:crypto/crypto.dart';

void main() {
  // Use a simple alphanumeric string as verifier
  final verifier = 'aura_wallpaper_fixed_verifier_2026_updated_v2';

  // Calculate S256 Challenge
  // 1. SHA256 matches
  final bytes = utf8.encode(verifier);
  final digest = sha256.convert(bytes);

  // 2. Base64 URL Safe without padding
  var challenge = base64UrlEncode(digest.bytes).replaceAll('=', '');

  print('Verifier: $verifier');
  print('Challenge: $challenge');
}
