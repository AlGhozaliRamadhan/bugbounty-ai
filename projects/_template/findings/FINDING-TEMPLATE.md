# <Finding title>

- **Project:** {{PROJECT_NAME}} (`{{PROJECT_SLUG}}`)
- **ID:** (local id, e.g. `F-001`)
- **Status:** confirmed <!-- confirmed | hypothesis | duplicate | out-of-scope | informative -->
- **Severity:** <Critical | High | Medium | Low | Informational> (CVSS: x.x — vector)
- **Confidence:** <confirmed | high | medium | low>
- **Affected asset:** <URL / endpoint / component> (must be in `scope/in-scope.txt`)
- **Weakness:** <CWE-id / class, e.g. CWE-89 SQL injection>
- **Date found:** YYYY-MM-DD

## Summary

(1–3 sentences: what the bug is and why it matters.)

## Impact

(what an attacker achieves; data/users affected; business impact. Concrete.)

## Reproduction steps

1. (exact steps, one per line; accounts/roles used; starting state)
2.
3.

## Proof of concept

(request/response, payload, commands. Scripts sit beside the finding, e.g. `findings/F-001-poc.py`. Exact method, URL, headers, payload, status, length, short response excerpt.)

## Evidence

- `evidence/...` references. Secrets redacted. Inference marked as inference.

## Remediation

(concrete fix; reference where in code if known.)

## References

(CWE, OWASP, advisories, related findings.)
