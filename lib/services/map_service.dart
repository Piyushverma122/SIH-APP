import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:flutter/services.dart';

/// Service class for handling location and map-related operations
class MapService {
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org';

  // Crime data caching
  static List<CrimeData>? _crimeDataCache;

  /// Check and request location permissions
  static Future<bool> requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return false;
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return true;
  }

  /// Get current location of the user
  static Future<LatLng?> getCurrentLocation() async {
    try {
      // Check permissions first
      bool hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  /// Search for a location using Nominatim API
  static Future<List<SearchResult>> searchLocation(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    try {
      // Construct the Nominatim search URL
      final url = Uri.parse(
        '$_nominatimBaseUrl/search?q=${Uri.encodeComponent(query)}&format=json&limit=5&addressdetails=1',
      );

      // Make HTTP request to Nominatim API
      final response = await http.get(
        url,
        headers: {
          'User-Agent':
              'SmartTouristApp/1.0', // Nominatim requires a User-Agent
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        // Parse the response and create SearchResult objects
        return data.map((item) => SearchResult.fromJson(item)).toList();
      } else {
        print('Search API error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching location: $e');
      return [];
    }
  }

  /// Calculate distance between two points
  static double calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  /// Format distance to human-readable string
  static String formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.round()} m';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
    }
  }

  /// Load and parse crime data from CSV files
  static Future<List<CrimeData>> loadCrimeData() async {
    if (_crimeDataCache != null) {
      return _crimeDataCache!;
    }

    try {
      List<CrimeData> allCrimeData = [];

      // Load Delhi crime data
      final delliCrimeString = await rootBundle.loadString('data/crime.csv');
      allCrimeData.addAll(await _parseCrimeDataDelhi(delliCrimeString));

      // Load Gurgaon crime data
      final gurgaonCrimeString = await rootBundle.loadString(
        'data/gurgaon.csv',
      );
      allCrimeData.addAll(await _parseCrimeDataGurgaon(gurgaonCrimeString));

      // Load Noida crime data
      final noidaCrimeString = await rootBundle.loadString('data/noida.csv');
      allCrimeData.addAll(await _parseCrimeDataNoida(noidaCrimeString));

      // Load Raipur crime data (2023)
      final raipurCrimeString = await rootBundle.loadString(
        'data/raipur_crime_2023_full.csv',
      );
      allCrimeData.addAll(await _parseCrimeDataRaipur(raipurCrimeString));

      // Load Raipur crime data (2021)
      final raipur2021CrimeString = await rootBundle.loadString(
        'data/raipur_crime_2021.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataRaipurYearly(raipur2021CrimeString, '2021'),
      );

      // Load Raipur crime data (2022)
      final raipur2022CrimeString = await rootBundle.loadString(
        'data/raipur_crime_2022.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataRaipurYearly(raipur2022CrimeString, '2022'),
      );

      // Load Raipur crime data (2024)
      final raipur2024CrimeString = await rootBundle.loadString(
        'data/raipur_crime_2024.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataRaipurYearly(raipur2024CrimeString, '2024'),
      );

      // Load Raipur crime data (2025)
      final raipur2025CrimeString = await rootBundle.loadString(
        'data/raipur_crime_2025.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataRaipurYearly(raipur2025CrimeString, '2025'),
      );

      // Load Jagdalpur crime data (2023)
      final jagdalpur2023CrimeString = await rootBundle.loadString(
        'data/jagdalpur_crime_2023.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataJagdalpurYearly(jagdalpur2023CrimeString, '2023'),
      );

      // Load Jagdalpur crime data (2024)
      final jagdalpur2024CrimeString = await rootBundle.loadString(
        'data/jagdalpur_crime_2024.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataJagdalpurYearly(jagdalpur2024CrimeString, '2024'),
      );

      // Load Jagdalpur crime data (2025)
      final jagdalpur2025CrimeString = await rootBundle.loadString(
        'data/jagdalpur_crime_2025.csv',
      );
      allCrimeData.addAll(
        await _parseCrimeDataJagdalpurYearly(jagdalpur2025CrimeString, '2025'),
      );

      // Cache the results
      _crimeDataCache = allCrimeData;
      return allCrimeData;
    } catch (e) {
      print('Error loading crime data: $e');
      return [];
    }
  }

  /// Parse Delhi crime data from CSV
  static Future<List<CrimeData>> _parseCrimeDataDelhi(String csvData) async {
    List<CrimeData> crimeDataList = [];
    List<String> lines = csvData.split('\n');

    // Skip header row
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        List<String> values = lines[i].split(',');
        if (values.length >= 14) {
          crimeDataList.add(
            CrimeData(
              location: values[0].trim(),
              longitude: double.parse(values[10]),
              latitude: double.parse(values[11]),
              murder: int.parse(values[1]),
              rape: int.parse(values[2]),
              gangRape: int.parse(values[3]),
              robbery: int.parse(values[4]),
              theft: int.parse(values[5]),
              assault: int.parse(values[6]),
              sexualHarassment: int.parse(values[7]),
              totalArea: double.parse(values[8]),
              totalCrime: int.parse(values[9]),
              crimeAreaRatio: double.parse(values[12]),
              city: 'Delhi',
            ),
          );
        }
      } catch (e) {
        print('Error parsing Delhi crime data line ${i + 1}: $e');
      }
    }
    return crimeDataList;
  }

  /// Parse Gurgaon crime data from CSV
  static Future<List<CrimeData>> _parseCrimeDataGurgaon(String csvData) async {
    List<CrimeData> crimeDataList = [];
    List<String> lines = csvData.split('\n');

    // Skip header row
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        List<String> values = lines[i].split(',');
        if (values.length >= 14) {
          crimeDataList.add(
            CrimeData(
              location: values[0].trim(),
              longitude: double.parse(values[10]),
              latitude: double.parse(values[11]),
              murder: int.parse(values[1]),
              rape: int.parse(values[2]),
              gangRape: int.parse(values[3]),
              robbery: int.parse(values[4]),
              theft: int.parse(values[5]),
              assault: int.parse(values[6]),
              sexualHarassment: int.parse(values[7]),
              totalArea: double.parse(values[8]),
              totalCrime: int.parse(values[9]),
              crimeAreaRatio: double.parse(values[12]),
              city: 'Gurgaon',
            ),
          );
        }
      } catch (e) {
        print('Error parsing Gurgaon crime data line ${i + 1}: $e');
      }
    }
    return crimeDataList;
  }

  /// Parse Noida crime data from CSV
  static Future<List<CrimeData>> _parseCrimeDataNoida(String csvData) async {
    List<CrimeData> crimeDataList = [];
    List<String> lines = csvData.split('\n');

    // Skip header row
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        List<String> values = lines[i].split(',');
        if (values.length >= 14) {
          crimeDataList.add(
            CrimeData(
              location: values[0].trim(),
              longitude: double.parse(values[10]),
              latitude: double.parse(values[11]),
              murder: int.parse(values[1]),
              rape: int.parse(values[2]),
              gangRape: int.parse(values[3]),
              robbery: int.parse(values[4]),
              theft: int.parse(values[5]),
              assault: int.parse(values[6]),
              sexualHarassment: int.parse(values[7]),
              totalArea: double.parse(values[8]),
              totalCrime: int.parse(values[9]),
              crimeAreaRatio: double.parse(values[12]),
              city: 'Noida',
            ),
          );
        }
      } catch (e) {
        print('Error parsing Noida crime data line ${i + 1}: $e');
      }
    }
    return crimeDataList;
  }

  /// Parse Raipur crime data from CSV
  static Future<List<CrimeData>> _parseCrimeDataRaipur(String csvData) async {
    List<CrimeData> crimeDataList = [];
    List<String> lines = csvData.split('\n');

    // Skip header row
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        List<String> values = lines[i].split(',');
        if (values.length >= 14) {
          crimeDataList.add(
            CrimeData(
              location: values[0].trim(),
              longitude: double.parse(values[10]), // longitude is at index 10
              latitude: double.parse(values[11]), // latitude is at index 11
              murder: int.parse(values[1]),
              rape: int.parse(values[2]),
              gangRape: int.parse(values[3]),
              robbery: int.parse(values[4]),
              theft: int.parse(values[5]),
              assault: int.parse(values[6]), // assault_murders column
              sexualHarassment: int.parse(values[7]),
              totalArea: double.parse(values[8]),
              totalCrime: int.parse(values[9]),
              crimeAreaRatio: double.parse(
                values[12],
              ), // crime/area is at index 12
              city: 'Raipur',
            ),
          );
        }
      } catch (e) {
        print('Error parsing Raipur crime data line ${i + 1}: $e');
      }
    }
    return crimeDataList;
  }

  /// Parse Raipur yearly crime data from CSV (2021-2025 format)
  static Future<List<CrimeData>> _parseCrimeDataRaipurYearly(
    String csvData,
    String year,
  ) async {
    List<CrimeData> crimeDataList = [];
    List<String> lines = csvData.split('\n');

    // Skip header row
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        List<String> values = lines[i].split(',');
        if (values.length >= 15) {
          // Parse area value to extract numeric part (remove "km²" suffix)
          String areaString = values[14].trim().replaceAll(' km²', '');
          double areaValue = double.parse(areaString);
          // Convert to square meters (multiply by 1,000,000)
          double totalAreaMeters = areaValue * 1000000;

          crimeDataList.add(
            CrimeData(
              location:
                  '${values[1].trim()} ($year)', // Add year to location for distinction
              longitude: double.parse(values[11]), // longitude is at index 11
              latitude: double.parse(values[12]), // latitude is at index 12
              murder: int.parse(values[2]),
              rape: int.parse(values[3]),
              gangRape: int.parse(values[4]),
              robbery: int.parse(values[5]),
              theft: int.parse(values[6]),
              assault: int.parse(values[7]), // assault_murders column
              sexualHarassment: int.parse(values[8]),
              totalArea: totalAreaMeters, // Convert km² to m²
              totalCrime: int.parse(values[10]),
              crimeAreaRatio: double.parse(
                values[13],
              ), // crime/area is at index 13
              city: 'Raipur ($year)', // Add year to city for distinction
            ),
          );
        }
      } catch (e) {
        print('Error parsing Raipur $year crime data line ${i + 1}: $e');
      }
    }
    return crimeDataList;
  }

  /// Parse Jagdalpur yearly crime data from CSV (2023-2025 format)
  static Future<List<CrimeData>> _parseCrimeDataJagdalpurYearly(
    String csvData,
    String year,
  ) async {
    List<CrimeData> crimeDataList = [];
    List<String> lines = csvData.split('\n');

    // Skip header row
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;

      try {
        List<String> values = lines[i].split(',');
        if (values.length >= 15) {
          // Parse area value to extract numeric part (remove "km²" suffix)
          String areaString = values[14].trim().replaceAll(' km²', '');
          double areaValue = double.parse(areaString);
          // Convert to square meters (multiply by 1,000,000)
          double totalAreaMeters = areaValue * 1000000;

          crimeDataList.add(
            CrimeData(
              location:
                  '${values[1].trim()} ($year)', // Add year to location for distinction
              longitude: double.parse(values[11]), // longitude is at index 11
              latitude: double.parse(values[12]), // latitude is at index 12
              murder: int.parse(values[2]),
              rape: int.parse(values[3]),
              gangRape: int.parse(values[4]),
              robbery: int.parse(values[5]),
              theft: int.parse(values[6]),
              assault: int.parse(values[7]), // assault_murders column
              sexualHarassment: int.parse(values[8]),
              totalArea: totalAreaMeters, // Convert km² to m²
              totalCrime: int.parse(values[10]),
              crimeAreaRatio: double.parse(
                values[13],
              ), // crime/area is at index 13
              city: 'Jagdalpur ($year)', // Add year to city for distinction
            ),
          );
        }
      } catch (e) {
        print('Error parsing Jagdalpur $year crime data line ${i + 1}: $e');
      }
    }
    return crimeDataList;
  }

  /// Get danger zones for map display
  static Future<List<DangerZone>> getDangerZones() async {
    List<CrimeData> crimeData = await loadCrimeData();
    List<DangerZone> dangerZones = [];

    for (CrimeData data in crimeData) {
      dangerZones.add(
        DangerZone(
          center: LatLng(data.latitude, data.longitude),
          dangerLevel: data.dangerLevel,
          radius: _calculateZoneRadius(data),
          crimeData: data,
        ),
      );
    }

    return dangerZones;
  }

  /// Check if a location is within any danger zone and return the zone info
  static Future<ZoneDetectionResult> detectZoneAtLocation(
    LatLng location,
  ) async {
    try {
      final dangerZones = await getDangerZones();

      for (DangerZone zone in dangerZones) {
        double distance = _calculateDistance(
          location.latitude,
          location.longitude,
          zone.center.latitude,
          zone.center.longitude,
        );

        if (distance <= zone.radius) {
          return ZoneDetectionResult(
            isInsideZone: true,
            zone: zone,
            distanceToCenter: distance,
          );
        }
      }

      return ZoneDetectionResult(isInsideZone: false); // Not in any danger zone
    } catch (e) {
      print('Error detecting zone at location: $e');
      return ZoneDetectionResult(isInsideZone: false);
    }
  }

  /// Calculate distance between two points in meters using Haversine formula
  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371000; // Earth's radius in meters

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Convert degrees to radians
  static double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  /// Get zone notification message based on danger level
  static String getZoneNotificationMessage(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
        return 'You are in a SAFE ZONE 🟢\nLow crime area - Feel secure!';
      case DangerLevel.low:
        return 'You are in a LOW RISK ZONE 🟡\nGenerally safe - Stay aware of surroundings';
      case DangerLevel.moderate:
        return 'You are in a MODERATE RISK ZONE 🟠\nExercise normal caution';
      case DangerLevel.high:
        return 'You are in a HIGH RISK ZONE 🔴\nStay alert and avoid isolated areas';
      case DangerLevel.extreme:
        return 'You are in an EXTREME DANGER ZONE ⚠️\nConsider leaving immediately!';
    }
  }

  /// Get zone notification color based on danger level
  static Color getZoneNotificationColor(DangerLevel level) {
    switch (level) {
      case DangerLevel.safe:
        return Colors.green;
      case DangerLevel.low:
        return Colors.lightGreen;
      case DangerLevel.moderate:
        return Colors.orange;
      case DangerLevel.high:
        return const Color(0xFFE53E3E); // Red theme color
      case DangerLevel.extreme:
        return Colors.red[900]!;
    }
  }

  /// Calculate radius for danger zone based on crime data
  static double _calculateZoneRadius(CrimeData data) {
    // Base radius of 500 meters, adjusted by crime severity
    double baseRadius = 500.0;

    switch (data.dangerLevel) {
      case DangerLevel.safe:
        return baseRadius * 0.5; // 250m
      case DangerLevel.low:
        return baseRadius * 0.7; // 350m
      case DangerLevel.moderate:
        return baseRadius * 1.0; // 500m
      case DangerLevel.high:
        return baseRadius * 1.5; // 750m
      case DangerLevel.extreme:
        return baseRadius * 2.0; // 1000m
    }
  }
}

