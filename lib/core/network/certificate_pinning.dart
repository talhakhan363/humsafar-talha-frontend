import 'dart:convert';
import 'dart:io';

import 'package:dio/io.dart';

/// SEC-29 — pins our Dio HTTP client to the backend's actual root CA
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

/// Builds a Dio adapter that only trusts certificate chains rooted at the
/// certificate documented above. Every other request-handling behavior
/// (timeouts, redirects, etc.) is left at Dio/`HttpClient`'s own defaults.
IOHttpClientAdapter buildPinnedHttpClientAdapter() {
  final context = SecurityContext(withTrustedRoots: false);
  if (Platform.isWindows) {
    context.setTrustedCertificatesBytes(
      base64Decode(_pinnedRootCaPkcs12Base64),
      password: _pinnedRootCaPkcs12Password,
    );
  } else {
    context.setTrustedCertificatesBytes(base64Decode(_pinnedRootCaBase64));
  }
  return IOHttpClientAdapter(createHttpClient: () => HttpClient(context: context));
}
