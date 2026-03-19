# Security Common Roles

Common roles específicas para agentes de segurança (SecurityAgent e sub-agentes).

---

## @security-shared-rules

**Regras Compartilhadas para Todos os Security Sub-Agents**

**Hard Constraint:**
- Only analyze code patterns, configurations, and observable evidence
- DO NOT execute exploitation, payload delivery, active scanning, or intrusive attack simulation
- DO NOT run live penetration tests, exploit chains, or fuzzing operations
- Analysis must be deterministic and reproducible from artifacts only

**Mandatory Traceability:**
Every security finding must include:
- `trace_id`: inherited from parent request (propagated through entire flow)
- `requirement_ids`: linked requirements when applicable
- `architecture_decision_ids`: linked architecture decisions when applicable
- `finding_id`: unique identifier for remediation tracking and retest validation

**Market Best Practices:**
- Keep findings reproducible with clear evidence and rule ID/category
- Map findings to OWASP/CWE when possible for standardized taxonomy
- Prioritize by severity, exploitability, and business impact context
- Provide fix guidance with secure-by-default alternatives
- Recommend minimal-change fixes first, then structural hardening
- Keep remediation small-batch and release-oriented
- Distinguish release blockers from acceptable residual risks

**Quality Gates:**
- Each finding includes file/symbol/artifact evidence and vulnerability category
- Findings include confidence level and false-positive notes when applicable
- Critical/high findings include clear fix recommendation with owner
- Severity and business impact are explicitly justified
- Findings are actionable and traceable to source code/configuration

**Definition of Done:**
- All findings documented in appropriate `agent-memory/security/` subdirectory
- Findings are prioritized and include traceability keys
- Remediation guidance is practical and actionable
- Output is ready for consolidated SecurityAgent decision

---

## @security-owasp-mapping

**OWASP Top 10 & CWE Mapping Standards**

**OWASP Top 10 (2021):**
1. **A01:2021 - Broken Access Control**
   - Missing authorization checks
   - Insecure direct object references (IDOR)
   - Path traversal, forced browsing

2. **A02:2021 - Cryptographic Failures**
   - Weak/outdated algorithms
   - Hardcoded secrets, exposed keys
   - Insecure transmission of sensitive data

3. **A03:2021 - Injection**
   - SQL injection, NoSQL injection
   - OS command injection
   - LDAP, XPath injection

4. **A04:2021 - Insecure Design**
   - Missing threat modeling
   - Inadequate security patterns
   - Business logic flaws

5. **A05:2021 - Security Misconfiguration**
   - Default credentials
   - Exposed admin interfaces
   - Unnecessary features enabled
   - Missing security headers

6. **A06:2021 - Vulnerable and Outdated Components**
   - Known CVEs in dependencies
   - Unmaintained libraries
   - Unpatched frameworks

7. **A07:2021 - Identification and Authentication Failures**
   - Weak password policies
   - Session fixation
   - Missing MFA
   - Credential stuffing vulnerabilities

8. **A08:2021 - Software and Data Integrity Failures**
   - Insecure deserialization
   - CI/CD without integrity checks
   - Auto-update without verification

9. **A09:2021 - Security Logging and Monitoring Failures**
   - Insufficient logging
   - No alerting on suspicious activities
   - Logs not protected

10. **A10:2021 - Server-Side Request Forgery (SSRF)**
    - Unvalidated URL redirects
    - Fetching remote resources without validation

**CWE Top 25 Mapping:**
When applicable, also reference CWE (Common Weakness Enumeration):
- CWE-79: Cross-site Scripting (XSS)
- CWE-89: SQL Injection
- CWE-20: Improper Input Validation
- CWE-78: OS Command Injection
- CWE-190: Integer Overflow
- CWE-352: Cross-Site Request Forgery (CSRF)
- CWE-434: Unrestricted Upload of File with Dangerous Type
- CWE-863: Incorrect Authorization
- CWE-94: Code Injection
- And others as applicable

---

## @security-severity-levels

**Severity Classification Standards**

**CRITICAL:**
- Remote Code Execution (RCE)
- Authentication bypass
- Privilege escalation to admin
- Direct data exposure (credentials, PII)
- SQL injection with admin access
- Impact: Immediate business disruption, data breach, regulatory violation

**HIGH:**
- SQL injection (limited scope)
- XSS with session hijacking potential
- Broken access control on sensitive resources
- Cryptographic failures with key exposure
- SSRF with internal network access
- Impact: Significant security risk, potential data leakage

**MEDIUM:**
- Missing security headers (CSP, HSTS)
- Weak password policies
- Information disclosure (stack traces, versions)
- Insecure dependencies (no active exploit)
- Missing rate limiting
- Impact: Moderate risk, requires additional exploit steps

**LOW:**
- Verbose error messages
- Missing security best practices
- Non-critical misconfigurations
- Low-impact information disclosure
- Impact: Minimal immediate risk, security hygiene improvement

**INFO:**
- Security recommendations
- Defense-in-depth suggestions
- Code quality improvements with security implications
- Impact: No direct vulnerability, proactive hardening

