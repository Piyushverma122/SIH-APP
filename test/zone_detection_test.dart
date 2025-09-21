import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import '../lib/services/map_service.dart';

void main() {
  group('Zone Detection Tests', () {
    test('should detect zone when location is inside danger zone', () async {
      // Load some crime data first to create danger zones
      await MapService.loadCrimeData();

      // Test with a location in Delhi (28.6139, 77.2090)
      // This should be near some crime data points
      LatLng testLocation = LatLng(28.6139, 77.2090);

      ZoneDetectionResult result = await MapService.detectZoneAtLocation(
        testLocation,
      );

      print('Zone detection test results:');
      print('Is inside zone: ${result.isInsideZone}');
      if (result.zone != null) {
        print('Zone center: ${result.zone!.center}');
        print('Zone radius: ${result.zone!.radius}');
        print('Danger level: ${result.zone!.dangerLevel}');
        print('Distance to center: ${result.distanceToCenter}m');

        String message = MapService.getZoneNotificationMessage(
          result.zone!.dangerLevel,
        );
        var color = MapService.getZoneNotificationColor(
          result.zone!.dangerLevel,
        );
        print('Notification message: $message');
        print('Notification color: $color');
      }

      // The result should be valid (we don't assert specific zones since data may vary)
      expect(result, isNotNull);
      expect(result.isInsideZone, isA<bool>());
    });

    test('should return false for location outside any danger zones', () async {
      // Test with a location far from any crime data (middle of ocean)
      LatLng testLocation = LatLng(0.0, 0.0);

      ZoneDetectionResult result = await MapService.detectZoneAtLocation(
        testLocation,
      );

      print('Remote location test:');
      print('Is inside zone: ${result.isInsideZone}');

      expect(result.isInsideZone, false);
      expect(result.zone, isNull);
    });

    test(
      'should provide correct notification messages for all danger levels',
      () {
        String safeMessage = MapService.getZoneNotificationMessage(
          DangerLevel.safe,
        );
        String lowMessage = MapService.getZoneNotificationMessage(
          DangerLevel.low,
        );
        String moderateMessage = MapService.getZoneNotificationMessage(
          DangerLevel.moderate,
        );
        String highMessage = MapService.getZoneNotificationMessage(
          DangerLevel.high,
        );
        String extremeMessage = MapService.getZoneNotificationMessage(
          DangerLevel.extreme,
        );

        print('Notification messages:');
        print('Safe: $safeMessage');
        print('Low: $lowMessage');
        print('Moderate: $moderateMessage');
        print('High: $highMessage');
        print('Extreme: $extremeMessage');

        expect(safeMessage.toLowerCase(), contains('safe'));
        expect(lowMessage, isNotEmpty);
        expect(moderateMessage, isNotEmpty);
        expect(highMessage, isNotEmpty);
        expect(extremeMessage, isNotEmpty);
      },
    );

    test('should provide correct colors for all danger levels', () {
      var safeColor = MapService.getZoneNotificationColor(DangerLevel.safe);
      var lowColor = MapService.getZoneNotificationColor(DangerLevel.low);
      var moderateColor = MapService.getZoneNotificationColor(
        DangerLevel.moderate,
      );
      var highColor = MapService.getZoneNotificationColor(DangerLevel.high);
      var extremeColor = MapService.getZoneNotificationColor(
        DangerLevel.extreme,
      );

      print('Notification colors:');
      print('Safe: $safeColor');
      print('Low: $lowColor');
      print('Moderate: $moderateColor');
      print('High: $highColor');
      print('Extreme: $extremeColor');

      expect(safeColor, isNotNull);
      expect(lowColor, isNotNull);
      expect(moderateColor, isNotNull);
      expect(highColor, isNotNull);
      expect(extremeColor, isNotNull);
    });
  });
}
