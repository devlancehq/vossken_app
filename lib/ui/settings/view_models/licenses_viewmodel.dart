import 'dart:async';

import 'package:flutter/foundation.dart';

/// The licenses of everything the app is built with, by package.
class LicensesViewModel extends ChangeNotifier {
  LicensesViewModel({Stream<LicenseEntry>? licenses}) {
    unawaited(_load(licenses ?? LicenseRegistry.licenses));
  }

  final _entries = <String, List<LicenseEntry>>{};
  List<String> _packages = const [];
  bool _loaded = false;
  bool _disposed = false;
  String? _openPackage;

  bool get loaded => _loaded;

  /// From A to Z.
  List<String> get packages => _packages;

  /// The package whose licenses are shown next to the list. Only where there
  /// is room for both.
  String? get openPackage => _openPackage;

  void open(String package) {
    _openPackage = package;
    notifyListeners();
  }

  /// The texts of a package's licenses, each as paragraphs.
  List<List<LicenseParagraph>> licensesOf(String package) => [
    for (final entry in _entries[package] ?? const <LicenseEntry>[])
      entry.paragraphs.toList(),
  ];

  Future<void> _load(Stream<LicenseEntry> licenses) async {
    await for (final entry in licenses) {
      if (_disposed) return;
      for (final package in entry.packages) {
        (_entries[package] ??= []).add(entry);
      }
    }
    if (_disposed) return;
    _packages = _entries.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    _openPackage = _packages.firstOrNull;
    _loaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
