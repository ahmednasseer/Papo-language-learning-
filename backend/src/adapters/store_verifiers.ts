/**
 * Store receipt checks («فوترة المتجر جوه التطبيق», ADR-0009). The app's word is never enough:
 * the server asks Google Play or the App Store itself.
 */
import { createSign } from 'node:crypto';
import type { PurchaseProof, ReceiptVerifier } from '../domain/purchases.js';

type Secret = () => Promise<string>;

function b64url(data: Buffer | string): string {
  return Buffer.from(data).toString('base64url');
}

function jwt(header: object, claims: object, key: string, alg: 'RS256' | 'ES256'): string {
  const unsigned = `${b64url(JSON.stringify(header))}.${b64url(JSON.stringify(claims))}`;
  const signer = createSign('SHA256');
  signer.update(unsigned);
  const sig = alg === 'ES256' ? signer.sign({ key, dsaEncoding: 'ieee-p1363' }) : signer.sign(key);
  return `${unsigned}.${b64url(sig)}`;
}

/**
 * Google Play Developer API, products.get. Secret: the service account JSON
 * (SSM `/papo/<env>/play/service-account`) with "View financial data".
 */
export class PlayVerifier implements ReceiptVerifier {
  constructor(
    private readonly packageName: string,
    private readonly serviceAccount: Secret,
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  private async accessToken(): Promise<string> {
    const sa = JSON.parse(await this.serviceAccount()) as { client_email: string; private_key: string };
    const now = Math.floor(Date.now() / 1000);
    const assertion = jwt(
      { alg: 'RS256', typ: 'JWT' },
      { iss: sa.client_email, scope: 'https://www.googleapis.com/auth/androidpublisher', aud: 'https://oauth2.googleapis.com/token', iat: now, exp: now + 600 },
      sa.private_key,
      'RS256',
    );
    const res = await this.fetcher('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion }),
    });
    if (!res.ok) throw new Error(`play oauth ${res.status}`);
    return ((await res.json()) as { access_token: string }).access_token;
  }

  async verify(p: PurchaseProof): Promise<{ valid: boolean; reason?: string }> {
    const url =
      `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${encodeURIComponent(this.packageName)}` +
      `/purchases/products/${encodeURIComponent(p.productId)}/tokens/${encodeURIComponent(p.token)}`;
    const res = await this.fetcher(url, { headers: { authorization: `Bearer ${await this.accessToken()}` } });
    if (!res.ok) return { valid: false, reason: `play_${res.status}` };
    const j = (await res.json()) as { purchaseState?: number };
    // 0 = purchased; 1 = cancelled; 2 = pending (not paid yet).
    return j.purchaseState === 0 ? { valid: true } : { valid: false, reason: `state_${j.purchaseState}` };
  }

  /** purchases.subscriptionsv2.get: Plus is active and paid (ADR-0020). */
  async verifySubscription(p: PurchaseProof): Promise<{ valid: boolean; expiresAt?: string }> {
    const url =
      `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${encodeURIComponent(this.packageName)}` +
      `/purchases/subscriptionsv2/tokens/${encodeURIComponent(p.token)}`;
    const res = await this.fetcher(url, { headers: { authorization: `Bearer ${await this.accessToken()}` } });
    if (!res.ok) return { valid: false };
    const j = (await res.json()) as { subscriptionState?: string; lineItems?: { productId?: string; expiryTime?: string }[] };
    const item = (j.lineItems ?? []).find((i) => i.productId === p.productId);
    const active = j.subscriptionState === 'SUBSCRIPTION_STATE_ACTIVE' || j.subscriptionState === 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD';
    return active && item !== undefined ? { valid: true, ...(item.expiryTime ? { expiresAt: item.expiryTime } : {}) } : { valid: false };
  }
}

/**
 * App Store Server API, Get Transaction Info. Secret: JSON
 * {issuerId, keyId, bundleId, privateKey} in SSM `/papo/<env>/appstore/key`.
 */
export class AppStoreVerifier implements ReceiptVerifier {
  constructor(
    private readonly key: Secret,
    private readonly sandbox: boolean,
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  async verify(p: PurchaseProof): Promise<{ valid: boolean; reason?: string }> {
    const k = JSON.parse(await this.key()) as { issuerId: string; keyId: string; bundleId: string; privateKey: string };
    const now = Math.floor(Date.now() / 1000);
    const token = jwt(
      { alg: 'ES256', kid: k.keyId, typ: 'JWT' },
      { iss: k.issuerId, iat: now, exp: now + 600, aud: 'appstoreconnect-v1', bid: k.bundleId },
      k.privateKey,
      'ES256',
    );
    const host = this.sandbox ? 'api.storekit-sandbox.itunes.apple.com' : 'api.storekit.itunes.apple.com';
    const res = await this.fetcher(`https://${host}/inApps/v1/transactions/${encodeURIComponent(p.token)}`, {
      headers: { authorization: `Bearer ${token}` },
    });
    if (!res.ok) return { valid: false, reason: `appstore_${res.status}` };
    const signed = ((await res.json()) as { signedTransactionInfo?: string }).signedTransactionInfo ?? '';
    // Fetched from Apple over TLS, so the payload is Apple's own answer.
    const info = JSON.parse(Buffer.from(signed.split('.')[1] ?? '', 'base64url').toString() || '{}') as {
      productId?: string;
      bundleId?: string;
      revocationDate?: number;
    };
    const valid = info.productId === p.productId && info.bundleId === k.bundleId && info.revocationDate === undefined;
    return valid ? { valid } : { valid, reason: 'mismatch' };
  }

  /** The same transaction call; a subscription carries expiresDate (ms). */
  async verifySubscription(p: PurchaseProof): Promise<{ valid: boolean; expiresAt?: string }> {
    const k = JSON.parse(await this.key()) as { issuerId: string; keyId: string; bundleId: string; privateKey: string };
    const now = Math.floor(Date.now() / 1000);
    const token = jwt(
      { alg: 'ES256', kid: k.keyId, typ: 'JWT' },
      { iss: k.issuerId, iat: now, exp: now + 600, aud: 'appstoreconnect-v1', bid: k.bundleId },
      k.privateKey,
      'ES256',
    );
    const host = this.sandbox ? 'api.storekit-sandbox.itunes.apple.com' : 'api.storekit.itunes.apple.com';
    const res = await this.fetcher(`https://${host}/inApps/v1/transactions/${encodeURIComponent(p.token)}`, {
      headers: { authorization: `Bearer ${token}` },
    });
    if (!res.ok) return { valid: false };
    const signed = ((await res.json()) as { signedTransactionInfo?: string }).signedTransactionInfo ?? '';
    const info = JSON.parse(Buffer.from(signed.split('.')[1] ?? '', 'base64url').toString() || '{}') as {
      productId?: string;
      bundleId?: string;
      revocationDate?: number;
      expiresDate?: number;
    };
    const ok = info.productId === p.productId && info.bundleId === k.bundleId && info.revocationDate === undefined && (info.expiresDate ?? 0) > Date.now();
    return ok ? { valid: true, expiresAt: new Date(info.expiresDate!).toISOString() } : { valid: false };
  }
}

export class StoreVerifier implements ReceiptVerifier {
  constructor(
    private readonly play: PlayVerifier,
    private readonly appStore: AppStoreVerifier,
  ) {}
  verify(p: PurchaseProof) {
    return p.platform === 'ios' ? this.appStore.verify(p) : this.play.verify(p);
  }
  verifySub(p: PurchaseProof) {
    return p.platform === 'ios' ? this.appStore.verifySubscription(p) : this.play.verifySubscription(p);
  }
}
