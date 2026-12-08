// App Attest for app reports (WHE-291): proves a report comes from a genuine copy of the
// WhereToKite app on a real Apple device, so a script can't fill the day's report ceiling.
//
// The phone makes a fresh Secure Enclave key per report and asks Apple to attest it, with
// SHA-256 of the exact request body as the client data. The Worker checks, with no storage:
//   1. the two certificates chain to Apple's App Attestation root (pinned below);
//   2. the leaf certificate's nonce = SHA-256(authData || SHA-256(body)), so the attestation
//      covers this body and no other;
//   3. the leaf public key hashes to the key id the phone sent;
//   4. authData names this app (team id + bundle id), counter 0, App Attest environment.
// Replaying a captured report gains nothing: same text, so it is dropped as a duplicate.
// Format: https://developer.apple.com/documentation/devicecheck/validating-apps-that-connect-to-your-server

/** Apple App Attestation Root CA (valid to 2045), SHA-256 fingerprint 1CB9823B…62 42 C9 32. */
export const APPLE_APP_ATTEST_ROOT_PEM = `-----BEGIN CERTIFICATE-----
MIICITCCAaegAwIBAgIQC/O+DvHN0uD7jG5yH2IXmDAKBggqhkjOPQQDAzBSMSYw
JAYDVQQDDB1BcHBsZSBBcHAgQXR0ZXN0YXRpb24gUm9vdCBDQTETMBEGA1UECgwK
QXBwbGUgSW5jLjETMBEGA1UECAwKQ2FsaWZvcm5pYTAeFw0yMDAzMTgxODMyNTNa
Fw00NTAzMTUwMDAwMDBaMFIxJjAkBgNVBAMMHUFwcGxlIEFwcCBBdHRlc3RhdGlv
biBSb290IENBMRMwEQYDVQQKDApBcHBsZSBJbmMuMRMwEQYDVQQIDApDYWxpZm9y
bmlhMHYwEAYHKoZIzj0CAQYFK4EEACIDYgAERTHhmLW07ATaFQIEVwTtT4dyctdh
NbJhFs/Ii2FdCgAHGbpphY3+d8qjuDngIN3WVhQUBHAoMeQ/cLiP1sOUtgjqK9au
Yen1mMEvRq9Sk3Jm5X8U62H+xTD3FE9TgS41o0IwQDAPBgNVHRMBAf8EBTADAQH/
MB0GA1UdDgQWBBSskRBTM72+aEH/pwyp5frq5eWKoTAOBgNVHQ8BAf8EBAMCAQYw
CgYIKoZIzj0EAwMDaAAwZQIwQgFGnByvsiVbpTKwSga0kP0e8EeDS4+sQmTvb7vn
53O5+FRXgeLhpJ06ysC5PrOyAjEAp5U4xDgEgllF7En3VcE3iexZZtKeYnpqtijV
oyFraWVIyd/dganmrduC1bmTBGwD
-----END CERTIFICATE-----`;

/** Team id + bundle id of the app (`DEVELOPMENT_TEAM` and `PRODUCT_BUNDLE_IDENTIFIER`). */
export const DEFAULT_APP_ATTEST_APP_ID = "YMM4B4C582.com.benjcvd.wheretokite";

/** Request headers the app sends with a report: the key id and the attestation, base64. */
export const ATTEST_KEY_HEADER = "X-App-Attest-Key";
export const ATTEST_HEADER = "X-App-Attest";

export interface AttestConfig {
  /** "TEAMID.bundle.id". */
  appId: string;
  /** DER of the trusted root (Apple's in production, a test root in tests). */
  rootDer: Uint8Array;
  now: number;
}

export type AttestResult = { status: "verified" } | { status: "missing" } | { status: "invalid"; reason: string };

export class AttestError extends Error {}

const fail = (reason: string): never => {
  throw new AttestError(reason);
};

// MARK: - Entry point

/** Checks the report's attestation headers against its body. Never throws. */
export async function checkReportAttestation(
  headers: Headers,
  body: Uint8Array,
  config: AttestConfig,
): Promise<AttestResult> {
  const keyId = headers.get(ATTEST_KEY_HEADER);
  const attestation = headers.get(ATTEST_HEADER);
  if (!keyId && !attestation) return { status: "missing" };
  try {
    if (!keyId || !attestation) fail("half_headers");
    await verifyAttestation(fromBase64(attestation!), fromBase64(keyId!), body, config);
    return { status: "verified" };
  } catch (e) {
    return { status: "invalid", reason: e instanceof AttestError ? e.message : "malformed" };
  }
}

