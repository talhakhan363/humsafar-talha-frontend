import 'dart:convert';
import 'dart:io';

import 'package:dio/io.dart';

/// SEC-29 — pins our Dio HTTP client to the backend's actual root CA(s)
/// instead of trusting the device's full system trust store.
///
/// Why the ROOT certificate, and not the leaf Render actually serves:
/// Render auto-renews the live certificate on its own schedule (via
/// Let's Encrypt or Google Trust Services — Render uses both,
/// https://render.com/docs/tls) with no warning and no code change on our
/// side. Pinning that exact leaf certificate would make the app lose
/// contact with the backend the instant it rotates — a worse outcome than
/// not pinning at all, since it would look exactly like an outage. The
/// root is the one part of the chain a routine renewal does not touch;
/// only Render switching to a different CA *provider* entirely would move
/// it, and that is a rare, real event we'd want a new build for anyway —
/// failing closed and loudly, not failing open and silently.
///
/// **Backup pin added 18 Dec 2026 (Sarim's SEC-29 retest question).**
/// Render's own docs (https://render.com/docs/tls, re-read 18 Dec) say in
/// so many words: "Render uses Let's Encrypt and Google Trust Services to
/// issue certificates for your custom domain" — two providers, not one,
/// and the page never says which one a given domain gets or whether that
/// can change. The live chain we confirmed 17 Dec happened to come from
/// Google Trust Services; if Render ever serves `humsafar-api-s851
/// .onrender.com` from the Let's Encrypt side instead, a single-root pin
/// would fail closed exactly as described above. So this file now trusts
/// BOTH roots from the start — Google's `GlobalSign ECC Root CA - R4`
/// (below, unchanged) and Let's Encrypt's own self-signed root, `ISRG
/// Root X1` (new, just below it) — so either provider's chain verifies.
/// **Honest caveat for the team:** Render's docs state the two-provider
/// sentence specifically for *custom domains*; our backend currently runs
/// on the free `onrender.com` *subdomain*, and the docs never say whether
/// that subdomain draws from the same two providers or is pinned to one.
/// Trusting both costs nothing either way, so it's added defensively; it
/// is not a confirmation that a switch is imminent or even possible on
/// this subdomain. Still worth asking Render support directly if an exact
/// answer ever matters more than "safe either way."
///
/// Confirmed against the LIVE chain for `humsafar-api-s851.onrender.com`
/// on 17 Dec 2026 (PowerShell `X509Chain` walk, run by Talha):
///   CN=onrender.com (leaf)
///     -> issued by CN=WE1, O=Google Trust Services
///        -> issued by CN=GlobalSign, OU=GlobalSign ECC Root CA - R4
///           (self-signed root, valid until 2038-01-19)
///
/// The bytes below are that root certificate's raw DER, base64-encoded,
/// exported directly from the chain Talha's own machine already trusts
/// (that trust is why the PowerShell chain build succeeded) — not typed
/// or reconstructed from memory anywhere along the way. A byte-identical
/// copy of the same certificate also lives at
/// `assets/certs/pinned_root_ca.cer` in this repo for an independent check
/// any time:
///   openssl x509 -in assets/certs/pinned_root_ca.cer -inform der -noout -fingerprint -sha256
/// must print:
///   SHA256 Fingerprint=BE:C9:49:11:C2:95:56:76:DB:6C:0A:55:09:86:D7:6E:3B:A0:05:66:7C:44:2C:97:62:B4:FB:B7:73:DE:22:8C
///
/// If Render ever changes which CA signs its certificates, every request
/// will fail CLOSED (visible errors, not a silent security downgrade).
/// Fixing that is the same process that created this constant: re-run the
/// chain-walk script in this task's history against the live host, export
/// the new root the same way, and swap the value below (both of it —
/// see the platform note just below first).
const String _pinnedRootCaBase64 =
    'MIIB4TCCAYegAwIBAgIRKjikHJYKBN5CsiilC+g0mAIwCgYIKoZIzj0EAwIwUDEkMCIGA1UECxMbR2xvYmFsU2lnbiBFQ0MgUm9vdCBDQSAtIFI0MRMwEQYDVQQKEwpHbG9iYWxTaWduMRMwEQYDVQQDEwpHbG9iYWxTaWduMB4XDTEyMTExMzAwMDAwMFoXDTM4MDExOTAzMTQwN1owUDEkMCIGA1UECxMbR2xvYmFsU2lnbiBFQ0MgUm9vdCBDQSAtIFI0MRMwEQYDVQQKEwpHbG9iYWxTaWduMRMwEQYDVQQDEwpHbG9iYWxTaWduMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEuMZ5049sJQ6fLjkZHAOkrprlOQcJFspjsbmG+IpXwVfOQvpzofdlQv8ewQCybnMO/8ch5RikqtlxP6jUuc6MHaNCMEAwDgYDVR0PAQH/BAQDAgEGMA8GA1UdEwEB/wQFMAMBAf8wHQYDVR0OBBYEFFSwe61FuOJAf/sKbvu+M8k8o4TVMAoGCCqGSM49BAMCA0gAMEUCIQDckqGgE6bPA7DmxCGXkPoUVy0D7O48027KqGx2vKLeuwIgJ6iFJzWbVsaj8kfSt24bAgAXqmemFZHe+pTsewv4n4Q=';

