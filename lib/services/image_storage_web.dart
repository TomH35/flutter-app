import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart' show XFile;

/// Na webe vráti fotografiu zakódovanú ako data URL – uloží sa do SQLite
/// (IndexedDB) spolu s ostatnými údajmi o mieste.
Future<String> storeImage(XFile image, String id) async {
  final bytes = await image.readAsBytes();
  return UriData.fromBytes(
    bytes,
    mimeType: image.mimeType ?? 'image/jpeg',
  ).toString();
}

Future<bool> storedImageExists(String reference) async =>
    reference.startsWith('data:');

Future<void> deleteStoredImage(String reference) async {
  // fotografia je súčasťou záznamu v databáze – nie je čo mazať
}

ImageProvider storedImageProvider(String reference) =>
    MemoryImage(UriData.parse(reference).contentAsBytes());
