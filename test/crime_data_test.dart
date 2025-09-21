import '../lib/services/map_service.dart';

Future<void> testCrimeDataLoading() async {
  try {
    print('Testing crime data loading...');

    // Test loading danger zones
    List<DangerZone> zones = await MapService.getDangerZones();

    print('Successfully loaded ${zones.length} danger zones');

    // Print sample zones
    for (int i = 0; i < zones.length && i < 5; i++) {
      DangerZone zone = zones[i];
      print('Zone ${i + 1}:');
      print('  Location: ${zone.crimeData.location}');
      print('  City: ${zone.crimeData.city}');
      print('  Danger Level: ${zone.dangerLevel}');
      print('  Description: ${zone.crimeData.dangerDescription}');
      print('  Total Crime: ${zone.crimeData.totalCrime}');
      print('  Coordinates: ${zone.center.latitude}, ${zone.center.longitude}');
      print('  Radius: ${zone.radius}m');
      print('---');
    }

    // Test danger level distribution
    Map<DangerLevel, int> distribution = {};
    for (DangerZone zone in zones) {
      distribution[zone.dangerLevel] =
          (distribution[zone.dangerLevel] ?? 0) + 1;
    }

    print('Danger Level Distribution:');
    distribution.forEach((level, count) {
      print('  ${level.name}: $count zones');
    });
  } catch (e) {
    print('Error testing crime data: $e');
  }
}

void main() async {
  await testCrimeDataLoading();
}