/** Throws AttestError(reason) unless `attestation` is a valid App Attest object for `clientData`. */
export async function verifyAttestation(
  attestation: Uint8Array,
  keyId: Uint8Array,
  clientData: Uint8Array,
  config: AttestConfig,
): Promise<void> {
  const obj = decodeCbor(attestation);
  if (!(obj instanceof Map)) fail("not_a_map");
  const map = obj as Map<unknown, unknown>;
  if (map.get("fmt") !== "apple-appattest") fail("format");
  const stmt = map.get("attStmt");
  const authData = map.get("authData");
  if (!(stmt instanceof Map) || !(authData instanceof Uint8Array)) fail("structure");
  const x5c = (stmt as Map<unknown, unknown>).get("x5c");
  if (!Array.isArray(x5c) || x5c.length !== 2 || !x5c.every((c) => c instanceof Uint8Array)) fail("x5c");
  const [leafDer, interDer] = x5c as Uint8Array[];

  // 1. Chain: root signs the intermediate, the intermediate signs the leaf. Fixed length 2, so
  // a leaf key (which the app controls) can never act as an issuer.
  const root = parseCertificate(config.rootDer);
  const inter = parseCertificate(interDer);
  const leaf = parseCertificate(leafDer);
  for (const c of [root, inter, leaf]) {
    if (config.now < c.notBefore || config.now > c.notAfter) fail("cert_expired");
  }
  if (!(await verifySignedBy(inter, root))) fail("chain_intermediate");
  if (!(await verifySignedBy(leaf, inter))) fail("chain_leaf");

  // 2. Nonce binds the attestation to this body.
  const clientDataHash = await sha256(clientData);
  const nonce = await sha256(concat(authData as Uint8Array, clientDataHash));
  const certNonce = leaf.extensions.get(NONCE_OID);
  if (!certNonce || !equal(nonceFromExtension(certNonce), nonce)) fail("nonce");

  // 3. Key id = SHA-256 of the leaf's public key (uncompressed point).
  const point = publicKeyPoint(leaf.spki);
  if (!equal(await sha256(point), keyId)) fail("key_id");

  // 4. authData: rpIdHash 32 | flags 1 | counter 4 | aaguid 16 | credIdLen 2 | credId | key.
  const ad = authData as Uint8Array;
  if (ad.length < 55) fail("auth_data");
  if (!equal(ad.subarray(0, 32), await sha256(new TextEncoder().encode(config.appId)))) fail("app_id");
  if (new DataView(ad.buffer, ad.byteOffset + 33, 4).getUint32(0) !== 0) fail("counter");
  const aaguid = ad.subarray(37, 53);
  if (!equal(aaguid, AAGUID_PRODUCTION) && !equal(aaguid, AAGUID_DEVELOPMENT)) fail("environment");
  const credLen = (ad[53] << 8) | ad[54];
  if (!equal(ad.subarray(55, 55 + credLen), keyId)) fail("credential_id");
}

const NONCE_OID = "1.2.840.113635.100.8.2";
const AAGUID_PRODUCTION = new Uint8Array([...new TextEncoder().encode("appattest"), 0, 0, 0, 0, 0, 0, 0]);
const AAGUID_DEVELOPMENT = new TextEncoder().encode("appattestdevelop");

// MARK: - Bytes

export function fromBase64(s: string): Uint8Array {
  let bin: string;
  try {
    bin = atob(s.replace(/-/g, "+").replace(/_/g, "/").replace(/\s/g, ""));
  } catch {
    return fail("base64");
  }
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

export function pemToDer(pem: string): Uint8Array {
  return fromBase64(pem.replace(/-----[^-]+-----/g, ""));
}

async function sha256(data: Uint8Array): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", data));
}

function concat(a: Uint8Array, b: Uint8Array): Uint8Array {
  const out = new Uint8Array(a.length + b.length);
  out.set(a);
  out.set(b, a.length);
  return out;
}

function equal(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a[i] ^ b[i];
  return diff === 0;
}

// MARK: - CBOR (the subset an attestation object uses)

