import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ImageStorage {
  ImageStorage({Directory? Function()? documentsDirectory, Uuid? uuid})
    : _documentsDirectory = documentsDirectory,
      _uuid = uuid ?? const Uuid();

  final Directory? Function()? _documentsDirectory;
  final Uuid _uuid;

  Future<Directory> _root() async {
    final override = _documentsDirectory?.call();
    if (override != null) return override;
    return getApplicationDocumentsDirectory();
  }

  Future<Directory> _imagesDir() async {
    final dir = Directory(
      p.join((await _root()).path, ImageConfig.imagesFolder),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies and stores [source], returning a relative path such as `images/id.jpg`.
  Future<String> save(XFile source) async {
    try {
      final images = await _imagesDir();
      final extension = p.extension(source.path).isEmpty
          ? '.jpg'
          : p.extension(source.path);
      final fileName = '${_uuid.v4()}$extension';
      final dest = File(p.join(images.path, fileName));
      await source.saveTo(dest.path);
      final relative = p.join(ImageConfig.imagesFolder, fileName);
      AppLog.info(AppLog.image, 'Saved image $relative');
      return relative;
    } catch (error, stack) {
      AppLog.error(
        AppLog.image,
        'Failed to save image from ${source.path}',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  Future<File?> fileFor(String? relativePath) async {
    if (relativePath == null || relativePath.isEmpty) return null;
    final file = File(p.join((await _root()).path, relativePath));
    if (await file.exists()) return file;
    AppLog.warn(AppLog.image, 'Image missing: $relativePath');
    return null;
  }

  Future<void> delete(String? relativePath) async {
    final file = await fileFor(relativePath);
    if (file == null) return;
    try {
      await file.delete();
      AppLog.info(AppLog.image, 'Deleted image $relativePath');
    } on FileSystemException catch (error, stack) {
      AppLog.error(
        AppLog.image,
        'Failed to delete image $relativePath',
        error: error,
        stackTrace: stack,
      );
    }
  }
}
