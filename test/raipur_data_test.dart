import '../lib/services/map_service.dart';

Future<void> testRaipurDataLoading() async {
  try {
    print('Testing Raipur crime data loading...');

    // Test loading all danger zones (including Raipur)
    List<DangerZone> zones = await MapService.getDangerZones();

    print('Successfully loaded ${zones.length} total danger zones');

    // Filter for Raipur zones specifically (including all years)
    List<DangerZone> raipurZones = zones
        .where((zone) => zone.crimeData.city.contains('Raipur'))
        .toList();

    print('Found ${raipurZones.length} total Raipur danger zones (all years)');

    // Print sample Raipur zones
    for (int i = 0; i < raipurZones.length && i < 5; i++) {
      DangerZone zone = raipurZones[i];
      print('Raipur Zone ${i + 1}:');
      print('  Location: ${zone.crimeData.location}');
      print('  City: ${zone.crimeData.city}');
      print('  Danger Level: ${zone.dangerLevel}');
      print('  Description: ${zone.crimeData.dangerDescription}');
      print('  Total Crime: ${zone.crimeData.totalCrime}');
      print('  Coordinates: ${zone.center.latitude}, ${zone.center.longitude}');
      print('  Radius: ${zone.radius}m');
      print('---');
    }

    // Test danger level distribution for Raipur
    Map<DangerLevel, int> raipurDistribution = {};
    for (DangerZone zone in raipurZones) {
      raipurDistribution[zone.dangerLevel] =
          (raipurDistribution[zone.dangerLevel] ?? 0) + 1;
    }

    print('Raipur Danger Level Distribution:');
    raipurDistribution.forEach((level, count) {
      print('  ${level.name}: $count zones');
    });

    // Test city distribution
    Map<String, int> cityDistribution = {};
    for (DangerZone zone in zones) {
      cityDistribution[zone.crimeData.city] =
          (cityDistribution[zone.crimeData.city] ?? 0) + 1;
    }

    print('\nAll Cities Distribution:');
    cityDistribution.forEach((city, count) {
      print('  $city: $count zones');
    });

    // Test year-wise distribution for Raipur
    Map<String, int> yearDistribution = {};
    for (DangerZone zone in raipurZones) {
      String city = zone.crimeData.city;
      yearDistribution[city] = (yearDistribution[city] ?? 0) + 1;
    }

    print('\nRaipur Year-wise Distribution:');
    yearDistribution.forEach((year, count) {
      print('  $year: $count wards');
    });
  } catch (e) {
    print('Error testing Raipur crime data: $e');
  }
}

void main() async {
  await testRaipurDataLoading();
}
