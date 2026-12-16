import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';

// Identifikátor aplikácie pre server dlaždíc OpenStreetMap.
// Mal by zodpovedať applicationId vašej aplikácie.
const kUserAgentPackageName = 'sk.ukf.favorite_places';

// Predvolený stred mapy (Nitra), ak nie je zadaná poloha
const kDefaultCenter = LatLng(48.3064, 18.0764);

// Spoločné vrstvy mapy – používajú ich MapScreen, PlaceDetailScreen
// aj náhľad v LocationInput.
TileLayer osmTileLayer() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: kUserAgentPackageName,
    );

MarkerLayer locationMarker(LatLng point, {double size = 44}) => MarkerLayer(
      markers: [
        Marker(
          point: point,
          width: size + 4,
          height: size + 4,
          child: Icon(
            Icons.location_pin,
            color: Colors.redAccent,
            size: size,
          ),
        ),
      ],
    );

final osmAttribution = ExpandableAttributionLayer(
  expandedBuilder: (context) => const Text('© OpenStreetMap contributors'),
);

// Dva režimy: zobrazenie uloženej polohy (isSelecting: false)
// a výber novej polohy dotykom (isSelecting: true).
class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.location,
    this.isSelecting = false,
  });

  final PlaceLocation? location;
  final bool isSelecting;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _pickedLocation;

  @override
  Widget build(BuildContext context) {
    final initialCenter = widget.location == null
        ? kDefaultCenter
        : LatLng(widget.location!.latitude, widget.location!.longitude);

    final markerPosition =
        _pickedLocation ?? (widget.location == null ? null : initialCenter);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isSelecting ? 'Select a Location' : 'Your Location',
        ),
        actions: [
          if (widget.isSelecting)
            IconButton(
              tooltip: 'Confirm location',
              onPressed: _pickedLocation == null
                  ? null
                  : () => Navigator.of(context).pop<LatLng>(_pickedLocation),
              icon: const Icon(Icons.check),
            ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: 14,
              onTap: widget.isSelecting
                  ? (tapPosition, position) {
                      setState(() {
                        _pickedLocation = position;
                      });
                    }
                  : null,
            ),
            children: [
              osmTileLayer(),
              if (markerPosition != null) locationMarker(markerPosition),
              osmAttribution,
            ],
          ),
          // nápoveda v režime výberu, kým nie je vybraný bod
          if (widget.isSelecting && _pickedLocation == null)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Tap the map to choose a location, then confirm with ✓.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
