import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:maps/business_logic/cubit/history_cubit.dart';
import 'package:maps/constants/Colors.dart';
import 'package:maps/helpers/Location_helpers.dart';
import 'package:maps/helpers/services.dart';
import 'package:maps/presentation/widgets/my_drawer.dart';
import 'package:material_floating_search_bar_2/material_floating_search_bar_2.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  FloatingSearchBarController controller = FloatingSearchBarController();
  Completer<GoogleMapController> _mapController = Completer();
  static Position? position;

  List<LatLng> polylineCoordinates = [];
  Set<Polyline> polylines = {};
  Set<Marker> markers = {};

  BitmapDescriptor? startMarkerIcon;
  BitmapDescriptor? endMarkerIcon;

  static final CameraPosition _myCurrentLocationCameraPosition = CameraPosition(
    bearing: 0.0,
    target: LatLng(position?.latitude ?? 0.0, position?.longitude ?? 0.0),
    tilt: 0.0,
    zoom: 17,
  );

  final NominatimService _nominatimService = NominatimService();
  List<Map<String, dynamic>> _suggestions = [];
  List<Map<String, dynamic>> _searchHistory = [];

  @override
  void initState() {
    super.initState();
    getMyCurrentLocation();
    _loadMarkerIcons();
  }

  Future<void> getMyCurrentLocation() async {
    position = await Location.determineCurrentLocation().whenComplete(() {
      setState(() {});
    });
  }

  Future<void> _loadMarkerIcons() async {
    startMarkerIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/pin.png',
    );
    endMarkerIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/ic_Pin.png',
    );
  }

  // ---------- Map ----------
  Widget buildMap() {
    return GoogleMap(
      mapType: MapType.normal,
      myLocationEnabled: true,
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      initialCameraPosition: _myCurrentLocationCameraPosition,
      polylines: polylines,
      markers: markers,
      onMapCreated: (GoogleMapController controller) {
        _mapController.complete(controller);
      },
      onTap: _onMapTap,
    );
  }

  Future<void> _goToMyCurrentLocation() async {
    final GoogleMapController controller = await _mapController.future;
    controller.animateCamera(
        CameraUpdate.newCameraPosition(_myCurrentLocationCameraPosition));
  }

  Future<void> _goToPlace(double lat, double lon) async {
    final GoogleMapController controller = await _mapController.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(
        target: LatLng(lat, lon),
        zoom: 17,
      ),
    ));
  }

  Future<void> _getRoute(LatLng start, LatLng end) async {
    final response = await http.get(
      Uri.parse(
          'http://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final geometry = data['routes'][0]['geometry'];
      final List<dynamic> coordinates = geometry['coordinates'];

      setState(() {
        polylineCoordinates.clear();
        for (var coordinate in coordinates) {
          polylineCoordinates.add(LatLng(coordinate[1], coordinate[0]));
        }
        polylines.clear();
        markers.clear();
        polylines.add(Polyline(
          polylineId: const PolylineId('route'),
          points: polylineCoordinates,
          color: const Color.fromARGB(255, 2, 2, 2),
          width: 5,
        ));

        markers.add(Marker(
          markerId: const MarkerId('start'),
          position: start,
          icon: startMarkerIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ));

        markers.add(Marker(
          markerId: const MarkerId('end'),
          position: end,
          icon: endMarkerIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ));
      });

      // Distance + Time
      double distanceInMeters = Geolocator.distanceBetween(
          start.latitude, start.longitude, end.latitude, end.longitude);
      double distanceInKilometers = distanceInMeters / 1000;
      double timeInHours = distanceInKilometers / 2;
      double timeInMinutes = timeInHours * 60;

      _showDistanceBottomSheet(distanceInKilometers, timeInMinutes);
    } else {
      throw Exception('Failed to load route');
    }
  }

  void _onMapTap(LatLng tappedPoint) async {
    if (position != null) {
      final start = LatLng(position!.latitude, position!.longitude);
      await _getRoute(start, tappedPoint);
      await _goToPlace(tappedPoint.latitude, tappedPoint.longitude);
    }
  }

  void _showDistanceBottomSheet(double distance, double time) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  height: 5,
                  width: 70,
                  decoration: const BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.all(Radius.circular(10)))),
              const SizedBox(height: 20),
              const Text('Driving to Destination ...',
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: <Widget>[
                      const Text('Arrival in',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 5),
                      Text('${time.toStringAsFixed(0)} min'),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Distance',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 5),
                      Text('${distance.toStringAsFixed(2)} km'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------- Floating Search Bar ----------
  Widget buildFloatingSearchBar() {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        return FloatingSearchBar(
          controller: controller,
          hint: 'Find a place',
          borderRadius: BorderRadius.circular(20),
          margins: const EdgeInsets.fromLTRB(20, 70, 20, 0),
          height: 52,
          debounceDelay: const Duration(milliseconds: 500),
          onQueryChanged: (query) async {
            if (query.length >= 3) {
              final suggestions = await _nominatimService.searchPlaces(query);
              setState(() {
                _suggestions = suggestions;
              });
            } else {
              setState(() {
                _suggestions = [];
              });
            }
          },
          builder: (context, transition) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Material(
                color: Colors.white,
                elevation: 4.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Suggestions
                    if (_suggestions.isNotEmpty)
                      ..._suggestions.map((place) {
                        return ListTile(
                          title: Text(place['display_name']),
                          onTap: () async {
                            final lat = double.parse(place['lat'].toString());
                            final lon = double.parse(place['lon'].toString());

                            context.read<HistoryCubit>().addPlace(place);

                            _goToPlace(lat, lon);
                            controller.close();

                            if (position != null) {
                              await _getRoute(
                                LatLng(position!.latitude, position!.longitude),
                                LatLng(lat, lon),
                              );
                            }
                          },
                        );
                      }),

                    // Divider + History
                    if (state.places.isNotEmpty) const Divider(),
                    if (state.places.isNotEmpty)
                      ...state.places.map((place) {
                        return ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(place['display_name']),
                          onTap: () async {
                            final lat = double.parse(place['lat'].toString());
                            final lon = double.parse(place['lon'].toString());

                            _goToPlace(lat, lon);
                            controller.close();

                            if (position != null) {
                              await _getRoute(
                                LatLng(position!.latitude, position!.longitude),
                                LatLng(lat, lon),
                              );
                            }
                          },
                        );
                      }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------- Build ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MyDrawer(onPlaceSelected: (lat, lon) async {
        await _goToPlace(lat, lon);
        if (position != null) {
          await _getRoute(
            LatLng(position!.latitude, position!.longitude),
            LatLng(lat, lon),
          );
        }
      }),
      body: Stack(
        fit: StackFit.expand,
        children: [
          position != null
              ? buildMap()
              : Center(
                  child: CircularProgressIndicator(color: MyColors.myblue),
                ),
          buildFloatingSearchBar(),
        ],
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.fromLTRB(0, 0, 8, 30),
        child: FloatingActionButton(
          backgroundColor: MyColors.myblue,
          onPressed: _goToMyCurrentLocation,
          child: Icon(Icons.place, color: MyColors.myWhite),
        ),
      ),
    );
  }
}
