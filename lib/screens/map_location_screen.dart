import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'dart:math' as math;

class LocationData {
  final double latitude;
  final double longitude;
  final String address;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

class RouteData {
  final List<LatLng> points;
  final String distance;
  final String duration;
  final int distanceValue;
  final int durationValue;

  RouteData({
    required this.points,
    required this.distance,
    required this.duration,
    required this.distanceValue,
    required this.durationValue,
  });
}

class LocationService {
  Future<LocationData> getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied');
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    String address = await _getAddressFromCoordinates(
        position.latitude, position.longitude);

    return LocationData(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
    );
  }

  Future<LocationData> getLocationFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isEmpty) {
        throw Exception('Address not found');
      }

      Location location = locations.first;
      String formattedAddress = await _getAddressFromCoordinates(
          location.latitude, location.longitude);

      return LocationData(
        latitude: location.latitude,
        longitude: location.longitude,
        address: formattedAddress,
      );
    } catch (e) {
      throw Exception('Failed to get location: $e');
    }
  }

  Future<String> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      }
      return 'Address not found';
    } catch (e) {
      return 'Address not available';
    }
  }
}

class RouteService {
  static const String _osrmUrl = "https://router.project-osrm.org/route/v1/driving";
  final PolylinePoints _polylinePoints = PolylinePoints();

  Future<RouteData> getRoute({
    required LocationData origin,
    required LocationData destination,
  }) async {
    try {
      final String url =
          "$_osrmUrl/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}"
          "?overview=full&geometries=polyline";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['code'] == 'Ok' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final geometry = route['geometry'];

          final List<PointLatLng> points = _polylinePoints.decodePolyline(geometry);

          final List<LatLng> routePoints = points
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList();

          return RouteData(
            points: routePoints,
            distance: "${(route['distance'] / 1000).toStringAsFixed(1)} km",
            duration: "${(route['duration'] / 60).toStringAsFixed(0)} mins",
            distanceValue: route['distance'].toInt(),
            durationValue: route['duration'].toInt(),
          );
        } else {
          throw Exception('OSRM error: ${data['message'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting OSRM route: $e');
      return _createStraightLineRoute(origin, destination);
    }
  }

  RouteData _createStraightLineRoute(LocationData origin, LocationData destination) {
    final points = [
      LatLng(origin.latitude, origin.longitude),
      LatLng(destination.latitude, destination.longitude),
    ];

    final double distance = _calculateDistance(
      origin.latitude, origin.longitude,
      destination.latitude, destination.longitude,
    );

    return RouteData(
      points: points,
      distance: '${distance.toStringAsFixed(1)} km',
      duration: '${(distance * 2).toInt()} mins',
      distanceValue: (distance * 1000).toInt(),
      durationValue: (distance * 2 * 60).toInt(),
    );
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371;
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) * math.sin(dLon / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();
  final RouteService _routeService = RouteService();
  final TextEditingController _searchController = TextEditingController();

  LocationData? _currentLocationData;
  bool _isLoading = false;
  Set<Marker> _markers = {};
  Set<Marker> _poiMarkers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      final locationData = await _locationService.getCurrentLocation();
      setState(() => _currentLocationData = locationData);
      _addCurrentLocationMarker();
      _animateToCurrentLocation();
    } catch (e) {
      _showSnackBar('Error getting location: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addCurrentLocationMarker() {
    if (_currentLocationData != null) {
      setState(() {
        _markers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: LatLng(_currentLocationData!.latitude, _currentLocationData!.longitude),
            infoWindow: InfoWindow(
              title: 'Your Location',
              snippet: _currentLocationData!.address,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          ),
        );
      });
    }
  }

