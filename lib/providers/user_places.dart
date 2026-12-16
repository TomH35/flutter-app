import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:sqflite/sqflite.dart';

import '../models/place.dart';
import '../services/image_storage.dart';
import '../services/place_database.dart';

class UserPlacesNotifier extends Notifier<List<Place>> {
  @override
  List<Place> build() {
    return [];
  }

  // Uloží fotografiu (súbor na zariadení / data URL na webe), zapíše miesto
  // do SQLite a až potom aktualizuje stav.
  Future<void> addPlace(
    String title,
    XFile image,
    PlaceLocation location,
  ) async {
    final newId = uuid.v4();
    final storedImage = await storeImage(image, newId);

    final place = Place(
      id: newId,
      title: title,
      image: storedImage,
      location: location,
    );

    try {
      final db = await PlaceDatabase.database;
      await db.insert(
        'user_places',
        {
          'id': place.id,
          'title': place.title,
          'image': storedImage,
          'lat': location.latitude,
          'lng': location.longitude,
          'address': location.address,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error) {
      // zápis zlyhal – odstránime uloženú fotografiu
      await deleteStoredImage(storedImage);
      rethrow;
    }

    state = [place, ...state];
  }

  // Obnoví uložené miesta z databázy (pri spustení aplikácie).
  Future<void> loadPlaces() async {
    final db = await PlaceDatabase.database;
    final rows = await db.query('user_places', orderBy: 'rowid DESC');

    final loaded = <Place>[];

    for (final row in rows) {
      final image = row['image'] as String;

      // záznam s chýbajúcou fotografiou preskočíme
      if (!await storedImageExists(image)) {
        continue;
      }

      loaded.add(
        Place(
          id: row['id'] as String,
          title: row['title'] as String,
          image: image,
          location: PlaceLocation(
            latitude: (row['lat'] as num).toDouble(),
            longitude: (row['lng'] as num).toDouble(),
            address: row['address'] as String,
          ),
        ),
      );
    }

    state = loaded;
  }
}

final userPlacesProvider =
    NotifierProvider<UserPlacesNotifier, List<Place>>(
  UserPlacesNotifier.new,
);
