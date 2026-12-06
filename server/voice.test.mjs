import assert from 'node:assert/strict';
import { once } from 'node:events';
import test from 'node:test';

import { createGeminiGenerator } from './ai.mjs';
import { createApp } from './index.mjs';
import { createVoiceAssistant, createVoiceAuthorizer } from './voice.mjs';

const clip = Buffer.alloc(46);
clip.write('RIFF', 0);
clip.writeUInt32LE(clip.length - 8, 4);
clip.write('WAVEfmt ', 8);
clip.writeUInt32LE(16, 16);
clip.writeUInt16LE(1, 20);
clip.writeUInt16LE(1, 22);
clip.writeUInt32LE(16000, 24);
clip.writeUInt32LE(32000, 28);
clip.writeUInt16LE(2, 32);
clip.writeUInt16LE(16, 34);
clip.write('data', 36);
clip.writeUInt32LE(2, 40);

const body = {
  audio: clip.toString('base64'),
  today: '2026-11-29',
  categories: [{ id: 17, name: 'Makanan', type: 'expense' }],
};

const proposal = {
  transcript: 'I just bought naspad 10k',
  type: 'expense',
  categoryId: 17,
  amount: 10000,
  date: '2026-11-29',
  description: 'Beli nasi Padang',
};

test('Voice Logging authenticates the caller and returns a reviewable transaction', async t => {
  let calls = 0;
  const parseVoice = createVoiceAssistant({
    authorize: createVoiceAuthorizer({
      url: 'https://test.supabase.co',
      publishableKey: 'test-publishable-key',
      fetchImpl: async (url, options) => {
        assert.equal(url.pathname, '/auth/v1/user');
        assert.equal(options.headers.apikey, 'test-publishable-key');
        return new Response(null, {
          status: options.headers.Authorization === 'Bearer signed-in' ? 200 : 401,
        });
      },
    }),
    generate: createGeminiGenerator({
      apiKey: 'test-key',
      fetchImpl: async (_, options) => {
        calls++;
        const request = JSON.parse(options.body);
        assert.deepEqual(request.contents[0].parts[1].inlineData, {
          mimeType: 'audio/wav',
          data: body.audio,
        });
        assert.match(request.systemInstruction.parts[0].text, /naspad 10k/);
        return Response.json({
          candidates: [{ finishReason: 'STOP', content: { parts: [{ text: JSON.stringify(proposal) }] } }],
        });
      },
    }),
  });
  const app = createApp({ parseVoice });
  app.listen(0, '127.0.0.1');
  await once(app, 'listening');
  t.after(() => new Promise(resolve => app.close(resolve)));
  const endpoint = `http://127.0.0.1:${app.address().port}/api/voice`;
  const send = token => fetch(endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
    body: JSON.stringify(body),
  });

  assert.equal((await send('expired')).status, 401);
  assert.equal(calls, 0);
  const response = await send('signed-in');
  assert.equal(response.status, 200);
  const { transcript, ...transaction } = proposal;
  assert.deepEqual(await response.json(), { transcript, transaction });
  assert.equal(calls, 1);
});

test('Voice Logging rejects invalid audio and keeps unmatched proposals unsaved', async () => {
  const parseVoice = createVoiceAssistant({
    authorize: async () => {},
    generate: async () => ({ ...proposal, type: 'income' }),
  });
  await assert.rejects(parseVoice({ ...body, audio: 'invalid' }), { status: 400 });
  assert.deepEqual(await parseVoice(body), {
    transcript: proposal.transcript,
    transaction: null,
  });
});
