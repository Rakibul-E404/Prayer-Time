// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_time_model.dart';

class ApiService {
  static const String _baseUrl = 'https://api.aladhan.com/v1';

  /// Fetch prayer timings by city and country for a specific date
  static Future<PrayerData> fetchPrayerTimes({
    required String city,
    required String country,
    int method = 1,
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();
    final dateStr =
        '${targetDate.day.toString().padLeft(2, '0')}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.year}';

    final uri = Uri.parse(
        '$_baseUrl/timingsByCity/$dateStr?city=${Uri.encodeComponent(city)}&country=${Uri.encodeComponent(country)}&method=$method');

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['code'] == 200) {
        return PrayerData.fromJson(json);
      } else {
        throw Exception('API returned error: ${json['status']}');
      }
    } else {
      throw Exception(
          'HTTP ${response.statusCode}: Failed to fetch prayer times');
    }
  }

  /// Search countries (static list for autocomplete)
  static List<String> getCountries() {
    return [
      'Afghanistan', 'Albania', 'Algeria', 'Andorra', 'Angola',
      'Argentina', 'Armenia', 'Australia', 'Austria', 'Azerbaijan',
      'Bahrain', 'Bangladesh', 'Belarus', 'Belgium', 'Benin',
      'Bolivia', 'Bosnia and Herzegovina', 'Botswana', 'Brazil', 'Brunei',
      'Bulgaria', 'Burkina Faso', 'Burundi', 'Cambodia', 'Cameroon',
      'Canada', 'Chad', 'Chile', 'China', 'Colombia',
      'Comoros', 'Congo', 'Croatia', 'Cuba', 'Cyprus',
      'Czech Republic', 'Denmark', 'Djibouti', 'Ecuador', 'Egypt',
      'El Salvador', 'Eritrea', 'Estonia', 'Ethiopia', 'Fiji',
      'Finland', 'France', 'Gabon', 'Gambia', 'Georgia',
      'Germany', 'Ghana', 'Greece', 'Guatemala', 'Guinea',
      'Guinea-Bissau', 'Guyana', 'Haiti', 'Honduras', 'Hungary',
      'Iceland', 'India', 'Indonesia', 'Iran', 'Iraq',
      'Ireland', 'Israel', 'Italy', 'Ivory Coast', 'Jamaica',
      'Japan', 'Jordan', 'Kazakhstan', 'Kenya', 'Kosovo',
      'Kuwait', 'Kyrgyzstan', 'Laos', 'Latvia', 'Lebanon',
      'Lesotho', 'Liberia', 'Libya', 'Lithuania', 'Luxembourg',
      'Madagascar', 'Malawi', 'Malaysia', 'Maldives', 'Mali',
      'Malta', 'Mauritania', 'Mauritius', 'Mexico', 'Moldova',
      'Mongolia', 'Montenegro', 'Morocco', 'Mozambique', 'Myanmar',
      'Namibia', 'Nepal', 'Netherlands', 'New Zealand', 'Nicaragua',
      'Niger', 'Nigeria', 'North Macedonia', 'Norway', 'Oman',
      'Pakistan', 'Palestine', 'Panama', 'Papua New Guinea', 'Paraguay',
      'Peru', 'Philippines', 'Poland', 'Portugal', 'Qatar',
      'Romania', 'Russia', 'Rwanda', 'Saudi Arabia', 'Senegal',
      'Serbia', 'Sierra Leone', 'Singapore', 'Slovakia', 'Slovenia',
      'Somalia', 'South Africa', 'South Sudan', 'Spain', 'Sri Lanka',
      'Sudan', 'Suriname', 'Sweden', 'Switzerland', 'Syria',
      'Taiwan', 'Tajikistan', 'Tanzania', 'Thailand', 'Timor-Leste',
      'Togo', 'Trinidad and Tobago', 'Tunisia', 'Turkey', 'Turkmenistan',
      'Uganda', 'Ukraine', 'United Arab Emirates', 'United Kingdom',
      'United States', 'Uruguay', 'Uzbekistan', 'Venezuela', 'Vietnam',
      'Yemen', 'Zambia', 'Zimbabwe',
    ];
  }

  static List<String> getCitiesForCountry(String country) {
    final Map<String, List<String>> countryCities = {
      'Bangladesh': [
        'Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi', 'Khulna', 'Barisal',
        'Rangpur', 'Mymensingh', 'Gazipur', 'Narayanganj', 'Comilla'
      ],
      'Saudi Arabia': ['Makkah', 'Medina', 'Riyadh', 'Jeddah', 'Dammam', 'Taif', 'Abha'],
      'United Arab Emirates': ['Dubai', 'Abu Dhabi', 'Sharjah', 'Ajman', 'Fujairah', 'Al Ain'],
      'Pakistan': ['Karachi', 'Lahore', 'Islamabad', 'Faisalabad', 'Rawalpindi', 'Multan'],
      'India': ['Mumbai', 'Delhi', 'Bangalore', 'Hyderabad', 'Chennai', 'Kolkata', 'Ahmedabad'],
      'United Kingdom': ['London', 'Birmingham', 'Manchester', 'Glasgow', 'Liverpool', 'Leeds'],
      'United States': ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia'],
      'Malaysia': ['Kuala Lumpur', 'George Town', 'Ipoh', 'Kuching', 'Johor Bahru'],
      'Indonesia': ['Jakarta', 'Surabaya', 'Bandung', 'Medan', 'Semarang', 'Makassar'],
      'Turkey': ['Istanbul', 'Ankara', 'Izmir', 'Bursa', 'Antalya', 'Adana'],
      'Egypt': ['Cairo', 'Alexandria', 'Giza', 'Shubra El Kheima', 'Port Said'],
      'Canada': ['Toronto', 'Montreal', 'Vancouver', 'Calgary', 'Edmonton', 'Ottawa'],
      'Australia': ['Sydney', 'Melbourne', 'Brisbane', 'Perth', 'Adelaide'],
      'Qatar': ['Doha', 'Al Wakrah', 'Al Rayyan', 'Al Khor'],
      'Kuwait': ['Kuwait City', 'Al Ahmadi', 'Hawalli', 'Salmiya'],
    };

    return countryCities[country] ??
        ['London', 'New York', 'Dubai', 'Makkah', 'Istanbul', 'Singapore'];
  }

  static List<Map<String, String>> getCalculationMethods() {
    return [
      {'id': '0', 'name': 'Shia Ithna-Ansari'},
      {'id': '1', 'name': 'University of Islamic Sciences, Karachi'},
      {'id': '2', 'name': 'Islamic Society of North America (ISNA)'},
      {'id': '3', 'name': 'Muslim World League (MWL)'},
      {'id': '4', 'name': 'Umm Al-Qura University, Makkah'},
      {'id': '5', 'name': 'Egyptian General Authority of Survey'},
      {'id': '7', 'name': 'Institute of Geophysics, University of Tehran'},
      {'id': '8', 'name': 'Gulf Region'},
      {'id': '9', 'name': 'Kuwait'},
      {'id': '10', 'name': 'Qatar'},
      {'id': '11', 'name': 'Majlis Ugama Islam Singapura, Singapore'},
      {'id': '12', 'name': 'Union Organization Islamic de France'},
      {'id': '13', 'name': 'Diyanet İşleri Başkanlığı, Turkey'},
      {'id': '14', 'name': 'Spiritual Administration of Muslims of Russia'},
      {'id': '15', 'name': 'Moonsighting Committee Worldwide'},
      {'id': '16', 'name': 'Dubai (unofficial)'},
      {'id': '99', 'name': 'Custom'},
    ];
  }
}
