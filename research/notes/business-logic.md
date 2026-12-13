---
title: Business logic flaws — taxonomy and hunting notes
date: 2026-12-13
type: technique
status: current
verified: 2026-12-13
sources:
  - https://portswigger.net/web-security/logic-flaws (Academy headings probed live 2026-12-13; note /business-logic-vulnerabilities 404s)
---

# Business logic flaws

Distilled from PortSwigger Academy's logic-flaws reference (verified live
2026-12-13). Fills the "business logic flaw taxonomy" slot in `_index.md`.
Access trap: the obvious slug `/web-security/business-logic-vulnerabilities`
returns **404** — the working path is `/web-security/logic-flaws`.

## What makes it logic, not injection

No malformed input, no parser trick: every request is well-formed, and
the server does exactly what it was told — the *sequence, quantity, or
price* is what's wrong. That's why scanners miss this class entirely and
why the TBHM 74-item checklist (`tbhm-methodology.md`) budgets manual
time for it. The flaw is in assumptions the application never re-checks.

## Taxonomy (hunt in this order)

1. **Excessive trust in client-supplied data** — price, discount,
   role/privilege flags, "isAdmin" booleans, account IDs arriving from
   the client and believed. Test: change the value the UI computes
   (price=0.01, discount=100, role flip) in the intercepted request.
2. **Negative / overflow quantities** — negative quantity or amount
   (credit instead of debit), huge values overflowing int validators,
   zero-price checkout. Any arithmetic the server doesn't range-check
   on *its* side is in scope.
3. **Workflow bypass** — skipping steps: paywall/verification/approval
   steps jumped by calling the final endpoint directly, reordering
   steps, or replaying a step token. Test each multi-step flow by
   requesting step N+1 without N.
4. **Logic flaws in flows/mechanisms** — password reset that doesn't
   invalidate old tokens, email-change that doesn't re-verify, invite
   links usable after expiry/revocation, single-use coupons replayed.
   The state machine is the target: list every state + transition, then
   try transitions out of order and after terminal states.
5. **Flaws in limits and conditions** — exceeding per-transaction/per-day
   caps by splitting or parallelizing (see `race-conditions.md`),
   coupon stacking, referral/self-referral abuse.

## Method

- **Map the flow before attacking it.** For each feature: actors,
  states, transitions, and what the server *re-checks* at each step
  versus what it trusts from step 1. The trust list is your test list.
- **Two accounts minimum** (as everywhere in this workspace): most logic
  flaws are comparisons between what account A earned/was charged and
  what account B can prove. One account cannot show the delta.
- **Negative testing:** for every numeric input, the four probes are
  `0`, `-1`, max-int, and absent. For every boolean, both values. For
  every stateful token, reuse-after-use and use-out-of-order.
- **Minimal-impact proof:** a negative-quantity credit is proven by the
  resulting balance line, not by draining an account. Stop at the
  arithmetic evidence.

## Impact framing

Programs pay logic flaws unevenly — a price-tamper with a clean
before/after balance delta pays; "theoretically could abuse referrals"
doesn't. Report shape: (1) the intended invariant ("total = price × qty,
qty ≥ 1"), (2) the request that breaks it, (3) the server's own record
of the broken state (order total, balance, ledger line). If you can't
produce (3) from the application's own responses, you have a hypothesis.

## Related

- `race-conditions.md` — the parallel-request form of limit flaws.
- `idor-bola.md` — object/state checks share the two-account method.
- `tbhm-methodology.md` — checklist items this note expands.
