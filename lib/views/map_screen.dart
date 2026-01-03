import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/location_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;
  StreamSubscription? positionStream;

  LatLng? currentPosition;
  List<LatLng> pathPoints = [];

  final LocationService locationService = LocationService();

  void startTracking() async {
    await locationService.checkPermission();

    currentPosition = await locationService.getCurrentLocation();
    setState(() {
      pathPoints.add(currentPosition!);
    });

    positionStream = locationService.getLocationStream().listen((position) {
      setState(() {
        currentPosition = position;
        pathPoints.add(position);
      });

      mapController?.animateCamera(
        CameraUpdate.newLatLng(position),
      );
    });
  }

  void stopTracking() {
    positionStream?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Location Tracker")),
      body: currentPosition == null
          ? const Center(child: Text("Press Start Tracking"))
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: currentPosition!,
          zoom: 17,
        ),
        myLocationEnabled: true,
        markers: {
          Marker(
            markerId: const MarkerId("user"),
            position: currentPosition!,
          ),
        },
        polylines: {
          Polyline(
            polylineId: const PolylineId("route"),
            points: pathPoints,
            color: Colors.blue,
            width: 5,
          )
        },
        onMapCreated: (controller) {
          mapController = controller;
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "start",
            child: const Icon(Icons.play_arrow),
            onPressed: startTracking,
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "stop",
            backgroundColor: Colors.red,
            child: const Icon(Icons.stop),
            onPressed: stopTracking,
          ),
        ],
      ),
    );
  }
}
