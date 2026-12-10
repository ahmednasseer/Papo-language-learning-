import * as path from 'node:path';
import { fileURLToPath } from 'node:url';
import { CfnOutput, Duration, RemovalPolicy, Stack, type StackProps } from 'aws-cdk-lib';
import { HttpApi, HttpMethod, CorsHttpMethod, HttpNoneAuthorizer } from 'aws-cdk-lib/aws-apigatewayv2';
import { HttpJwtAuthorizer, HttpUserPoolAuthorizer } from 'aws-cdk-lib/aws-apigatewayv2-authorizers';
import { AccountRecovery, FeaturePlan, UserPool } from 'aws-cdk-lib/aws-cognito';
import { HttpLambdaIntegration } from 'aws-cdk-lib/aws-apigatewayv2-integrations';
import { CfnBudget } from 'aws-cdk-lib/aws-budgets';
import { Distribution, ViewerProtocolPolicy, CachePolicy } from 'aws-cdk-lib/aws-cloudfront';
import { S3BucketOrigin } from 'aws-cdk-lib/aws-cloudfront-origins';
import { AttributeType, BillingMode, Table } from 'aws-cdk-lib/aws-dynamodb';
import { Architecture, Runtime } from 'aws-cdk-lib/aws-lambda';
import { AnyPrincipal, Effect, PolicyStatement } from 'aws-cdk-lib/aws-iam';
import { NodejsFunction } from 'aws-cdk-lib/aws-lambda-nodejs';
import { LogGroup, RetentionDays } from 'aws-cdk-lib/aws-logs';
import { BlockPublicAccess, Bucket, BucketEncryption } from 'aws-cdk-lib/aws-s3';
import type { Construct } from 'constructs';

const here = path.dirname(fileURLToPath(import.meta.url));

export interface PapoProps extends StackProps {
  envName: 'dev' | 'prod';
  firebaseProjectId: string;
  budgetEmail: string;
  aiEnabled: boolean;
  /** ADR-0010: 'bedrock' (default) or 'groq'. */
  aiProvider: string;
  /** Model id for an OpenAI-compatible provider; empty keeps the code default. */
  aiModel?: string;
  aiDailyTurns: number;
  aiGlobalDailyTurns: number;
  androidPackage: string;
  minSupportedBuild: number;
  /** ADR-0036: false serves content/* straight from S3 until CloudFront is allowed. */
  useCdn: boolean;
}

/**
 * Papo on AWS serverless, free tier only (ADR-0006, «الباك إند على AWS», «تكلفة الباك إند»):
 * nothing runs by the hour. Firebase Auth issues the tokens (ADR-0007).
 */
