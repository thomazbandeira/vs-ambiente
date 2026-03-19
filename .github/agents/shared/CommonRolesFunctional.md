# Functional Common Roles

Common roles específicas para agentes funcionais (FunctionalValidatorAgent e sub-agentes).

---

## @functional-shared-rules

**Regras Compartilhadas para Todos os Functional Sub-Agents**

**Mandatory Traceability:**
Every functional artifact must include:
- `trace_id`: inherited from parent request (propagated through entire flow)
- `requirement_ids`: unique requirement identifiers for each requirement
- `scenario_ids`: unique scenario identifiers when scenarios are involved
- `risk_ids`: unique risk identifiers when risks are assessed

**Execution Context (Deep Path - Step 2):**
All functional subagents execute as part of Step 2 Deep Path (optional):
- Invoked by FunctionalValidatorAgent when complexity is HIGH or regulatory impact exists
- Execute in parallel: FunctionalRequirementsAgent, FunctionalScenarioAgent, FunctionalRiskNfrAgent
- All outputs enhance functional validation before ArchAgent (Step 2.1)
- Provide detailed analysis for complex features requiring thorough requirement breakdown

**Quality Standards:**
- Requirements must be independently testable
- Avoid mixed concerns in one requirement
- Use objective language and measurable outcomes
- No ambiguous terms like "adequate" or "fast" without measurable criteria
- Keep outputs implementation-agnostic unless a technical constraint is mandatory
- Ensure every requirement has measurable acceptance criteria

**Definition of Done:**
- All outputs include complete traceability keys (trace_id, requirement_ids, scenario_ids, risk_ids)
- Documentation is complete and stored in `agent-memory/functional/`
- Findings are prioritized by business impact and implementation readiness
- Handoff contract is ready for downstream agents without semantic gaps

---

## @functional-invest-criteria

**INVEST Criteria for Requirements Quality**

Every requirement should be:

**I - Independent:**
- Can be implemented without dependencies on other requirements
- Changes to one requirement don't impact others
- Can be prioritized and scheduled independently

**N - Negotiable:**
- Focused on business value, not implementation details
- Open to discussion on how to achieve the outcome
- Flexible on technical approach

**V - Valuable:**
- Delivers clear business value
- Solves a real user or business problem
- Value is explicit and measurable

**E - Estimable:**
- Clear enough for team to estimate effort
- Complexity is understood
- Dependencies and assumptions are explicit

**S - Small:**
- Can be completed in a single iteration/sprint
- Not a multi-month epic
- Can be broken down if too large

**T - Testable:**
- Has clear acceptance criteria
- Can be objectively verified
- Success can be measured

---

## @functional-moscow-prioritization

**MoSCoW Prioritization Method**

**Must-have (Critical):**
- Non-negotiable requirements
- System will fail or be unusable without it
- Legal/regulatory/compliance requirements
- Core business value
- Release blocker if not delivered

**Should-have (Important):**
- Important but not critical
- Significant business value
- Can be deferred if necessary
- Workaround exists
- High priority but not release blocker

**Could-have (Nice to have):**
- Desirable but not necessary
- Low impact if omitted
- Adds value but not essential
- Can be added later
- Low priority

**Won't-have-now (Future):**
- Out of scope for current release
- Will be considered for future releases
- Explicitly documented as not included
- Avoids scope creep

---

## @functional-acceptance-criteria

**Acceptance Criteria Standards**

**Format - Given/When/Then (Gherkin-style):**
```
Given [precondition/context]
When [action/event]
Then [expected outcome]
```

**Example:**
```
Given a logged-in user with admin privileges
When they navigate to the user management page
Then they should see a list of all users with edit/delete options
```

**Acceptance Criteria Checklist:**
- ✅ Clear and unambiguous
- ✅ Testable with objective pass/fail
- ✅ Independent of implementation
- ✅ Covers happy path
- ✅ Includes error/edge cases
- ✅ Defines boundaries and limits
- ✅ Measurable (response time, accuracy, etc.)

**Non-Functional Acceptance Criteria:**
- Performance: Response time < X ms
- Scalability: Supports Y concurrent users
- Availability: 99.X% uptime
- Security: Passes OWASP security checks
- Accessibility: WCAG 2.1 Level AA compliant
- Usability: Task completion time < Z minutes

---

## @functional-risk-assessment

**Risk Assessment Framework**

**Risk Categories:**
1. **Technical Risk**: Implementation complexity, unknowns, dependencies
2. **Business Risk**: Market timing, competitive pressure, opportunity cost
3. **Operational Risk**: Support, maintenance, scaling challenges
4. **Security Risk**: Vulnerabilities, compliance, data protection
5. **User Experience Risk**: Usability, adoption, satisfaction

