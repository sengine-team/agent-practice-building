// 8 byte ranges split at whitespace; one worker_thread per range counts into its own Map; maps merged.
const { Worker, isMainThread, parentPort, workerData } = require("worker_threads");
const fs = require("fs");
const isSpace = (b) => b === 32 || (b >= 9 && b <= 13);
if (isMainThread) {
  const buf = fs.readFileSync(process.argv[2]);
  const n = 8, jobs = []; let start = 0;
  for (let i = 1; i <= n; i++) {
    let end = i === n ? buf.length : Math.max(Math.floor(buf.length * i / n), start);
    while (end < buf.length && !isSpace(buf[end])) end++;
    jobs.push([start, end]); start = end;
  }
  const shared = new Uint8Array(new SharedArrayBuffer(buf.length)); shared.set(buf);
  Promise.all(jobs.map(([s, e]) => new Promise((res, rej) => {
    const w = new Worker(__filename, { workerData: { shared, s, e } });
    w.on("message", res); w.on("error", rej);
  }))).then((parts) => {
    const counts = new Map(); let total = 0;
    for (const p of parts) for (const [w, c] of p) { counts.set(w, (counts.get(w) || 0) + c); total += c; }
    let bw = "", bn = -1;
    for (const [w, c] of counts) if (c > bn || (c === bn && w < bw)) { bw = w; bn = c; }
    console.log(total, counts.size, bw, bn);
  });
} else {
  const { shared, s, e } = workerData;
  const text = Buffer.from(shared.buffer, s, e - s).toString("utf8").toLowerCase();
  const m = new Map();
  for (const w of text.split(/\s+/)) if (w !== "") m.set(w, (m.get(w) || 0) + 1);
  parentPort.postMessage(m);
}
