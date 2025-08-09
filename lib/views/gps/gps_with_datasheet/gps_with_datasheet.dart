import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';

class GpsCurrentLocation extends StatefulWidget {
  const GpsCurrentLocation({Key? key}) : super(key: key);

  @override
  State<GpsCurrentLocation> createState() => _GpsCurrentLocationState();
}

class _GpsCurrentLocationState extends State<GpsCurrentLocation> {
  String location = 'Location not yet fetched.';
  String address = 'Address not yet fetched.';
  String locationInfo = 'No info for this location yet.';

  final List<Map<String, String>> localAddressData = [
    {
      "locality": "Dhaka",
      "area": "Banani",
      "info": "Banani is a commercial and residential area in Dhaka."
    },
    {
      "locality": "Dhaka",
      "area": "Dhanmondi",
      "info": "Dhanmondi is popular for its restaurants and schools."
    },
    {
      "locality": "Chattogram",
      "area": "Panchlaish",
      "info": "Panchlaish is a prime location in Chattogram."
    },
    {
      "locality": "Sylhet",
      "area": "Zindabazar",
      "info": "Zindabazar is a famous shopping hub in Sylhet."
    },
  ];



  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;


    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        location = 'Location services are disabled.';
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          location = 'Location permission denied.';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        location = 'Location permission is permanently denied.';
      });
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      location =
      'Latitude: ${position.latitude}, Longitude: ${position.longitude}';
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String locality = place.locality ?? '';
        String subLocality = place.subLocality ?? '';
        String name = place.name ?? '';

        print("🧭 Detected: $locality | Area: $subLocality | Name: $name");

        // Match from local dataset
        final matchedData = localAddressData.firstWhere(
              (item) =>
          item['locality']!.toLowerCase() == locality.toLowerCase() &&
              (item['area']!.toLowerCase() == subLocality.toLowerCase() ||
                  item['area']!.toLowerCase() == name.toLowerCase()),
          orElse: () => {"info": "No custom info for this location."},
        );

        setState(() {
          address =
          '${place.name}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}';
          locationInfo = matchedData['info']!;
        });
      } else {
        setState(() {
          address = 'No address found.';
          locationInfo = 'No info matched.';
        });
      }
    } catch (e) {
      setState(() {
        address = 'Failed to fetch address: $e';
        locationInfo = 'Error looking up info.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color(0xFFEBF8FF),
      appBar: AppBar(
        title: Text(
          'Current Location Info',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFFEBF8FF),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                location,
                style: GoogleFonts.montserrat(fontSize: 16),
              ),
              const SizedBox(height: 10),
              Text(
                address,
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                locationInfo,
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _getCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: Text(
                  "Fetch My Location",
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00419D),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
