import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapUser {
  final String id;
  final String name;
  final int age;
  final String image;
  final LatLng latLng;
  final String? hometownCity;
  final String? currentCity;
  final double? distanceKm;

  MapUser({
    required this.id,
    required this.name,
    required this.age,
    required this.image,
    required this.latLng,
    this.hometownCity,
    this.currentCity,
    this.distanceKm,
  });
}