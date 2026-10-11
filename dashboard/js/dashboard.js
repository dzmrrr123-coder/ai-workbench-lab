/* AI Workbench Lab Dashboard
   Implements DESIGN-DIRECTION.md.

   Data discipline: every number on this screen is read from a file on disk.
   Nothing is inferred, defaulted, or synthesised. A file that is missing
   renders as an explicit error naming the path, never as a zero and never as
   a plausible-looking default. */

/* Served by dashboard/serve.py. The lab root is static; /global/ is an
   allowlisted read-only mount of ~/.config/opencode, because the live
   capability graph and opencode.jsonc live outside the lab tree. */
const SOURCES = {
  // Prefer the live registry beside AGENTS.md; fall back to the lab snapshot.
  capabilities: '../global/capability-graph.json',
  capabilitiesFallback: '../v4/CAPABILITY-GRAPH.json',
  config: '../global/opencode.jsonc',
  gate: '../wb-check-state.json',
  patterns: 'pattern-analysis.json',
  templates: '../templates/TEMPLATE_REGISTRY.json',
  workflows: '../.github/workflows',
};

const state = {
  capabilities: [],
  capabilitySource: null,
  validityWindowDays: null,
  gate: null,
  patterns: null,
  templates: [],
  filter: { text: '', category: '' },
};

const $ = (sel) => document.querySelector(sel);
const $$ = (sel) => Array.from(document.querySelectorAll(sel));

/* ---------- loaders ---------- */

async function loadText(path) {
  const res = await fetch(path, { cache: 'no-store' });
  if (!res.ok) throw new Error(`${res.status} ${res.statusText}`);
  return res.text();
}

async function loadJSON(path) {
  return JSON.parse(await loadText(path));
}

/* jsonc -> json. Strips // and /* *\/ comments outside strings only. */
function stripJSONC(input) {
  let out = '';
  let inString = false;
  let inLine = false;
  let inBlock = false;
  let escaped = false;

  for (let i = 0; i < input.length; i++) {
    const c = input[i];
    const n = input[i + 1];

    if (inLine) {
      if (c === '\n') { inLine = false; out += c; }
      continue;
    }
    if (inBlock) {
      if (c === '*' && n === '/') { inBlock = false; i++; }
      else if (c === '\n') out += c;
      continue;
    }
    if (inString) {
      out += c;
      if (escaped) escaped = false;
      else if (c === '\\') escaped = true;
      else if (c === '"') inString = false;
      continue;
    }
    if (c === '"') { inString = true; out += c; continue; }
    if (c === '/' && n === '/') { inLine = true; i++; continue; }
    if (c === '/' && n === '*') { inBlock = true; i++; continue; }
    out += c;
  }
  return out;
}

async function tryPaths(paths) {
  const failures = [];
  for (const p of paths) {
    try {
      return { data: await loadText(p), path: p };
    } catch (err) {
      failures.push(`${p} (${err.message})`);
    }
  }
  const e = new Error('not found');
  e.detail = failures.join('; ');
  throw e;
}

/* ---------- helpers ---------- */

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text != null) node.textContent = text;
  return node;
}

function fmtBytes(n) {
  if (n == null) return '--';
  const units = ['B', 'KB', 'MB', 'GB'];
  let i = 0;
  while (n >= 1024 && i < units.length - 1) { n /= 1024; i++; }
  return `${n.toFixed(i === 0 ? 0 : 1)} ${units[i]}`;
}

function fmtWhen(iso) {
  if (!iso) return '--';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return String(iso);
  return d.toLocaleString();
}

/* Refused default #2: a stat with no file behind it shows the missing path,
   never 0 and never a delta. */
function statCard(value, label, source, missing) {
  const card = el('div', 'stat-card');
  const v = el('div', missing ? 'stat-value missing' : 'stat-value', missing ? '--' : String(value));
  card.append(v, el('div', 'stat-label', label));
  if (source) card.append(el('div', 'stat-source', source));
  return card;
}

