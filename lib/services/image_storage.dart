// Ukladanie fotografií miest – implementácia sa vyberá podľa platformy:
//  * Android/iOS/desktop: súbor v adresári dokumentov aplikácie,
//    v databáze je uložená cesta k nemu,
//  * web (Edge, Chrome…): súborový systém nie je k dispozícii, preto sa
//    fotografia uloží priamo do databázy ako data URL.
export 'image_storage_io.dart'
    if (dart.library.js_interop) 'image_storage_web.dart';
