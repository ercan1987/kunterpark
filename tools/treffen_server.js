// Testserver für das Treffen: ahmt das Realtime-Protokoll von Supabase nach (Join, Presence, Broadcast).
// Start: node tools/treffen_server.js 8791, Spiel dann mit „-- … --relay=ws://127.0.0.1:8791“
const { WebSocketServer } = require(process.env.WS_PATH || 'ws');
const port = +(process.argv[2] || 8791), rooms = {};
let n = 0;
const stat = { join: 0, broadcast: 0, out: 0, big: 0 };
// Briefkasten wie backend/kunterpark_online.sql
const boxes = {}, sha = t => require('crypto').createHash('sha256').update(t).digest('hex');
const web = require('http').createServer((q, r) => {
	let b = '';
	q.on('data', c => b += c).on('end', () => {
		const a = JSON.parse(b || '{}');
		let o;
		if (q.url.endsWith('kunterpark_open')) { const k = sha(a.secret); o = boxes[k] || []; boxes[k] = []; }
		else o = !boxes[a.target] ? 'weg' : boxes[a.target].length >= 20 ? 'voll' : (boxes[a.target].push(a.present), 'ok');
		console.log(q.url, JSON.stringify(o).slice(0, 200));
		r.setHeader('Content-Type', 'application/json'); r.end(JSON.stringify(o));
	});
}).listen(port);
new WebSocketServer({ server: web, maxPayload: 1 << 20 }).on('connection', ws => {
	const mine = new Set();
	const say = (w, d) => { stat.out++; w.send(JSON.stringify(d)); };
	const others = t => [...(rooms[t] || new Map())].filter(([w]) => w !== ws);
	const bye = t => {
		const m = rooms[t]?.get(ws);
		rooms[t]?.delete(ws); mine.delete(t);
		if (m?.meta) for (const [w] of rooms[t]) say(w, { topic: t, event: 'presence_diff', payload: { joins: {}, leaves: { [m.key]: { metas: [m.meta] } } }, ref: null });
	};
	ws.on('message', raw => {
		const d = JSON.parse(raw), t = d.topic;
		if (d.event === 'heartbeat') return say(ws, { topic: 'phoenix', event: 'phx_reply', payload: { status: 'ok', response: {} }, ref: d.ref });
		if (d.event === 'phx_join') {
			stat.join++;
			(rooms[t] ||= new Map()).set(ws, { key: d.payload.config.presence.key });
			mine.add(t);
			say(ws, { topic: t, event: 'phx_reply', payload: { status: 'ok', response: { postgres_changes: [] } }, ref: d.ref });
			const state = {};
			for (const [, m] of others(t)) if (m.meta) state[m.key] = { metas: [m.meta] };
			return say(ws, { topic: t, event: 'presence_state', payload: state, ref: null });
		}
		if (d.event === 'phx_leave') return bye(t);
		const m = rooms[t]?.get(ws);
		if (!m) return;
		if (d.event === 'presence') {
			m.meta = { ...d.payload.payload, phx_ref: 'r' + ++n };
			for (const [w] of rooms[t]) say(w, { topic: t, event: 'presence_diff', payload: { joins: { [m.key]: { metas: [m.meta] } }, leaves: {} }, ref: null });
		} else if (d.event === 'broadcast') {
			stat.broadcast++; stat.big = Math.max(stat.big, raw.length);
			for (const [w] of others(t)) say(w, { topic: t, event: 'broadcast', payload: d.payload, ref: null });
		}
	});
	ws.on('close', () => { for (const t of [...mine]) bye(t); });
});
setInterval(() => console.log(JSON.stringify(stat)), 5000);
console.log('Treffen-Server auf', port);
