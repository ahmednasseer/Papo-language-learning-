/**
 * AI providers (ADR-0010). Each one keeps nothing and trains on nothing
 * («الصوت من غير بصمة»); the consent screen names the company («موافقة قبل الـ AI»).
 */
import { BedrockRuntimeClient, ConverseCommand, type Message } from '@aws-sdk/client-bedrock-runtime';
import type { AiMessage, AiProvider } from '../domain/ai.js';

const MAX_OUTPUT_TOKENS = 400;

/**
 * Option A (default): Amazon Bedrock, Amazon Nova Micro through the EU
 * inference profile. Same AWS account and DPA; Bedrock does not store
 * prompts or use them for training. No speech to text here.
 */
export class BedrockProvider implements AiProvider {
  readonly id = 'bedrock';
  readonly displayName = 'Amazon Web Services (Amazon Bedrock)';
  constructor(
    private readonly modelId: string = 'eu.amazon.nova-micro-v1:0',
    private readonly client: BedrockRuntimeClient = new BedrockRuntimeClient({}),
  ) {}

  async chat(system: string, history: readonly AiMessage[]): Promise<string> {
    // Bedrock wants the talk to start with the user and alternate.
    const messages: Message[] = [];
    for (const t of history) {
      const role = t.fromLearner ? 'user' : 'assistant';
      const last = messages[messages.length - 1];
      if (last && last.role === role) {
        last.content = [...(last.content ?? []), { text: t.text }];
      } else if (messages.length > 0 || role === 'user') {
        messages.push({ role, content: [{ text: t.text }] });
      }
    }
    if (messages.length === 0) messages.push({ role: 'user', content: [{ text: 'Hallo!' }] });
    const res = await this.client.send(
      new ConverseCommand({
        modelId: this.modelId,
        system: [{ text: system }],
        messages,
        inferenceConfig: { maxTokens: MAX_OUTPUT_TOKENS, temperature: 0.5 },
      }),
    );
    return (res.output?.message?.content ?? []).map((c) => c.text ?? '').join('');
  }
}

/**
 * Option B: an OpenAI-compatible API, e.g. Groq's free tier with Zero Data
 * Retention switched on in its Data Controls. ⚖️ Servers in the US: only
 * with a DPA and the Egyptian transfer licence («تصاريح نقل البيانات»).
 */
export class OpenAiCompatibleProvider implements AiProvider {
  readonly id: string;
  readonly displayName: string;
  constructor(
    opts: { id: string; displayName: string; baseUrl: string; chatModel: string; sttModel?: string },
    private readonly apiKey: () => Promise<string>,
    private readonly fetcher: typeof fetch = fetch,
  ) {
    this.id = opts.id;
    this.displayName = opts.displayName;
    this.baseUrl = opts.baseUrl.replace(/\/$/, '');
    this.chatModel = opts.chatModel;
    if (opts.sttModel) {
      const model = opts.sttModel;
      this.transcribe = (audio, format) => this.speechToText(model, audio, format);
    }
  }
  private readonly baseUrl: string;
  private readonly chatModel: string;
  readonly transcribe?: (audio: Buffer, format: string) => Promise<string>;

  async chat(system: string, history: readonly AiMessage[]): Promise<string> {
    const res = await this.fetcher(`${this.baseUrl}/chat/completions`, {
      method: 'POST',
      headers: { authorization: `Bearer ${await this.apiKey()}`, 'content-type': 'application/json' },
      body: JSON.stringify({
        model: this.chatModel,
        max_tokens: MAX_OUTPUT_TOKENS,
        temperature: 0.5,
        response_format: { type: 'json_object' },
        messages: [
          { role: 'system', content: system },
          ...history.map((t) => ({ role: t.fromLearner ? 'user' : 'assistant', content: t.text })),
        ],
      }),
    });
    if (!res.ok) throw new Error(`ai provider ${res.status}`);
    const j = (await res.json()) as { choices?: { message?: { content?: string } }[] };
    return j.choices?.[0]?.message?.content ?? '';
  }

  private async speechToText(model: string, audio: Buffer, format: string): Promise<string> {
    const form = new FormData();
    form.append('model', model);
    form.append('language', 'de');
    form.append('file', new Blob([new Uint8Array(audio)]), `turn.${format}`);
    const res = await this.fetcher(`${this.baseUrl}/audio/transcriptions`, {
      method: 'POST',
      headers: { authorization: `Bearer ${await this.apiKey()}` },
      body: form,
    });
    if (!res.ok) throw new Error(`stt provider ${res.status}`);
    const j = (await res.json()) as { text?: string };
    return j.text ?? '';
  }
}