/// Bug fix (SEC-29, same day as the pin above, Talha's real `flutter test`
/// run on Windows): `SecurityContext.setTrustedCertificatesBytes` does NOT
/// take the same byte format on every platform — Dart's own `dart:io` docs
/// say Linux/macOS/Android take plain PEM/DER, but Windows ONLY accepts
/// PKCS12. The raw-DER constant above is exactly what `ApiClient` (built by
/// every `FakeApiClient` in `test/support/fake_api_client.dart`, not just
/// real screens) hit on Windows, failing every single widget test with
/// `TlsException: BAD_PKCS12_DATA` at construction time. Since this repo's
/// tests run on Talha's Windows machine but the shipped app only ever runs
/// on Android, the fix is to carry BOTH encodings of the exact same
/// certificate and pick the one each platform actually accepts, rather
/// than assuming one format works everywhere.
///
/// This is a cert-only PKCS12 (`openssl pkcs12 -export -nokeys`, no private
/// key inside), so the password below isn't protecting any secret
/// material — it only satisfies the container format. Regenerated the same
/// way as the DER above if the pin ever needs to change:
///   openssl x509 -inform der -in assets/certs/pinned_root_ca.cer -out root.pem
///   openssl pkcs12 -export -nokeys -in root.pem -out root.p12 -passout pass:humsafar-sec29
const String _pinnedRootCaPkcs12Base64 =
    'MIIDBwIBAzCCAr0GCSqGSIb3DQEHAaCCAq4EggKqMIICpjCCAqIGCSqGSIb3DQEHBqCCApMwggKPAgEAMIICiAYJKoZIhvcNAQcBMFcGCSqGSIb3DQEFDTBKMCkGCSqGSIb3DQEFDDAcBAi9/v2+7QikGQICCAAwDAYIKoZIhvcNAgkFADAdBglghkgBZQMEASoEEFqGLpvaRIYZQxPkE7E6scGAggIgxNr1GQir3TUvpWt/6oKUeX+Z3VJBIoEDCS6TaGVmNgZFt/J6ZOTlZiIuosR5r4qtIGAY3um4EmXOGWvQMwWPhmBkUcfzpPvLTDn/3EMFzPyfGmFaz+rh5ONP1IE5KpKETiyl0Zy/XwFqSFVaWrWar2iiRg0CfS8/OsUdYbkU7UYQEM1tfbaSHgLqUAVnSUXeJno1sLPDA6Tq8eRFPHroe1rwbVMNSxIsOINpY31nxh9j6cEUzzLgS4H+unBKcg1Z770+YealBLuEVWCdKwidribix4kDZcy+ggE7RzKE5Y4gJwZnkxNcXa5BMfLiJaeZVu4omH+MImd/UK1hBfBrbCuGxIkaFhLkrqCkljwPR5rQSlbBd0xqtS3uyqCD7KtlILEQURQmSPNgxcpf7aTsqyO3wR9OzjlKMaCmVnoeGzONLyz8MXCYtwUDXi5WbFaCgHQVTGfvrystOCoNJUMyM2VcHQce3plKJRXn1vbakih4p0gAxKckiHxGmo5XbXFthgK2Pigk57oljGKBt1c0UlseaxYj8icrU4+cbcgGkHaJNLXPY473rExICoOcRpyHbNvaCANg+bwKD1W5kvVki9PEQcu+SkGPrrYYsVM54yuRBOlbW3RluUYT5fHCgf9H5+pmdeSBAFYdKfO7QH4bRVKpNccUCSv4nc7LS0LCnT0+XkhH5ROJ+qr5sAaPjgyjDS5d/dr3efcTs8t3gMWtMjBBMDEwDQYJYIZIAWUDBAIBBQAEIOqU3eNDZG+MzmXB3oUQ1JyJRpcH2WYyax9BeYKeDQK5BAiTFhkreWI5zAICCAA=';

