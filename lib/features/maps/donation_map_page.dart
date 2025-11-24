import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants.dart';


class DonationMapPage extends StatefulWidget {
  const DonationMapPage({super.key});

  @override
  State<DonationMapPage> createState() => _DonationMapPageState();
}

class _DonationMapPageState extends State<DonationMapPage> {
  GoogleMapController? _controller;
  LatLng? _userLocation;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    final permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    setState(() {
      _userLocation = LatLng(pos.latitude, pos.longitude);
    });
  }

  @override
  Widget build(BuildContext context) {
    // If location is not ready yet → show a loading screen
    if (_userLocation == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Nearby blood donation'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // When location is ready → show the map
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby blood donation'),
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _userLocation!,
          zoom: 14,
        ),
        markers: {
          Marker(
            markerId: const MarkerId('you'),
            position: _userLocation!,
            infoWindow: const InfoWindow(
              title: 'You are here',
            ),
          ),
        },
      ),
    );
  }
}
