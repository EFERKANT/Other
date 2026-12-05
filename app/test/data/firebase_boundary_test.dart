import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Firebase'e özgü paketler yalnız uyarlayıcı klasöründe; başka bir sunucuya
/// taşınırken yalnız bu klasör değişir (KHV-NFR-047, NFR-048).
void main() {
  test('Firebase SDK türleri yalnız lib/data/remote/firebase içinde '
      '(KHV-NFR-048)', () {
    final firebase = RegExp(
      r'''(import|export)\s+['"]package:(cloud_firestore|firebase_[a-z_]+|cloud_functions)/''',
    );
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path
                .replaceAll(r'\', '/')
                .startsWith('lib/data/remote/firebase/') &&
            firebase.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
    // Kuralın kendisi: örnek bir ihlal yakalanır.
    expect(
      firebase.hasMatch(
        "import 'package:cloud_firestore/cloud_firestore.dart';",
      ),
      isTrue,
    );
  });
}