/// Model class for search results
class SearchResult {
  final String displayName;
  final LatLng location;
  final String? type;
  final Map<String, dynamic>? address;

  SearchResult({
    required this.displayName,
    required this.location,
    this.type,
    this.address,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      displayName: json['display_name'] ?? 'Unknown Location',
      location: LatLng(double.parse(json['lat']), double.parse(json['lon'])),
      type: json['type'],
      address: json['address'],
    );
  }

  /// Get formatted short name for display
  String get shortName {
    if (address != null) {
      // Try to get city, town, or village name
      final city =
          address!['city'] ??
          address!['town'] ??
          address!['village'] ??
          address!['hamlet'];

      final country = address!['country'];

      if (city != null && country != null) {
        return '$city, $country';
      } else if (city != null) {
        return city;
      } else if (country != null) {
        return country;
      }
    }

    // Fallback to shortened display name
    final parts = displayName.split(',');
    if (parts.length > 2) {
      return '${parts[0]}, ${parts[1]}';
    }
    return displayName;
  }
}

/// Enum for danger levels
enum DangerLevel {
  safe, // Green - Very safe area
  low, // Light Green - Low crime area
  moderate, // Yellow - Moderate crime area
  high, // Orange - High crime area
  extreme, // Red - Extreme danger area
}

