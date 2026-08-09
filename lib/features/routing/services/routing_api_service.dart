import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class RoutingApiService {
  // Using the physical device IP address from earlier
  static const String baseUrl = 'http://192.168.0.103:8000/api/v1/routing';

  /// Fetch directions between an origin and destination via our FastAPI backend
  Future<Map<String, dynamic>?> getDirections(String origin, String destination) async {
    try {
      final uri = Uri.parse('$baseUrl/directions').replace(queryParameters: {
        'origin': origin,
        'destination': destination,
      });

      debugPrint('Fetching directions via proxy: $uri');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint('Routing Proxy Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Routing API Exception: $e');
      return null;
    }
  }

  /// Fetch distance matrix for a list of origins and destinations via our FastAPI backend
  Future<Map<String, dynamic>?> getDistanceMatrix(List<String> origins, List<String> destinations) async {
    try {
      final uri = Uri.parse('$baseUrl/distance-matrix').replace(queryParameters: {
        'origins': origins,
        'destinations': destinations,
      });

      debugPrint('Fetching distance matrix via proxy: $uri');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint('Distance Matrix Proxy Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Distance Matrix API Exception: $e');
      return null;
    }
  }
}
