import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Skopíruje fotografiu do trvalého adresára a vráti cestu k nej.
Future<String> storeImage(XFile image, String id) async {
  final directory = await getApplicationDocumentsDirectory();
  final imagesDir = Directory(path.join(directory.path, 'place_images'));
  await imagesDir.create(recursive: true);

  final extension = path.extension(image.path).toLowerCase();
  final imagePath = path.join(
    imagesDir.path,
    '$id${extension.isEmpty ? '.jpg' : extension}',
  );

  await image.saveTo(imagePath);
  return imagePath;
}

Future<bool> storedImageExists(String reference) => File(reference).exists();

Future<void> deleteStoredImage(String reference) async {
  final file = File(reference);
  if (await file.exists()) {
    await file.delete();
  }
}

ImageProvider storedImageProvider(String reference) =>
    FileImage(File(reference));