/// Model class for crime data
class CrimeData {
  final String location;
  final double longitude;
  final double latitude;
  final int murder;
  final int rape;
  final int gangRape;
  final int robbery;
  final int theft;
  final int assault;
  final int sexualHarassment;
  final double totalArea;
  final int totalCrime;
  final double crimeAreaRatio;
  final String city;

  CrimeData({
    required this.location,
    required this.longitude,
    required this.latitude,
    required this.murder,
    required this.rape,
    required this.gangRape,
    required this.robbery,
    required this.theft,
    required this.assault,
    required this.sexualHarassment,
    required this.totalArea,
    required this.totalCrime,
    required this.crimeAreaRatio,
    required this.city,
  });

  /// Calculate danger level based on crime statistics
  DangerLevel get dangerLevel {
    // Calculate weighted crime score
    double crimeScore = 0.0;

    // Weight serious crimes higher
    crimeScore += murder * 10.0; // Murder has highest weight
    crimeScore += rape * 8.0; // Rape has very high weight
    crimeScore += gangRape * 9.0; // Gang rape has very high weight
    crimeScore += assault * 6.0; // Assault has high weight
    crimeScore += sexualHarassment * 5.0; // Sexual harassment high weight
    crimeScore += robbery * 4.0; // Robbery moderate weight
    crimeScore += theft * 2.0; // Theft lower weight

    // Normalize by area (crimes per sq km)
    double normalizedScore =
        crimeScore / (totalArea / 1000000); // Convert to sq km

    // Also consider crime/area ratio from data
    double combinedScore = (normalizedScore + crimeAreaRatio) / 2;

    // Classify danger levels
    if (combinedScore <= 50) {
      return DangerLevel.safe;
    } else if (combinedScore <= 150) {
      return DangerLevel.low;
    } else if (combinedScore <= 300) {
      return DangerLevel.moderate;
    } else if (combinedScore <= 500) {
      return DangerLevel.high;
    } else {
      return DangerLevel.extreme;
    }
  }

