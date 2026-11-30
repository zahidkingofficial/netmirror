import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:netmirror/services/app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService instance = AppUpdateService._();
  static const _installChannel = MethodChannel('harryflix.update');
  static final _latestReleaseUri = Uri.https(
    'api.github.com',
    '/repos/zahidkingofficial/netmirror/releases/latest',
  );

  Future<AppUpdate?> checkForUpdate() async {
    if (!Platform.isAndroid) return null;

    final packageInfo = await PackageInfo.fromPlatform();
    final response = await Dio().getUri<String>(
      _latestReleaseUri,
      options: Options(
        responseType: ResponseType.plain,
        validateStatus: (status) => status != null && status < 500,
        headers: const {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'HarryFlix',
        },
        receiveTimeout: const Duration(seconds: 5),
      ),
    );

    if (response.statusCode != 200 || response.data == null) return null;
    final release = jsonDecode(response.data!);
    if (release is! Map<String, dynamic>) return null;

    return AppUpdate.fromRelease(release, currentVersion: packageInfo.version);
  }

  Future<File> downloadUpdate(
    AppUpdate update, {
    void Function(int received, int total)? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('APK updates are available on Android only.');
    }

    final supportDirectory = await getApplicationSupportDirectory();
    final updateDirectory = Directory(p.join(supportDirectory.path, 'updates'));
    await updateDirectory.create(recursive: true);

    final apk = File(
      p.join(updateDirectory.path, 'harry-flix-${update.version}.apk'),
    );

    try {
      final response = await Dio().download(
        update.apkUri.toString(),
        apk.path,
        onReceiveProgress: onProgress,
        options: Options(
          headers: const {'User-Agent': 'HarryFlix'},
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      if (response.statusCode != 200 ||
          !await apk.exists() ||
          await apk.length() == 0) {
        throw StateError('The APK download did not complete.');
      }

      return apk;
    } catch (_) {
      if (await apk.exists()) await apk.delete();
      rethrow;
    }
  }

  Future<String?> installUpdate(File apk) {
    return _installChannel.invokeMethod<String>('installApk', {
      'path': apk.path,
    });
  }
}
