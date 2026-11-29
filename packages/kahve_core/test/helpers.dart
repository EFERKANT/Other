import 'dart:convert';
import 'dart:io';

import 'package:kahve_core/kahve_core.dart';

/// Uygulamaya gömülü içerik paketini okur; testler gerçek içerikle çalışır.
ContentBundle loadBundle() => ContentBundle.fromJson(loadBundleJson());

/// Gömülü içerik paketinin ham JSON'u.
Map<String, Object?> loadBundleJson() {
  final file = File('../../app/assets/content/bundle.json');
  return (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
}

Recipe recipeOf(ContentBundle b, BrewMethod m) =>
    b.recipes.firstWhere((r) => r.method == m);
