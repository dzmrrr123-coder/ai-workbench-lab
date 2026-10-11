/**
 * Static file server for local preview, built from node: built-ins only so the
 * project stays dependency-free. ES modules cannot be loaded over file://,
 * so the page needs a real origin to run.
 *
 *   node serve.mjs           -> http://localhost:8080/
 *   PORT=3000 node serve.mjs
 */
import { createServer } from 'node:http'
import { readFile } from 'node:fs/promises'
import { extname, resolve, sep } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = resolve(fileURLToPath(new URL('.', import.meta.url)))
const PORT = Number(process.env.PORT ?? 8080)

const CONTENT_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
}

const server = createServer(async (request, response) => {
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    respond(response, 405, 'method not allowed')
    return
  }

  const pathname = decodePath(request.url)
  if (pathname === null) {
    respond(response, 400, 'bad request')
    return
  }

  const requested = pathname === '/' ? 'login.html' : pathname.replace(/^\/+/, '')
  const target = resolve(ROOT, requested)

  // Refuse anything that escapes the project directory.
  if (target !== ROOT && !target.startsWith(ROOT + sep)) {
    respond(response, 403, 'forbidden')
    return
  }

  try {
    const body = await readFile(target)
    response.writeHead(200, {
      'content-type': CONTENT_TYPES[extname(target)] ?? 'application/octet-stream',
      'cache-control': 'no-store',
    })
    response.end(request.method === 'HEAD' ? undefined : body)
  } catch {
    respond(response, 404, 'not found')
  }
})

server.listen(PORT, () => {
  console.log('login demo: http://localhost:' + PORT + '/')
})

function decodePath(url) {
  try {
    return decodeURIComponent(new URL(url, 'http://localhost').pathname)
  } catch {
    return null
  }
}

function respond(response, status, text) {
  response.writeHead(status, { 'content-type': 'text/plain; charset=utf-8' })
  response.end(text)
}
