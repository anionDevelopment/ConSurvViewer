import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// The channel to the android-side of the app, see "UserCertificatesChannel.kt".
const MethodChannel userCertificatesChannel = MethodChannel('con_surv_viewer/user_certificates');

/// Lets [context] trust the certificate-authorities which the user installed on the device, in addition to the ones
/// it trusts already. Dart reads only the certificate-authorities which are part of android by itself, so without this
/// a server with a certificate of an own certificate-authority (for example of a company) would not be trusted.
Future<void> trustUserCertificates(SecurityContext context) async {
  final List<Uint8List>? certificates = await userCertificatesChannel.invokeListMethod<Uint8List>('getUserCertificates');
  for (final Uint8List certificate in certificates!) {
    context.setTrustedCertificatesBytes(ascii.encode(_toPem(certificate)));
  }
}

String _toPem(Uint8List derCertificate) {
  return '-----BEGIN CERTIFICATE-----\n${base64.encode(derCertificate)}\n-----END CERTIFICATE-----\n';
}
