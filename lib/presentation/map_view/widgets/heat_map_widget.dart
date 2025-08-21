import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math' as math;

/// Heat Map Widget for displaying traffic density zones on Google Maps
/// Creates visual heat zones using gradient circles based on crowd levels
class HeatMapWidget extends StatelessWidget {
  final List<Map<String, dynamic>> venues;
  final GoogleMapController? mapController;

  const HeatMapWidget({
    super.key,
    required this.venues,
    this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(); // Google Maps handles overlays internally
  }

  /// Generate heat map data points from venue crowd information
  static List<WeightedLatLng> generateHeatMapData(
      List<Map<String, dynamic>> venues) {
    List<WeightedLatLng> heatMapData = [];

    for (var venue in venues) {
      double lat = venue['latitude'] as double;
      double lng = venue['longitude'] as double;
      String crowdLevel = venue['crowdLevel'] as String;

      // Convert crowd level to heat intensity
      double intensity = _getCrowdIntensity(crowdLevel);

      // Add main venue point
      heatMapData.add(WeightedLatLng(LatLng(lat, lng), weight: intensity));

      // Add surrounding points for better heat visualization
      _addSurroundingHeatPoints(heatMapData, lat, lng, intensity);
    }

    return heatMapData;
  }

  /// Create heat map circles as map overlays
  static Set<Circle> generateHeatMapCircles(List<Map<String, dynamic>> venues) {
    Set<Circle> circles = {};

    for (int i = 0; i < venues.length; i++) {
      var venue = venues[i];
      double lat = venue['latitude'] as double;
      double lng = venue['longitude'] as double;
      String crowdLevel = venue['crowdLevel'] as String;

      Color circleColor = _getHeatColor(crowdLevel);
      double radius = _getHeatRadius(crowdLevel);

      circles.add(
        Circle(
          circleId: CircleId('heat_zone_$i'),
          center: LatLng(lat, lng),
          radius: radius,
          fillColor: circleColor.withAlpha(102),
          strokeColor: circleColor.withAlpha(204),
          strokeWidth: 2,
        ),
      );
    }

    return circles;
  }

  /// Generate polygons for complex heat zones
  static Set<Polygon> generateHeatMapPolygons(
      List<Map<String, dynamic>> venues) {
    Set<Polygon> polygons = {};

    // Group nearby venues to create heat zone polygons
    List<List<Map<String, dynamic>>> clusters = _clusterVenues(venues);

    for (int i = 0; i < clusters.length; i++) {
      var cluster = clusters[i];
      if (cluster.length >= 3) {
        // Create polygon for cluster
        List<LatLng> polygonPoints = _generatePolygonPoints(cluster);
        Color polygonColor = _getClusterHeatColor(cluster);

        polygons.add(
          Polygon(
            polygonId: PolygonId('heat_polygon_$i'),
            points: polygonPoints,
            fillColor: polygonColor.withAlpha(77),
            strokeColor: polygonColor.withAlpha(179),
            strokeWidth: 2,
          ),
        );
      }
    }

    return polygons;
  }

  static double _getCrowdIntensity(String crowdLevel) {
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return 0.3;
      case 'moderate':
        return 0.6;
      case 'busy':
        return 0.8;
      case 'at_capacity':
        return 1.0;
      default:
        return 0.3;
    }
  }

  static Color _getHeatColor(String crowdLevel) {
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'moderate':
        return Colors.yellow;
      case 'busy':
        return Colors.orange;
      case 'at_capacity':
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  static double _getHeatRadius(String crowdLevel) {
    switch (crowdLevel.toLowerCase()) {
      case 'low':
        return 100.0;
      case 'moderate':
        return 150.0;
      case 'busy':
        return 200.0;
      case 'at_capacity':
        return 250.0;
      default:
        return 100.0;
    }
  }

  static void _addSurroundingHeatPoints(
    List<WeightedLatLng> heatMapData,
    double centerLat,
    double centerLng,
    double intensity,
  ) {
    // Add points in a circle around the main venue for better heat visualization
    int numPoints = 8;
    double radius = 0.001; // About 100 meters

    for (int i = 0; i < numPoints; i++) {
      double angle = (i * 2 * math.pi) / numPoints;
      double offsetLat = centerLat + (radius * math.cos(angle));
      double offsetLng = centerLng + (radius * math.sin(angle));

      heatMapData.add(WeightedLatLng(
        LatLng(offsetLat, offsetLng),
        weight: intensity * 0.5, // Reduced intensity for surrounding points
      ));
    }
  }

  static List<List<Map<String, dynamic>>> _clusterVenues(
      List<Map<String, dynamic>> venues) {
    List<List<Map<String, dynamic>>> clusters = [];
    List<Map<String, dynamic>> unprocessed = List.from(venues);

    while (unprocessed.isNotEmpty) {
      var seed = unprocessed.removeAt(0);
      List<Map<String, dynamic>> cluster = [seed];

      // Find nearby venues within 500 meters
      unprocessed.removeWhere((venue) {
        double distance = _calculateDistance(
          seed['latitude'],
          seed['longitude'],
          venue['latitude'],
          venue['longitude'],
        );

        if (distance <= 0.5) {
          // 500 meters
          cluster.add(venue);
          return true;
        }
        return false;
      });

      clusters.add(cluster);
    }

    return clusters;
  }

  static List<LatLng> _generatePolygonPoints(
      List<Map<String, dynamic>> cluster) {
    List<LatLng> points = [];

    // Calculate centroid
    double centroidLat = 0;
    double centroidLng = 0;
    for (var venue in cluster) {
      centroidLat += venue['latitude'] as double;
      centroidLng += venue['longitude'] as double;
    }
    centroidLat /= cluster.length;
    centroidLng /= cluster.length;

    // Create polygon points around the cluster
    double radius = 0.002; // About 200 meters
    int numPoints = 12;

    for (int i = 0; i < numPoints; i++) {
      double angle = (i * 2 * math.pi) / numPoints;
      double lat = centroidLat + (radius * math.cos(angle));
      double lng = centroidLng + (radius * math.sin(angle));
      points.add(LatLng(lat, lng));
    }

    return points;
  }

  static Color _getClusterHeatColor(List<Map<String, dynamic>> cluster) {
    // Calculate average intensity of the cluster
    double totalIntensity = 0;
    for (var venue in cluster) {
      totalIntensity += _getCrowdIntensity(venue['crowdLevel'] as String);
    }
    double avgIntensity = totalIntensity / cluster.length;

    if (avgIntensity >= 0.8) return Colors.red;
    if (avgIntensity >= 0.6) return Colors.orange;
    if (avgIntensity >= 0.4) return Colors.yellow;
    return Colors.green;
  }

  static double _calculateDistance(
      double lat1, double lng1, double lat2, double lng2) {
    // Haversine formula for calculating distance
    const double earthRadius = 6371; // Earth's radius in kilometers

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLng = _degreesToRadians(lng2 - lng1);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}

/// Weighted coordinates for heat map visualization
class WeightedLatLng {
  final LatLng point;
  final double weight;

  WeightedLatLng(this.point, {this.weight = 1.0});
}
