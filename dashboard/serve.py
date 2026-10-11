#!/usr/bin/env python
"""Read-only dev server for the Workbench Lab dashboard.

Serves the lab root as static files, plus a small allowlisted mount at
/global/ that maps to the user's opencode config directory.

Why the mount exists: opencode.jsonc and the live capability-graph.json live
in ~/.config/opencode/, which is outside the lab tree. Without the mount the
dashboard's Config tab can only report "not found" -- a true but useless state.

Safety properties, deliberate rather than incidental:
  * binds 127.0.0.1 only (loopback, not reachable off-host)
  * GET/HEAD only; no directory traversal, no upload, no exec
  * /global/ is an explicit allowlist, not a general file bridge
  * the allowlist is config inspection files, which carry no credentials;
    .env / secret / key files are excluded by name and by extension

Run:  python dashboard/serve.py [port]
"""

from __future__ import annotations

import http.server
import os
import socketserver
import sys
from pathlib import Path

LAB_ROOT = Path(__file__).resolve().parent.parent
GLOBAL_ROOT = Path(os.environ.get("OPENCODE_CONFIG_DIR") or (Path.home() / ".config" / "opencode"))

# Only these names may be read through /global/.
GLOBAL_ALLOWLIST = {
    "opencode.jsonc",
    "opencode.json",
    "capability-graph.json",
    "verification-map.json",
    "AGENTS.md",
    "SKILL_CATALOG.md",
    "registration.json",
}

BLOCKED_SUFFIXES = {".env", ".key", ".pem", ".pfx", ".p12", ".crt"}
BLOCKED_STEMS = {"secrets", "credentials", "auth", "token", "id_rsa", "id_ed25519"}


def _is_allowed(name: str) -> bool:
    if name not in GLOBAL_ALLOWLIST:
        return False
    path = Path(name)
    if path.suffix.lower() in BLOCKED_SUFFIXES:
        return False
    if path.stem.lower() in BLOCKED_STEMS:
        return False
    return True


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(LAB_ROOT), **kwargs)

    def _resolve(self, path: str):
        """Map a URL path to (filesystem_path, as_json) or (None, None)."""
        clean = path.split("?", 1)[0].split("#", 1)[0].lstrip("/")

        if clean.startswith("global/"):
            name = clean[len("global/"):]
            if "/" in name or not _is_allowed(name):
                return None, None
            target = GLOBAL_ROOT / name
            if not target.is_file():
                return None, None
            return target, True

        # Reject traversal anywhere in the tree.
        if ".." in Path(clean).parts:
            return None, None

        target = (LAB_ROOT / clean) if clean else LAB_ROOT
        try:
            resolved = target.resolve()
            resolved.relative_to(LAB_ROOT.resolve())
        except (ValueError, OSError):
            return None, None
        return resolved, False

    def do_GET(self):  # noqa: N802
        target, is_global = self._resolve(self.path)

        if target is None:
            self.send_error(404, "Not found or not allowlisted")
            return

        if target.is_dir():
            # Serve the directory listing only if it is a real lab directory.
            if is_global:
                self.send_error(404, "Not found")
                return
            return super().do_GET()

        try:
            data = target.read_bytes()
        except OSError as exc:
            self.send_error(404, f"Unreadable: {exc.strerror}")
            return

        # guess_type returns a str (e.g. "text/css"), not a tuple -- do not index it.
        ctype = self.guess_type(str(target)) or "application/octet-stream"
        if is_global and target.suffix == ".jsonc":
            ctype = "text/plain; charset=utf-8"

        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        # This server only ever reads files; make that explicit to the browser.
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(data)

    do_HEAD = do_GET

    def log_message(self, fmt, *args):
        sys.stderr.write("%s - %s\n" % (self.log_date_time_string(), fmt % args))


def main() -> int:
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8899

    if not GLOBAL_ROOT.is_dir():
        print(f"note: global config dir not found at {GLOBAL_ROOT}; /global/ will 404")

    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("127.0.0.1", port), Handler) as httpd:
        print(f"serving {LAB_ROOT} on http://127.0.0.1:{port}/dashboard/index.html")
        print(f"global mount -> {GLOBAL_ROOT} (allowlist: {len(GLOBAL_ALLOWLIST)} files)")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nstopped")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())