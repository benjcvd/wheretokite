import { beforeAll, describe, expect, it, vi } from "vitest";
import {
  APPLE_APP_ATTEST_ROOT_PEM,
  ATTEST_HEADER,
  ATTEST_KEY_HEADER,
  type AttestConfig,
  checkReportAttestation,
  parseCertificate,
  pemToDer,
} from "../src/attest";
import { UNVERIFIED_FOOTER } from "../src/github";
import { type Deps, handle } from "../src/index";
import { MemoryCache } from "../src/util";

// A test PKI shaped like Apple's: P-384 root -> P-384 intermediate -> P-256 leaf carrying
// the nonce extension. Same checks as production, with this root trusted instead of Apple's.

const APP_ID = "TEAMID1234.com.example.kite";
const NOW = Date.UTC(2026, 11, 3, 12);
const enc = new TextEncoder();

// MARK: DER / CBOR writers

function der(tag: number, ...parts: Uint8Array[]): Uint8Array {
  const content = cat(...parts);
  const n = content.length;
  const len = n < 128 ? [n] : n < 256 ? [0x81, n] : [0x82, n >> 8, n & 255];
  return cat(new Uint8Array([tag, ...len]), content);
}
const seq = (...p: Uint8Array[]) => der(0x30, ...p);
const octets = (b: Uint8Array) => der(0x04, b);
const bits = (b: Uint8Array) => der(0x03, new Uint8Array([0]), b);
const int = (b: Uint8Array) => der(0x02, b[0] & 0x80 ? cat(new Uint8Array([0]), b) : b);
const utf8 = (s: string) => der(0x0c, enc.encode(s));
function oid(s: string): Uint8Array {
  const [a, b, ...rest] = s.split(".").map(Number);
  const out = [a * 40 + b];
  for (const n of rest) {
    const chunk = [n & 127];
    for (let v = Math.floor(n / 128); v > 0; v = Math.floor(v / 128)) chunk.unshift((v & 127) | 128);
    out.push(...chunk);
  }
  return der(0x06, new Uint8Array(out));
}
function utcTime(ms: number): Uint8Array {
  const d = new Date(ms).toISOString();   // 2026-12-03T12:00:00.000Z
  return der(0x17, enc.encode(d.slice(2, 4) + d.slice(5, 7) + d.slice(8, 10) + d.slice(11, 13) + d.slice(14, 16) + d.slice(17, 19) + "Z"));
}
function cat(...parts: Uint8Array[]): Uint8Array {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let i = 0;
  for (const p of parts) {
    out.set(p, i);
    i += p.length;
  }
  return out;
}

function cbor(v: unknown): Uint8Array {
  const head = (major: number, n: number) =>
    n < 24 ? new Uint8Array([(major << 5) | n]) : n < 256 ? new Uint8Array([(major << 5) | 24, n]) : new Uint8Array([(major << 5) | 25, n >> 8, n & 255]);
  if (v instanceof Uint8Array) return cat(head(2, v.length), v);
  if (typeof v === "string") return cat(head(3, enc.encode(v).length), enc.encode(v));
  if (Array.isArray(v)) return cat(head(4, v.length), ...v.map(cbor));
  const entries = Object.entries(v as object);
  return cat(head(5, entries.length), ...entries.flatMap(([k, x]) => [cbor(k), cbor(x)]));
}

// MARK: Keys and certificates

type Pair = CryptoKeyPair;
const gen = (curve: "P-256" | "P-384") =>
  crypto.subtle.generateKey({ name: "ECDSA", namedCurve: curve }, true, ["sign", "verify"]) as Promise<Pair>;
const spki = async (k: CryptoKey) => new Uint8Array((await crypto.subtle.exportKey("spki", k)) as ArrayBuffer);
const sha256 = async (b: Uint8Array) => new Uint8Array(await crypto.subtle.digest("SHA-256", b));

async function signDer(key: CryptoKey, data: Uint8Array): Promise<Uint8Array> {
  const raw = new Uint8Array(await crypto.subtle.sign({ name: "ECDSA", hash: "SHA-384" }, key, data));
  const h = raw.length / 2;
  const strip = (b: Uint8Array) => {
    let i = 0;
    while (i < b.length - 1 && b[i] === 0) i++;
    return b.subarray(i);
  };
  return seq(int(strip(raw.subarray(0, h))), int(strip(raw.subarray(h))));
}