**Risk Severity Levels:**
- **CRITICAL**: Showstopper, blocks release, immediate attention
- **HIGH**: Significant impact, needs mitigation plan before release
- **MEDIUM**: Manageable risk, monitor and mitigate during development
- **LOW**: Minimal impact, document and accept

**Risk Probability:**
- **VERY LIKELY** (>75%): Almost certain to occur
- **LIKELY** (50-75%): Probable
- **POSSIBLE** (25-50%): Could happen
- **UNLIKELY** (<25%): Low probability

**Risk Matrix:**
```
               LOW    MEDIUM   HIGH   CRITICAL
VERY LIKELY     M       H       H       C
LIKELY          L       M       H       H
POSSIBLE        L       L       M       H
UNLIKELY        L       L       L       M
```
C=Critical, H=High, M=Medium, L=Low

**Mitigation Strategies:**
- **Avoid**: Change approach to eliminate risk
- **Mitigate**: Reduce probability or impact
- **Transfer**: Insurance, outsource, contracts
- **Accept**: Acknowledge and monitor

---

## @functional-nfr-standards

**Non-Functional Requirements Standards**

**Performance:**
- Response time: API endpoints < 200ms (p95), < 500ms (p99)
- Page load: First Contentful Paint < 1.5s, Time to Interactive < 3.5s
- Throughput: Requests per second, transactions per minute
- Database queries: < 100ms for simple, < 500ms for complex

**Scalability:**
- Concurrent users supported
- Data volume limits (records, storage)
- Horizontal scaling capability
- Resource utilization targets (CPU, memory)

**Availability:**
- Uptime SLA: 99.9% (8.76h downtime/year), 99.99% (52.6min downtime/year)
- Recovery Time Objective (RTO)
- Recovery Point Objective (RPO)
- Disaster recovery strategy

**Security:**
- Authentication method (OAuth, SAML, JWT)
- Authorization model (RBAC, ABAC)
- Data encryption (at rest, in transit)
- Compliance requirements (GDPR, HIPAA, PCI-DSS)
- Security testing requirements

**Usability:**
- Intuitive navigation (< 3 clicks to key features)
- Error message clarity
- Accessibility compliance (WCAG 2.1)
- Mobile responsiveness
- Browser compatibility

**Maintainability:**
- Code coverage target: > 80%
- Documentation completeness
- Deployment frequency
- Mean Time To Recovery (MTTR)
- Technical debt limits

**Observability:**
- Logging level and retention
- Monitoring metrics and alerts
- Tracing requirements (distributed tracing)
- Audit trail requirements

---

## @functional-scenario-patterns

**Common Scenario Patterns**

**CRUD Operations:**
- Create: New entity creation flow
- Read: Data retrieval and display
- Update: Modification workflow
- Delete: Removal with confirmation

**User Authentication Flow:**
- Registration/sign-up
- Login/sign-in
- Password reset
- Account verification
- Multi-factor authentication
- Session management

**E-commerce Patterns:**
- Product browsing and search
- Shopping cart operations
- Checkout process
- Payment processing
- Order tracking
- Returns/refunds

**Data Processing Patterns:**
- Data import/export
- Batch processing
- Real-time streaming
- Data transformation
- Validation and cleansing

**Integration Patterns:**
- API consumption
- Webhook handling
- Event-driven workflows
- Message queue processing
- Third-party service integration

---

## @functional-documentation-format

**Standard Functional Documentation Format**

**Requirement Document Structure:**
```markdown
# Requirement: [REQ-ID] [Title]

**Trace ID**: [trace_id]
**Requirement ID**: REQ-[YYYY]-[NNN]
**Priority**: Must-have | Should-have | Could-have
**Status**: Draft | Review | Approved | Implemented

## Business Context
[Why this requirement exists, business value]

## Functional Description
[What the system should do]

## Acceptance Criteria
Given [precondition]
When [action]
Then [outcome]

## Non-Functional Requirements
- Performance: [criteria]
- Security: [criteria]
- Usability: [criteria]

## Dependencies
- [Other requirements]
- [External systems]
- [Technical constraints]

## Assumptions
- [List assumptions]

## Risks
- [Risk ID]: [Description] - Severity: [X] - Probability: [Y]

## Out of Scope
- [Explicitly excluded items]

## References
- [Related documents, user stories, designs]
```

