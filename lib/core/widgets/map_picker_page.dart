import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/widgets/map_picker_widgets.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';

export 'package:wassal/core/widgets/map_picker_widgets.dart' show PickedLocation;

/// Reusable full-screen OpenStreetMap location picker (free, no API key).
class MapPickerPage extends StatefulWidget {
  final double initialLatitude;
  final double initialLongitude;
  final String title;
  const MapPickerPage({super.key, required this.initialLatitude, required this.initialLongitude, this.title = 'اختر موقع المسجد'});
  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  final _mapController = MapController();
  final _locationService = LocationService();
  late LatLng _selectedCenter;
  String? _city, _address;
  bool _isGeocoding = false, _isLocating = false;
  Timer? _geocodeDebounce;
  int _geocodeRequestId = 0;

  @override
  void initState() {
    super.initState();
    _selectedCenter = LocationService.isValidCoordinate(widget.initialLatitude, widget.initialLongitude)
        ? LatLng(widget.initialLatitude, widget.initialLongitude)
        : const LatLng(30.0444, 31.2357);
    _reverseGeocode(_selectedCenter);
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    _selectedCenter = camera.center;
    if (!hasGesture) return;
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(const Duration(milliseconds: 550), () => _reverseGeocode(camera.center));
  }

  Future<void> _reverseGeocode(LatLng point) async {
    if (!mounted || !LocationService.isValidCoordinate(point.latitude, point.longitude)) return;
    final reqId = ++_geocodeRequestId;
    setState(() => _isGeocoding = true);
    try {
      final res = await reverseGeocodeMapPoint(point);
      if (!mounted || reqId != _geocodeRequestId) return;
      setState(() { _city = res?.city; _address = res?.address; _isGeocoding = false; });
    } catch (_) {
      if (mounted && reqId == _geocodeRequestId) setState(() => _isGeocoding = false);
    }
  }

  Future<void> _moveToMyLocation() async {
    setState(() => _isLocating = true);
    try {
      final res = await _locationService.resolveCurrentLocation(
        requestPermission: true, accuracy: LocationAccuracy.high, timeout: const Duration(seconds: 10),
      );
      if (!mounted) return;
      if (!res.isSuccess || res.position == null) {
        if (res.status == LocationStatus.serviceDisabled) {
          ErrorHandler.showErrorSnackBar(context, 'فعّل خدمة الموقع (GPS) أو حرّك الخريطة يدوياً');
          await _locationService.openLocationSettings();
        } else if (res.status == LocationStatus.permissionDeniedForever) {
          ErrorHandler.showErrorSnackBar(context, 'يمكنك تفعيل إذن الموقع من الإعدادات أو تحريك الخريطة يدوياً');
          await _locationService.openAppSettings();
        } else {
          ErrorHandler.showErrorSnackBar(context, 'يمكنك تحريك الخريطة يدوياً لتحديد موقع المسجد');
        }
        return;
      }
      final target = LatLng(res.position!.latitude, res.position!.longitude);
      _selectedCenter = target;
      _mapController.move(target, 16);
      await _reverseGeocode(target);
      if (res.isFromCache && mounted) {
        ErrorHandler.showSuccessSnackBar(context, 'تم استخدام آخر موقع معروف — يمكنك تعديل الدبوس بدقة');
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _confirm() {
    if (!LocationService.isValidCoordinate(_selectedCenter.latitude, _selectedCenter.longitude)) {
      ErrorHandler.showErrorSnackBar(context, 'الموقع المختار غير صالح، حرّك الخريطة لموقع المسجد');
      return;
    }
    Navigator.of(context).pop(PickedLocation(
      latitude: _selectedCenter.latitude, longitude: _selectedCenter.longitude,
      city: _city, formattedAddress: _address,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: const WassalBackButton(), leadingWidth: 56, title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'موقعي الحالي', onPressed: _isLocating ? null : _moveToMyLocation,
            icon: _isLocating ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(LucideIcons.crosshair, size: 20),
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: _selectedCenter, initialZoom: 15, minZoom: 3, maxZoom: 19, onPositionChanged: _onPositionChanged, onTap: (_, p) { _selectedCenter = p; _mapController.move(p, _mapController.camera.zoom); _reverseGeocode(p); }),
            children: [TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.wassal.app')],
          ),
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 36),
              child: Icon(Icons.location_pin, size: 48, color: context.isDark ? palette.gold : const Color(0xFF0E1D30), shadows: const [Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))]),
            ),
          ),
          MapPickerConfirmSheet(isGeocoding: _isGeocoding, address: _address, selectedCenter: _selectedCenter, onConfirm: _confirm),
        ],
      ),
    );
  }
}
