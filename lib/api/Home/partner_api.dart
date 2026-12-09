import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../constants/constant.dart';
import '../../models/Partner/partner.dart';

class PartnerApi {
  Future<List<Partner>> fetchPartners({String language = 'en'}) async {
    final base = AppConstants.myAPILink.endsWith('/')
        ? AppConstants.myAPILink.substring(0, AppConstants.myAPILink.length - 1)
        : AppConstants.myAPILink;

    final uri = Uri.parse('$base/api/our-partners/')
        .replace(queryParameters: {'lang': language.toLowerCase()});

    final resp = await http
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 30));

    if (resp.statusCode != 200) {
      throw Exception('Failed to load partners (HTTP ${resp.statusCode})');
    }
    final decoded = jsonDecode(resp.body);
    if (decoded is! List) {
      throw Exception('Unexpected partners response shape.');
    }
    return decoded
        .whereType<Map>()
        .map((m) => Partner.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
}