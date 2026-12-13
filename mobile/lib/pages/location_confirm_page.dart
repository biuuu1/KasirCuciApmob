// Halaman Konfirmasi Lokasi & Peta setelah Login (Geolocator + OpenStreetMap + LocationStorage).
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../admin/components/admin_ui.dart';
import '../utils/security.dart';

class LocationConfirmPage extends StatefulWidget {
  final String role;
  final String? label;
  final VoidCallback onContinue;

  const LocationConfirmPage({
    super.key,
    required this.role,
    this.label,
    required this.onContinue,
  });

  @override
  State<LocationConfirmPage> createState() => _LocationConfirmPageState();
}

class _LocationConfirmPageState extends State<LocationConfirmPage> {
  final _latCtrl = TextEditingController(text: '-7.5592');
  final _lngCtrl = TextEditingController(text: '110.8561');
  final _mapCtrl = MapController();
  double _lat = -7.5592;
  double _lng = 110.8561;
  bool _locating = true;
  bool _saving = false;
  String _status = 'Mengambil koordinat GPS otomatis...';

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  // Ambil koordinat GPS otomatis dari perangkat/browser dengan fallback ke koordinat default.
  Future<void> _fetchLocation() async {
    setState(() {
      _locating = true;
      _status = 'Mengambil koordinat lokasi saat ini...';
    });
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _locating = false;
            _status = 'Izin lokasi ditolak, memakai koordinat default outlet.';
          });
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _latCtrl.text = _lat.toStringAsFixed(6);
        _lngCtrl.text = _lng.toStringAsFixed(6);
        _locating = false;
        _status = 'Lokasi berhasil diambil otomatis dari perangkat.';
      });
      _mapCtrl.move(LatLng(_lat, _lng), 16);
    } catch (_) {
      if (mounted) {
        setState(() {
          _locating = false;
          _status = 'GPS tidak tersedia, memakai koordinat default outlet.';
        });
      }
    }
  }

  // Terapkan koordinat yang diketik manual ke peta.
  void _applyManualCoords() {
    final la = double.tryParse(_latCtrl.text.trim().replaceAll(',', '.'));
    final ln = double.tryParse(_lngCtrl.text.trim().replaceAll(',', '.'));
    if (la == null || ln == null) return;
    setState(() {
      _lat = la;
      _lng = ln;
    });
    _mapCtrl.move(LatLng(_lat, _lng), 16);
  }

  // Simpan koordinat ke penyimpanan internal (shared_preferences) lalu lanjut ke dashboard.
  Future<void> _saveAndContinue() async {
    _applyManualCoords();
    setState(() => _saving = true);
    await LocationStorage.saveLoginLocation(
      lat: _lat,
      lng: _lng,
      role: widget.role,
      label: widget.label,
    );
    if (mounted) {
      setState(() => _saving = false);
      widget.onContinue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(_lat, _lng);
    return Scaffold(
      backgroundColor: AdminColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Konfirmasi Lokasi Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  number: 1,
                  title: 'Koordinat Lokasi (Latitude & Longitude)',
                  subtitle: 'Terisi otomatis dari GPS, ketuk peta, atau ubah manual',
                ),
                const SizedBox(height: 10),
                Text(_status, style: const TextStyle(fontSize: 12, color: AdminColors.indigo, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _latCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        decoration: adminInputDecoration('Latitude'),
                        onSubmitted: (_) => _applyManualCoords(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _lngCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        decoration: adminInputDecoration('Longitude'),
                        onSubmitted: (_) => _applyManualCoords(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _locating ? null : _fetchLocation,
                  icon: const Icon(Icons.my_location, size: 18),
                  label: Text(_locating ? 'Mengambil Lokasi...' : 'Ambil Lokasi Otomatis'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AdminCard(
            padding: const EdgeInsets.all(8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 280,
                child: FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(
                    initialCenter: point,
                    initialZoom: 16,
                    onTap: (_, tapped) {
                      setState(() {
                        _lat = tapped.latitude;
                        _lng = tapped.longitude;
                        _latCtrl.text = _lat.toStringAsFixed(6);
                        _lngCtrl.text = _lng.toStringAsFixed(6);
                        _status = 'Pin dipindahkan manual di peta.';
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.kasircuci_mobile',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: point,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_on, color: Colors.red, size: 38),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AdminPrimaryButton(
            label: _saving ? 'Menyimpan...' : 'Simpan Lokasi & Masuk Dashboard',
            onPressed: _saving ? null : _saveAndContinue,
          ),
        ],
      ),
    );
  }
}
