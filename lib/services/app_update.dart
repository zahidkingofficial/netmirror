class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.apkUri,
    required this.releaseNotes,
  });

  final String version;
  final Uri apkUri;
  final String releaseNotes;

  static AppUpdate? fromRelease(
    Map<String, dynamic> release, {
    required String currentVersion,
  }) {
    if (release['draft'] == true || release['prerelease'] == true) {
      return null;
    }

    final tag = release['tag_name'];
    if (tag is! String) return null;
    final releaseVersion = _parseVersion(tag);
    final installedVersion = _parseVersion(currentVersion);
    if (releaseVersion == null ||
        installedVersion == null ||
        _compareVersions(releaseVersion, installedVersion) <= 0) {
      return null;
    }

    final assets = release['assets'];
    if (assets is! List) return null;

    Map<String, dynamic>? selectedAsset;
    for (final preferredName in const [
      'app-release.apk',
      'app-arm64-v8a-release.apk',
      'app-x86_64-release.apk',
    ]) {
      for (final asset in assets) {
        if (asset is Map && asset['name'] == preferredName) {
          selectedAsset = Map<String, dynamic>.from(asset);
          break;
        }
      }
      if (selectedAsset != null) break;
    }

    if (selectedAsset == null) return null;
    final rawUrl = selectedAsset['browser_download_url'];
    if (rawUrl is! String) return null;

    final apkUri = Uri.tryParse(rawUrl);
    if (apkUri == null ||
        apkUri.scheme != 'https' ||
        apkUri.host != 'github.com' ||
        !apkUri.path.contains('/releases/download/')) {
      return null;
    }

    final notes = release['body'];
    return AppUpdate(
      version: releaseVersion.join('.'),
      apkUri: apkUri,
      releaseNotes: notes is String ? notes : '',
    );
  }

  static List<int>? _parseVersion(String value) {
    final withoutPrefix = value.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final numericVersion = withoutPrefix.split('+').first;
    final parts = numericVersion.split('.');
    if (parts.isEmpty ||
        parts.any((part) => !RegExp(r'^\d+$').hasMatch(part))) {
      return null;
    }
    return parts.map(int.parse).toList();
  }

  static int _compareVersions(List<int> left, List<int> right) {
    final length = left.length > right.length ? left.length : right.length;
    for (var i = 0; i < length; i++) {
      final leftPart = i < left.length ? left[i] : 0;
      final rightPart = i < right.length ? right[i] : 0;
      if (leftPart != rightPart) return leftPart.compareTo(rightPart);
    }
    return 0;
  }
}