function errorBanner(message, detail) {
  const box = el('div', 'error-banner');
  box.append(el('strong', null, message));
  if (detail) box.append(el('div', null, detail));
  return box;
}

/* ---------- capabilities ---------- */

async function loadCapabilities() {
  const paths = [SOURCES.capabilities, SOURCES.capabilitiesFallback];
  try {
    const { data, path } = await tryPaths(paths);
    const parsed = JSON.parse(data);
    state.capabilities = Array.isArray(parsed.capabilities) ? parsed.capabilities : [];
    state.capabilitySource = path;
    state.capabilityGraphNote = parsed._note || null;
    state.stalenessRule = parsed._stalenessRule || null;
    state.claimRule = parsed.claimRule || null;
    state.validityWindowDays = Number.isFinite(parsed.validityWindowDays)
      ? parsed.validityWindowDays
      : null;
  } catch (err) {
    state.capabilities = [];
    state.capabilitySource = null;
    state.capabilityError = err.detail || err.message;
  }
}

/* The registry is a CACHE, NOT AN ORACLE: availability is an observation that
   decays (AGENTS.md 11, and the file's own _stalenessRule). Age each row
   against the file's own validityWindowDays and surface the verdict. */
function stalenessOf(cap) {
  if (!cap.lastObserved) return { ageDays: null, stale: null, label: 'not recorded' };

  const observed = new Date(cap.lastObserved);
  if (Number.isNaN(observed.getTime())) {
    return { ageDays: null, stale: null, label: `unparsed: ${cap.lastObserved}` };
  }

  const ageDays = Math.floor((Date.now() - observed.getTime()) / 86400000);
  const window = state.validityWindowDays;
  const stale = window != null ? ageDays > window : null;

  // "within window" is the boring default and costs a third line; only the
  // failing verdict earns ink.
  const verdict = stale === true ? ' STALE' : '';
  return { ageDays, stale, label: `${cap.lastObserved} · ${ageDays}d${verdict}` };
}

function renderCapabilities() {
  const tbody = $('#skills-table tbody');
  tbody.replaceChildren();

  const { text, category } = state.filter;
  const rows = state.capabilities.filter((c) => {
    if (category && c.category !== category) return false;
    if (!text) return true;
    const hay = `${c.name} ${c.category} ${c.scope || ''}`.toLowerCase();
    return hay.includes(text.toLowerCase());
  });

  for (const c of rows) {
    const tr = el('tr');

    const nameTd = el('td', 'cell-name');
    nameTd.append(document.createTextNode(c.name));
    if (c._note) nameTd.append(el('span', 'cell-note', c._note));
    nameTd.setAttribute('data-label', 'Name');
    tr.append(nameTd);

    const catTd = el('td', 'mono', c.category || '--');
    catTd.setAttribute('data-label', 'Category');
    tr.append(catTd);

    /* signature anchor: availability rail + explicit observation age */
    const obs = stalenessOf(c);
    const avTd = el('td', `row-availability av-${c.availability || 'UNKNOWN'}`);
    avTd.append(el('span', `badge badge-${c.availability || 'UNKNOWN'}`, c.availability || 'UNKNOWN'));
    const obsLine = el('div', 'cell-note', obs.label);
    if (obs.stale) obsLine.classList.add('cell-stale');
    avTd.append(obsLine);
    avTd.setAttribute('data-label', 'Availability');
    tr.append(avTd);

    const riskTd = el('td', `mono risk-${c.risk || 'unknown'}`, c.risk || '--');
    riskTd.setAttribute('data-label', 'Risk');
    tr.append(riskTd);

    const useTd = el('td', 'cell-muted', c.expectedUse || '--');
    useTd.setAttribute('data-label', 'Expected use');
    tr.append(useTd);

    const actTd = el('td');
    const btn = el('button', 'btn btn-secondary', 'Inspect');
    btn.addEventListener('click', () => openSkillModal(c, state.capabilitySource));
    actTd.append(btn);
    actTd.setAttribute('data-label', 'Actions');
    tr.append(actTd);

    tbody.append(tr);
  }

  // stats, all read from the graph file itself
  const stats = $('#skills-stats');
  stats.replaceChildren();
  const missing = state.capabilities.length === 0;
  const byAvail = state.capabilities.reduce((acc, c) => {
    const k = c.availability || 'UNKNOWN';
    acc[k] = (acc[k] || 0) + 1;
    return acc;
  }, {});

  stats.append(statCard(state.capabilities.length, 'Capabilities', state.capabilitySource, missing));
  stats.append(statCard(byAvail.AVAILABLE || 0, 'AVAILABLE', null, missing));
  stats.append(statCard(byAvail.DEGRADED || 0, 'DEGRADED', null, missing));
  stats.append(statCard(byAvail.UNAVAILABLE || 0, 'UNAVAILABLE', null, missing));

  // A stale AVAILABLE is a fabrication vector -- count it where it is visible.
  const staleCount = state.capabilities.filter((c) => stalenessOf(c).stale === true).length;
  stats.append(
    statCard(
      staleCount,
      `STALE (past ${state.validityWindowDays ?? '?'}d window)`,
      'lastObserved vs validityWindowDays',
      missing
    )
  );

  if (state.capabilityError) {
    stats.before
      ? null
      : $('#skills-table').before(
          errorBanner('Capability graph could not be loaded', state.capabilityError)
        );
  }
}