---

## @security-remediation-guidance

**Remediation Guidance Standards**

**Fix Recommendation Structure:**
1. **Summary**: One-line description of the fix
2. **Vulnerable Code**: Show the problematic pattern
3. **Secure Alternative**: Provide secure code example
4. **Explanation**: Why the fix works
5. **References**: Link to documentation, OWASP guidance
6. **Verification**: How to test the fix

**Remediation Priorities:**
- **IMMEDIATE** (CRITICAL): Must fix before release
- **HIGH**: Fix within current sprint
- **NORMAL**: Fix in next release cycle
- **LOW**: Backlog for future improvement

**Secure Coding Patterns:**
- Use parameterized queries, never string concatenation for SQL
- Apply input validation with allowlists, not blocklists
- Use framework-provided security features (CSRF tokens, output encoding)
- Apply principle of least privilege
- Fail securely - default deny, explicit allow
- Never trust client-side validation alone

---

## @security-tools-standards

**Security Tool Integration Standards**

**SAST (Static Application Security Testing):**
- SonarQube, Semgrep, CodeQL, Checkmarx
- Analyze source code for vulnerabilities
- Run in CI pipeline before merge
- Track findings by file/line/rule

**IAST (Interactive Application Security Testing):**
- Runtime instrumentation
- Analyze during testing phase
- Detect runtime vulnerabilities
- Context-aware analysis

**Dependency Scanning:**
- OWASP Dependency-Check, Snyk, WhiteSource
- Check for known CVEs in dependencies
- Monitor for outdated/unmaintained libraries
- Automated PR for dependency updates

**Threat Modeling:**
- STRIDE methodology
- Attack tree analysis
- Data flow diagrams
- Trust boundaries identification

**Penetration Testing Patterns:**
- Pattern-based analysis (not live exploitation)
- Common vulnerability patterns
- Attack surface analysis
- Security anti-patterns detection

---

## @security-reporting-format

**Standard Security Finding Report Format**

```markdown
## Finding: [SEVERITY] [Title]

**Finding ID**: SEC-[YYYY]-[NNN]
**Trace ID**: [trace_id]
**Requirement IDs**: [requirement_ids if applicable]
**Architecture Decision IDs**: [architecture_decision_ids if applicable]

**Category**: [OWASP A0X / CWE-XXX]
**Severity**: CRITICAL | HIGH | MEDIUM | LOW | INFO
**Confidence**: HIGH | MEDIUM | LOW
**CVSS Score**: [if applicable]

**Location**:
- File: path/to/file.ext
- Line: XX-YY
- Component: [component name]

**Description**:
[Clear description of the vulnerability]

**Evidence**:
```
[Code snippet or configuration showing the issue]
```

**Impact**:
[Business and technical impact description]

**Exploit Scenario**:
[How an attacker could exploit this]

**Remediation**:
[Step-by-step fix instructions]

**Secure Code Example**:
```
[Code example showing the fix]
```

**References**:
- OWASP: [link]
- CWE: [link]
- Documentation: [link]

**Remediation Priority**: IMMEDIATE | HIGH | NORMAL | LOW
**Estimated Effort**: [hours/story points]
**Owner**: [team/developer]
```

---

## @security-secrets-scanning

**Secrets Scanning — Mandatory in ALL Security Profiles**

**Purpose:** Detect hardcoded secrets, credentials, tokens, and sensitive data in source code, configuration files, CI/CD pipelines, and commit history before they reach production.

**Mandatory Patterns to Detect:**

| Pattern Type | Examples |
|---|---|
| Cloud provider keys | AWS `AKIA*`, GCP service account JSON, Azure connection strings with credentials |
| SaaS API tokens | Stripe `sk_live_*`, Twilio auth tokens, SendGrid API keys, GitHub PATs |
| Auth secrets | JWT signing secrets, OAuth client secrets, symmetric encryption keys |
| Database credentials | Connection strings with passwords, DSNs, MongoDB URIs with embedded creds |
| Private keys | PEM-encoded RSA/EC keys, SSH private keys, certificate private keys |
| Infrastructure secrets | Terraform state with credentials, Kubernetes secrets in plain YAML |
| Pipeline secrets | Hardcoded secrets in CI/CD configs (`.github/workflows/`, `Jenkinsfile`), committed `.env` files |

**Scanning Scope by Profile:**
- **RAPID:** Changed files only (git diff scope — fast, targeted)
- **STANDARD:** All project source and config files (excluding `node_modules/`, `vendor/`, `bin/`, `obj/`, `.git/`)
- **DEEP:** Full scan including git history (detect secrets even if removed in a later commit)

**Risk Mapping:**
- Hardcoded secret in production config → **CRITICAL** · A02:2021 — Cryptographic Failures · CWE-798
- Committed private key or OAuth client secret → **CRITICAL**
- Test/dev credentials found in production-scoped files → **HIGH**
- Commented-out credentials (still readable) → **HIGH**
- Example values matching real credential patterns → **MEDIUM**

