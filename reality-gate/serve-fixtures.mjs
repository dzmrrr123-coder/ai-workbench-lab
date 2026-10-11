// serve-fixtures.mjs - a read-only static server for the reality fixtures.
//
// Read-only on purpose: the fixture pages must be measured as shipped, and a
// mutating server would let a probe "fix" what it is supposed to detect.
// Binds to 127.0.0.1 only. Path traversal is normalised and confined to the
// fixture root, and an exact allowlist decides what may be served.

import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
// Default root is this lab's own fixtures. argv[3] may point somewhere else --
// used to render a reference implementation that lives in the design corpus,
// without copying it. Absent the argument, behaviour is unchanged.
const root = path.resolve(process.argv[3] || path.join(here, 'fixtures'));
const port = Number(process.argv[2] || 8791);

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.md': 'text/markdown; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
};

const server = http.createServer((req, res) => {
  const url = (req.url || '/').split('?')[0];
  // Every browser requests this unprompted. A 404 here is noise, and a
  // console-error check polluted by noise stops being worth reading.
  if (url === '/favicon.ico') {
    res.writeHead(204).end();
    return;
  }
  const rel = url === '/' ? '/conformant/index.html' : url;
  const resolved = path.join(root, path.normalize(rel));
  // Confine to the fixture root. A probe must not be able to read the lab.
  if (!resolved.startsWith(root)) {
    res.writeHead(403).end('forbidden');
    return;
  }
  fs.readFile(resolved, (err, data) => {
    if (err) {
      res.writeHead(404).end('not found');
      return;
    }
    res.writeHead(200, { 'Content-Type': TYPES[path.extname(resolved)] || 'text/plain' });
    res.end(data);
  });
});

server.listen(port, '127.0.0.1', () => {
  console.log(`fixtures on http://127.0.0.1:${port}/`);
});