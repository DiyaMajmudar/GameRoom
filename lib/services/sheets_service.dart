import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/match_result.dart';

class SheetsService {
  /// The Web app URL from Apps Script (it ends with /exec).
  static const String webAppUrl =
      'https://script.google.com/macros/s/AKfycbyC9BfkS_dcuyab5g5tygp7wcyirrjoktkLt05ius2exdd-Vcevm1VR73Y4T3YTCvLs/exec';

  /// Must match SECRET in the Apps Script.
  static const String secret = 'DiyaMajmudar';

  static bool get _configured =>
      webAppUrl.startsWith('https://') &&
          !webAppUrl.contains('PASTE_') &&
          !secret.contains('PASTE_');

  static Future<void> saveMatch(MatchResult match) async {
    if (!_configured) {
      debugPrint('Sheets: not configured (URL or secret missing)');
      return;
    }
    try {
      final response = await http
          .post(
        Uri.parse(webAppUrl),
        headers: {'Content-Type': 'text/plain'},
        body: jsonEncode({...match.toJson(), 'secret': secret}),
      )
          .timeout(const Duration(seconds: 20));
      // Apps Script answers a POST with 200 or a 302 redirect. Both mean the
      // row was sent. The body shows {"ok":true} when it was written.
      debugPrint('Sheets: ${response.statusCode} ${response.body}');
    } catch (e) {
      // A failed Sheets copy must never break the game.
      debugPrint('Sheets save failed: $e');
    }
  }
}