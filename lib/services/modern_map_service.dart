import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Modern map layer management following Leaflet 2.0 patterns
class ModernMapLayers {
  /// Base tile layer factory - equivalent to new TileLayer() in Leaflet 2.0
  static TileLayer createBaseTileLayer({
    required String urlTemplate,
    int maxZoom = 19,
    int minZoom = 2,
    String attribution =
        '&copy; <a href="http://www.openstreetmap.org/copyright">OpenStreetMap</a>',
    String? userAgent,
  }) {
    return TileLayer(
      urlTemplate: urlTemplate,
      maxNativeZoom: maxZoom,
      maxZoom: maxZoom.toDouble(),
      minZoom: minZoom.toDouble(),
      userAgentPackageName:
          userAgent ?? 'com.example.smart_tourist_app_flutter',
      tileSize: 256,
      retinaMode: false,
      keepBuffer: 2,
      panBuffer: 1,
      errorTileCallback: (tile, error, stackTrace) {
        debugPrint('Tile loading error: $error');
      },
    );
  }

  /// OpenStreetMap layer - equivalent to Leaflet 2.0 OSM layer
  static TileLayer openStreetMapLayer() {
    return createBaseTileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      maxZoom: 19,
      attribution:
          '&copy; <a href="http://www.openstreetmap.org/copyright">OpenStreetMap</a>',
    );
  }

  /// Satellite imagery layer
  static TileLayer satelliteLayer() {
    return createBaseTileLayer(
      urlTemplate:
          'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
      maxZoom: 18,
      attribution: '&copy; <a href="https://www.esri.com/">Esri</a>',
    );
  }

  /// Labels overlay layer for satellite view
  static TileLayer labelsOverlayLayer() {
    return TileLayer(
      urlTemplate:
          'https://cartodb-basemaps-{s}.global.ssl.fastly.net/light_only_labels/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.example.smart_tourist_app_flutter',
      subdomains: const ['a', 'b', 'c'],
      maxNativeZoom: 16,
      maxZoom: 16,
      minZoom: 8,
      tileSize: 256,
      keepBuffer: 1,
      panBuffer: 0,
      errorTileCallback: (tile, error, stackTrace) {
        debugPrint('Overlay tile loading error: $error');
      },
    );
  }

  /// Marker layer factory - equivalent to new Marker() in Leaflet 2.0
  static MarkerLayer createMarkerLayer(List<Marker> markers) {
    return MarkerLayer(
      markers: markers,
      alignment: Alignment.center,
      rotate: false,
    );
  }

  /// Circle layer factory - equivalent to new Circle() in Leaflet 2.0
  static CircleLayer createCircleLayer(List<CircleMarker> circles) {
    return CircleLayer(circles: circles);
  }

  /// Polygon layer factory - equivalent to new Polygon() in Leaflet 2.0
  static PolygonLayer createPolygonLayer(List<Polygon> polygons) {
    return PolygonLayer(polygons: polygons);
  }
}

/// Modern map factory following Leaflet 2.0 constructor pattern
class ModernMapFactory {
  /// Create a new Map instance - equivalent to new Map() in Leaflet 2.0
  static MapOptions createMapOptions({
    required LatLng center,
    required double zoom,
    double rotation = 0.0,
    double minZoom = 2.0,
    double maxZoom = 18.0,
    bool enableRotation = false,
    Function(MapCamera, bool)? onPositionChanged,
    Function(TapPosition, LatLng)? onTap,
  }) {
    return MapOptions(
      initialCenter: center,
      initialZoom: zoom,
      initialRotation: rotation,
      minZoom: minZoom,
      maxZoom: maxZoom,
      interactionOptions: InteractionOptions(
        flags: enableRotation
            ? InteractiveFlag.all
            : InteractiveFlag.all & ~InteractiveFlag.rotate,
        enableMultiFingerGestureRace: false,
      ),
      onPositionChanged: onPositionChanged,
      onTap: onTap,
    );
  }

  /// Set view method - equivalent to map.setView() in Leaflet 2.0
  static void setView(MapController controller, LatLng center, double zoom) {
    controller.move(center, zoom);
  }

  /// Add layer to map - equivalent to layer.addTo(map) in Leaflet 2.0
  static List<Widget> addLayersToMap({
    required List<Widget> existingLayers,
    required Widget newLayer,
  }) {
    return [...existingLayers, newLayer];
  }
}

/// Modern marker factory following Leaflet 2.0 patterns
class ModernMarkerFactory {
  /// Create marker - equivalent to new Marker() in Leaflet 2.0
  static Marker createMarker({
    required LatLng point,
    required Widget child,
    Key? key,
    double width = 30.0,
    double height = 30.0,
    Alignment alignment = Alignment.center,
  }) {
    return Marker(
      key: key,
      point: point,
      width: width,
      height: height,
      alignment: alignment,
      child: child,
    );
  }

  /// Create circle marker - equivalent to new Circle() in Leaflet 2.0
  static CircleMarker createCircle({
    required LatLng point,
    required double radius,
    Color color = const Color(0xFF3388ff),
    Color? borderColor,
    double borderStrokeWidth = 0.0,
    bool useRadiusInMeter = true,
  }) {
    return CircleMarker(
      point: point,
      radius: radius,
      color: color,
      borderColor: borderColor ?? color,
      borderStrokeWidth: borderStrokeWidth,
      useRadiusInMeter: useRadiusInMeter,
    );
  }

  /// Create popup marker with content - equivalent to marker.bindPopup() in Leaflet 2.0
  static Marker createMarkerWithPopup({
    required LatLng point,
    required Widget markerChild,
    required String popupTitle,
    required String popupContent,
    VoidCallback? onTap,
    Key? key,
  }) {
    return Marker(
      key: key,
      point: point,
      width: 40.0,
      height: 40.0,
      child: GestureDetector(onTap: onTap, child: markerChild),
    );
  }
}

/// Map event handlers following Leaflet 2.0 patterns
class ModernMapEvents {
  /// Handle position changed event - equivalent to map.on('moveend') in Leaflet 2.0
  static Function(MapCamera, bool) onMoveEnd(
    Function(LatLng center, double zoom) callback,
  ) {
    return (MapCamera camera, bool hasGesture) {
      if (hasGesture) {
        Future.delayed(const Duration(milliseconds: 100), () {
          callback(camera.center, camera.zoom);
        });
      }
    };
  }

  /// Handle tap event - equivalent to map.on('click') in Leaflet 2.0
  static Function(TapPosition, LatLng) onMapClick(
    Function(LatLng point) callback,
  ) {
    return (TapPosition tapPosition, LatLng point) {
      callback(point);
    };
  }

  /// Handle zoom event - equivalent to map.on('zoomend') in Leaflet 2.0
  static Function(MapCamera, bool) onZoomEnd(Function(double zoom) callback) {
    return (MapCamera camera, bool hasGesture) {
      if (hasGesture) {
        callback(camera.zoom);
      }
    };
  }
}