function openSkillModal(cap, source) {
  $('#modal-title').textContent = cap.name;
  const body = $('#modal-body');
  body.replaceChildren();

  const obs = stalenessOf(cap);
  const rows = [
    ['Category', cap.category],
    ['Availability', cap.availability],
    ['Last observed', obs.ageDays === null ? obs.label : `${cap.lastObserved} (${obs.ageDays}d ago)`],
    ['Verdict', obs.stale === null ? 'no validity window in file' : obs.stale ? 'STALE -- re-probe before relying on it' : `within ${state.validityWindowDays}d window`],
    ['Source', source || '--'],
    ['Scope', cap.scope],
    ['Permission boundary', cap.permissionBoundary],
    ['Expected use', cap.expectedUse],
    ['Risk', cap.risk],
    ['Verification ability', cap.verificationAbility],
    ['Fallback', cap.fallback],
    ['Dependencies', Array.isArray(cap.dependencies) ? cap.dependencies.join(', ') || 'none' : 'none'],
  ];

  if (cap._note) rows.push(['_note', cap._note]);

  for (const [k, v] of rows) {
    const row = el('div', 'detail-row');
    row.append(el('div', 'detail-key', k), el('div', 'detail-val', v == null ? '--' : String(v)));
    body.append(row);
  }

  if (state.claimRule) {
    body.append(el('div', 'decision-note', state.claimRule));
  }

  const modal = $('#skill-modal');
  if (typeof modal.showModal === 'function') modal.showModal();
  else modal.setAttribute('open', '');
}

function closeModal() {
  const modal = $('#skill-modal');
  if (typeof modal.close === 'function') modal.close();
  else modal.removeAttribute('open');
}

/* ---------- config ---------- */

async function loadConfig() {
  const container = $('#config-sections');
  container.replaceChildren();

  const targets = [
    { label: 'opencode config', paths: [SOURCES.config], jsonc: true },
    { label: 'verification map', paths: ['../global/verification-map.json'], jsonc: false },
    { label: 'gate state (wb-check-state.json)', paths: [SOURCES.gate], jsonc: false },
  ];

  for (const target of targets) {
    const details = el('details', 'config-file');
    const summary = el('summary', 'config-file-header');

    const pathSpan = el('span', 'config-path', target.paths[0]);
    summary.append(el('span', 'config-label', target.label), pathSpan);

    let body;
    try {
      const { data, path } = await tryPaths(target.paths);
      let text = data;
      let bytes = new Blob([data]).size;
      if (target.jsonc) {
        try {
          text = JSON.stringify(JSON.parse(stripJSONC(data)), null, 2);
          pathSpan.textContent = path;
        } catch (err) {
          text = data;
        }
      }
      body = el('pre', 'config-body', text);
      summary.append(el('span', 'config-meta', fmtBytes(bytes)));
    } catch (err) {
      body = el('div', 'config-error', `Not loaded. Tried: ${target.paths.join(', ')}`);
      summary.append(el('span', 'config-meta', 'unavailable'));
    }

    details.append(summary, body);
    container.append(details);
  }
}

