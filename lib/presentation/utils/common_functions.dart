import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart';

Future<Uint8List> getMarker(String path) async {
  ByteData data = await rootBundle.load(path);
  Codec codec = await instantiateImageCodec(
    data.buffer.asUint8List(),
    targetHeight: 150,
  );
  FrameInfo fi = await codec.getNextFrame();
  return (await fi.image.toByteData(
    format: ImageByteFormat.png,
  ))!.buffer.asUint8List();
}