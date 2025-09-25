import 'dart:convert';
import 'package:http/http.dart' as http;

class NominatimService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org/search';

  Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    final response = await http.get(
      Uri.parse('$_baseUrl?q=$query&format=json&addressdetails=1'),
      headers: {
        'User-Agent': 'maps/1.0 (noran.nassef12@gmail.com)', // مهم جدا
      },
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((place) {
        return {
          'display_name': place['display_name'],
          'lat': double.tryParse(place['lat'].toString()) ?? 0.0,
          'lon': double.tryParse(place['lon'].toString()) ?? 0.0,
        };
      }).toList();
    } else {
      print("❌ Error ${response.statusCode}: ${response.body}");
      throw Exception('Failed to load places');
    }
  }
}
