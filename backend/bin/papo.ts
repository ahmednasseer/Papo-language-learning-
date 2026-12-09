import { existsSync, readFileSync } from 'node:fs';
import { App } from 'aws-cdk-lib';
import { PapoStack } from '../lib/papo-stack.js';

const app = new App();
const ctx = (k: string) => String(app.node.tryGetContext(k) ?? '');
// Owner-only values (ADR-0013), git-ignored.
const local = (existsSync('cdk.context.local.json') ? JSON.parse(readFileSync('cdk.context.local.json', 'utf8')) : {}) as Record<string, string>;

for (const envName of ['dev', 'prod'] as const) {
  new PapoStack(app, envName === 'dev' ? 'PapoDev' : 'PapoProd', {
    envName,
    // «الباك إند على AWS»: Frankfurt, until a law asks for in-region storage.
    env: { region: ctx('region') || 'eu-central-1', ...(process.env['CDK_DEFAULT_ACCOUNT'] ? { account: process.env['CDK_DEFAULT_ACCOUNT'] } : {}) },
    firebaseProjectId: ctx('firebaseProjectId'),
    // ADR-0013: the owner's email comes from the environment or a
    // git-ignored cdk.context.local.json, never from the repo.
    budgetEmail: process.env['PAPO_BUDGET_EMAIL'] ?? local['budgetEmail'] ?? ctx('budgetEmail'),
    aiEnabled: ctx('aiEnabled') === 'true',
    aiProvider: ctx('aiProvider') || 'bedrock',
    aiDailyTurns: Number(ctx('aiDailyTurns') || '20'),
    aiGlobalDailyTurns: Number(ctx('aiGlobalDailyTurns') || '2000'),
    androidPackage: ctx('androidPackage') || 'app.papo',
    minSupportedBuild: Number(ctx('minSupportedBuild') || '1'),
    // ADR-0035: admin user ids are owner-only too (git-ignored file or context).
    adminUids: (local['adminUids'] ?? ctx('adminUids')).split(',').filter(Boolean),
  });
}
