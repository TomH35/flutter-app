import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart' as device_location;

import '../models/place.dart';
import '../screens/map.dart';
import '../services/address_service.dart';

class LocationInput extends StatefulWidget {
  const LocationInput({super.key, required this.onSelectLocation});

  final void Function(PlaceLocation location) onSelectLocation;

  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;
  bool _isGettingLocation = false;

  // Spoločné spracovanie pre GPS aj výber na mape:
  // adresa → PlaceLocation → lokálny stav + callback rodičovi
  Future<void> _saveLocation(double latitude, double longitude) async {
    final address = await resolveAddress(latitude, longitude);
    if (!mounted) return;

    final result = PlaceLocation(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );

    setState(() {
      _pickedLocation = result;
    });

    widget.onSelectLocation(result);
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;
    setState(() => _isGettingLocation = true);

    try {
      final service = device_location.Location();

      var enabled = await service.serviceEnabled();
      if (!enabled) enabled = await service.requestService();
      if (!enabled) throw Exception('Služba polohy je vypnutá.');

      var permission = await service.hasPermission();
      if (permission == device_location.PermissionStatus.denied) {
        permission = await service.requestPermission();
      }
      if (permission != device_location.PermissionStatus.granted &&
          permission != device_location.PermissionStatus.grantedLimited) {
        throw Exception('Prístup k polohe nebol povolený.');
      }

      final coordinates = await service.getLocation();
      await _saveLocation(coordinates.latitude, coordinates.longitude);
    } catch (error) {
      _showError('Polohu sa nepodarilo získať: $error');
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _selectOnMap() async {
    if (_isGettingLocation) return;

    final selected = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (context) => MapScreen(
          location: _pickedLocation,
          isSelecting: true,
        ),
      ),
    );

    // zrušený výber – pôvodná poloha zostáva
    if (!mounted || selected == null) return;

    setState(() => _isGettingLocation = true);
    try {
      await _saveLocation(selected.latitude, selected.longitude);
    } catch (error) {
      _showError('Vybranú polohu sa nepodarilo spracovať: $error');
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _pickedLocation;

    return Column(
      children: [
        Container(
          height: 180,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
          child: selected == null
              ? Text(
                  'No location chosen.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                )
              : ClipRect(
                  // neinteraktívny náhľad – na zmenu treba otvoriť mapu
                  child: IgnorePointer(
                    child: FlutterMap(
                      // kľúč zabezpečí nové vycentrovanie po zmene polohy
                      key: ValueKey('${selected.latitude},${selected.longitude}'),
                      options: MapOptions(
                        initialCenter:
                            LatLng(selected.latitude, selected.longitude),
                        initialZoom: 14,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.none,
                        ),
                      ),
                      children: [
                        osmTileLayer(),
                        locationMarker(
                          LatLng(selected.latitude, selected.longitude),
                          size: 40,
                        ),
                        osmAttribution,
                      ],
                    ),
                  ),
                ),
        ),
        if (selected != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              selected.address,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: _isGettingLocation ? null : _getCurrentLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('Get Current Location'),
            ),
            TextButton.icon(
              onPressed: _isGettingLocation ? null : _selectOnMap,
              icon: const Icon(Icons.map),
              label: const Text('Select on Map'),
            ),
          ],
        ),
        if (_isGettingLocation) const LinearProgressIndicator(),
      ],
    );
  }
}