  /// Get color for this crime data's danger level
  int get dangerColor {
    switch (dangerLevel) {
      case DangerLevel.safe:
        return 0xFF4CAF50; // Green
      case DangerLevel.low:
        return 0xFF8BC34A; // Light Green
      case DangerLevel.moderate:
        return 0xFFFFEB3B; // Yellow
      case DangerLevel.high:
        return 0xFFFF9800; // Orange
      case DangerLevel.extreme:
        return 0xFFF44336; // Red
    }
  }

  /// Get danger level description
  String get dangerDescription {
    switch (dangerLevel) {
      case DangerLevel.safe:
        return 'Safe Area';
      case DangerLevel.low:
        return 'Low Crime';
      case DangerLevel.moderate:
        return 'Moderate Risk';
      case DangerLevel.high:
        return 'High Risk';
      case DangerLevel.extreme:
        return 'Extreme Danger';
    }
  }

  /// Get icon for this danger level
  String get dangerIcon {
    switch (dangerLevel) {
      case DangerLevel.safe:
        return '✅'; // Check mark
      case DangerLevel.low:
        return '🟢'; // Green circle
      case DangerLevel.moderate:
        return '🟡'; // Yellow circle
      case DangerLevel.high:
        return '🟠'; // Orange circle
      case DangerLevel.extreme:
        return '🔴'; // Red circle
    }
  }
}