  void _animateToCurrentLocation() {
    if (_currentLocationData != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(_currentLocationData!.latitude, _currentLocationData!.longitude),
            zoom: 16.0,
          ),
        ),
      );
    }
  }

  Future<void> _searchNearbyPlaces(String type) async {
    if (_currentLocationData == null) return;

    setState(() => _isLoading = true);
    _poiMarkers.clear();

    try {
      // Using Overpass API (more reliable for POI searches)
      final response = await http.get(Uri.parse(
          'https://overpass-api.de/api/interpreter?'
              'data=[out:json];'
              '(node["amenity"="$type"](around:5000,${_currentLocationData!.latitude},${_currentLocationData!.longitude});'
              'way["amenity"="$type"](around:5000,${_currentLocationData!.latitude},${_currentLocationData!.longitude});'
              'relation["amenity"="$type"](around:5000,${_currentLocationData!.latitude},${_currentLocationData!.longitude}););'
              'out center;'
      ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final elements = data['elements'] as List;

        setState(() {
          _poiMarkers = elements.map((element) {
            double lat, lon;
            if (element['type'] == 'node') {
              lat = element['lat'];
              lon = element['lon'];
            } else {
              lat = element['center']['lat'];
              lon = element['center']['lon'];
            }

            return Marker(
              markerId: MarkerId('${element['id']}'),
              position: LatLng(lat, lon),
              infoWindow: InfoWindow(
                title: element['tags']?['name'] ?? 'Unnamed $type',
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueAzure, // Google Maps blue color
              ),
            );
          }).toSet();
        });

        if (_poiMarkers.isNotEmpty) {
          _fitMarkersInView();
          _showSnackBar('Found ${_poiMarkers.length} ${type}s nearby');
        } else {
          _showSnackBar('No $type found nearby');
        }
      }
    } catch (e) {
      _showSnackBar('Error finding $type: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showRouteDialog() {
    final destinationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        insetPadding: const EdgeInsets.all(20),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[700],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Get Directions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _LocationTile(
                      icon: Icons.my_location,
                      iconColor: Colors.blue,
                      title: 'From',
                      subtitle: _currentLocationData?.address ?? 'Current location',
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Colors.grey),
                    const SizedBox(height: 16),
                    _LocationTile(
                      icon: Icons.location_on,
                      iconColor: Colors.red,
                      title: 'To',
                      isEditable: true,
                      controller: destinationController,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.blue),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (destinationController.text.isNotEmpty) {
                                Navigator.pop(context);
                                _findBestRoute(destinationController.text);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Get Route',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _findBestRoute(String destination) async {
    setState(() => _isLoading = true);
    try {
      final destinationData = await _locationService.getLocationFromAddress(destination);
      final routeData = await _routeService.getRoute(
        origin: _currentLocationData!,
        destination: destinationData,
      );

      setState(() {
        _polylines.clear();
        _markers.removeWhere((m) => m.markerId.value == 'destination');
        _markers.removeWhere((m) => m.markerId.value == 'searched_location');

        _markers.add(
          Marker(
            markerId: const MarkerId('destination'),
            position: LatLng(destinationData.latitude, destinationData.longitude),
            infoWindow: InfoWindow(title: 'Destination', snippet: destination),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );

        _polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: routeData.points,
            color: Colors.blue,
            width: 5,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
            jointType: JointType.round,
          ),
        );
      });

      _fitMarkersInView();
      _showSnackBar('Route: ${routeData.distance}, ${routeData.duration}');
    } catch (e) {
      _showSnackBar('Failed to get route: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchLocation(String query) async {
    if (query.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final locationData = await _locationService.getLocationFromAddress(query);

      setState(() {
        _polylines.clear();
        _markers.removeWhere((m) => m.markerId.value == 'searched_location');
        _markers.removeWhere((m) => m.markerId.value == 'destination');

        _markers.add(
          Marker(
            markerId: const MarkerId('searched_location'),
            position: LatLng(locationData.latitude, locationData.longitude),
            infoWindow: InfoWindow(
              title: 'Searched Location',
              snippet: locationData.address,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          ),
        );

        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(locationData.latitude, locationData.longitude),
              zoom: 16.0,
            ),
          ),
        );
      });

      _showSnackBar('Location found: ${locationData.address}');
    } catch (e) {
      _showSnackBar('Failed to find location: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _fitMarkersInView() {
    if (_mapController != null && _markers.length + _poiMarkers.length >= 2) {
      LatLngBounds boundsFromLatLngList(List<LatLng> list) {
        double? x0, x1, y0, y1;
        for (LatLng latLng in list) {
          if (x0 == null) {
            x0 = x1 = latLng.latitude;
            y0 = y1 = latLng.longitude;
          } else {
            if (latLng.latitude > x1!) x1 = latLng.latitude;
            if (latLng.latitude < x0) x0 = latLng.latitude;
            if (latLng.longitude > y1!) y1 = latLng.longitude;
            if (latLng.longitude < y0!) y0 = latLng.longitude;
          }
        }
        return LatLngBounds(
          northeast: LatLng(x1!, y1!),
          southwest: LatLng(x0!, y0!),
        );
      }

      final allMarkers = [..._markers, ..._poiMarkers];
      final bounds = boundsFromLatLngList(
        allMarkers.map((m) => m.position).toList(),
      );

      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100),
      );
    }
  }

  void _clearRoute() {
    setState(() {
      _polylines.clear();
      _markers.removeWhere((marker) => marker.markerId.value == 'destination');
      _poiMarkers.clear();
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            initialCameraPosition: CameraPosition(
              target: _currentLocationData != null
                  ? LatLng(_currentLocationData!.latitude, _currentLocationData!.longitude)
                  : const LatLng(0, 0),
              zoom: 15,
            ),
            markers: {..._markers, ..._poiMarkers},
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            compassEnabled: true,
          ),

          // Header Section with back button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 10,
                bottom: 15,
                left: 10,
                right: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Map Navigation',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // To balance the row with the back button
                ],
              ),
            ),
          ),

          // Search and POI Buttons Section (below header)
          Positioned(
            top: MediaQuery.of(context).padding.top + 70, // Below header
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search location...',
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 15),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _markers.removeWhere((m) => m.markerId.value == 'searched_location');
                            });
                          },
                        )
                            : null,
                      ),
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          _searchLocation(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.local_hospital, size: 20),
                        label: const Text('Hospitals'),
                        onPressed: () => _searchNearbyPlaces('hospital'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.fitness_center, size: 20),
                        label: const Text('Gyms'),
                        onPressed: () => _searchNearbyPlaces('gym'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Floating Action Buttons
          Positioned(
            right: 16,
            bottom: 150,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'location',
                  mini: true,
                  onPressed: _animateToCurrentLocation,
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'directions',
                  onPressed: _showRouteDialog,
                  child: const Icon(Icons.directions),
                ),
              ],
            ),
          ),

          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool isEditable;
  final TextEditingController? controller;

  const _LocationTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.isEditable = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isEditable
                ? TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter destination',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: 16),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}