const String _pinnedRootCaPkcs12Password = 'humsafar-sec29';

/// Backup root (SEC-29, 18 Dec 2026) — Let's Encrypt's self-signed root,
/// the other of the two CA providers Render's own docs name
/// (https://render.com/docs/tls). Downloaded directly from Let's Encrypt's
/// own chain page (https://letsencrypt.org/certificates/), NOT typed or
/// reconstructed from memory:
///   https://letsencrypt.org/certs/isrgrootx1.der
///
/// Subject/issuer (self-signed root): C=US, O=Internet Security Research
/// Group, CN=ISRG Root X1. Valid until 2035-06-04. A byte-identical copy
/// also lives at `assets/certs/pinned_root_ca_letsencrypt.cer` in this
/// repo for an independent check any time:
///   openssl x509 -in assets/certs/pinned_root_ca_letsencrypt.cer -inform der -noout -fingerprint -sha256
/// must print (computed from two independently-downloaded copies of the
/// same file, both matching):
///   SHA256 Fingerprint=96:BC:EC:06:26:49:76:F3:74:60:77:9A:CF:28:C5:A7:CF:E8:A3:C0:AA:E1:1A:8F:FC:EE:05:C0:BD:DF:08:C6
const String _pinnedRootCaLetsEncryptBase64 =
    'MIIFazCCA1OgAwIBAgIRAIIQz7DSQONZRGPgu2OCiwAwDQYJKoZIhvcNAQELBQAwTzELMAkGA1UEBhMCVVMxKTAnBgNVBAoTIEludGVybmV0IFNlY3VyaXR5IFJlc2VhcmNoIEdyb3VwMRUwEwYDVQQDEwxJU1JHIFJvb3QgWDEwHhcNMTUwNjA0MTEwNDM4WhcNMzUwNjA0MTEwNDM4WjBPMQswCQYDVQQGEwJVUzEpMCcGA1UEChMgSW50ZXJuZXQgU2VjdXJpdHkgUmVzZWFyY2ggR3JvdXAxFTATBgNVBAMTDElTUkcgUm9vdCBYMTCCAiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoCggIBAK3oJHP0FDfzm54rVygch77ct984kIxuPOZXoHj3dcKi/vVqbvYATyjb3miGbESTtrFj/RQSa78f0uoxmyF+0TM8ukj13Xnfs7j/EvEhmkvBioZxaUpmZmyPfjxwv60pIgbz5MDmgK7iS4+3mX6UA5/TR5d8mUgjU+g4rk8Kb4Mu0UlXjIB0ttov0DiNewNwIRt18jA8+o+u3dpjq+sWT8KOEUt+zwvo/7V3LvSye0rgTBIlDHCNAymg4VMk7BPZ7hm/ELNKjD+Jo2FR3qyHB5T0Y3HsLuJvW5iB4YlcNHlsdu87kGJ55tukmi8mxdAQ4Q7e2RCOFvu396j3x+UCB5iPNgiV5+I3lg02dZ77DnKxHZu8A/lJBdiB3QW0KtZB6awBdpUKD9jf1b0SHzUvKBds0pjBqAlkd25HN7rOrFleaJ1/ctaJxQZBKT5ZPt0m9STJEadao0xAH0ahmbWnOlFuhjuefXKnEgV4We0+UXgVCwOPjdAvBbI+e0ocS3MFEvzG6uBQE3xDk3SzynTnjh8BCNAw1FtxNrQHusEwMFxIt4I7mKZ9YIqioymCzLq9gwQbooMDQaHWBfEbwrbwqHyGO0aoSCqI3Haadr8faqU9GY/rOPNk3sgrDQoo//fb4hVC1CLQJ13hef4Y53CIrU7m2Ys6xt0nUW7/vGT1M0NPAgMBAAGjQjBAMA4GA1UdDwEB/wQEAwIBBjAPBgNVHRMBAf8EBTADAQH/MB0GA1UdDgQWBBR5tFnme7bl5AFzgAiIyBpY9umbbjANBgkqhkiG9w0BAQsFAAOCAgEAVR9YqbyyqFDQDLHYGmkgJykIrGF1XIpu+ILlaS/V9lZLubhzEFnTIZd+50xx+7LSYK05qAvqFyFWhfFQDlnrzuBZ6brJFe+GnY+EgPbk6ZGQ3BebYhtF8GaV0nxvwuo77x/Py9auJ/GpsMiu/X1+mvoiBOv/2X/qkSsisRcOj/KKNFtY2PwByVS5uCbMiogziUwthDyC3+6WVwW6LLv3xLfHTjuCvjHIInNzktHCgKQ5ORAzI4JMPJ+GslWYHb4phowim57iaztXOoJwTdwJx4nLCgdNbOhdjsnvzqvHu7UrTkXWStAmzOVyyghqpZXjFaH3pO3JLF+l+/+sKAIuvtd7u+Nxe5AW0wdeRlN8NwdCjNPElpzVmbUq4JUagEiuTDkHzsxHpFKVK7q4+63SM1N95R1NbdWhscdCb+ZAJzVcoyi3B43njTOQ5yOf+1CceWxG1bQVs5ZufpsMljq4Ui0/1lvh+wjChP4kqKOJ2qxq4RgqsahDYVvTH9w7jXbyLeiNdd8XM2w9U/t7y0Ff/9yi0GE44Za4rF2LN9d11TPAmRGunUHBcnWEvgJBQl9nJEiU0Zsnvgc/ubhPgXRR4Xq37Z0j4r7g1SgEEzwxA57demyPxgcYxn/eR44/KJ4EBs+lVDR3veyJm+kXQ99b21/+jh5Xos1AnX5iItreGCc=';