export function decodeCbor(data: Uint8Array): unknown {
  let pos = 0;
  const need = (n: number) => {
    if (pos + n > data.length) fail("cbor_truncated");
  };
  const readLength = (info: number): number => {
    if (info < 24) return info;
    const size = info === 24 ? 1 : info === 25 ? 2 : info === 26 ? 4 : info === 27 ? 8 : fail("cbor_length");
    need(size);
    let n = 0;
    for (let i = 0; i < size; i++) n = n * 256 + data[pos++];
    if (!Number.isSafeInteger(n)) fail("cbor_length");
    return n;
  };
  const item = (depth: number): unknown => {
    if (depth > 16) fail("cbor_depth");
    need(1);
    const head = data[pos++];
    const major = head >> 5;
    const info = head & 31;
    switch (major) {
      case 0: return readLength(info);
      case 1: return -1 - readLength(info);
      case 2: case 3: {
        const n = readLength(info);
        need(n);
        const bytes = data.subarray(pos, pos + n);
        pos += n;
        return major === 2 ? bytes : new TextDecoder().decode(bytes);
      }
      case 4: {
        const n = readLength(info);
        const out: unknown[] = [];
        for (let i = 0; i < n; i++) out.push(item(depth + 1));
        return out;
      }
      case 5: {
        const n = readLength(info);
        const out = new Map<unknown, unknown>();
        for (let i = 0; i < n; i++) out.set(item(depth + 1), item(depth + 1));
        return out;
      }
      case 6: readLength(info); return item(depth + 1);
      default:
        if (info === 20) return false;
        if (info === 21) return true;
        if (info === 22) return null;
        return fail("cbor_type");
    }
  };
  return item(0);
}

// MARK: - DER / X.509 (just what the chain check needs)

interface Tlv {
  tag: number;
  /** Whole element, header included. */
  raw: Uint8Array;
  content: Uint8Array;
}

function readTlv(data: Uint8Array, pos: number): Tlv & { end: number } {
  if (pos + 2 > data.length) fail("der_truncated");
  const tag = data[pos];
  if ((tag & 31) === 31) fail("der_tag");
  let len = data[pos + 1];
  let header = 2;
  if (len & 0x80) {
    const size = len & 0x7f;
    if (size < 1 || size > 3 || pos + 2 + size > data.length) fail("der_length");
    len = 0;
    for (let i = 0; i < size; i++) len = len * 256 + data[pos + 2 + i];
    header += size;
  }
  const end = pos + header + len;
  if (end > data.length) fail("der_truncated");
  return { tag, raw: data.subarray(pos, end), content: data.subarray(pos + header, end), end };
}

function children(data: Uint8Array): Tlv[] {
  const out: Tlv[] = [];
  for (let pos = 0; pos < data.length; ) {
    const t = readTlv(data, pos);
    out.push(t);
    pos = t.end;
  }
  return out;
}

function oid(content: Uint8Array): string {
  const parts = [Math.floor(content[0] / 40), content[0] % 40];
  let n = 0;
  for (let i = 1; i < content.length; i++) {
    n = n * 128 + (content[i] & 0x7f);
    if (!(content[i] & 0x80)) {
      parts.push(n);
      n = 0;
    }
  }
  return parts.join(".");
}

function time(t: Tlv): number {
  const s = new TextDecoder().decode(t.content);
  // UTCTime YYMMDDHHMMSSZ (years 1950-2049) or GeneralizedTime YYYYMMDDHHMMSSZ.
  const m = t.tag === 0x17 ? /^(\d\d)(\d\d)(\d\d)(\d\d)(\d\d)(\d\d)Z$/.exec(s) : /^(\d{4})(\d\d)(\d\d)(\d\d)(\d\d)(\d\d)Z$/.exec(s);
  if (!m) return fail("der_time");
  let year = Number(m[1]);
  if (t.tag === 0x17) year += year < 50 ? 2000 : 1900;
  return Date.UTC(year, Number(m[2]) - 1, Number(m[3]), Number(m[4]), Number(m[5]), Number(m[6]));
}

export interface Certificate {
  tbs: Uint8Array;
  signatureAlgorithm: string;
  /** DER ECDSA-Sig-Value. */
  signature: Uint8Array;
  /** SubjectPublicKeyInfo, whole element (WebCrypto "spki"). */
  spki: Uint8Array;
  notBefore: number;
  notAfter: number;
  /** Extension OID -> extnValue content (the bytes inside the OCTET STRING). */
  extensions: Map<string, Uint8Array>;
}

