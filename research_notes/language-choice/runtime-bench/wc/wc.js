const fs = require("fs");
const text = fs.readFileSync(process.argv[2], "utf8").toLowerCase();
const counts = new Map();
let total = 0;
for (const w of text.split(/\s+/)) {
  if (w === "") continue;
  counts.set(w, (counts.get(w) || 0) + 1);
  total++;
}
let bw = "", bn = -1;
for (const [w, n] of counts) if (n > bn || (n === bn && w < bw)) { bw = w; bn = n; }
console.log(total, counts.size, bw, bn);
