import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models.dart';
import '../services/donor_repository.dart';
import '../theme.dart';

/// Live-style OpenStreetMap view with donor blood-group pins.
class DonorMap extends StatefulWidget {
  final List<Donor> donors;
  final ValueChanged<Donor> onDonorTap;
  const DonorMap({super.key, required this.donors, required this.onDonorTap});

  @override
  State<DonorMap> createState() => _DonorMapState();
}

class _DonorMapState extends State<DonorMap> {
  final _controller = MapController();
  static final _centre =
      LatLng(DonorRepository.centre.lat, DonorRepository.centre.lng);

  void _zoom(double delta) {
    final cam = _controller.camera;
    _controller.move(cam.center, (cam.zoom + delta).clamp(10.0, 18.0));
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 256,
        decoration: BoxDecoration(
          border: Border.all(color: HC.outlineVariant.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _centre,
              initialZoom: 12.5,
              minZoom: 10,
              maxZoom: 18,
              interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.hemova.app',
              ),
              MarkerLayer(markers: [
                // current location
                Marker(
                  point: _centre,
                  width: 40,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: HC.primary.withOpacity(0.2)),
                    alignment: Alignment.center,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                          color: HC.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: const Center(
                          child: CircleAvatar(radius: 3, backgroundColor: Colors.white)),
                    ),
                  ),
                ),
                for (final d in widget.donors)
                  Marker(
                    point: LatLng(d.lat, d.lng),
                    width: 40,
                    height: 52,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => widget.onDonorTap(d),
                      child: Column(children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: d.canContact ? HC.primary : HC.tertiaryContainer,
                                width: 2),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                            ],
                          ),
                          child: Text(d.bloodGroup,
                              style: inter(10, FontWeight.w700,
                                  color: d.canContact ? HC.primary : HC.tertiaryContainer)),
                        ),
                        Container(
                            width: 3,
                            height: 10,
                            color: d.canContact ? HC.primary : HC.tertiaryContainer),
                      ]),
                    ),
                  ),
              ]),
              const RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                showFlutterMapAttribution: false,
                attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
              ),
            ],
          ),
          // tint like the design
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [HC.primaryContainer.withOpacity(0.12), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 28,
            child: Column(children: [
              _MapBtn(Icons.add, () => _zoom(1)),
              const SizedBox(height: 8),
              _MapBtn(Icons.remove, () => _zoom(-1)),
              const SizedBox(height: 8),
              _MapBtn(Icons.my_location, () => _controller.move(_centre, 12.5)),
            ]),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: HC.surface.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: HC.softShadow),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.my_location, size: 14, color: HC.primary),
                const SizedBox(width: 4),
                Text('Koramangala, Bangalore',
                    style: HText.labelSm.copyWith(color: HC.primary)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _MapBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MapBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) => Material(
        color: HC.surface.withOpacity(0.92),
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 40, height: 40, child: Icon(icon, color: HC.onSurface)),
        ),
      );
}