/* ---------- patterns ---------- */

async function loadPatterns() {
  const content = $('#patterns-content');
  const stats = $('#patterns-stats');
  const stamp = $('#patterns-updated');
  content.replaceChildren();
  stats.replaceChildren();

  let data;
  try {
    data = await loadJSON(SOURCES.patterns);
  } catch (err) {
    stamp.textContent = 'not loaded';
    stats.append(statCard('--', 'Invocations', SOURCES.patterns, true));
    content.replaceChildren(
      errorBanner(
        'Pattern analysis file not found',
        `${SOURCES.patterns} is produced by the Pattern Miner workflow. No data has been generated in this workspace yet.`
      )
    );
    return;
  }

  state.patterns = data;
  stamp.textContent = `loaded ${fmtWhen(data.analysis_date)}`;

  stats.append(statCard(data.total_invocations, 'Invocations', SOURCES.patterns, false));
  stats.append(statCard(data.unique_skills_used, 'Unique skills', null, false));
  stats.append(statCard((data.candidates_for_promotion || []).length, 'Promotion candidates', null, false));
  stats.append(statCard((data.unused_skills || []).length, 'Unused skills', null, false));

  // frequency as bars -- refused default #3 forbids a pie here
  const freq = data.skill_frequency || {};
  const entries = Object.entries(freq).sort((a, b) => b[1] - a[1]);
  if (entries.length) {
    const max = entries[0][1];
    const list = el('div');
    list.append(el('h3', null, 'Invocation frequency'));
    for (const [name, count] of entries) {
      const row = el('div', 'pattern-bar-row');
      row.append(el('div', 'pattern-bar-label', name));
      const track = el('div', 'pattern-bar-track');
      const fill = el('div', 'pattern-bar-fill');
      fill.style.width = `${Math.max(2, (count / max) * 100)}%`;
      track.append(fill);
      row.append(track, el('div', 'pattern-bar-value', String(count)));
      list.append(row);
    }
    content.append(list);
  }

  const candidates = data.candidates_for_promotion || [];
  if (candidates.length) {
    const wrap = el('div', 'candidate-list');
    wrap.append(el('h3', null, 'Promotion candidates'));
    for (const c of candidates) {
      const box = el('div', 'candidate');
      box.append(el('div', 'candidate-name', c.skill));
      box.append(el('div', 'candidate-reason', c.reason));
      wrap.append(box);
    }
    wrap.append(
      el(
        'div',
        'decision-note',
        'These are PROPOSED only. AGENTS.md section 3 requires human review before any skill is promoted to the global workbench, and a code change matching a proposal is not adoption.'
      )
    );
    content.append(wrap);
  }
}

/* ---------- templates ---------- */

async function loadTemplates() {
  const grid = $('#template-grid');
  grid.replaceChildren();

  let data;
  try {
    data = await loadJSON(SOURCES.templates);
  } catch (err) {
    grid.append(errorBanner('Template registry not loaded', SOURCES.templates));
    return;
  }

  state.templates = data.templates || [];
  for (const t of state.templates) {
    const card = el('div', 'template-card');
    card.append(el('div', 'template-id', t.id));
    card.append(el('div', 'template-desc', t.description || ''));

    const stack = el('div', 'stack-list');
    for (const s of t.stack || []) stack.append(el('span', 'stack-tag', s));
    card.append(stack);

    const flags = el('div', 'template-flags');
    flags.append(el('span', t.docker ? 'flag-on' : 'flag-off', t.docker ? 'docker' : 'no docker'));
    flags.append(el('span', t.ci ? 'flag-on' : 'flag-off', t.ci ? 'ci' : 'no ci'));
    card.append(flags);

    grid.append(card);
  }
}

