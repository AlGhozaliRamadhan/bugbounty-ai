---
title: Prototype pollution — sources, sinks, gadgets
date: 2026-12-13
type: technique
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/web-security/prototype-pollution (Academy headings probed live 2026-12-13)
  - https://portswigger.net/research/dom-invader-v3 (gadget-scan context, live probe 2026-12-13)
---

# Prototype pollution

Distilled from PortSwigger Academy (verified live 2026-12-13). Fills the
"prototype pollution and JS supply chain" slot in `_index.md` (supply-chain
half: see the XZ case in `cve-casebook-2024-2026.md`).

## Mechanism in one paragraph

JavaScript objects inherit from `Object.prototype`. If attacker JSON
like `{"__proto__": {"polluted": "x"}}` (or `constructor.prototype`
paths) is recursively merged/copied into an object without filtering,
the assignment lands on the shared prototype — and *every* object in
the process now "has" that property. Pollution itself is usually just
denial-of-state; impact comes from **gadgets**: existing code that reads
the polluted property and acts on it (auth checks defaulting a flag,
option merges like `isAdmin`, template/URL builders, feature flags).

## Sources (where polluted JSON can enter)

- **JSON input** — request bodies merged with `_.merge`, `Object.assign`
  deep variants, custom recursive cloners, config loaders. The classic
  API shape: POST JSON → server-side deep merge into a defaults object.
- **The URL** — query-string parsers that build nested objects from
  keys like `?a[__proto__][x]=1` / `?__proto__.x=1`. Client-side, this is
  where DOM Invader v3 scans: DOM XSS sources double as pollution
  sources when parsed into objects (see `portswigger-techniques.md`).
- **Client-side merges** — URL params → `Object.assign({}, defaults,
  parsed)`, stored-preferences JSON, postMessage handlers doing merges.

## Sinks and gadgets (where impact is decided)

Academy's framing, kept as a checklist:

1. **Find the sink:** does any code path deep-merge untrusted objects?
   (Server: lodash `merge`/`defaultsDeep`, custom `extend`. Client:
   jQuery `$.extend` historically, hand-rolled merges.)
2. **Find a gadget:** a property the app reads *without setting it
   itself first*, whose polluted value changes behavior — authz flags,
   `admin`/`isAdmin`, role defaults, URL/host options fed to fetchers
   (pollution → SSRF chain), template engine options (pollution → XSS),
   `polluted` values reaching `eval`-adjacent sinks.
3. **Prove the chain, not just the pollution.** "I can set
   `Object.prototype.x`" is a primitive. The finding is
   "…which makes `checkAdmin()` return true / makes the fetcher call
   my host." DOM Invader v3's gadget scanning exists because step 2 is
   where humans under-test.

## Testing notes

- **Server-side, prove in a lab-shaped way:** pollute a *harmless,
  observable* property first (a string that echoes in a response or
  changes a visible default), confirm persistence across requests
  (new session still polluted = prototype, not instance), then hunt
  the gadget. One-shot, then retest after restart — server pollution
  usually dies on restart; say so in the report if relevant.
- **Client-side:** pollute via URL in a fresh browser context and watch
  for changed behavior (DOM Invader v3 does this systematically —
  "scan every parameter" per its Dec 2026 research).
- **Bypass shapes when `__proto__` is filtered:** `constructor.prototype`
  paths, `__defineGetter__`, JSON `__proto__` with different encodings,
  bracket-notation query keys. Filter lists that block one spelling.
- **No-DoS rule applies:** polluting a shared prototype on a production
  API can corrupt other users' sessions. Use the least-visible property
  that proves the primitive, and stop.

## Related

- `security-journals-and-feeds-2026.md` — DOM Invader v3 post (gadget
  scanning "built for agents", Dec 2026).
- `cve-casebook-2024-2026.md` — XZ case for the supply-chain half of
  this topic slot.
- `graphql.md` — JSON-merging APIs are also GraphQL argument surfaces.
