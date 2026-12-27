import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const maxFileBytes = 10 * 1024 * 1024;
const allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

enum FileCheck { ok, badType, tooBig }

// FR-22: PDF, JPEG or PNG only, up to 10 MB.
FileCheck checkFile(String name, int bytes) {
  final ext = p.extension(name).replaceFirst('.', '').toLowerCase();
  if (!allowedExtensions.contains(ext)) return FileCheck.badType;
  if (bytes > maxFileBytes) return FileCheck.tooBig;
  return FileCheck.ok;
}

bool isImageName(String name) {
  final ext = p.extension(name).toLowerCase();
  return ext == '.jpg' || ext == '.jpeg' || ext == '.png';
}

// FR-34: compress images on the phone to about 1 MB while keeping them readable.
// Returns the original file for PDFs or images that are already small.
Future<File> compressIfImage(File file) async {
  if (!isImageName(file.path)) return file;
  if (await file.length() <= 1024 * 1024) return file;

  final dir = await getTemporaryDirectory();
  var quality = 85;
  File? result;
  while (quality >= 45) {
    final target = p.join(dir.path, '${DateTime.now().microsecondsSinceEpoch}.jpg');
    final out = await FlutterImageCompress.compressAndGetFile(
      file.path,
      target,
      quality: quality,
      minWidth: 1600,
      minHeight: 1600,
      format: CompressFormat.jpeg,
    );
    if (out == null) break;
    result = File(out.path);
    if (await result.length() <= 1024 * 1024) break;
    quality -= 15;
  }
  return result ?? file;
}
