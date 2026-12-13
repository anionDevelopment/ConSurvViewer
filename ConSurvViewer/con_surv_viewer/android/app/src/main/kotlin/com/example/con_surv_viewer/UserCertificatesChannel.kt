package com.example.con_surv_viewer

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore

/**
 * Gives the app the certificate-authorities which the user installed on the device. Dart only trusts the ones which
 * are part of android by itself (see lib/security/user_certificates.dart, which uses this channel).
 */
object UserCertificatesChannel {
    private const val CHANNEL_NAME = "con_surv_viewer/user_certificates"

    /** The prefix of the aliases of the certificates which the user installed, in the keystore of android. */
    private const val USER_ALIAS_PREFIX = "user:"

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            if (call.method == "getUserCertificates") {
                result.success(readUserCertificates())
            } else {
                result.notImplemented()
            }
        }
    }

    /** Returns the certificates in the DER-format. */
    private fun readUserCertificates(): List<ByteArray> {
        val keyStore = KeyStore.getInstance("AndroidCAStore")
        keyStore.load(null)
        return keyStore.aliases().toList()
            .filter { it.startsWith(USER_ALIAS_PREFIX) }
            .map { keyStore.getCertificate(it).encoded }
    }
}