export function parseCertificate(der: Uint8Array): Certificate {
  const cert = readTlv(der, 0);
  if (cert.tag !== 0x30) fail("der_cert");
  const [tbs, sigAlg, sig] = children(cert.content);
  if (!tbs || !sigAlg || !sig || tbs.tag !== 0x30 || sig.tag !== 0x03) fail("der_cert");
  const fields = children(tbs.content);
  const i = fields[0]?.tag === 0xa0 ? 1 : 0;   // optional [0] version
  // serial, signature, issuer, validity, subject, spki
  const validity = fields[i + 3];
  const spki = fields[i + 5];
  if (!validity || !spki || validity.tag !== 0x30 || spki.tag !== 0x30) fail("der_tbs");
  const [notBefore, notAfter] = children(validity.content);
  const extensions = new Map<string, Uint8Array>();
  const extField = fields.slice(i + 6).find((f) => f.tag === 0xa3);
  if (extField) {
    const [list] = children(extField.content);
    for (const ext of list ? children(list.content) : []) {
      const parts = children(ext.content);
      const value = parts[parts.length - 1];
      if (parts[0]?.tag === 0x06 && value?.tag === 0x04) extensions.set(oid(parts[0].content), value.content);
    }
  }
  return {
    tbs: tbs.raw,
    signatureAlgorithm: oid(children(sigAlg.content)[0]?.content ?? new Uint8Array()),
    signature: sig.content.subarray(1),   // skip the unused-bits byte
    spki: spki.raw,
    notBefore: time(notBefore),
    notAfter: time(notAfter),
    extensions,
  };
}

/** The uncompressed EC point in a SubjectPublicKeyInfo. */
function publicKeyPoint(spki: Uint8Array): Uint8Array {
  const [, bits] = children(readTlv(spki, 0).content);
  if (!bits || bits.tag !== 0x03) fail("spki");
  return bits.content.subarray(1);
}

/** Apple's nonce extension: SEQUENCE { [1] EXPLICIT OCTET STRING nonce }. */
function nonceFromExtension(value: Uint8Array): Uint8Array {
  const [seq] = children(value);
  const [tagged] = seq ? children(seq.content) : [];
  const [octets] = tagged?.tag === 0xa1 ? children(tagged.content) : [];
  if (!octets || octets.tag !== 0x04) return fail("nonce_format");
  return octets.content;
}

const HASHES: Record<string, string> = {
  "1.2.840.10045.4.3.2": "SHA-256",
  "1.2.840.10045.4.3.3": "SHA-384",
};
const CURVES: Record<string, { name: string; size: number }> = {
  "1.2.840.10045.3.1.7": { name: "P-256", size: 32 },
  "1.3.132.0.34": { name: "P-384", size: 48 },
};

async function verifySignedBy(cert: Certificate, issuer: Certificate): Promise<boolean> {
  const hash = HASHES[cert.signatureAlgorithm] ?? fail("sig_algorithm");
  // spki = SEQUENCE { SEQUENCE { ecPublicKey, curve }, BIT STRING }
  const [alg] = children(readTlv(issuer.spki, 0).content);
  const curveOid = alg ? children(alg.content)[1] : undefined;
  const curve = (curveOid && CURVES[oid(curveOid.content)]) ?? fail("curve");
  const key = await crypto.subtle.importKey("spki", issuer.spki, { name: "ECDSA", namedCurve: curve.name }, false, ["verify"]);
  return crypto.subtle.verify({ name: "ECDSA", hash }, key, derToRawSignature(cert.signature, curve.size), cert.tbs);
}

/** DER SEQUENCE { r INTEGER, s INTEGER } -> r || s, each left-padded to the curve size. */
function derToRawSignature(der: Uint8Array, size: number): Uint8Array {
  const [r, s] = children(readTlv(der, 0).content);
  if (!r || !s) fail("signature");
  const out = new Uint8Array(size * 2);
  [r, s].forEach((n, k) => {
    let v = n.content;
    while (v.length > size && v[0] === 0) v = v.subarray(1);
    if (v.length > size) fail("signature");
    out.set(v, k * size + size - v.length);
  });
  return out;
}
