import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

enum FileType { png, jpg }

Future<File> savePngImageDataToFile(
  Uint8List pngImageData,
  fileBaseName, {
  FileType fileType = FileType.jpg,
}) async {
  final appDocumentsDir = await getApplicationDocumentsDirectory();
  Uint8List imageData;
  File file;
  if (fileType == FileType.jpg) {
    imageData = img.encodeJpg(img.decodeImage(pngImageData)!);
    file = File('${appDocumentsDir.path}/$fileBaseName.jpg');
  } else {
    imageData = pngImageData;
    file = File('${appDocumentsDir.path}/$fileBaseName.png');
  }
  await file.writeAsBytes(imageData);
  return file;
}

Future<File> saveInvisibleWidgeteToFile(
  BuildContext context,
  Widget invisibleWidget,
  String fileName,
) async {
  final controller = ScreenshotController();

  /// Use the given context, or will cause the logo to be blurred
  final pngImageData = await controller.captureFromWidget(
    invisibleWidget,
    context: context,
  );
  final file = await savePngImageDataToFile(pngImageData, fileName);
  return file;
}

Future<void> saveFileToAlbum(BuildContext context, File file) async {
  await Gal.putImage(file.path);
}

Future<void> shareFile(BuildContext context, File file, {String? text}) async {
  final params = ShareParams(text: text, files: [XFile(file.path)]);
  await SharePlus.instance.share(params);
}
