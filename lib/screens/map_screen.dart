import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../models/data_models.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final DataService _dataService = DataService();
  final MapController _mapController = MapController();

  LatLng? _currentPosition;
  bool _locationLoading = false;
  String? _locationError;
  bool _isSatellite = false;
  bool _showNotifications = false;

  late AnimationController _sosPulseController;
  late Animation<double> _sosPulseAnimation;

  static const LatLng _masjidAlHaram = LatLng(21.4225, 39.8262);
  static const LatLng _safa = LatLng(21.4208, 39.8259);
  static const LatLng _marwa = LatLng(21.4239, 39.8265);

  // Polyline for navigation route
  List<LatLng> _routePoints = [];
  LatLng? _navigatingTo;

  @override
  void initState() {
    super.initState();
    _sosPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _sosPulseAnimation = Tween<double>(begin: 0.0, end: 12.0).animate(
      CurvedAnimation(parent: _sosPulseController, curve: Curves.easeOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _determinePosition());
  }

  @override
  void dispose() {
    _sosPulseController.dispose();
    super.dispose();
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    // Sacred site markers
    markers.add(Marker(
      point: _masjidAlHaram,
      width: 44,
      height: 50,
      child: _buildMarkerIcon(Icons.mosque, const Color(0xFFE65100), 'Kaaba'),
    ));
    markers.add(Marker(
      point: _safa,
      width: 40,
      height: 46,
      child: _buildMarkerIcon(Icons.terrain, const Color(0xFF7B1FA2), 'Safa'),
    ));
    markers.add(Marker(
      point: _marwa,
      width: 40,
      height: 46,
      child: _buildMarkerIcon(Icons.terrain, const Color(0xFF7B1FA2), 'Marwa'),
    ));

    // Group member markers
    final members = _dataService.getGroupMembers();
    for (final member in members) {
      if (member.latitude == 0 && member.longitude == 0) continue;
      final pos = LatLng(member.latitude, member.longitude);
      markers.add(Marker(
        point: pos,
        width: 48,
        height: 56,
        child: GestureDetector(
          onTap: () => _showMemberNavDialog(member),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: member.isOnline ? const Color(0xFF004A23) : const Color(0xFF6B7280),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [BoxShadow(
                    color: member.isOnline
                        ? const Color(0xFF004A23).withOpacity(0.4)
                        : Colors.grey.withOpacity(0.3),
                    blurRadius: 6, spreadRadius: 1,
                  )],
                ),
                child: Center(
                  child: Text(
                    member.initials,
                    style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: member.isOnline ? const Color(0xFF004A23) : const Color(0xFF6B7280),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  member.name,
                  style: GoogleFonts.lexend(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ));
    }

    // User's current location (blue dot)
    if (_currentPosition != null) {
      markers.add(Marker(
        point: _currentPosition!,
        width: 32,
        height: 32,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3).withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF2196F3), width: 2),
          ),
          child: Center(
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(color: Color(0xFF2196F3), shape: BoxShape.circle),
            ),
          ),
        ),
      ));
    }

    return markers;
  }

  Widget _buildMarkerIcon(IconData icon, Color color, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 6, spreadRadius: 1)],
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 2)],
          ),
          child: Text(label, style: GoogleFonts.lexend(fontSize: 8, fontWeight: FontWeight.w700, color: color)),
        ),
      ],
    );
  }

  // ── Location ──
  Future<void> _determinePosition() async {
    setState(() { _locationLoading = true; _locationError = null; });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) { _handleLocationFallback('Location services off — showing Makkah area'); return; }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        _handleLocationFallback('Location permission denied — showing Makkah area'); return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 8)),
      );
      if (!mounted) return;
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _locationLoading = false;
      });
      _mapController.move(_currentPosition!, 16);
    } catch (e) {
      if (!mounted) return;
      _handleLocationFallback(null);
    }
  }

  void _handleLocationFallback(String? message) {
    setState(() { _locationLoading = false; _locationError = message; });
    if (message != null) {
      Future.delayed(const Duration(seconds: 4), () { if (mounted) setState(() => _locationError = null); });
    }
  }

  void _recenterToUser() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 16);
    } else {
      _determinePosition();
    }
  }

  // ── Navigation to member ──
  void _navigateToMember(GroupMember member) {
    final dest = LatLng(member.latitude, member.longitude);
    setState(() {
      _navigatingTo = dest;
      _routePoints = _currentPosition != null ? [_currentPosition!, dest] : [dest];
    });
    _dataService.navigateToMember(member);
    _mapController.move(dest, 17);
    _showPushNotification('Navigation Active', 'Heading to ${member.name}\'s location');
  }

  void _clearNavigation() {
    setState(() { _routePoints = []; _navigatingTo = null; });
  }

  // ── Dialogs ──
  void _showGroupCodeDialog() {
    final codeController = TextEditingController();
    final isInGroup = _dataService.isInGroup;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.group, color: Color(0xFF004A23), size: 28),
            const SizedBox(width: 8),
            Text(isInGroup ? 'Your Group' : 'Join / Create Group', style: GoogleFonts.lexend(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isInGroup) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF004A23), Color(0xFF006432)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text('Your Group Code', style: GoogleFonts.lexend(fontSize: 11, color: Colors.white.withOpacity(0.7), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(_dataService.groupCode, style: GoogleFonts.lexend(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 3)),
                    const SizedBox(height: 8),
                    Text('Share this code with your companions', style: GoogleFonts.lexend(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Connected Members (${_dataService.getGroupMembers().length})',
                style: GoogleFonts.lexend(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              ..._dataService.getGroupMembers().map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: m.isOnline ? const Color(0xFF004A23) : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Text(m.initials, style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(m.name, style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w500))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: m.isOnline ? const Color(0xFFE0F5E8) : const Color(0xFFF3F3F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(m.isOnline ? 'Online' : 'Offline',
                        style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.w600, color: m.isOnline ? const Color(0xFF004A23) : Colors.grey)),
                    ),
                  ],
                ),
              )),
            ] else ...[
              Text(
                'Enter a group code shared by your travel companion, or create a new group.',
                style: GoogleFonts.lexend(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: codeController,
                style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 2),
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Group Code',
                  hintText: 'e.g. RFQ-1234',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  prefixIcon: const Icon(Icons.key, color: Color(0xFF004A23)),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (isInGroup) ...[
            TextButton(
              onPressed: () {
                _dataService.leaveGroup();
                Navigator.of(ctx).pop();
              },
              child: Text('Leave Group', style: GoogleFonts.lexend(color: const Color(0xFFBA1A1A), fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004A23), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: Text('Close', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
            ),
          ] else ...[
            TextButton(
              onPressed: () {
                final code = _dataService.generateGroupCode();
                Navigator.of(ctx).pop();
                _showPushNotification('Group Created', 'Code: $code — share with companions');
              },
              child: Text('Create Group', style: GoogleFonts.lexend(color: const Color(0xFF004A23), fontWeight: FontWeight.w700)),
            ),
            ElevatedButton(
              onPressed: () {
                final code = codeController.text.trim();
                if (code.isEmpty) return;
                final success = _dataService.joinGroupWithCode(code);
                Navigator.of(ctx).pop();
                if (success) {
                  _showPushNotification('Group Joined', 'Connected with ${_dataService.getGroupMembers().length} members');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004A23), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: Text('Join', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }

  void _showMemberNavDialog(GroupMember member) {
    final pos = LatLng(member.latitude, member.longitude);
    double distance = 0;
    if (_currentPosition != null) {
      distance = const Distance().as(LengthUnit.Meter, _currentPosition!, pos);
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: member.isOnline ? const Color(0xFF004A23) : Colors.grey,
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(member.initials, style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white))),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(member.name, style: GoogleFonts.lexend(fontWeight: FontWeight.w700))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(member.isOnline ? Icons.circle : Icons.circle_outlined, color: member.isOnline ? Colors.green : Colors.grey, size: 10),
              const SizedBox(width: 6),
              Text(member.isOnline ? 'Online — sharing live location' : 'Offline — last known location',
                style: GoogleFonts.lexend(fontSize: 13, color: const Color(0xFF3F4940))),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFF3F3F6), borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.location_on, color: Color(0xFF004A23), size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'GPS: ${member.latitude.toStringAsFixed(5)}, ${member.longitude.toStringAsFixed(5)}',
                  style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w500),
                )),
              ]),
            ),
            if (distance > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Distance: ${distance < 1000 ? "${distance.toStringAsFixed(0)}m" : "${(distance / 1000).toStringAsFixed(1)}km"} away',
                style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF004A23)),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Close', style: GoogleFonts.lexend(fontWeight: FontWeight.w600, color: const Color(0xFF3F4940))),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              _navigateToMember(member);
            },
            icon: const Icon(Icons.navigation, size: 18),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004A23), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            label: Text('Navigate', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showDirectionsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          const Icon(Icons.directions, color: Color(0xFF004A23), size: 28),
          const SizedBox(width: 8),
          Text('Navigate to Kaaba', style: GoogleFonts.lexend(fontWeight: FontWeight.w700)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('The Holy Kaaba', style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF004A23))),
            Text('Masjid al-Haram, Makkah', style: GoogleFonts.lexend(fontSize: 14, color: const Color(0xFF3F4940))),
            const SizedBox(height: 12),
            Text('Head towards Masjid al-Haram. Enter through the nearest gate and proceed towards the Mataf area.',
              style: GoogleFonts.lexend(fontSize: 14, height: 1.4)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _navigatingTo = _masjidAlHaram;
                _routePoints = _currentPosition != null ? [_currentPosition!, _masjidAlHaram] : [_masjidAlHaram];
              });
              _mapController.move(_masjidAlHaram, 18);
              _showPushNotification('Navigation Active', 'Heading to The Holy Kaaba');
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004A23), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: Text('Navigate', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showSOSDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          const Icon(Icons.warning, color: Color(0xFFBA1A1A), size: 28),
          const SizedBox(width: 8),
          Text('SOS Emergency', style: GoogleFonts.lexend(fontWeight: FontWeight.w700)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Broadcast your live GPS location to your group leader and local safety officers?',
              style: GoogleFonts.lexend(fontSize: 15, height: 1.4)),
            if (_currentPosition != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF3F3F6), borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  const Icon(Icons.location_on, color: Color(0xFF004A23), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(
                    'GPS: ${_currentPosition!.latitude.toStringAsFixed(5)}, ${_currentPosition!.longitude.toStringAsFixed(5)}',
                    style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w500),
                  )),
                ]),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: GoogleFonts.lexend(color: const Color(0xFF3F4940), fontWeight: FontWeight.w600))),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showPushNotification('SOS Broadcasted', 'Your location has been sent to all group members');
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFBA1A1A), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: Text('Broadcast SOS', style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ── Notification Toast ──
  void _showPushNotification(String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: const Icon(Icons.notifications_active, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
              Text(message, style: GoogleFonts.lexend(fontSize: 11, color: Colors.white.withOpacity(0.85))),
            ],
          )),
        ]),
        backgroundColor: const Color(0xFF004A23),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Notification Panel ──
  void _toggleNotificationPanel() {
    setState(() { _showNotifications = !_showNotifications; });
    if (_showNotifications) _dataService.markAllNotificationsRead();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF004A23);
    const Color primaryContainer = Color(0xFF006432);
    const Color surfaceCard = Colors.white;
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color outlineVariant = Color(0xFFBFC9BD);
    const Color errorColor = Color(0xFFBA1A1A);

    final user = _authService.currentUser;
    final userName = user?.displayName ?? 'Pilgrim';
    final pilgrimageType = user?.pilgrimage ?? 'Umrah';
    final unread = _dataService.unreadCount;

    return Scaffold(
      body: Stack(
        children: [
          // ── Map ──
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: const MapOptions(initialCenter: _masjidAlHaram, initialZoom: 16, minZoom: 3, maxZoom: 19),
              children: [
                TileLayer(
                  urlTemplate: _isSatellite
                      ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
                      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.rafiq.companion.rafiq_app',
                  maxZoom: 19,
                ),
                if (_isSatellite)
                  TileLayer(
                    urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
                    maxZoom: 19,
                  ),
                MarkerLayer(markers: _buildMarkers()),
                if (_routePoints.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        strokeWidth: 4,
                        color: primaryGreen,
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // ── Location Banner ──
          if (_locationLoading || _locationError != null)
            Positioned(
              top: 80, left: 16, right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _locationError != null ? Colors.amber.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _locationError != null ? Colors.amber.shade300 : Colors.blue.shade200),
                ),
                child: Row(children: [
                  if (_locationLoading && _locationError == null)
                    const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue))
                  else
                    Icon(Icons.info_outline, color: Colors.amber.shade800, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    _locationError ?? 'Detecting your location...',
                    style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w500,
                      color: _locationError != null ? Colors.amber.shade800 : Colors.blue.shade700),
                  )),
                ]),
              ),
            ),

          // ── Navigation Active Banner ──
          if (_navigatingTo != null)
            Positioned(
              top: 80, left: 16, right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F5E8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryGreen.withOpacity(0.3)),
                ),
                child: Row(children: [
                  const Icon(Icons.navigation, color: primaryGreen, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    'Navigation active — route shown on map',
                    style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w600, color: primaryGreen),
                  )),
                  GestureDetector(
                    onTap: _clearNavigation,
                    child: const Icon(Icons.close, color: primaryGreen, size: 18),
                  ),
                ]),
              ),
            ),

          // ── Top Bar ──
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 72,
              padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
              decoration: BoxDecoration(
                color: surfaceCard.withOpacity(0.95),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: primaryGreen),
                  child: const Icon(Icons.mosque, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rafiq', style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.w800, color: primaryGreen)),
                      Text('$userName \u2022 $pilgrimageType Type', style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w500, color: textVariant)),
                    ],
                  ),
                ),
                // Satellite toggle
                GestureDetector(
                  onTap: () => setState(() => _isSatellite = !_isSatellite),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isSatellite ? primaryGreen : primaryGreen.withOpacity(0.1),
                    ),
                    child: Icon(Icons.satellite_alt, color: _isSatellite ? Colors.white : primaryGreen, size: 20),
                  ),
                ),
                const SizedBox(width: 4),
                // Recenter
                GestureDetector(
                  onTap: _recenterToUser,
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: primaryGreen.withOpacity(0.1)),
                    child: const Icon(Icons.my_location, color: primaryGreen, size: 20),
                  ),
                ),
                const SizedBox(width: 4),
                // Notifications
                GestureDetector(
                  onTap: _toggleNotificationPanel,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: primaryGreen.withOpacity(0.1)),
                        child: Icon(
                          _showNotifications ? Icons.notifications : Icons.notifications_outlined,
                          color: primaryGreen, size: 20,
                        ),
                      ),
                      if (unread > 0)
                        Positioned(
                          right: -2, top: -2,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: errorColor, shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            child: Text('$unread', style: GoogleFonts.lexend(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                        ),
                    ],
                  ),
                ),
              ]),
            ),
          ),

          // ── Group Code Button ──
          Positioned(
            top: 82, right: 16,
            child: GestureDetector(
              onTap: _showGroupCodeDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _dataService.isInGroup ? primaryGreen : surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.group, color: _dataService.isInGroup ? Colors.white : primaryGreen, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _dataService.isInGroup ? _dataService.groupCode : 'Join Group',
                      style: GoogleFonts.lexend(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: _dataService.isInGroup ? Colors.white : primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Notification Panel ──
          if (_showNotifications)
            Positioned(
              top: 72, right: 0,
              child: Container(
                width: 320,
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 4))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        Text('Notifications', style: GoogleFonts.lexend(fontWeight: FontWeight.w700, fontSize: 16, color: textDark)),
                        const Spacer(),
                        if (_dataService.notifications.isNotEmpty)
                          GestureDetector(
                            onTap: () { _dataService.clearNotifications(); },
                            child: Text('Clear all', style: GoogleFonts.lexend(fontSize: 12, color: errorColor, fontWeight: FontWeight.w600)),
                          ),
                      ]),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: _dataService.notifications.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.notifications_none, size: 40, color: textVariant.withOpacity(0.4)),
                                  const SizedBox(height: 12),
                                  Text('No notifications yet', style: GoogleFonts.lexend(fontSize: 14, color: textVariant.withOpacity(0.6))),
                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _dataService.notifications.length,
                              itemBuilder: (context, i) {
                                final n = _dataService.notifications[i];
                                IconData icon = Icons.info;
                                Color iconColor = primaryGreen;
                                if (n.type == 'sos') { icon = Icons.warning; iconColor = errorColor; }
                                if (n.type == 'join') { icon = Icons.group_add; iconColor = primaryGreen; }
                                if (n.type == 'leave') { icon = Icons.logout; iconColor = Colors.grey; }
                                if (n.type == 'location') { icon = Icons.navigation; iconColor = Colors.blue; }
                                return ListTile(
                                  leading: Container(
                                    width: 36, height: 36,
                                    decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
                                    child: Icon(icon, color: iconColor, size: 18),
                                  ),
                                  title: Text(n.title, style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w600)),
                                  subtitle: Text(n.message, style: GoogleFonts.lexend(fontSize: 11, color: textVariant), maxLines: 2),
                                  dense: true,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Bottom Card ──
          Positioned(
            bottom: 86, left: 16, right: 16,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: outlineVariant.withOpacity(0.4)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: primaryContainer, borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: const Icon(Icons.mosque, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Masjid al-Haram', style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w600, color: textDark)),
                      const SizedBox(height: 2),
                      Text('The Holy Kaaba', style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold, color: primaryGreen)),
                      const SizedBox(height: 2),
                      Text('Makkah, Saudi Arabia', style: GoogleFonts.lexend(fontSize: 11, fontWeight: FontWeight.w500, color: textVariant)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _showDirectionsDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    minimumSize: const Size(80, 40), elevation: 0,
                  ),
                  child: Text('Navigate', style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ),

          // ── SOS Button ──
          Positioned(
            bottom: 166, right: 16,
            child: AnimatedBuilder(
              animation: _sosPulseAnimation,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(
                      color: errorColor.withOpacity(0.5),
                      blurRadius: _sosPulseAnimation.value,
                      spreadRadius: _sosPulseAnimation.value * 0.7,
                    )],
                  ),
                  child: child,
                );
              },
              child: FloatingActionButton.large(
                onPressed: _showSOSDialog,
                backgroundColor: errorColor, foregroundColor: Colors.white,
                shape: const CircleBorder(), elevation: 10,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.emergency_share, size: 28),
                    const SizedBox(height: 4),
                    Text('SOS', style: GoogleFonts.lexend(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
