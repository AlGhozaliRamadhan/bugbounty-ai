---
title: GraphQL API testing — endpoint, introspection, authz, alias attacks
date: 2026-12-13
type: technique
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/web-security/graphql (Academy headings probed live 2026-12-13)
---

# GraphQL API testing

Distilled from PortSwigger Academy's GraphQL reference (verified live
2026-12-13). Fills the "GraphQL-specific testing" slot in `_index.md`.
For per-field authorization methodology generally, pair with
`idor-bola.md` — most GraphQL payouts are BOLA with a query language.

## 1. Find the endpoint

GraphQL hides in plain sight; the crawl (`katana -jc`, JS bundles) usually
names it before any dictionary does:

- **Universal queries** — if the frontend is GraphQL-driven, every API
  call in the JS bundle *is* a query; extract them from the bundle
  instead of guessing.
- **Common endpoint names** — `/graphql`, `/api/graphql`, `/api/query`,
  plus framework defaults (Hasura, Apollo Server, GraphiQL/Playground
  paths). A `GET` with `?query=` is a strong tell.
- **Request methods** — modern GraphQL is POST JSON, but `GET ?query=`
  (persisted queries, simple reads) and batching arrays both appear.
  Probe both shapes; the method split decides the CSRF section below.
- A GraphiQL/Playground UI exposed in production is itself a finding
  candidate (schema + query console for free) — and a recon gift.

## 2. Introspection — map the schema, then check the gate

- Full introspection query (`__schema`/`__type`) gives every type, field,
  and argument in one request. **Enabled introspection on a production
  API is an information-disclosure finding by itself** in most programs —
  but the higher-value read is what it lets you hunt next.
- **Probing for introspection when it's "disabled":** minimal
  `__typename` queries, then field-suggestion error messages — many
  servers answer a mistyped field with "did you mean `fieldName`?"
  (**suggestions**), which leaks schema vocabulary one word at a time.
  Treat suggestions-leak as its own small finding; schema reconstruction
  from suggestions is slower but real.
- Whether introspection is on or reconstructed, the output is a *test
  plan*: every mutation is an authz surface, every argument named
  `id`/`userId`/`accountId` is a BOLA candidate, every field returning
  another *object* is a nested-authz question (below).

## 3. Authorization is per-field, not per-endpoint

This is where GraphQL payouts live, and where REST instincts fail:

- **No central endpoint to protect.** REST authz tends to sit on routes;
  GraphQL authz must sit on *every resolver/object/field*. Apps that
  migrated from REST often check "is this query authenticated" and forget
  "is *this object* yours."
- **Nested objects:** `query { me { friends { email } } }`-shaped access to
  other users' objects through relationship fields — the field exists,
  the object-level check doesn't.
- **Argument injection:** unsanitized arguments flowing into SQL/NoSQL/
  downstream fetchers are classic injection, now with field-level reach
  (Academy's "exploiting unsanitized arguments"). Test arguments the way
  you'd test any API input — the schema just tells you where they are.
- **Two-account minimum** (from `idor-bola.md`): create two accounts in
  different roles, replay account A's queries with B's token, diff. Most
  GraphQL authz bugs are visible in exactly one diff.

## 4. Alias-based rate-limit bypass

- One query can repeat a field under many **aliases**
  (`a1: login(...) a2: login(...) …`), executing the resolver N times in
  one HTTP request. Per-*request* rate limits see one request;
  per-resolver limits see the truth. This is the standard bypass for
  login/OTP/coupon brute-force protections on GraphQL auth endpoints —
  test (within program rate rules) whether N aliases = N executions.
- The defensive mirror (Academy's prevention section): rate-limit
  *operations/aliases per query*, cap query depth/complexity, disable
  batching on auth mutations.

## 5. CSRF over GraphQL

GraphQL CSRF needs a mutation reachable by a simple request:

- Mutations accepted via **GET** (`?query=mutation{…}`) are CSRF-able
  outright.
- Mutations accepted as POST with a **simple content type**
  (`text/plain`, form-encoded) and no custom header requirement are
  CSRF-able from a cross-origin form/fetch — the server must not rely on
  "JSON-only implies same-origin" while also accepting simple types.
- Cookies as auth + either condition above = testable CSRF. Absence of
  both (POST-only, JSON content-type enforced, custom header or token
  required) closes it — verify which one the server actually enforces,
  not what the docs claim.

## 6. Quick test sequence (per endpoint, in order)

1. Identify method(s) and content types accepted; note query vs mutation.
2. Introspection on? If off, probe `__typename` + a deliberate typo for
   suggestions-leak.
3. Schema in hand: list mutations → authz-test each with the second
   account's token (object-level checks, nested fields).
4. Arguments named `*Id`: BOLA swap test.
5. Auth mutations: alias-count execution test (bounded, within rate rules).
6. CSRF conditions: GET mutation? simple-content-type POST?
   cookie auth? — all three needed for a CSRF finding.

## Related

- `idor-bola.md` — the authz-comparison method this note assumes.
- `oauth-oidc.md` — token handling for the API under the GraphQL layer.
- `ssrf.md` — GraphQL arguments feeding fetchers/webhooks are SSRF inputs.
