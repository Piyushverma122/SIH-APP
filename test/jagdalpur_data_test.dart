import '../lib/services/map_service.dart';

void main() async {
  print('Testing Jagdalpur crime data integration...');

  // Load all crime data including Jagdalpur
  final crimeData = await MapService.loadCrimeData();

  print('\nTotal crime records loaded: ${crimeData.length}');

  // Filter Jagdalpur data
  final jagdalpurData = crimeData
      .where((data) => data.city.contains('Jagdalpur'))
      .toList();

  print('\n=== Jagdalpur Data Summary ===');
  print('Total Jagdalpur records: ${jagdalpurData.length}');

  // Group by year
  final jagdalpur2023 = jagdalpurData
      .where((data) => data.city.contains('2023'))
      .toList();
  final jagdalpur2024 = jagdalpurData
      .where((data) => data.city.contains('2024'))
      .toList();
  final jagdalpur2025 = jagdalpurData
      .where((data) => data.city.contains('2025'))
      .toList();

  print('Jagdalpur 2023 records: ${jagdalpur2023.length}');
  print('Jagdalpur 2024 records: ${jagdalpur2024.length}');
  print('Jagdalpur 2025 records: ${jagdalpur2025.length}');

  // Sample data verification for 2023
  if (jagdalpur2023.isNotEmpty) {
    print('\n=== Sample Jagdalpur 2023 Data ===');
    final sample = jagdalpur2023.first;
    print('Location: ${sample.location}');
    print('City: ${sample.city}');
    print('Coordinates: ${sample.latitude}, ${sample.longitude}');
    print('Total Crime: ${sample.totalCrime}');
    print('Area: ${sample.totalArea} m²');
    print('Crime/Area Ratio: ${sample.crimeAreaRatio}');
  }

  // Sample data verification for 2024
  if (jagdalpur2024.isNotEmpty) {
    print('\n=== Sample Jagdalpur 2024 Data ===');
    final sample = jagdalpur2024.first;
    print('Location: ${sample.location}');
    print('City: ${sample.city}');
    print('Coordinates: ${sample.latitude}, ${sample.longitude}');
    print('Total Crime: ${sample.totalCrime}');
    print('Area: ${sample.totalArea} m²');
    print('Crime/Area Ratio: ${sample.crimeAreaRatio}');
  }

  // Sample data verification for 2025
  if (jagdalpur2025.isNotEmpty) {
    print('\n=== Sample Jagdalpur 2025 Data ===');
    final sample = jagdalpur2025.first;
    print('Location: ${sample.location}');
    print('City: ${sample.city}');
    print('Coordinates: ${sample.latitude}, ${sample.longitude}');
    print('Total Crime: ${sample.totalCrime}');
    print('Area: ${sample.totalArea} m²');
    print('Crime/Area Ratio: ${sample.crimeAreaRatio}');
  }

  print('\n=== Jagdalpur Crime Statistics ===');

  // Calculate aggregate statistics
  var totalCrimes2023 = jagdalpur2023.fold(
    0,
    (sum, data) => sum + data.totalCrime,
  );
  var totalCrimes2024 = jagdalpur2024.fold(
    0,
    (sum, data) => sum + data.totalCrime,
  );
  var totalCrimes2025 = jagdalpur2025.fold(
    0,
    (sum, data) => sum + data.totalCrime,
  );

  print('Total crimes in Jagdalpur 2023: $totalCrimes2023');
  print('Total crimes in Jagdalpur 2024: $totalCrimes2024');
  print('Total crimes in Jagdalpur 2025: $totalCrimes2025');

  var avgCrimes2023 = jagdalpur2023.isEmpty
      ? 0
      : totalCrimes2023 / jagdalpur2023.length;
  var avgCrimes2024 = jagdalpur2024.isEmpty
      ? 0
      : totalCrimes2024 / jagdalpur2024.length;
  var avgCrimes2025 = jagdalpur2025.isEmpty
      ? 0
      : totalCrimes2025 / jagdalpur2025.length;

  print(
    'Average crimes per ward in Jagdalpur 2023: ${avgCrimes2023.toStringAsFixed(2)}',
  );
  print(
    'Average crimes per ward in Jagdalpur 2024: ${avgCrimes2024.toStringAsFixed(2)}',
  );
  print(
    'Average crimes per ward in Jagdalpur 2025: ${avgCrimes2025.toStringAsFixed(2)}',
  );

  // Check geographic bounds
  if (jagdalpurData.isNotEmpty) {
    var minLat = jagdalpurData
        .map((d) => d.latitude)
        .reduce((a, b) => a < b ? a : b);
    var maxLat = jagdalpurData
        .map((d) => d.latitude)
        .reduce((a, b) => a > b ? a : b);
    var minLon = jagdalpurData
        .map((d) => d.longitude)
        .reduce((a, b) => a < b ? a : b);
    var maxLon = jagdalpurData
        .map((d) => d.longitude)
        .reduce((a, b) => a > b ? a : b);

    print('\n=== Jagdalpur Geographic Bounds ===');
    print('Latitude range: $minLat to $maxLat');
    print('Longitude range: $minLon to $maxLon');
    print(
      'Center approximately: ${(minLat + maxLat) / 2}, ${(minLon + maxLon) / 2}',
    );
  }

  print('\nJagdalpur crime data integration test completed successfully!');
}