/* ---------- workflows ---------- */

async function loadWorkflows() {
  const grid = $('#workflow-grid');
  grid.replaceChildren();

  const res = await fetch(SOURCES.workflows, { cache: 'no-store' });
  if (!res.ok) {
    grid.append(errorBanner('Workflow directory not readable', SOURCES.workflows));
    return;
  }

  const html = await res.text();
  // Python's SimpleHTTPRequestHandler emits bare hrefs ("ci.yml"); a GitHub
  // tree view emits prefixed ones (".../workflows/ci.yml"). Accept both.
  const names = Array.from(html.matchAll(/href="([^"]+\.ya?ml)"/gi)).map((m) =>
    decodeURIComponent(m[1].split('/').pop())
  );
  const found = names.length ? Array.from(new Set(names)) : [];

  if (!found.length) {
    grid.append(
      errorBanner(
        'No workflow files listed',
        `${SOURCES.workflows} responded but contained no .yml entries. The directory may be empty or the listing format changed.`
      )
    );
    return;
  }

  for (const name of found) {
    const card = el('div', 'workflow-card st-unknown');
    card.append(el('div', 'workflow-name', name));
    card.append(el('div', 'workflow-purpose', 'Run status is not observable from the workspace. GitHub Actions results live on the remote and are NOT fetched here.'));
    card.append(el('div', 'workflow-trigger', 'status: not observed'));
    grid.append(card);
  }
}

/* ---------- tabs ---------- */

function initTabs() {
  for (const btn of $$('.nav-btn')) {
    btn.addEventListener('click', () => {
      $$('.nav-btn').forEach((b) => b.classList.remove('active'));
      $$('.tab-panel').forEach((p) => p.classList.remove('active'));
      btn.classList.add('active');
      const panel = $(`#tab-${btn.dataset.tab}`);
      if (panel) panel.classList.add('active');
    });
  }
}

/* ---------- boot ---------- */

async function boot() {
  initTabs();

  const status = $('#global-status');
  const setStatus = (cls, text) => {
    status.className = `status-indicator ${cls}`;
    status.lastElementChild.textContent = text;
  };

  const results = await Promise.allSettled([
    loadCapabilities(),
    loadGate(),
    loadTemplates(),
  ]);

  const failed = results.filter((r) => r.status === 'rejected');
  setStatus(failed.length ? 'warn' : 'ok', failed.length ? 'partial' : 'local files loaded');

  renderCapabilities();
  await loadConfig();
  await loadPatterns();
  await loadWorkflows();

  $('#skills-search').addEventListener('input', (e) => {
    state.filter.text = e.target.value;
    renderCapabilities();
  });
  $('#skills-category').addEventListener('change', (e) => {
    state.filter.category = e.target.value;
    renderCapabilities();
  });
  $('#refresh-config').addEventListener('click', loadConfig);
  $('#refresh-patterns').addEventListener('click', loadPatterns);
  $('#refresh-ci').addEventListener('click', loadWorkflows);
  $('#download-config').addEventListener('click', () => {
    const blob = new Blob([JSON.stringify(state.patterns ?? {}, null, 2)], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = 'dashboard-state.json';
    a.click();
    URL.revokeObjectURL(a.href);
  });
  $('.modal-close').addEventListener('click', closeModal);

  $('#footer-time').textContent = `refreshed ${new Date().toLocaleTimeString()}`;
}

/* Observed in wb-status.ps1 output, not a field in the JSON -- deliberately
   not used as an observation date. Per-capability lastObserved is the source. */
async function loadGate() {
  try {
    state.gate = await loadJSON(SOURCES.gate);
  } catch {
    state.gate = null;
  }
}

boot();