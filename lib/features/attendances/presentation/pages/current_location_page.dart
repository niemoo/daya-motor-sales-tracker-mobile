import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile/features/attendances/presentation/pages/store_detail_page.dart';

// ─── Replace with your actual import path ────────────────────────────────────
// import 'package:mobile/presentation/pages/store_detail_page.dart';
// ─────────────────────────────────────────────────────────────────────────────

class CurrentLocationPage extends StatefulWidget {
  final String type;

  const CurrentLocationPage({super.key, required this.type});

  @override
  State<CurrentLocationPage> createState() => _CurrentLocationPageState();
}

class _CurrentLocationPageState extends State<CurrentLocationPage> {
  final MapController _mapController = MapController();

  Position? _currentLocation;
  String _currentAddress = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      _currentLocation = await _getCurrentLocation();
      _currentAddress = await _getAddress(_currentLocation!);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable them.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission is permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<String> _getAddress(Position pos) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      final place = placemarks.first;
      final parts = [
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
      ].where((p) => p != null && p.isNotEmpty).toList();
      return parts.join(', ');
    } catch (_) {
      return 'Address unavailable';
    }
  }

  void _recenter() {
    if (_currentLocation == null) return;
    HapticFeedback.selectionClick();
    _mapController.move(
      LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
      17,
    );
  }

  void _onConfirm() {
    HapticFeedback.lightImpact();
    
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoreDetailPage(
          latitude: _currentLocation!.latitude,
          longitude: _currentLocation!.longitude,
          address: _currentAddress,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _errorMessage != null
                ? _buildErrorState()
                : _buildMapContent(),
          ),
        ],
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A6BFF),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Location',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'GPS • High Accuracy',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (!_isLoading && _errorMessage == null)
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        setState(() {
                          _isLoading = true;
                          _errorMessage = null;
                        });
                        _init();
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Loading State ────────────────────────────────────────────────────────

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1A6BFF).withOpacity(0.1),
            ),
            child: const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(Color(0xFF1A6BFF)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Fetching your location...',
            style: TextStyle(
              color: Color(0xFF2D3748),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Please allow location access if prompted',
            style: TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ─── Error State ──────────────────────────────────────────────────────────

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF5F5),
                border: Border.all(
                  color: const Color(0xFFE53E3E).withOpacity(0.2),
                ),
              ),
              child: const Icon(
                Icons.location_off_rounded,
                color: Color(0xFFE53E3E),
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Location Unavailable',
              style: TextStyle(
                color: Color(0xFF2D3748),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unable to get your location.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF718096),
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _init();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6BFF),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1A6BFF).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Map Content ──────────────────────────────────────────────────────────

  Widget _buildMapContent() {
    final userPoint = LatLng(
      _currentLocation!.latitude,
      _currentLocation!.longitude,
    );

    return Stack(
      children: [
        // Map
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(initialCenter: userPoint, initialZoom: 16.5),
          children: [
            TileLayer(
              urlTemplate:
                  'https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=XeTdVolm82QOwpbxB7C3',
              userAgentPackageName: 'com.example.app',
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: userPoint,
                  radius: _currentLocation!.accuracy,
                  useRadiusInMeter: true,
                  color: const Color(0xFF1A6BFF).withOpacity(0.12),
                  borderStrokeWidth: 1.5,
                  borderColor: const Color(0xFF1A6BFF).withOpacity(0.4),
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  width: 48,
                  height: 48,
                  point: userPoint,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF1A6BFF),
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A6BFF).withOpacity(0.45),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Map Controls
        Positioned(
          top: 16,
          right: 16,
          child: Column(
            children: [
              _mapButton(
                icon: Icons.add,
                onTap: () => _mapController.move(
                  _mapController.camera.center,
                  _mapController.camera.zoom + 1,
                ),
              ),
              const SizedBox(height: 10),
              _mapButton(
                icon: Icons.remove,
                onTap: () => _mapController.move(
                  _mapController.camera.center,
                  _mapController.camera.zoom - 1,
                ),
              ),
              const SizedBox(height: 10),
              _mapButton(
                icon: Icons.my_location_rounded,
                onTap: _recenter,
                highlight: true,
              ),
            ],
          ),
        ),

        // Bottom card with info + confirm button
        Positioned(left: 0, right: 0, bottom: 0, child: _buildInfoCard()),
      ],
    );
  }

  // ─── Map Button ───────────────────────────────────────────────────────────

  Widget _mapButton({
    required IconData icon,
    required VoidCallback onTap,
    bool highlight = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: highlight ? const Color(0xFF1A6BFF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: highlight ? Colors.white : const Color(0xFF2D3748),
        ),
      ),
    );
  }

  // ─── Info Card ────────────────────────────────────────────────────────────

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  color: const Color(0xFF1A6BFF).withOpacity(0.1),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFF1A6BFF),
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Location',
                      style: TextStyle(
                        color: Color(0xFFADB5BD),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _currentAddress.isNotEmpty
                          ? _currentAddress
                          : 'Locating address...',
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Coordinates row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                _coordItem(
                  label: 'Latitude',
                  value: _currentLocation!.latitude.toStringAsFixed(6),
                ),
                Container(
                  width: 1,
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: const Color(0xFFE2E8F0),
                ),
                _coordItem(
                  label: 'Longitude',
                  value: _currentLocation!.longitude.toStringAsFixed(6),
                ),
                Container(
                  width: 1,
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: const Color(0xFFE2E8F0),
                ),
                _coordItem(
                  label: 'Accuracy',
                  value: '±${_currentLocation!.accuracy.round()} m',
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Confirm button
          GestureDetector(
            onTap: _onConfirm,
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1A6BFF),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A6BFF).withOpacity(0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Confirm Location',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _coordItem({required String label, required String value}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFADB5BD),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF2D3748),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:latlong2/latlong.dart';

// class CurrentLocationPage extends StatefulWidget {
//   const CurrentLocationPage({super.key});

//   @override
//   State<CurrentLocationPage> createState() => _CurrentLocationPageState();
// }

// class _CurrentLocationPageState extends State<CurrentLocationPage> {
//   final MapController _mapController = MapController();

//   Position? _currentLocation;
//   String _currentAddress = '';
//   bool _isLoading = true;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _init();
//   }

//   Future<void> _init() async {
//     try {
//       _currentLocation = await _getCurrentLocation();
//       _currentAddress = await _getAddress(_currentLocation!);
//     } catch (e) {
//       _errorMessage = e.toString();
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   Future<Position> _getCurrentLocation() async {
//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       throw Exception('Location services are disabled. Please enable them.');
//     }

//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         throw Exception('Location permission was denied.');
//       }
//     }
//     if (permission == LocationPermission.deniedForever) {
//       throw Exception('Location permission is permanently denied.');
//     }

//     return await Geolocator.getCurrentPosition(
//       locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
//     );
//   }

//   Future<String> _getAddress(Position pos) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         pos.latitude,
//         pos.longitude,
//       );
//       final place = placemarks.first;
//       final parts = [
//         place.street,
//         place.subLocality,
//         place.locality,
//         place.subAdministrativeArea,
//       ].where((p) => p != null && p.isNotEmpty).toList();
//       return parts.join(', ');
//     } catch (_) {
//       return 'Address unavailable';
//     }
//   }

//   void _recenter() {
//     if (_currentLocation == null) return;
//     HapticFeedback.selectionClick();
//     _mapController.move(
//       LatLng(_currentLocation!.latitude, _currentLocation!.longitude),
//       17,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F6FA),
//       body: Column(
//         children: [
//           _buildHeader(context),
//           Expanded(
//             child: _isLoading
//                 ? _buildLoadingState()
//                 : _errorMessage != null
//                 ? _buildErrorState()
//                 : _buildMapContent(),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Header ───────────────────────────────────────────────────────────────

//   Widget _buildHeader(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Color(0xFF1A6BFF),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(28),
//           bottomRight: Radius.circular(28),
//         ),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: -20,
//             right: -20,
//             child: Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withOpacity(0.06),
//               ),
//             ),
//           ),
//           SafeArea(
//             bottom: false,
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
//               child: Row(
//                 children: [
//                   GestureDetector(
//                     onTap: () => Navigator.of(context).pop(),
//                     child: Container(
//                       width: 38,
//                       height: 38,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.15),
//                         borderRadius: BorderRadius.circular(11),
//                       ),
//                       child: const Icon(
//                         Icons.arrow_back_ios_new_rounded,
//                         color: Colors.white,
//                         size: 17,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 14),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Your Location',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: -0.4,
//                         ),
//                       ),
//                       Text(
//                         'GPS • High Accuracy',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.65),
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const Spacer(),
//                   if (!_isLoading && _errorMessage == null)
//                     GestureDetector(
//                       onTap: () {
//                         HapticFeedback.mediumImpact();
//                         setState(() {
//                           _isLoading = true;
//                           _errorMessage = null;
//                         });
//                         _init();
//                       },
//                       child: Container(
//                         width: 38,
//                         height: 38,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.15),
//                           borderRadius: BorderRadius.circular(11),
//                         ),
//                         child: const Icon(
//                           Icons.refresh_rounded,
//                           color: Colors.white,
//                           size: 19,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Loading State ────────────────────────────────────────────────────────

//   Widget _buildLoadingState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 72,
//             height: 72,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: const Color(0xFF1A6BFF).withOpacity(0.1),
//             ),
//             child: const Center(
//               child: SizedBox(
//                 width: 28,
//                 height: 28,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 3,
//                   valueColor: AlwaysStoppedAnimation(Color(0xFF1A6BFF)),
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 18),
//           const Text(
//             'Fetching your location...',
//             style: TextStyle(
//               color: Color(0xFF2D3748),
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 6),
//           const Text(
//             'Please allow location access if prompted',
//             style: TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Error State ──────────────────────────────────────────────────────────

//   Widget _buildErrorState() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 32),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: 72,
//               height: 72,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: const Color(0xFFFFF5F5),
//                 border: Border.all(
//                   color: const Color(0xFFE53E3E).withOpacity(0.2),
//                 ),
//               ),
//               child: const Icon(
//                 Icons.location_off_rounded,
//                 color: Color(0xFFE53E3E),
//                 size: 30,
//               ),
//             ),
//             const SizedBox(height: 18),
//             const Text(
//               'Location Unavailable',
//               style: TextStyle(
//                 color: Color(0xFF2D3748),
//                 fontSize: 16,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Unable to get your location.',
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 color: Color(0xFF718096),
//                 fontSize: 13,
//                 height: 1.5,
//               ),
//             ),
//             const SizedBox(height: 24),
//             GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _isLoading = true;
//                   _errorMessage = null;
//                 });
//                 _init();
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 28,
//                   vertical: 13,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF1A6BFF),
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: const Color(0xFF1A6BFF).withOpacity(0.3),
//                       blurRadius: 12,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: const Text(
//                   'Try Again',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── Map Content ──────────────────────────────────────────────────────────

//   Widget _buildMapContent() {
//     final userPoint = LatLng(
//       _currentLocation!.latitude,
//       _currentLocation!.longitude,
//     );

//     return Stack(
//       children: [
//         // Map
//         ClipRRect(
//           child: FlutterMap(
//             mapController: _mapController,
//             options: MapOptions(initialCenter: userPoint, initialZoom: 16.5),
//             children: [
//               TileLayer(
//                 // urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                 urlTemplate:
//                     'https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=XeTdVolm82QOwpbxB7C3',
//                 userAgentPackageName: 'com.example.app',
//               ),
//               // Accuracy circle
//               CircleLayer(
//                 circles: [
//                   CircleMarker(
//                     point: userPoint,
//                     radius: _currentLocation!.accuracy,
//                     useRadiusInMeter: true,
//                     color: const Color(0xFF1A6BFF).withOpacity(0.12),
//                     borderStrokeWidth: 1.5,
//                     borderColor: const Color(0xFF1A6BFF).withOpacity(0.4),
//                   ),
//                 ],
//               ),
//               // User marker
//               MarkerLayer(
//                 markers: [
//                   Marker(
//                     width: 48,
//                     height: 48,
//                     point: userPoint,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: const Color(0xFF1A6BFF),
//                         border: Border.all(color: Colors.white, width: 3),
//                         boxShadow: [
//                           BoxShadow(
//                             color: const Color(0xFF1A6BFF).withOpacity(0.45),
//                             blurRadius: 16,
//                             spreadRadius: 2,
//                           ),
//                         ],
//                       ),
//                       child: const Icon(
//                         Icons.person_rounded,
//                         color: Colors.white,
//                         size: 22,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),

//         // Map Controls
//         Positioned(
//           top: 16,
//           right: 16,
//           child: Column(
//             children: [
//               _mapButton(
//                 icon: Icons.add,
//                 onTap: () => _mapController.move(
//                   _mapController.camera.center,
//                   _mapController.camera.zoom + 1,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               _mapButton(
//                 icon: Icons.remove,
//                 onTap: () => _mapController.move(
//                   _mapController.camera.center,
//                   _mapController.camera.zoom - 1,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               _mapButton(
//                 icon: Icons.my_location_rounded,
//                 onTap: _recenter,
//                 highlight: true,
//               ),
//             ],
//           ),
//         ),

//         // Bottom info card
//         Positioned(left: 0, right: 0, bottom: 0, child: _buildInfoCard()),
//       ],
//     );
//   }

//   // ─── Map Button ───────────────────────────────────────────────────────────

//   Widget _mapButton({
//     required IconData icon,
//     required VoidCallback onTap,
//     bool highlight = false,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 42,
//         height: 42,
//         decoration: BoxDecoration(
//           color: highlight ? const Color(0xFF1A6BFF) : Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Icon(
//           icon,
//           size: 20,
//           color: highlight ? Colors.white : const Color(0xFF2D3748),
//         ),
//       ),
//     );
//   }

//   // ─── Info Card ────────────────────────────────────────────────────────────

//   Widget _buildInfoCard() {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 24,
//             offset: const Offset(0, -4),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Address row
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: 38,
//                 height: 38,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(11),
//                   color: const Color(0xFF1A6BFF).withOpacity(0.1),
//                 ),
//                 child: const Icon(
//                   Icons.location_on_rounded,
//                   color: Color(0xFF1A6BFF),
//                   size: 19,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Current Location',
//                       style: TextStyle(
//                         color: Color(0xFFADB5BD),
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       _currentAddress.isNotEmpty
//                           ? _currentAddress
//                           : 'Locating address...',
//                       style: const TextStyle(
//                         color: Color(0xFF2D3748),
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                         height: 1.4,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 14),

//           // Coordinates row
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF5F6FA),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: const Color(0xFFE2E8F0)),
//             ),
//             child: Row(
//               children: [
//                 _coordItem(
//                   label: 'Latitude',
//                   value: _currentLocation!.latitude.toStringAsFixed(6),
//                 ),
//                 Container(
//                   width: 1,
//                   height: 28,
//                   margin: const EdgeInsets.symmetric(horizontal: 14),
//                   color: const Color(0xFFE2E8F0),
//                 ),
//                 _coordItem(
//                   label: 'Longitude',
//                   value: _currentLocation!.longitude.toStringAsFixed(6),
//                 ),
//                 Container(
//                   width: 1,
//                   height: 28,
//                   margin: const EdgeInsets.symmetric(horizontal: 14),
//                   color: const Color(0xFFE2E8F0),
//                 ),
//                 _coordItem(
//                   label: 'Accuracy',
//                   value: '±${_currentLocation!.accuracy.round()} m',
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _coordItem({required String label, required String value}) {
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               color: Color(0xFFADB5BD),
//               fontSize: 10,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Color(0xFF2D3748),
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
