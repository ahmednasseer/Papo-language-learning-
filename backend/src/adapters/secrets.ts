/**
 * Server secrets live in SSM Parameter Store (SecureString) only: the ZEGO
 * ServerSecret, store API keys, an optional AI key (ADR-0011). Never in the
 * app, the repo or an environment variable. Cached per Lambda instance.
 */
import { GetParameterCommand, SSMClient } from '@aws-sdk/client-ssm';

const client = new SSMClient({});
const cache = new Map<string, Promise<string>>();

export function secret(name: string): Promise<string> {
  let p = cache.get(name);
  if (p === undefined) {
    p = client
      .send(new GetParameterCommand({ Name: name, WithDecryption: true }))
      .then((r) => {
        const v = r.Parameter?.Value;
        if (!v) throw new Error(`missing secret ${name}`);
        return v;
      });
    p.catch(() => cache.delete(name));
    cache.set(name, p);
  }
  return p;
}