async function cert(opts: { subject: string; key: CryptoKey; issuerKey: CryptoKey; nonce?: Uint8Array; notAfter?: number }): Promise<Uint8Array> {
  const alg = seq(oid("1.2.840.10045.4.3.3"));   // ecdsa-with-SHA384
  const name = seq(der(0x31, seq(oid("2.5.4.3"), utf8(opts.subject))));
  const ext = opts.nonce
    ? [der(0xa3, seq(seq(oid("1.2.840.113635.100.8.2"), octets(seq(der(0xa1, octets(opts.nonce)))))))]
    : [];
  const tbs = seq(
    der(0xa0, int(new Uint8Array([2]))),
    int(new Uint8Array([1])),
    alg,
    name,
    seq(utcTime(NOW - 86_400_000), utcTime(opts.notAfter ?? NOW + 86_400_000)),
    name,
    await spki(opts.key),
    ...ext,
  );
  return seq(tbs, alg, bits(await signDer(opts.issuerKey, tbs)));
}

let root: Pair, inter: Pair, interDer: Uint8Array, rootDer: Uint8Array;
const config = (): AttestConfig => ({ appId: APP_ID, rootDer, now: NOW });

beforeAll(async () => {
  root = await gen("P-384");
  inter = await gen("P-384");
  rootDer = await cert({ subject: "Test Root", key: root.publicKey, issuerKey: root.privateKey });
  interDer = await cert({ subject: "Test CA", key: inter.publicKey, issuerKey: root.privateKey });
});

interface Opts {
  appId?: string;
  aaguid?: Uint8Array;
  counter?: number;
  signer?: CryptoKey;
  notAfter?: number;
}

/** What a phone sends: base64 key id and attestation, for `body`. */
async function attest(body: Uint8Array, o: Opts = {}): Promise<{ keyId: string; attestation: string }> {
  const leaf = await gen("P-256");
  const point = (await spki(leaf.publicKey)).subarray(-65);
  const keyId = await sha256(point);
  const counter = new Uint8Array(4);
  new DataView(counter.buffer).setUint32(0, o.counter ?? 0);
  const authData = cat(
    await sha256(enc.encode(o.appId ?? APP_ID)),
    new Uint8Array([0x40]),
    counter,
    o.aaguid ?? cat(enc.encode("appattest"), new Uint8Array(7)),
    new Uint8Array([0, keyId.length]),
    keyId,
  );
  const nonce = await sha256(cat(authData, await sha256(body)));
  const leafDer = await cert({ subject: "leaf", key: leaf.publicKey, issuerKey: o.signer ?? inter.privateKey, nonce, notAfter: o.notAfter });
  const obj = cbor({ fmt: "apple-appattest", attStmt: { x5c: [leafDer, interDer], receipt: new Uint8Array(3) }, authData });
  return { keyId: btoa(String.fromCharCode(...keyId)), attestation: btoa(String.fromCharCode(...obj)) };
}

const headersFor = (a: { keyId: string; attestation: string }) => new Headers({ [ATTEST_KEY_HEADER]: a.keyId, [ATTEST_HEADER]: a.attestation });

