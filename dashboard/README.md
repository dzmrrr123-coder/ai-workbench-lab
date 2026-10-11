# Workbench Lab Dashboard

Read-only introspection surface for the workbench: capability registry, config,
mined patterns, template catalog, and CI/CD workflow inventory.

## Run it

```powershell
python dashboard\serve.py 8899
# open http://127.0.0.1:8899/dashboard/index.html
```

`serve.py` is required rather than opening `index.html` directly: the page
fetches sibling files, and `file://` blocks those requests.

## What it shows

| Tab | Source | Live? |
|---|---|---|
| Skills | `~/.config/opencode/capability-graph.json` (falls back to `v4/`) | yes |
| Config | `~/.config/opencode/opencode.jsonc`, `verification-map.json`, `wb-check-state.json` | yes |
| Patterns | `dashboard/pattern-analysis.json` | only if the pattern miner has run |
| Templates | `templates/TEMPLATE_REGISTRY.json` | yes |
| CI/CD | `.github/workflows/` | file list only |

## Two things worth knowing

**Staleness is computed, not asserted.** The capability graph is a cache with a
`validityWindowDays` (currently 30) and a per-capability `lastObserved`. Each row
shows its own observation age, and any capability past the window is counted and
labelled `STALE`. An `AVAILABLE` badge past its window is a fabrication vector —
the registry records what was true when observed, not what is true now.

**Missing data says so.** A file that is not present renders as `--` with the
path that was tried, never as `0` and never as an invented number. `pattern-analysis.json`
is absent unless the pattern miner has run, so the Patterns tab starts empty by
design.

## Safety of `serve.py`

- binds `127.0.0.1` only
- GET/HEAD only
- `/global/` is a fixed allowlist of config-inspection files, not a file bridge
- `.env`, `*.key`, `*.pem`, `*.pfx`, `*.crt` and credential-named files are rejected
- traversal outside the lab root is rejected

The global config it exposes (`opencode.jsonc`) contains MCP definitions only —
no credentials. Verify before widening the allowlist.

## Files

```
dashboard/
  index.html                      shell + tab panels
  css/dashboard.css               tokens, layout, responsive
  js/dashboard.js                 loaders, rendering, staleness
  serve.py                        read-only dev server
  DESIGN-DIRECTION.md             visual direction (PROPOSED)
  pattern-analysis.fixture.json   sample input for developing the Patterns tab
```

## Developing the Patterns tab

`pattern-analysis.json` is generated output and is not committed. To exercise the
populated render path, copy the fixture and refresh:

```powershell
Copy-Item dashboard\pattern-analysis.fixture.json dashboard\pattern-analysis.json
```

Delete it afterwards — the fixture is invented data and must not be mistaken for
a real mining run.

## Design

`DESIGN-DIRECTION.md` records the palette, scale, signature anchor, and three
refused defaults. It is `PROPOSED`: the visual identity stays human-owned, and
the tokens in `css/dashboard.css` implement that draft rather than establishing it.