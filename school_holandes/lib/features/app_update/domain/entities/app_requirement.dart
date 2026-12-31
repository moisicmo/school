class AppRequirement {
  const AppRequirement({required this.minimumVersion, required this.storeUrl});

  final String minimumVersion;
  final String storeUrl;

  bool isOutdated(String version) {
    final required = _parts(minimumVersion);
    final current = _parts(version);

    for (var index = 0; index < required.length; index++) {
      final part = index < current.length ? current[index] : 0;
      if (part != required[index]) return part < required[index];
    }
    return false;
  }

  List<int> _parts(String value) {
    return value.split('+').first.split('.').map(int.parse).toList();
  }
}
