import 'dart:io';

import 'package:con_surv_viewer/security/user_certificates.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests the Dart-side of the channel. The android-side is replaced, because a test has no certificate-store.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void answerWith(List<Uint8List> certificates) {
    final TestDefaultBinaryMessenger messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(userCertificatesChannel, (MethodCall call) async => certificates);
    addTearDown(() => messenger.setMockMethodCallHandler(userCertificatesChannel, null));
  }

  test('nothing is added if the user installed no certificate', () async {
    answerWith(<Uint8List>[]);

    await expectLater(trustUserCertificates(SecurityContext()), completes);
  });

  test('a certificate which can not be read is reported', () async {
    answerWith(<Uint8List>[Uint8List.fromList(<int>[1, 2, 3])]);

    await expectLater(trustUserCertificates(SecurityContext()), throwsA(isA<TlsException>()));
  });
}