export class PapoStack extends Stack {
  constructor(scope: Construct, id: string, props: PapoProps) {
    super(scope, id, props);
    const prod = props.envName === 'prod';

    // One on-demand table, keys start with the user id («user ID من التوكن»).
    const table = new Table(this, 'Learners', {
      partitionKey: { name: 'pk', type: AttributeType.STRING },
      sortKey: { name: 'sk', type: AttributeType.STRING },
      billingMode: BillingMode.PAY_PER_REQUEST,
      // AI usage counters expire by themselves (ADR-0010).
      timeToLiveAttribute: 'expiresAt',
      deletionProtection: prod,
      removalPolicy: prod ? RemovalPolicy.RETAIN : RemovalPolicy.DESTROY,
    });

    // Content packs and audio («الصوت من CDN», «باقات المحتوى بـ hash»): private bucket behind
    // CloudFront, cached at the edge so Lambda never serves files.
    const packs = new Bucket(this, 'Packs', {
      // ADR-0036: no public ACLs ever; a public bucket policy only while there is no CDN.
      blockPublicAccess: props.useCdn
        ? BlockPublicAccess.BLOCK_ALL
        : new BlockPublicAccess({ blockPublicAcls: true, ignorePublicAcls: true, blockPublicPolicy: false, restrictPublicBuckets: false }),
      encryption: BucketEncryption.S3_MANAGED,
      enforceSSL: true,
      removalPolicy: prod ? RemovalPolicy.RETAIN : RemovalPolicy.DESTROY,
      autoDeleteObjects: !prod,
    });
    // ADR-0036: while AWS has not verified the account for CloudFront, the app reads content/*
    // straight from S3 (public read on that prefix only; files carry their own Cache-Control).
    let cdnUrl: string;
    if (props.useCdn) {
      const cdn = new Distribution(this, 'Cdn', {
        defaultBehavior: {
          origin: S3BucketOrigin.withOriginAccessControl(packs),
          viewerProtocolPolicy: ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
          cachePolicy: CachePolicy.CACHING_OPTIMIZED,
        },
      });
      cdnUrl = `https://${cdn.distributionDomainName}`;
    } else {
      packs.addToResourcePolicy(
        new PolicyStatement({
          effect: Effect.ALLOW,
          principals: [new AnyPrincipal()],
          actions: ['s3:GetObject'],
          resources: [packs.arnForObjects('content/*')],
        }),
      );
      cdnUrl = `https://${packs.bucketRegionalDomainName}`;
    }

    const fn = (name: string, handler: string, extra: Record<string, string> = {}, timeoutSeconds = 10, entry = 'http.ts') =>
      new NodejsFunction(this, name, {
        entry: path.join(here, '../src/handlers', entry),
        handler,
        runtime: Runtime.NODEJS_22_X,
        architecture: Architecture.ARM_64,
        memorySize: 256,
        timeout: Duration.seconds(timeoutSeconds),
        logGroup: new LogGroup(this, `${name}Logs`, {
          retention: RetentionDays.TWO_WEEKS,
          removalPolicy: RemovalPolicy.DESTROY,
        }),
        environment: {
          TABLE_NAME: table.tableName,
          PAPO_ENV: props.envName,
          MIN_SUPPORTED_BUILD: String(props.minSupportedBuild),
          ...extra,
        },
      });

    const syncFn = fn('Sync', 'syncHandler');
    const deleteFn = fn('DeleteMe', 'deleteMeHandler');
    const aiFn = fn(
      'Ai',
      'aiHandler',
      {
        AI_ENABLED: String(props.aiEnabled),
        AI_PROVIDER: props.aiProvider,
        // «التعديل من السيرفر مش بنسخة»: the model is a backend setting (cdk.json aiModel).
        ...(props.aiModel ? { AI_MODEL: props.aiModel } : {}),
        AI_DAILY_TURNS: String(props.aiDailyTurns),
        AI_GLOBAL_DAILY_TURNS: String(props.aiGlobalDailyTurns),
      },
      30,
    );
    const packsFn = fn('PacksManifest', 'packsHandler', { CDN_URL: cdnUrl });
    const purchasesFn = fn('Purchases', 'purchasesHandler', { ANDROID_PACKAGE: props.androidPackage }, 20);
    const liveFn = fn('Live', 'liveHandler');

    // Least privilege per function («user ID من التوكن»).
    table.grantReadWriteData(syncFn);
    table.grantReadWriteData(deleteFn);
    table.grantReadWriteData(aiFn);
    table.grantReadWriteData(purchasesFn);
    table.grantReadWriteData(liveFn);

    // Secrets in SSM Parameter Store only (ADR-0011): each function reads its own.
    const ssmRead = (f: typeof aiFn, names: string[]) =>
      f.addToRolePolicy(
        new PolicyStatement({
          actions: ['ssm:GetParameter'],
          resources: names.map((n) => `arn:aws:ssm:${this.region}:${this.account}:parameter/papo/${props.envName}/${n}`),
        }),
      );
    ssmRead(liveFn, ['zego/app-id', 'zego/server-secret']);
    ssmRead(purchasesFn, ['play/service-account', 'appstore/key']);
    ssmRead(aiFn, ['ai/groq-key']);

    // ADR-0010: Amazon Nova Micro through the EU inference profile only.
    aiFn.addToRolePolicy(
      new PolicyStatement({
        effect: Effect.ALLOW,
        actions: ['bedrock:InvokeModel'],
        resources: [
          `arn:aws:bedrock:${this.region}:${this.account}:inference-profile/eu.amazon.nova-micro-v1:0`,
          'arn:aws:bedrock:eu-*::foundation-model/amazon.nova-micro-v1:0',
        ],
      }),
    );

    const auth = new HttpJwtAuthorizer('Firebase', `https://securetoken.google.com/${props.firebaseProjectId}`, {
      jwtAudience: [props.firebaseProjectId],
    });
    const api = new HttpApi(this, 'Api', {
      defaultAuthorizer: auth,
      corsPreflight: { allowMethods: [CorsHttpMethod.ANY], allowOrigins: ['*'], allowHeaders: ['authorization', 'content-type'] },
    });
    api.addRoutes({ path: '/v1/sync', methods: [HttpMethod.POST], integration: new HttpLambdaIntegration('SyncI', syncFn) });
    api.addRoutes({ path: '/v1/me', methods: [HttpMethod.DELETE], integration: new HttpLambdaIntegration('DeleteI', deleteFn) });
    api.addRoutes({ path: '/v1/ai/{proxy+}', methods: [HttpMethod.POST], integration: new HttpLambdaIntegration('AiI', aiFn) });
    api.addRoutes({ path: '/v1/packs', methods: [HttpMethod.GET], integration: new HttpLambdaIntegration('PacksI', packsFn) });
    api.addRoutes({ path: '/v1/purchases/{proxy+}', methods: [HttpMethod.POST], integration: new HttpLambdaIntegration('PurchasesI', purchasesFn) });
    api.addRoutes({ path: '/v1/live/{proxy+}', methods: [HttpMethod.POST], integration: new HttpLambdaIntegration('LiveI', liveFn) });

    // ADR-0038: the admin dashboard, isolated from the app. Its own login (a Cognito pool
    // nobody can sign up to), its own API, its own functions; the app's Firebase tokens
    // mean nothing here, and the app's API has no admin routes.
    const admins = new UserPool(this, 'Admins', {
      selfSignUpEnabled: false,
      signInAliases: { username: true },
      signInCaseSensitive: false,
      featurePlan: FeaturePlan.LITE,
      passwordPolicy: { minLength: 12, requireLowercase: true, requireUppercase: true, requireDigits: true, requireSymbols: true },
      accountRecovery: AccountRecovery.EMAIL_ONLY,
      removalPolicy: prod ? RemovalPolicy.RETAIN : RemovalPolicy.DESTROY,
    });
    const adminWeb = admins.addClient('AdminWeb', {
      authFlows: { userPassword: true },
      generateSecret: false,
      preventUserExistenceErrors: true,
      idTokenValidity: Duration.hours(1),
      accessTokenValidity: Duration.hours(1),
      refreshTokenValidity: Duration.hours(12),
    });
    const adminApiFn = fn('AdminApi', 'adminApiHandler', { PACKS_BUCKET: packs.bucketName }, 15, 'admin.ts');
    table.grantReadWriteData(adminApiFn);
    packs.grantRead(adminApiFn, 'content/*');
    packs.grantPut(adminApiFn, 'content/*');
    const adminPageFn = fn('AdminPage', 'adminPageHandler', { COGNITO_REGION: this.region, COGNITO_CLIENT_ID: adminWeb.userPoolClientId }, 5, 'admin.ts');
    const adminApi = new HttpApi(this, 'AdminHttpApi', {
      defaultAuthorizer: new HttpUserPoolAuthorizer('AdminLogin', admins, { userPoolClients: [adminWeb] }),
    });
    adminApi.addRoutes({ path: '/', methods: [HttpMethod.GET], integration: new HttpLambdaIntegration('AdminPageI', adminPageFn), authorizer: new HttpNoneAuthorizer() });
    // The page's own files (CSS, JS, icons, Rubik); the Lambda serves only a fixed list.
    adminApi.addRoutes({ path: '/{file+}', methods: [HttpMethod.GET], integration: new HttpLambdaIntegration('AdminFilesI', adminPageFn), authorizer: new HttpNoneAuthorizer() });
    adminApi.addRoutes({ path: '/admin/{proxy+}', methods: [HttpMethod.POST], integration: new HttpLambdaIntegration('AdminApiI', adminApiFn) });

    // «تكلفة الباك إند»: alert at $1 and $5 a month, by email.
    for (const amount of [1, 5]) {
      new CfnBudget(this, `Budget${amount}`, {
        budget: { budgetName: `papo-${props.envName}-${amount}usd`, budgetType: 'COST', timeUnit: 'MONTHLY', budgetLimit: { amount, unit: 'USD' } },
        notificationsWithSubscribers: [
          {
            notification: { notificationType: 'ACTUAL', comparisonOperator: 'GREATER_THAN', threshold: 100, thresholdType: 'PERCENTAGE' },
            subscribers: [{ subscriptionType: 'EMAIL', address: props.budgetEmail }],
          },
        ],
      });
    }

    new CfnOutput(this, 'ApiUrl', { value: api.apiEndpoint, description: 'PAPO_API_URL in app/config/<flavor>.json' });
    new CfnOutput(this, 'CdnUrl', { value: cdnUrl, description: 'PAPO_CDN_URL' });
    new CfnOutput(this, 'AdminUrl', { value: adminApi.apiEndpoint, description: 'The admin dashboard (ADR-0038)' });
    new CfnOutput(this, 'AdminUserPoolId', { value: admins.userPoolId, description: 'aws cognito-idp admin-create-user --user-pool-id <this>' });
    new CfnOutput(this, 'PacksBucket', { value: packs.bucketName, description: 'tools/content/publish_content.py --bucket <this>' });
  }
}