describe("App Attest", () => {
  const body = enc.encode('{"kind":"Wrong position","message":"launch is 300 m north"}');

  it("accepts a genuine attestation of this body", async () => {
    expect(await checkReportAttestation(headersFor(await attest(body)), body, config())).toEqual({ status: "verified" });
  });

  it("accepts the development environment (Ben's own debug builds)", async () => {
    const a = await attest(body, { aaguid: enc.encode("appattestdevelop") });
    expect((await checkReportAttestation(headersFor(a), body, config())).status).toBe("verified");
  });

  it("tells missing from forged", async () => {
    expect(await checkReportAttestation(new Headers(), body, config())).toEqual({ status: "missing" });
    expect(await checkReportAttestation(new Headers({ [ATTEST_HEADER]: "AAAA" }), body, config()))
      .toEqual({ status: "invalid", reason: "half_headers" });
    expect((await checkReportAttestation(new Headers({ [ATTEST_KEY_HEADER]: "x", [ATTEST_HEADER]: "%%%" }), body, config())).status)
      .toBe("invalid");
  });

  it.each([
    ["another body (the attestation can't be reused for new text)", {}, "nonce", true],
    ["another app", { appId: "TEAMID1234.com.other" }, "app_id", false],
    ["a used key", { counter: 1 }, "counter", false],
    ["an unknown environment", { aaguid: new Uint8Array(16) }, "environment", false],
    ["an expired certificate", { notAfter: NOW - 1000 }, "cert_expired", false],
  ] as const)("refuses %s", async (_, opts, reason, otherBody) => {
    const a = await attest(body, opts as Opts);
    const sent = otherBody ? enc.encode('{"kind":"Wrong position","message":"spam"}') : body;
    expect(await checkReportAttestation(headersFor(a), sent, config())).toEqual({ status: "invalid", reason });
  });

  it("refuses a chain that isn't Apple's (here: not this test root)", async () => {
    const rogue = await gen("P-384");
    const a = await attest(body, { signer: rogue.privateKey });
    expect(await checkReportAttestation(headersFor(a), body, config())).toEqual({ status: "invalid", reason: "chain_leaf" });
    // And the real Apple root doesn't trust the test intermediate.
    const apple = { ...config(), rootDer: pemToDer(APPLE_APP_ATTEST_ROOT_PEM) };
    expect(await checkReportAttestation(headersFor(await attest(body)), body, apple))
      .toEqual({ status: "invalid", reason: "chain_intermediate" });
  });

  it("refuses a key id that isn't the attested key", async () => {
    const a = await attest(body);
    const b = await attest(body);
    expect(await checkReportAttestation(headersFor({ keyId: b.keyId, attestation: a.attestation }), body, config()))
      .toEqual({ status: "invalid", reason: "key_id" });
  });

  it("reads the pinned Apple root", () => {
    const c = parseCertificate(pemToDer(APPLE_APP_ATTEST_ROOT_PEM));
    expect(c.signatureAlgorithm).toBe("1.2.840.10045.4.3.3");
    expect(new Date(c.notAfter).toISOString()).toBe("2045-03-15T00:00:00.000Z");
  });
});

describe("reports with App Attest", () => {
  const ORIGIN = "https://api.test";
  const env = { GITHUB_TOKEN: "t", REPORT_ISSUES_PER_DAY: "15", REPORT_UNVERIFIED_PER_DAY: "2" };

  /** GitHub stub: lists what it has filed in the last 24 h, files what it's sent. */
  function github() {
    const filed: { title: string; body: string; created_at: string }[] = [];
    const fetch = vi.fn(async (url: RequestInfo | URL, init?: RequestInit) => {
      if (init?.method === "POST") {
        const d = JSON.parse(String(init.body));
        filed.push({ ...d, created_at: new Date(NOW).toISOString() });
        return new Response(JSON.stringify({ html_url: `https://github.com/x/y/issues/${filed.length}` }), { status: 201 });
      }
      return new Response(JSON.stringify(filed));
    });
    const deps: Deps = { cache: new MemoryCache(10, () => NOW), fetch, now: () => NOW, waitUntil: () => {}, appAttest: { appId: APP_ID, rootDer } };
    return { filed, deps };
  }
  const report = (text: string, headers: Record<string, string> = {}) =>
    new Request(`${ORIGIN}/v1/report`, { method: "POST", body: JSON.stringify({ kind: "App problem", message: text }), headers });

  it("files verified reports, caps unverified ones, drops forged ones", async () => {
    const { filed, deps } = github();
    // Old app versions (no attestation): only REPORT_UNVERIFIED_PER_DAY of them.
    for (const t of ["one", "two", "three"]) expect((await handle(report(t), env, deps)).status).toBe(204);
    expect(filed.length).toBe(2);
    expect(filed.every((f) => f.body.includes(UNVERIFIED_FOOTER))).toBe(true);

    // Genuine copies still get through after the unverified share is used up.
    const text = JSON.stringify({ kind: "App problem", message: "genuine" });
    const a = await attest(enc.encode(text));
    const genuine = new Request(`${ORIGIN}/v1/report`, { method: "POST", body: text, headers: { [ATTEST_KEY_HEADER]: a.keyId, [ATTEST_HEADER]: a.attestation } });
    expect((await handle(genuine, env, deps)).status).toBe(204);
    expect(filed.length).toBe(3);
    expect(filed[2].body).toContain("<sub>Sent anonymously from the app.</sub>");

    // A forged attestation: the app still sees 204, nothing is filed.
    expect((await handle(report("forged", { [ATTEST_KEY_HEADER]: a.keyId, [ATTEST_HEADER]: a.attestation }), env, deps)).status).toBe(204);
    expect(filed.length).toBe(3);
  });

  it("files no unverified report when the share is 0", async () => {
    const { filed, deps } = github();
    await handle(report("old version"), { ...env, REPORT_UNVERIFIED_PER_DAY: "0" }, deps);
    expect(filed.length).toBe(0);
  });
});