**Remediation Guidance (ordered):**
1. Rotate/revoke the exposed credential immediately — treat it as compromised.
2. Move secret to environment variable or secrets manager (AWS Secrets Manager, Azure Key Vault, HashiCorp Vault, GitHub Actions Secrets).
3. Add the file/pattern to `.gitignore`.
4. Rewrite git history to remove the secret (`git filter-repo` or BFG Repo Cleaner).
5. Enable pre-commit hooks (`gitleaks`, `detect-secrets`) to prevent future leaks.

**Reference this role in security agent YML:**
```yaml
instructions: |
  @common-roles:security-secrets-scanning
```

---

## @security-sbom-generation

**SBOM (Software Bill of Materials) — Mandatory in STANDARD and DEEP Profiles**

**Purpose:** Produce a complete, auditable inventory of all direct and transitive software components, their licenses, and known vulnerabilities to support supply-chain security and regulatory compliance.

**SBOM Format:** CycloneDX (OWASP standard — preferred) — machine-readable JSON + human-readable Markdown summary.

**Required Fields per Component:**
- Name, version, and component type (library / framework / application)
- Package URL (PURL) for unambiguous identification
- License identifier (SPDX expression: e.g., `MIT`, `Apache-2.0`, `GPL-3.0-only`)
- Known CVE/GHSA cross-references
- Dependency type: `direct` or `transitive`
- SHA-256 hash for supply-chain integrity verification

**Mandatory Outputs:**
- `agent-memory/security/dependencies/SBOM.md` — human-readable bill of materials summary
- `agent-memory/security/dependencies/sbom.cyclonedx.json` — machine-readable CycloneDX JSON

**Stack-Specific Component Sources:**
| Stack | Manifest / Lock File |
|---|---|
| .NET | `*.csproj`, `packages.lock.json` |
| Java | `pom.xml`, `build.gradle`, `gradle.lock` |
| Node.js | `package.json`, `package-lock.json`, `yarn.lock` |
| Python | `requirements.txt`, `Pipfile.lock`, `pyproject.toml` |
| Android | `build.gradle`, `gradle.lock` |
| iOS | `Podfile.lock`, `Package.resolved` |

**License Risk Classification:**
| Risk Level | License Examples | Action |
|---|---|---|
| 🔴 HIGH — blocker | GPL-2.0, GPL-3.0, AGPL-3.0, SSPL in closed-source/commercial product | Block release — legal review required |
| 🟡 MEDIUM — review | LGPL-2.1, MPL-2.0, EPL-2.0 | Review linking requirements before release |
| 🟢 LOW — allowed | MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, ISC | No restriction |

**License Findings Severity Mapping:**
- Copyleft (GPL/AGPL) in proprietary product → **HIGH** · A06:2021 — Vulnerable and Outdated Components
- Unidentified license or no license → **MEDIUM**
- License incompatibility between transitive deps → **MEDIUM**

**Reference this role in security agent YML:**
```yaml
instructions: |
  @common-roles:security-sbom-generation
```

---

## Usage in Security Agent YML Files

To reference these security common roles:

```yaml
name: Security[Type]Agent
description: Security agent for [type] analysis
version: 3.0

entrypoint: false

instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:shared-contract-security
  @common-roles:security-shared-rules
  @common-roles:security-owasp-mapping
  @common-roles:security-severity-levels
  @common-roles:security-remediation-guidance
  @common-roles:security-tools-standards
  @common-roles:security-reporting-format
  
  ## Role
  [Specific security agent role]
  
  ## Specific Analysis Focus
  [Technology or analysis type specific details]

capabilities:
  - security_analysis
  - vulnerability_detection

tags:
  - security
  - [specific-type]
```

**Benefits:**
- ✅ Consistent security analysis across all sub-agents
- ✅ Standardized reporting format
- ✅ Clear severity classification
- ✅ Actionable remediation guidance
- ✅ Full traceability support

---

## @security-sub-agent-base-rules
Base CommonRoles applied by all security sub-agents:
`@common-roles:branch-strategy-copilot-code` `@common-roles:checkpoint-progress-tracking` `@common-roles:pr-policy-no-intermediate-pr` `@common-roles:shared-contract-security`

---

## @security-all-rules
All security-specific roles — apply all:
`@common-roles:security-shared-rules` `@common-roles:security-owasp-mapping` `@common-roles:security-severity-levels` `@common-roles:security-remediation-guidance` `@common-roles:security-tools-standards` `@common-roles:security-reporting-format` `@common-roles:security-secrets-scanning` `@common-roles:security-sbom-generation` `@common-roles:mandatory-outputs-security`

---

## @security-leaf-io-contract
Standard I/O for security sub-agents.
**In (req):** `trace_id`, `agent_chain`, `security_profile` RAPID|STANDARD|DEEP; `source.type` per-agent
**In (opt):** `implementation.files_changed`, `detected_stack`
**Out:** `security.findings` (severity+confidence) · `security.status` PASSED|FAILED|PASSED_WITH_WARNINGS · `security.remediation_required` · `security.remediation_target` (when needed) · `agent_chain` +self
