/* testmes 중계 서버: 브라우저 <-> SQL Server(TESTDB). 비밀번호는 .env 에만 존재, 화면에는 노출되지 않음 */
const http = require('http'), fs = require('fs'), path = require('path'), sql = require('mssql');
try { fs.readFileSync(path.join(__dirname, '.env'), 'utf8').split(/\r?\n/).forEach(l => { const m = l.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/); if (m && !(m[1] in process.env)) process.env[m[1]] = m[2].replace(/^["']|["']$/g, ''); }); } catch (e) { console.error('.env 를 읽을 수 없습니다'); }
const E = process.env;
const cfg = { server: E.DB_SERVER, port: +E.DB_PORT || 1433, database: E.DB_NAME, user: E.DB_USER, password: E.DB_PASSWORD, connectionTimeout: 60000, requestTimeout: 60000,
  options: { encrypt: E.DB_ENCRYPT === 'true', trustServerCertificate: true, useUTC: false }, pool: { max: 10 } };
const TABLES = ['Alarm','BillOfMaterial','Code','Defect','DefectResult','Employee','Factory','Line','InputPlan','LastSerial','Lot','LotStop','Machine','MachineLoss','MachineStop','Management','ManagementSpec','Material','MaterialInventory','MaterialMove','Process','ProcessResult','Routing','RoutingProcess','Spec','SpecResult','WhereHouse'];
const PROCS = ['InputPlan_Save','InputPlan_Delete','Lot_Create','Lot_Delete','Lot_Process_Run','Lot_Process_Cancel','LotStop_Stop','LotStop_Release','MachineStop_Stop','MachineStop_Release','SpecResult_Save','MaterialInventory_Create','MaterialMove_Moving2'];
let pool; const getPool = async () => (pool && pool.connected) ? pool : (pool = await new sql.ConnectionPool(cfg).connect());
const p2 = n => String(n).padStart(2, '0');
const fd = (d, only) => { if (!(d instanceof Date)) return d; const y = d.getFullYear(); if (y < 1901) return ''; const s = `${y}-${p2(d.getMonth() + 1)}-${p2(d.getDate())}`; return only ? s : `${s} ${p2(d.getHours())}:${p2(d.getMinutes())}:${p2(d.getSeconds())}`; };
const rows = rs => rs.map(r => { const o = {}; for (const k in r) o[k] = typeof r[k] === 'string' ? r[k].trimEnd() : fd(r[k], rs.columns[k] && rs.columns[k].type === sql.Date); return o; });
const toDate = v => (v === '' || v == null) ? new Date('1900-01-01T00:00:00') : new Date(String(v).replace(' ', 'T'));
const meta = {};
async function getMeta(t) {
  if (!TABLES.includes(t)) throw new Error('허용되지 않은 테이블: ' + t);
  if (meta[t]) return meta[t];
  const r = await (await getPool()).request().input('t', t).query(`SELECT c.name, ty.name AS type, c.is_identity AS id FROM sys.columns c JOIN sys.types ty ON ty.user_type_id=c.user_type_id WHERE c.object_id=OBJECT_ID('dbo.'+QUOTENAME(@t))`);
  if (!r.recordset.length) throw new Error(`TESTDB 에 dbo.${t} 테이블이 없습니다 — sql/01_TESTDB_schema.sql 을 먼저 실행하세요`);
  return meta[t] = Object.fromEntries(r.recordset.map(c => [c.name, c]));
}
const val = (c, v) => /date/.test(c.type) ? toDate(v) : /int|numeric|decimal|float|real|money/.test(c.type) ? (v === '' || v == null ? 0 : Number(v)) : (v ?? '');
async function tableOp(t, b) {
  const m = await getMeta(t), rq = (await getPool()).request(); let i = 0; const stamp = { EventTime: new Date(), EventUser: b.user || 'SYSTEM' };
  const bind = (c, v) => { const n = 'p' + (i++); rq.input(n, val(m[c], v)); return '@' + n; };
  const where = () => { const ks = Object.keys(b.pk || {}); if (!ks.length) throw new Error('PK 누락'); return ks.map(k => { if (!m[k]) throw new Error('알 수 없는 컬럼: ' + k); return `[${k}]=${bind(k, b.pk[k])}`; }).join(' AND '); };
  if (b.op === 'ins') {
    const d = { ...b.row, ...stamp }, cs = Object.keys(d).filter(c => m[c] && !m[c].id);
    await rq.query(`INSERT INTO dbo.[${t}] (${cs.map(c => `[${c}]`).join(',')}) VALUES (${cs.map(c => bind(c, d[c])).join(',')})`);
  } else if (b.op === 'upd') {
    const d = { ...b.row, ...stamp }, cs = Object.keys(d).filter(c => m[c] && !m[c].id && !(c in (b.pk || {})));
    const set = cs.map(c => `[${c}]=${bind(c, d[c])}`).join(','); await rq.query(`UPDATE dbo.[${t}] SET ${set} WHERE ${where()}`);
  } else if (b.op === 'del') await rq.query(`DELETE FROM dbo.[${t}] WHERE ${where()}`);
  else throw new Error('알 수 없는 작업');
}
async function exec(proc, params) {
  if (!PROCS.includes(proc)) throw new Error('허용되지 않은 프로시저: ' + proc);
  const rq = (await getPool()).request();
  for (const k in params) { let v = params[k]; if (k === 'EventTime') v = toDate(v); rq.input(k, v); }
  const r = await rq.execute('dbo.' + proc);
  if (r.returnValue < 0) throw new Error(`${proc} 실패 (코드 ${r.returnValue})`);
  return { ok: true, rv: r.returnValue };
}
const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.txt': 'text/plain; charset=utf-8', '.ico': 'image/x-icon' };
const WEB = path.resolve(E.WEB_DIR || path.join(__dirname, '..', 'testmes'));
const body = req => new Promise((ok, no) => { let s = ''; req.on('data', c => { s += c; if (s.length > 5e6) req.destroy(); }); req.on('end', () => { try { ok(s ? JSON.parse(s) : {}); } catch (e) { no(e); } }); });
const send = (res, code, o) => { res.writeHead(code, { 'Content-Type': 'application/json; charset=utf-8' }); res.end(JSON.stringify(o)); };
http.createServer(async (req, res) => {
  const u = new URL(req.url, 'http://x');
  try {
    if (u.pathname === '/api/health') { const r = await (await getPool()).request().query('SELECT DB_NAME() AS db'); const t = await (await getPool()).request().query(`SELECT COUNT(*) AS n FROM sys.tables WHERE name IN (${TABLES.map(x => `'${x}'`)})`); return send(res, 200, { db: r.recordset[0].db, tables: t.recordset[0].n, expected: TABLES.length }); }
    if (u.pathname === '/api/tables' && req.method === 'GET') { const p = await getPool(), out = {}; for (const t of TABLES) { try { const r = await p.request().query(`SELECT * FROM dbo.[${t}] WITH(NOLOCK)`); out[t] = rows(r.recordset); } catch (e) { if (/Invalid object name/.test(e.message)) throw new Error(`TESTDB 에 dbo.${t} 테이블이 없습니다 — sql/01_TESTDB_schema.sql 을 먼저 실행하세요`); throw e; } } return send(res, 200, out); }
    if (u.pathname === '/api/exec' && req.method === 'POST') { const b = await body(req); return send(res, 200, await exec(b.proc, b.params || {})); }
    if (u.pathname.startsWith('/api/table/') && req.method === 'POST') { await tableOp(decodeURIComponent(u.pathname.slice(11)), await body(req)); return send(res, 200, { ok: true }); }
    if (u.pathname.startsWith('/api/')) return send(res, 404, { error: 'not found' });
    let f = path.join(WEB, decodeURIComponent(u.pathname === '/' ? '/index.html' : u.pathname)); f = path.resolve(f);
    if (!f.startsWith(WEB) || !MIME[path.extname(f)] || !fs.existsSync(f)) { res.writeHead(404); return res.end('Not found'); }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(f)] }); fs.createReadStream(f).pipe(res);
  } catch (e) { console.error(e.message); send(res, 500, { error: e.message }); }
}).listen(+E.PORT || 3000, E.HOST || '127.0.0.1', () => {
  console.log(`testmes 서버: http://${E.HOST || '127.0.0.1'}:${E.PORT || 3000}/   (웹: ${WEB})`);
  getPool().then(() => console.log(`SQL Server 연결 성공: ${E.DB_SERVER},${E.DB_PORT} / ${E.DB_NAME}`)).catch(e => console.error('SQL Server 연결 실패:', e.message));
});
