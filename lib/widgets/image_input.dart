import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class ImageInput extends StatefulWidget {
  const ImageInput({super.key, required this.onPickImage});

  final void Function(XFile image) onPickImage;

  @override
  State<ImageInput> createState() => _ImageInputState();
}

class _ImageInputState extends State<ImageInput> {
  // náhľad z bajtov funguje rovnako na mobile aj na webe
  Uint8List? _previewBytes;

  Future<void> _takePicture() async {
    final picker = ImagePicker();
    // na webe/desktope bez fotoaparátu prehliadač ponúkne výber súboru
    final pickedImage = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
    );

    // používateľ zavrel fotoaparát bez fotky
    if (pickedImage == null) {
      return;
    }

    final bytes = await pickedImage.readAsBytes();
    if (!mounted) return;

    setState(() {
      _previewBytes = bytes;
    });

    widget.onPickImage(pickedImage);
  }

  @override
  Widget build(BuildContext context) {
    Widget content = TextButton.icon(
      onPressed: _takePicture,
      icon: const Icon(Icons.camera),
      label: const Text('Take Picture'),
    );

    if (_previewBytes != null) {
      // kliknutím na obrázok sa dá odfotiť znova
      content = GestureDetector(
        onTap: _takePicture,
        child: Image.memory(
          _previewBytes!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      );
    }

    return Container(
      height: 250,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(
          width: 1,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: content,
    );
  }
}
