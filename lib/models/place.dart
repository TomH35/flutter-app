import 'package:flutter/painting.dart';
import 'package:uuid/uuid.dart';

import '../services/image_storage.dart';

const uuid = Uuid();

// Geografická poloha miesta a jej textová adresa
class PlaceLocation {
  final double latitude;
  final double longitude;
  final String address;

  const PlaceLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

class Place {
  final String id;
  final String title;

  // Odkaz na uloženú fotografiu: cesta k súboru (mobil/desktop)
  // alebo data URL (web) – pozri services/image_storage.dart.
  final String image;
  final PlaceLocation location;

  // Vytvorí sa raz, aby sa obrázok pri každom prekreslení nenačítaval znova.
  late final ImageProvider imageProvider = storedImageProvider(image);

  // id je voliteľné: pri načítaní z databázy sa zachová pôvodné,
  // pri vytvorení nového miesta sa vygeneruje nové UUID.
  Place({
    String? id,
    required this.title,
    required this.image,
    required this.location,
  }) : id = id ?? uuid.v4();
}