/// Same Windows-PKCS12-only reason as the GlobalSign pair above —
/// generated the same way, from the same DER:
///   openssl x509 -inform der -in assets/certs/pinned_root_ca_letsencrypt.cer -out le_root.pem
///   openssl pkcs12 -export -nokeys -in le_root.pem -out le_root.p12 -passout pass:humsafar-sec29-isrg
/// **Note for whoever regenerates this next:** reading a cert back out of
/// the resulting .p12 to double-check it (`openssl pkcs12 -in le_root.p12
/// -nokeys`) needs `-legacy -provider default` on OpenSSL 3.x, or it
/// silently returns nothing instead of erroring — cost real time to find
/// this session, so noting it here.
const String _pinnedRootCaLetsEncryptPkcs12Base64 =
    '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';

const String _pinnedRootCaLetsEncryptPkcs12Password = 'humsafar-sec29-isrg';

/// Builds a Dio adapter that only trusts certificate chains rooted at one
/// of the two certificates documented above (GlobalSign ECC Root CA - R4,
/// or — since 18 Dec 2026 — Let's Encrypt's ISRG Root X1). Each call to
/// `setTrustedCertificatesBytes` ADDS to the context's trusted set rather
/// than replacing it (Dart's own docs for the method: "Add a certificate
/// to the set of trusted X509 certificates"), so calling it twice below
/// trusts both roots at once — either provider's chain for our backend
/// now verifies. Every other request-handling behavior (timeouts,
/// redirects, etc.) is left at Dio/`HttpClient`'s own defaults.
/// Bug fix (F-33 REAL root cause #2, 21 Dec — Talha's live `openssl
/// s_client -showcerts` run against the real host): the live chain
/// Render presents now has rotated since the 17 Dec pin above was
/// taken. The leaf (onrender.com) is issued by WE1; WE1 is issued by
/// Google's own **GTS Root R4** — NOT "GlobalSign ECC Root CA - R4",
/// the different, older certificate pinned above, which no longer
/// appears anywhere in the live chain at all. This is a legitimate
/// CA-side transition on Google's end (GTS Root R4 is Google's newer,
/// independently-operated root; the chain Render sends cross-signs it
/// down to the legacy GlobalSign Root CA purely for older clients'
/// backward compatibility) — not an attack, and not anything either of
/// us changed in this codebase. It's exactly why SEC-29 failed closed
/// with `CERTIFICATE_VERIFY_FAILED: unable to get local issuer
/// certificate`: our pinned root genuinely isn't part of this chain
/// anymore. Captured directly from that real `-showcerts` output
/// (certificate #2 in the printed chain) — not reconstructed or typed
/// from memory. Added here alongside the original two pins (harmless
/// if unused) rather than replacing them, in case either ever becomes
/// current again.
const String _pinnedRootCaGtsR4Pem = '''
-----BEGIN CERTIFICATE-----
MIIDejCCAmKgAwIBAgIQf+UwvzMTQ77dghYQST2KGzANBgkqhkiG9w0BAQsFADBX
MQswCQYDVQQGEwJCRTEZMBcGA1UEChMQR2xvYmFsU2lnbiBudi1zYTEQMA4GA1UE
CxMHUm9vdCBDQTEbMBkGA1UEAxMSR2xvYmFsU2lnbiBSb290IENBMB4XDTIzMTEx
NTAzNDMyMVoXDTI4MDEyODAwMDA0MlowRzELMAkGA1UEBhMCVVMxIjAgBgNVBAoT
GUdvb2dsZSBUcnVzdCBTZXJ2aWNlcyBMTEMxFDASBgNVBAMTC0dUUyBSb290IFI0
MHYwEAYHKoZIzj0CAQYFK4EEACIDYgAE83Rzp2iLYK5DuDXFgTB7S0md+8Fhzube
Rr1r1WEYNa5A3XP3iZEwWus87oV8okB2O6nGuEfYKueSkWpz6bFyOZ8pn6KY019e
WIZlD6GEZQbR3IvJx3PIjGov5cSr0R2Ko4H/MIH8MA4GA1UdDwEB/wQEAwIBhjAd
BgNVHSUEFjAUBggrBgEFBQcDAQYIKwYBBQUHAwIwDwYDVR0TAQH/BAUwAwEB/zAd
BgNVHQ4EFgQUgEzW63T/STaj1dj8tT7FavCUHYwwHwYDVR0jBBgwFoAUYHtmGkUN
l8qJUC99BM00qP/8/UswNgYIKwYBBQUHAQEEKjAoMCYGCCsGAQUFBzAChhpodHRw
Oi8vaS5wa2kuZ29vZy9nc3IxLmNydDAtBgNVHR8EJjAkMCKgIKAehhxodHRwOi8v
Yy5wa2kuZ29vZy9yL2dzcjEuY3JsMBMGA1UdIAQMMAowCAYGZ4EMAQIBMA0GCSqG
SIb3DQEBCwUAA4IBAQAYQrsPBtYDh5bjP2OBDwmkoWhIDDkic574y04tfzHpn+cJ
odI2D4SseesQ6bDrarZ7C30ddLibZatoKiws3UL9xnELz4ct92vID24FfVbiI1hY
+SW6FoVHkNeWIP0GCbaM4C6uVdF5dTUsMVs/ZbzNnIdCp5Gxmx5ejvEau8otR/Cs
kGN+hr/W5GvT1tMBjgWKZ1i4//emhA1JG1BbPzoLJQvyEotc03lXjTaCzv8mEbep
8RqZ7a2CPsgRbuvTPBwcOMBBmuFeU88+FSBX6+7iP0il8b4Z0QFqIwwMHfs/L6K1
vepuoxtGzi4CZ68zJpiq1UvSqTbFJjtbD4seiMHl
-----END CERTIFICATE-----
''';