/// Model class for danger zones on the map
class DangerZone {
  final LatLng center;
  final DangerLevel dangerLevel;
  final double radius; // in meters
  final CrimeData crimeData;

  DangerZone({
    required this.center,
    required this.dangerLevel,
    required this.radius,
    required this.crimeData,
  });

  /// Get color with transparency for map overlay
  int get overlayColor {
    switch (dangerLevel) {
      case DangerLevel.safe:
        return 0x334CAF50; // Green with 20% opacity
      case DangerLevel.low:
        return 0x338BC34A; // Light Green with 20% opacity
      case DangerLevel.moderate:
        return 0x33FFEB3B; // Yellow with 20% opacity
      case DangerLevel.high:
        return 0x33FF9800; // Orange with 20% opacity
      case DangerLevel.extreme:
        return 0x33F44336; // Red with 20% opacity
    }
  }

  /// Get border color for map overlay
  int get borderColor {
    switch (dangerLevel) {
      case DangerLevel.safe:
        return 0xFF4CAF50; // Green
      case DangerLevel.low:
        return 0xFF8BC34A; // Light Green
      case DangerLevel.moderate:
        return 0xFFFFEB3B; // Yellow
      case DangerLevel.high:
        return 0xFFFF9800; // Orange
      case DangerLevel.extreme:
        return 0xFFF44336; // Red
    }
  }
}

// Zone detection result model
class ZoneDetectionResult {
  final bool isInsideZone;
  final DangerZone? zone;
  final double? distanceToCenter; // in meters

  ZoneDetectionResult({
    required this.isInsideZone,
    this.zone,
    this.distanceToCenter,
  });
}