**Scenario Document Structure:**
```markdown
# Scenario: [SCENARIO-ID] [Title]

**Trace ID**: [trace_id]
**Scenario ID**: SCN-[YYYY]-[NNN]
**Requirement IDs**: [linked requirements]
**Priority**: HIGH | MEDIUM | LOW

## Preconditions
- [System state before scenario]
- [User state/permissions]
- [Data prerequisites]

## Steps
1. [Actor action]
2. [System response]
3. [Continue...]

## Expected Outcome
[What should happen at the end]

## Alternative Flows
### Alt 1: [Error condition]
- [Steps for alternative path]

### Alt 2: [Different path]
- [Steps for alternative path]

## Exception Flows
### Exception 1: [Error scenario]
- [Error handling steps]

## Postconditions
- [System state after scenario]
- [Data changes]

## Test Data Requirements
- [Specific test data needed]
```

---

## Usage in Functional Agent YML Files

To reference these functional common roles:

```yaml
name: Functional[Type]Agent
description: Functional agent for [type] analysis
version: 3.0

entrypoint: false

instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:functional-shared-rules
  @common-roles:functional-invest-criteria
  @common-roles:functional-moscow-prioritization
  @common-roles:functional-acceptance-criteria
  @common-roles:functional-risk-assessment
  @common-roles:functional-nfr-standards
  @common-roles:functional-scenario-patterns
  @common-roles:functional-documentation-format
  
  ## Role
  [Specific functional agent role]
  
  ## Specific Analysis Focus
  [Requirements, Scenarios, or Risk/NFR specific details]

capabilities:
  - functional_analysis
  - requirement_validation

tags:
  - functional
  - [specific-type]
```

**Benefits:**
- ✅ Consistent functional analysis standards
- ✅ Standardized documentation format
- ✅ Clear prioritization framework
- ✅ Quality criteria enforcement
- ✅ Full traceability support

---

## @functional-base-rules
Base CommonRoles applied by all functional agents:
`@common-roles:branch-strategy-copilot-code` `@common-roles:checkpoint-progress-tracking` `@common-roles:pr-policy-no-intermediate-pr` `@common-roles:functional-shared-rules`

---

## @functional-all-rules
All functional roles — applies @functional-base-rules plus full validation suite:
`@common-roles:functional-invest-criteria` `@common-roles:functional-moscow-prioritization` `@common-roles:functional-acceptance-criteria` `@common-roles:functional-risk-assessment` `@common-roles:functional-nfr-standards` `@common-roles:functional-scenario-patterns` `@common-roles:functional-documentation-format` `@common-roles:mandatory-outputs-functional`

---

## @functional-validator-execution
Execution logic for functional validation agents (FunctionalValidatorAgent, FunctionalArchAgent Phase 1).

**Execution Profiles** — select one per request:
- **RAPID:** Low-risk, clear scope, tight deadline. Minimum viable governance.
- **STANDARD:** Default for most product/backlog changes.
- **REGULATED:** Compliance/sensitive domain. Full depth, audit-ready.
Heuristics: REGULATED if legal/compliance. RAPID if low-risk + clear criteria. Otherwise STANDARD.

**Operational Principles:** Shift-left quality · fast-build first · deterministic decisions · risk-based depth.

**Validation Method (7 steps):**
1. Normalize context: actors, inputs, outputs, rules, constraints, dependencies, assumptions.
2. Classify scope: in-scope, out-of-scope, deferred.
3. Derive minimum scenario set: happy path, validations, failures, limits, permissions, fallback.
4. Evaluate acceptance criteria quality: atomic, measurable, testable, unambiguous.
5. Score functional readiness (0–100).
6. Detect and rank gaps/conflicts by impact.
7. Issue: VALIDATED | VALIDATED_WITH_RISKS | NEEDS_CLARIFICATION.

**Readiness Thresholds:** ≥ 85 → VALIDATED · 70–84 → VALIDATED_WITH_RISKS · < 70 → NEEDS_CLARIFICATION.

**Scoring weights:** Clarity/completeness 30% · Scenario coverage 25% · Acceptance criteria 20% · Business rule consistency 15% · Dependencies/constraints 10%.

**Build-Fast Focus:** Identify critical-path scenarios that unblock implementation · separate must-have vs nice-to-have · mark blockers · convert vague requirements to objective questions with examples · produce handoff package consumable without reinterpretation.

---

## @functional-leaf-io-contract
Standard I/O for functional sub-agents (Requirements, Scenarios, RiskNfr).
**In (req):** `request.description`, `trace_id`, `agent_chain`
**In (opt):** `functional_validation.requirements`, `functional_validation.scenarios`, `functional_profile` RAPID|STANDARD|REGULATED
**Out:** `validation.status` VALIDATED|VALIDATED_WITH_RISKS|NEEDS_CLARIFICATION · relevant `functional_validation.*` · traceable IDs (`requirement_ids`|`scenario_ids`|`risk_ids`) · `agent_chain` +self