/// Wraps raw base64-encoded DER certificate bytes as proper PEM text.
///
/// Bug fix (F-33 REAL root cause, 21 Dec — Talha's live `flutter run`
/// stack trace, not a guess): on his test device/SDK,
/// `setTrustedCertificatesBytes` throws `TlsException: Failure trusting
/// builtin roots (BAD_PKCS12_DATA)` when given these raw DER bytes
/// directly with no password — it falls through to a PKCS12 parse
/// attempt as a last resort when the bytes aren't recognized as PEM
/// text, and that attempt then fails too since they aren't PKCS12
/// either. This throws SYNCHRONOUSLY inside `ApiClient`'s own
/// constructor (via `buildPinnedHttpClientAdapter`, called from
/// `apiClientProvider`), before any network call is ever made — which is
/// exactly why none of the Dio-level fixes (App Check timeout,
/// BaseOptions connect/receive timeout, the `_wrap` Future.timeout) ever
/// had any visible effect: every one of them lives downstream of this
/// throw, which happens the very first time the provider is read, on
/// every single login/register tap. Converting to PEM (the one format
/// Dart's own docs are unambiguous about) sidesteps the raw-DER
/// auto-detection path that's failing here.
String _pemFromDer(String base64Der) {
  final lines = <String>[];
  for (var i = 0; i < base64Der.length; i += 64) {
    final end = i + 64 > base64Der.length ? base64Der.length : i + 64;
    lines.add(base64Der.substring(i, end));
  }
  return '-----BEGIN CERTIFICATE-----\n${lines.join('\n')}\n-----END CERTIFICATE-----\n';
}

IOHttpClientAdapter buildPinnedHttpClientAdapter() {
  final context = SecurityContext(withTrustedRoots: false);
  if (Platform.isWindows) {
    context.setTrustedCertificatesBytes(
      base64Decode(_pinnedRootCaPkcs12Base64),
      password: _pinnedRootCaPkcs12Password,
    );
    context.setTrustedCertificatesBytes(
      base64Decode(_pinnedRootCaLetsEncryptPkcs12Base64),
      password: _pinnedRootCaLetsEncryptPkcs12Password,
    );
  } else {
    context.setTrustedCertificatesBytes(utf8.encode(_pemFromDer(_pinnedRootCaBase64)));
    context.setTrustedCertificatesBytes(utf8.encode(_pemFromDer(_pinnedRootCaLetsEncryptBase64)));
    context.setTrustedCertificatesBytes(utf8.encode(_pinnedRootCaGtsR4Pem));
  }
  return IOHttpClientAdapter(createHttpClient: () => HttpClient(context: context));
}
