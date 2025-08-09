
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class TrackingMapPage extends StatefulWidget {
  const TrackingMapPage({Key? key}) : super(key: key);

  @override
  State<TrackingMapPage> createState() => _TrackingMapPageState();
}

class _TrackingMapPageState extends State<TrackingMapPage> {
  final Completer<GoogleMapController> _controller = Completer();

  final ValueNotifier<Position?> _currentPosition = ValueNotifier(null);
  final ValueNotifier<String> _currentAddress = ValueNotifier("Fetching address...");
  final List<LatLng> _routeCoords = [];
  final ValueNotifier<Set<Polyline>> _polylines = ValueNotifier({});

  @override
  void initState() {
    super.initState();
    _initLocationTracking();
  }

  Future<void> _initLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _currentAddress.value = "Location services are disabled.";
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _currentAddress.value = "Location permission denied.";
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _currentAddress.value = "Location permission permanently denied.";
      return;
    }

    // Location updates
    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      _currentPosition.value = position;

      final latLng = LatLng(position.latitude, position.longitude);
      _routeCoords.add(latLng);

      _polylines.value = {
        Polyline(
          polylineId: const PolylineId("route"),
          points: _routeCoords,
          color: Colors.blue,
          width: 5,
        ),
      };

      _updateCamera(latLng);
      _getAddress(latLng);
    });
  }

  Future<void> _updateCamera(LatLng latLng) async {
    final controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newLatLng(latLng));
  }

  Future<void> _getAddress(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        _currentAddress.value =
        "${place.name}, ${place.locality}, ${place.postalCode}, ${place.country}";
      } else {
        _currentAddress.value = "No address found.";
      }
    } catch (e) {
      _currentAddress.value = "Failed to fetch address: $e";
    }
  }

  @override
  void dispose() {
    _currentPosition.dispose();
    _currentAddress.dispose();
    _polylines.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Live Tracking Map",style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),),
      backgroundColor: Color(0xFFEBF8FF),
      centerTitle: true,),
      body: ValueListenableBuilder<Position?>(
        valueListenable: _currentPosition,
        builder: (context, position, _) {
          if (position == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final latLng = LatLng(position.latitude, position.longitude);

          return Container(decoration: BoxDecoration(
            color: Color(0xFFEBF8FF),
          ),
            child: Column(
              children: [
                Expanded(
                  child: ValueListenableBuilder<Set<Polyline>>(
                    valueListenable: _polylines,
                    builder: (context, polylines, _) {
                      return GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: latLng,
                          zoom: 16,
                        ),
                        onMapCreated: (controller) => _controller.complete(controller),
                        polylines: polylines,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Location: Lat: ${position.latitude}, Lng: ${position.longitude}",
                        style: const TextStyle(fontSize: 16,color: Colors.black45),
                      ),
                      const SizedBox(height: 5),
                      ValueListenableBuilder<String>(
                        valueListenable: _currentAddress,
                        builder: (context, address, _) {
                          return Text(
                            "Address: $address",
                            style: TextStyle(fontSize: 14, color: Colors.blue[800],fontWeight: FontWeight.w600),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
//
// class TrackingMapPage extends StatefulWidget {
//   const TrackingMapPage({Key? key}) : super(key: key);
//
//   @override
//   State<TrackingMapPage> createState() => _TrackingMapPageState();
// }
//
// class _TrackingMapPageState extends State<TrackingMapPage> {
//
//
//   final Completer<GoogleMapController> _controller = Completer();
//   Position? _currentPosition;
//   String _currentAddress = "Fetching address...";
//   final List<LatLng> _routeCoords = [];
//   final Set<Polyline> _polylines = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _determinePosition();
//   }
//
//   Future<void> _determinePosition() async {
//     bool serviceEnabled;
//     LocationPermission permission;
//
//
//     serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       setState(() {
//         _currentAddress = 'Location services are disabled.';
//       });
//       return;
//     }
//
//
//     permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         setState(() {
//           _currentAddress = 'Location permissions are denied';
//         });
//         return;
//       }
//     }
//
//     if (permission == LocationPermission.deniedForever) {
//       setState(() {
//         _currentAddress = 'Location permissions are permanently denied';
//       });
//       return;
//     }
//
//
//     Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 10,
//       ),
//     ).listen((Position position) {
//       setState(() {
//         _currentPosition = position;
//         final latLng = LatLng(position.latitude, position.longitude);
//         _routeCoords.add(latLng);
//         _polylines.clear();
//         _polylines.add(Polyline(
//           polylineId: const PolylineId("route"),
//           points: _routeCoords,
//           color: Colors.blue,
//           width: 5,
//         ));
//       });
//
//       _getAddressFromLatLng(position);
//       _controller.future.then((controller) {
//         controller.animateCamera(CameraUpdate.newLatLng(
//             LatLng(position.latitude, position.longitude)));
//       });
//     });
//   }
//
//   Future<void> _getAddressFromLatLng(Position position) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         position.latitude,
//         position.longitude,
//       );
//
//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks.first;
//         setState(() {
//           _currentAddress =
//           "${place.name}, ${place.locality}, ${place.postalCode}, ${place.country}";
//         });
//       } else {
//         setState(() {
//           _currentAddress = "No address found.";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _currentAddress = "Failed to fetch address: $e";
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Live Tracking Map")),
//       body: _currentPosition == null
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//         children: [
//           Expanded(
//             child: GoogleMap(
//               initialCameraPosition: CameraPosition(
//                 target: LatLng(
//                   _currentPosition!.latitude,
//                   _currentPosition!.longitude,
//                 ),
//                 zoom: 16,
//               ),
//               onMapCreated: (GoogleMapController controller) {
//                 _controller.complete(controller);
//               },
//               polylines: _polylines,
//               myLocationEnabled: true,
//               myLocationButtonEnabled: true,
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Location: Lat: ${_currentPosition!.latitude}, Lng: ${_currentPosition!.longitude}",
//                   style: const TextStyle(fontSize: 16),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   "Address: $_currentAddress",
//                   style: const TextStyle(
//                       fontSize: 14, color: Colors.grey),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }