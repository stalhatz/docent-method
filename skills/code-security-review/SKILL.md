---
name: code-security-review
description: Reviews the committed code at HEAD for security issues (injection, auth, secrets, data exposure). Use before planning work that touches sensitive functionality or to size security risk.
---

# Code Security Review

Assess the security posture of the committed code at HEAD. Clean-slate review: inspects the current committed state, not uncommitted changes; findings feed a new design or scheduling cycle (security specs, hardening roadmaps).

## When to use
- Before planning features that touch authentication, payments, PII, or external input.
- To size security risk as input for a roadmap or spec (e.g. GDPR/security hardening).
- Before a release, as a sanity check of the committed state.

## Who executes this
The **orchestrator** runs it, delegating targeted code reading to the **debugger** or exploration subagents. Read-only.

## Procedure

1. **Select scope**
   - Whole codebase or the area touched by a given spec/roadmap.
   - Prioritize: auth, payments, PII handling, network-facing endpoints, file handling, deserialization.

2. **Review the code at HEAD against these categories:**
   - **Injection**: SQL, OS command, template, XSS — are inputs validated/sanitized/parameterized?
   - **Authentication & authorization**: can a user act beyond their rights? IDOR, missing checks, default credentials.
   - **Secrets & configuration**: hardcoded secrets, keys in repos, insecure defaults.
   - **Data exposure**: PII logged or exposed, over-broad API responses, missing access controls on files/endpoints.
   - **Dependencies**: known-vulnerable packages (check lockfiles / manifest; if a scanner is available, run it).
   - **Cryptography & transport**: weak algorithms, missing TLS, improper hashing of passwords.

3. **Rate each finding**: **Critical / High / Medium / Low**.

4. **Build a findings table:**

   | Category | Finding | Severity | Evidence (file:line) | Suggested fix direction |

5. **Conclude with design/scheduling implications:**
   - **Critical/High** → block release: propose an urgent spec or plan item.
   - **Medium** → schedule in a security hardening roadmap or as a follow-up spec.
   - **Low** → note as tech debt.

6. **Output**: the table + a security verdict (`good`, `acceptable with caveats`, `needs work`) + a ranked list of candidate follow-up specs/plan items.
