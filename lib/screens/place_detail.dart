import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import 'map.dart';

class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final location = place.location;
    final coordinates = LatLng(location.latitude, location.longitude);
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: Text(place.title)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image(
              image: place.imageProvider,
              width: double.infinity,
              height: 280,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                location.address,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(color: textColor),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'GPS: ${location.latitude.toStringAsFixed(5)}, '
              '${location.longitude.toStringAsFixed(5)}',
              style: TextStyle(color: textColor),
            ),
            const SizedBox(height: 18),
            // náhľad mapy – kliknutím sa otvorí celá mapa
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => MapScreen(
                        location: location,
                        isSelecting: false,
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  height: 210,
                  width: double.infinity,
                  child: IgnorePointer(
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: coordinates,
                        initialZoom: 14,
                      ),
                      children: [
                        osmTileLayer(),
                        locationMarker(coordinates),
                        osmAttribution,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Tap the map to view location',
                style: TextStyle(color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
