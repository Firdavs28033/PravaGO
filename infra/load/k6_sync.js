// k6 load test for the sync/read endpoints (ROADMAP Phase 5: p95 <= 300 ms
// at 200 RPS on staging). Seed file: {"tokens": [access JWTs of test
// learners], "questions": [{question_id, revision_id, topic_id, option_id}]}
// built from [SYNTHETIC] content only. Never point this at production.
//
//   k6 run -e BASE=https://staging-api.example/api/v1 -e SEED=seed.json \
//     -e RPS=200 -e DURATION=60s infra/load/k6_sync.js
import http from 'k6/http';
import { check } from 'k6';

const seed = JSON.parse(open(__ENV.SEED || 'seed.json'));
const BASE = __ENV.BASE || 'http://127.0.0.1:8000/api/v1';
const RPS = Number(__ENV.RPS || 200);

export const options = {
  scenarios: {
    mixed: {
      executor: 'constant-arrival-rate',
      rate: RPS,
      timeUnit: '1s',
      duration: __ENV.DURATION || '60s',
      preAllocatedVUs: 100,
      maxVUs: 400,
    },
  },
  thresholds: {
    'http_req_duration{kind:pull}': ['p(95)<300'],
    'http_req_duration{kind:push}': ['p(95)<300'],
    'http_req_duration{kind:summary}': ['p(95)<300'],
    http_req_failed: ['rate<0.01'],
  },
};

function uuid4() {
  const h = '0123456789abcdef';
  let s = '';
  for (let i = 0; i < 32; i++) s += h[Math.floor(Math.random() * 16)];
  return `${s.slice(0, 8)}-${s.slice(8, 12)}-4${s.slice(13, 16)}-a${s.slice(17, 20)}-${s.slice(20, 32)}`;
}

// Each virtual user acts as one device of one learner and pulls
// incrementally from its own cursor, like the app does.
let cursor = 0;

export default function () {
  const token = seed.tokens[(__VU - 1) % seed.tokens.length];
  const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };
  const r = Math.random();
  if (r < 0.5) {
    const res = http.get(`${BASE}/sync/state?since=${cursor}&limit=500`, {
      headers,
      tags: { kind: 'pull' },
    });
    if (check(res, { 'pull 200': (x) => x.status === 200 })) cursor = res.json('next_since');
  } else if (r < 0.85) {
    const events = [];
    for (let i = 0; i < 10; i++) {
      const q = seed.questions[Math.floor(Math.random() * seed.questions.length)];
      events.push({
        client_event_id: uuid4(),
        type: 'attempt',
        payload: {
          session_id: uuid4(),
          mode: 'topic',
          source_id: q.topic_id,
          question_id: q.question_id,
          revision_id: q.revision_id,
          topic_id: q.topic_id,
          selected_option_id: q.option_id,
          pack_version: 2,
          response_ms: 3000,
          answered_at: new Date().toISOString(),
        },
      });
    }
    const res = http.post(`${BASE}/sync/events`, JSON.stringify({ events }), {
      headers: { ...headers, 'Idempotency-Key': uuid4().replace(/-/g, '') },
      tags: { kind: 'push' },
    });
    check(res, { 'push 200': (x) => x.status === 200 });
  } else {
    const res = http.get(`${BASE}/progress/summary`, { headers, tags: { kind: 'summary' } });
    check(res, { 'summary 200': (x) => x.status === 200 });
  }
}
