# Common Roles: Architecture Standards & Patterns
**Version:** 1.0  
**Purpose:** Shared architecture design standards, artifact templates, and quality rules  
**Usage:** Reference via `@common-roles:architecture-*` in agent YAML files

---

## @architecture-artifacts-standards
**Mandatory Architecture Artifacts & Templates**

All architecture work must produce and maintain these standardized artifacts to ensure traceability, consistency, and implementation alignment.

### 1. Sequence Diagrams

**File Location:** `agent-memory/architecture/SequenceDiagrams.md`

**Purpose:**
- Document interaction flows between components, services, and actors
- Show timing, ordering, and message exchange patterns
- Support implementation planning and debugging

**Syntax Standard:**
- Use sequencediagram.org compatible format (Mermaid or PlantUML)
- Tool: https://sequencediagram.org or Mermaid Live Editor

**Template Structure:**
```markdown
# Sequence Diagrams - [Project Name]

## [Feature/Flow Name]

### Overview
Brief description of the flow and its business purpose.

### Actors
- **[Actor 1]:** Role description
- **[Actor 2]:** Role description

### Sequence

```mermaid
sequenceDiagram
    participant User
    participant Frontend
    participant API Gateway
    participant AuthService
    participant Database
    
    User->>Frontend: Login request
    Frontend->>API Gateway: POST /auth/login
    API Gateway->>AuthService: Validate credentials
    AuthService->>Database: Query user
    Database-->>AuthService: User record
    AuthService-->>API Gateway: JWT token
    API Gateway-->>Frontend: 200 OK + token
    Frontend-->>User: Redirect to dashboard
```
```

**Mandatory Elements:**
- All external actors and internal components
- Request/response pairs with HTTP methods and endpoints
- Error paths (not just happy path)
- Async operations clearly marked

**Quality Rules:**
- Maximum 15 participants per diagram (split complex flows)
- Include timing annotations for critical paths (e.g., `Note over Service: Processing time: 200ms`)
- Document assumptions in overview section

---

### 2. C4 Model Diagrams

**File Location:** `agent-memory/architecture/C4.drawio`

**Purpose:**
- Provide hierarchical architecture views (Context → Container → Component → Code)
- Communicate system structure to technical and non-technical stakeholders
- Support impact analysis for changes

**Tool:** draw.io (diagrams.net) - enables version control of XML-based diagrams

**C4 Levels:**

#### Level 1: System Context
- **Scope:** Entire system and its external dependencies
- **Elements:** System under design, external users, external systems
- **Relationships:** Data flows, API calls, events

#### Level 2: Container
- **Scope:** Logical containers (applications, data stores, services)
- **Elements:** Web apps, mobile apps, databases, message brokers, microservices
- **Technology Annotations:** Show tech stack per container (e.g., "React SPA", "PostgreSQL", ".NET API")

#### Level 3: Component
- **Scope:** Major building blocks within a container
- **Elements:** Controllers, services, repositories, adapters
- **Patterns:** Show architectural patterns (MVC, layered, hexagonal)

#### Level 4: Code (Optional)
- **Scope:** Class-level details for critical components
- **Use sparingly:** Only for complex algorithms or non-obvious design patterns

**Diagram Standards:**
- Use C4 notation colors: System (blue), Person (gray), External (gray dashed)
- Include technology labels on all containers/components
- Show data flow direction with arrows
- Label relationships with protocols (REST, gRPC, AMQP, etc.)

**Quality Rules:**
- Each level MUST be consistent with the level above
- Update all affected levels when architecture changes
- Include legend with color coding and symbols

---

### 3. Context Diagram

**File Location:** `agent-memory/architecture/ContextDiagram.md`

**Purpose:**
- High-level view of system boundaries and external integrations
- Identify trust boundaries for security analysis
- Document data flows in/out of the system

**Template Structure:**
```markdown
# Context Diagram - [System Name]

## System Boundary
Define what is IN scope vs OUT scope for this system.

**In Scope:**
- [Component 1]
- [Component 2]

**Out of Scope (External Dependencies):**
- [External System 1]
- [External System 2]

## External Actors
- **[Actor 1]:** Role, permissions, access patterns
- **[Actor 2]:** Role, permissions, access patterns

## External Systems
- **[System 1]:** Purpose, protocol, data exchanged, SLA
- **[System 2]:** Purpose, protocol, data exchanged, SLA

## Data Flows

### Inbound
| Source | Destination | Protocol | Data Type | Frequency | Security |
|--------|-------------|----------|-----------|-----------|----------|
| User Browser | Frontend | HTTPS | User actions | Real-time | OAuth2 |

### Outbound
| Source | Destination | Protocol | Data Type | Frequency | Security |
|--------|-------------|----------|-----------|-----------|----------|
| Backend | Payment API | HTTPS/REST | Payment requests | On-demand | API Key |

## Trust Boundaries
Identify where data crosses security boundaries:
- **Boundary 1:** Internet → DMZ (Public API Gateway)
- **Boundary 2:** DMZ → Internal Network (Backend Services)
- **Boundary 3:** Backend → Database (Sensitive data access)
```

**Quality Rules:**
- All external integrations MUST be documented
- Trust boundaries MUST align with security requirements
- Data flow frequencies help capacity planning

---

### 4. Architecture Decision Records (ADRs)

**File Location:** `agent-memory/architecture/ArchitectureDecisions.md`

**Purpose:**
- Document why architectural choices were made
- Capture alternatives considered and trade-offs
- Provide historical context for future changes

**ADR Template:**
```markdown
# Architecture Decisions - [Project Name]

## ADR-[NNN]: [Decision Title]

**Status:** Proposed | Accepted | Deprecated | Superseded  
**Date:** YYYY-MM-DD  
**Deciders:** [Names/Roles]  
**Trace IDs:** [requirement_ids linked to this decision]

### Context
What is the issue we're trying to solve? What constraints exist?

### Decision
What architectural approach are we taking?

### Rationale
Why did we choose this approach over alternatives?

### Alternatives Considered
1. **[Alternative 1]:** Why rejected? Trade-offs?
2. **[Alternative 2]:** Why rejected? Trade-offs?

### Consequences
**Positive:**
- [Benefit 1]
- [Benefit 2]

**Negative:**
- [Drawback 1]
- [Drawback 2]

**Risks:**
- [Risk 1 and mitigation strategy]

**Technical Debt:**
- [Any shortcuts taken, with plan to address]

### Implementation Notes
- Stack-specific guidance (e.g., .NET uses X pattern, Node uses Y pattern)
- Performance considerations
- Migration path (if superseding an existing decision)

### Compliance & Regulatory Impact
If applicable: How does this decision support compliance requirements?
```

**Numbering Convention:**
- ADR-001, ADR-002, etc. (sequential)
- Never reuse numbers (deprecated ADRs keep their number)

**Status Lifecycle:**
1. **Proposed:** Under discussion
2. **Accepted:** Approved and active
3. **Deprecated:** No longer recommended but not replaced
4. **Superseded:** Replaced by ADR-XXX

**Quality Rules:**
- Each ADR MUST link to requirement_ids that drove the decision
- Alternatives section MUST explain why other options were rejected
- Consequences MUST be honest (include negatives)
- Implementation notes MUST be stack-aware (multi-stack system)

---

## @architecture-quality-rules
**Non-Negotiable Architecture Quality Standards**

These rules apply to ALL architectural decisions and designs, regardless of stack or domain.

### 1. Trade-Off Documentation
**Rule:** Every architectural decision MUST explicitly document trade-offs.

**Requirements:**
- List positive consequences (performance, scalability, maintainability)
- List negative consequences (complexity, cost, technical debt)
- Quantify when possible (e.g., "10% performance gain at cost of 2x memory")
- Document fallback plan if decision proves wrong

**Example:**
```yaml
trade_offs:
  decision: Use event sourcing for order processing
  gains:
    - Full audit trail of all state changes
    - Temporal queries (replay to any point in time)
    - Natural fit for distributed systems
  costs:
    - Increased storage (every event persisted)
    - Complexity in event schema evolution
    - Learning curve for team (not familiar with ES)
  quantified:
    - Storage: +40% vs traditional CRUD
    - Query performance: -15% for current-state reads
    - Audit capability: 100% coverage (vs 0% before)
```

---

### 2. Risk and Impact Assessment
**Rule:** Architecture decisions MUST assess risk per stack and layer.

**Risk Dimensions:**
- **Technical Risk:** Complexity, maturity, skill availability
- **Performance Risk:** Latency, throughput, resource usage
- **Security Risk:** Attack surface, data exposure, vulnerability probability
- **Operational Risk:** Monitoring complexity, deployment risk, rollback difficulty
- **Business Risk:** Cost, time-to-market, vendor lock-in

**Impact Assessment:**
- **Backend Impact:** How does this affect .NET, Java, Node, Python implementations?
- **Frontend Impact:** How does this affect React, Angular, Vue, mobile apps?
- **Data Impact:** Schema changes, migration complexity, data consistency
- **Integration Impact:** Changes to APIs, events, message contracts

**Template:**
```yaml
risk_assessment:
  technical_risk: MEDIUM
    reason: Team has partial experience with GraphQL
    mitigation: Pair programming, code reviews, training
  
  performance_risk: LOW
    reason: GraphQL federation adds minimal latency (<10ms)
    mitigation: Performance testing in staging
  
  security_risk: HIGH
    reason: New API surface, query complexity attacks possible
    mitigation: Query depth limiting, rate limiting, security review

  backend_impact:
    dotnet: Requires HotChocolate library, repository pattern changes
    java: Requires GraphQL Java, Spring integration
    node: Native support via Apollo Server
  
  frontend_impact:
    react: Apollo Client integration straightforward
    angular: Requires Apollo Angular setup
    mobile: Additional dependency (Apollo iOS/Android SDK)
```

---

### 3. Non-Functional Requirements (NFRs)
**Rule:** Every architecture design MUST define minimum NFRs.

**Mandatory NFR Categories:**

#### Security NFRs
- Authentication mechanism (OAuth2, JWT, API Keys)
- Authorization model (RBAC, ABAC, claims-based)
- Data encryption (at rest, in transit)
- Sensitive data handling (PII, PCI, PHI)
- Audit logging requirements

#### Scalability NFRs
- Expected load (requests/sec, concurrent users)
- Growth projections (1 year, 3 years)
- Horizontal scaling capability (stateless design)
- Vertical scaling limits (max resources per instance)

#### Observability NFRs
- Logging standards (structured logs, correlation IDs)
- Metrics collection (Prometheus, Application Insights)
- Distributed tracing (OpenTelemetry, Jaeger)
- Alerting thresholds (error rate, latency, availability)

#### Resilience NFRs
- Availability target (99.9%, 99.99%)
- RTO (Recovery Time Objective) and RPO (Recovery Point Objective)
- Fault tolerance patterns (circuit breaker, retry, fallback)
- Degraded mode behavior (graceful degradation)

**NFR Documentation Template:**
```yaml
nfrs:
  security:
    authentication: OAuth2 with JWT tokens
    authorization: Role-based access control (RBAC)
    encryption_at_rest: AES-256 for sensitive fields
    encryption_in_transit: TLS 1.3 minimum
    audit_logging: All write operations logged with user context
  
  scalability:
    current_load: 1000 req/sec peak
    projected_load_1y: 5000 req/sec
    scaling_strategy: Horizontal (Kubernetes HPA)
    max_instance_size: 4 CPU, 16GB RAM
  
  observability:
    logging: Structured JSON logs with correlation_id
    metrics: Prometheus with Grafana dashboards
    tracing: OpenTelemetry to Azure Application Insights
    alerts: Error rate > 1%, P95 latency > 500ms
  
  resilience:
    availability_target: 99.95% (4.38 hours downtime/year)
    rto: 15 minutes
    rpo: 5 minutes
    fault_tolerance: Circuit breaker on external APIs, retry with exponential backoff
    degraded_mode: Serve cached data when dependencies unavailable
```

---

### 4. Technology Lock-In Avoidance
**Rule:** Avoid unnecessary vendor/technology lock-in that limits future flexibility.

**Principles:**
- **Abstraction Layers:** Use interfaces/abstractions for external dependencies
- **Standard Protocols:** Prefer open standards (REST, gRPC, AMQP) over proprietary
- **Portable Data Formats:** JSON, Protobuf, Avro (not vendor-specific binary)
- **Cloud Portability:** Abstract cloud-specific services when feasible

**Acceptable Lock-In:**
- PaaS services when operational cost savings > portability value
- Managed databases when high-availability is critical
- Cloud-native services for non-differentiating capabilities (e.g., blob storage)

**Document Lock-In Decisions:**
```yaml
lock_in_analysis:
  decision: Use Azure Service Bus for messaging
  lock_in_level: MEDIUM
  rationale:
    - AMQP protocol provides some portability
    - Alternative: RabbitMQ (self-hosted), AWS SQS (similar lock-in)
    - Cost: $200/month managed vs $1500/month self-hosted (ops overhead)
  mitigation:
    - Abstract messaging behind IMessageBus interface
    - Use standardized message format (CloudEvents)
    - Document migration path to RabbitMQ if needed
  exit_cost: 2 weeks development + testing
```

---

### 5. Repository Pattern Reuse
**Rule:** Reuse existing architectural patterns from the codebase unless there's a compelling reason to diverge.

**Benefits:**
- Consistency reduces cognitive load for developers
- Faster onboarding for new team members
- Proven patterns reduce risk
- Shared utilities and libraries

**When to Deviate:**
- **Performance:** Existing pattern has proven bottlenecks
- **Scale:** Current pattern won't support projected load
- **Technology Mismatch:** Pattern doesn't fit new stack (e.g., async patterns in Node vs sync in traditional Java)
- **Compliance:** New regulatory requirements demand different approach

**Document Deviations:**
```yaml
pattern_deviation:
  existing_pattern: Repository pattern with Entity Framework
  proposed_pattern: CQRS with separate read/write models
  reason:
    - 80% of operations are reads (reporting)
    - Current pattern causes N+1 queries under load
    - Read model can be optimized independently
  migration_plan:
    - Phase 1: Implement CQRS for new orders module (pilot)
    - Phase 2: Evaluate performance gains (target: 50% latency reduction)
    - Phase 3: Expand to other modules if successful
  backward_compatibility: Maintained via API versioning
```

---

## @architecture-decision-records-format
**Standardized ADR Structure & Best Practices**

Detailed guidance on writing effective Architecture Decision Records.

### ADR Structure (Mandatory Sections)

```markdown
## ADR-[NNN]: [Short, Descriptive Title]

**Status:** [Proposed|Accepted|Deprecated|Superseded by ADR-XXX]  
**Date:** YYYY-MM-DD  
**Deciders:** [Name/Role, Name/Role]  
**Trace IDs:** [REQ-001, REQ-042] ← Links to requirements  
**Stakeholders:** [Teams/roles impacted by this decision]

### Context
What is the architectural problem or opportunity?
- Current state: What exists today?
- Drivers: What forces are pushing for change?
- Constraints: Technical, business, regulatory, resource limitations
- Assumptions: What are we taking as given?

### Decision
Clear statement of the architectural choice being made.
- WHAT are we doing?
- WHERE does it apply (which services, components, layers)?
- WHEN does this take effect?

### Rationale
WHY did we choose this over alternatives?
- Technical benefits
- Business benefits
- Alignment with strategy/roadmap
- Risk mitigation

### Alternatives Considered

#### Alternative 1: [Name]
- **Description:** Brief explanation
- **Pros:** What are the advantages?
- **Cons:** What are the disadvantages?
- **Why Rejected:** Specific reason for not choosing

#### Alternative 2: [Name]
- [Same structure]

### Consequences

**Positive:**
- [Benefit 1]: Description and quantification if possible
- [Benefit 2]

**Negative:**
- [Drawback 1]: Description and mitigation plan
- [Drawback 2]

**Neutral:**
- [Changes that are neither clearly positive nor negative]

**Risks:**
- [Risk 1]: Description, likelihood, impact, mitigation
- [Risk 2]

**Technical Debt:**
- [Any shortcuts or compromises made]
- [Plan to address: when, how, who]

### Implementation Guidance

**Stack-Specific Notes:**
- **Backend (.NET):** [Specific guidance for .NET implementation]
- **Backend (Java):** [Specific guidance for Java implementation]
- **Backend (Node):** [Specific guidance for Node implementation]
- **Backend (Python):** [Specific guidance for Python implementation]
- **Frontend (React/Angular/Vue):** [Specific guidance for frontend]
- **Mobile (Android/iOS):** [Specific guidance for mobile]

**Migration Path:**
- For new features: [Approach]
- For existing code: [Refactoring strategy, timeline]

**Performance Considerations:**
- Expected impact on latency, throughput, resource usage
- Testing criteria to validate

**Security Implications:**
- New attack surface introduced
- Security controls required
- Threat model updates needed

### Compliance & Regulatory
If applicable:
- How does this decision support compliance (GDPR, HIPAA, PCI-DSS, SOC2)?
- Audit requirements
- Data residency implications

### References
- [Link to RFC]
- [Link to prototype/POC]
- [External documentation]
- [Related ADRs: ADR-042, ADR-137]
```

---

### ADR Best Practices

#### 1. One Decision Per ADR
- Each ADR should address a single architectural decision
- If a decision has multiple parts, consider splitting into separate ADRs with cross-references

#### 2. Write for Future Readers
- Assume reader has no context (the team may change)
- Explain acronyms and domain-specific terms
- Include links to background reading

#### 3. Be Honest About Trade-Offs
- Don't oversell the decision
- Acknowledge weaknesses and risks
- Document technical debt transparently

#### 4. Update Status, Don't Delete
- When a decision is superseded, update status and link to new ADR
- Never delete ADRs (they're historical record)
- Mark deprecated decisions clearly

#### 5. Review and Approval Process
```yaml
adr_lifecycle:
  1_draft: Author writes initial ADR, shares with team
  2_review: Technical leads review, provide feedback
  3_discussion: Team discusses in architecture review meeting
  4_decision: Stakeholders vote/consensus
  5_accepted: ADR status changed to "Accepted", implemented
  6_retrospective: After 3-6 months, review if decision was sound
```

---

## @architecture-deployment-diagram

**Deployment Diagram — Mandatory Architecture Artifact**

**File Location:** `agent-memory/architecture/DeploymentDiagram.md`

**Purpose:**
- Document the runtime infrastructure topology: where components are deployed, how they communicate, and which environments exist.
- Align with DevOps/Infrastructure teams on deployment targets, resource sizing, and network boundaries.
- Support security threat modeling by making infrastructure trust boundaries explicit.

**Template Structure:**
```markdown
# Deployment Diagram — [System Name]

## Environments
| Environment | Purpose | Host | Access |
|-------------|---------|------|--------|
| Development | Local dev | Developer machine | Internal only |
| Staging | Pre-production validation | Cloud VM / K8s namespace | Internal + QA |
| Production | Live system | Cloud K8s cluster / PaaS | Public / Restricted |

## Infrastructure Topology

### Production Architecture

```mermaid
graph TB
    subgraph Internet["🌐 Internet (Public)"]
        Client["👤 Client Browser / Mobile"]
    end

    subgraph CDN["☁️ CDN / Edge"]
        EdgeCache["Edge Cache / WAF"]
    end

    subgraph LoadBalancer["⚖️ Load Balancer"]
        LB["Application Load Balancer"]
    end

    subgraph AppTier["🖥️ Application Tier (K8s Cluster)"]
        API["API Service (3 replicas)"]
        Worker["Background Worker (2 replicas)"]
    end

    subgraph DataTier["🗄️ Data Tier"]
        DB_Primary["PostgreSQL Primary"]
        DB_Replica["PostgreSQL Read Replica"]
        Cache["Redis Cache"]
        Queue["Message Queue (RabbitMQ / SQS)"]
    end

    subgraph Observability["📊 Observability"]
        Logs["Log Aggregation (ELK / Datadog)"]
        Metrics["Metrics (Prometheus / Grafana)"]
        Traces["Tracing (Jaeger / Application Insights)"]
    end

    Client --> EdgeCache --> LB --> API
    API --> DB_Primary
    API --> Cache
    API --> Queue
    Worker --> Queue
    Worker --> DB_Primary
    DB_Primary --> DB_Replica
    API --> Logs & Metrics & Traces
```
```

## Resource Sizing

| Component | Instance Type | Replicas | CPU | Memory | Auto-Scale |
|-----------|--------------|----------|-----|--------|------------|
| API Service | Standard | 3 | 500m | 512Mi | Yes (3–10) |
| Worker | Standard | 2 | 250m | 256Mi | No |
| PostgreSQL | Managed | 1P + 1R | 2 vCPU | 8 GB | No |
| Redis | Managed | 1 | 1 vCPU | 2 GB | No |

## Network Boundaries and Ports

| Source | Destination | Port / Protocol | Direction |
|--------|-------------|-----------------|-----------|
| Internet | Load Balancer | 443/HTTPS | Inbound |
| Load Balancer | API Service | 8080/HTTP | Inbound |
| API Service | PostgreSQL | 5432/TCP | Outbound |
| API Service | Redis | 6379/TCP | Outbound |
| Worker | RabbitMQ | 5672/AMQP | Bidirectional |

## Secrets and Configuration
- All secrets injected via environment variables from secrets manager (never hardcoded).
- Config maps used for non-sensitive runtime configuration.
- TLS certificates managed via cert-manager or cloud-native certificate service.

## High Availability and Disaster Recovery
- RTO: [X minutes] — time to restore service after failure
- RPO: [Y minutes] — maximum acceptable data loss
- DB failover: Automatic promotion of read replica on primary failure
- Multi-AZ deployment for all stateless components

## CI/CD Pipeline Integration
- Build → Test → Security Scan → Deploy to Staging → Smoke Tests → Deploy to Production
- Rollback: Blue/green or canary deployment; previous image tag available for instant rollback
```

**Quality Rules:**
- Every component from C4 Level 2 (Container) MUST appear in the deployment diagram.
- Network boundaries MUST align with trust boundaries in `ContextDiagram.md`.
- Resource sizing targets MUST reference NFR scalability requirements from `ArchitectureDecisions.md`.
- Disaster recovery (RTO/RPO) MUST be consistent with availability NFRs.
- Rollback strategy MUST be explicitly documented.

---

## Usage Examples

### Example 1: ArchAgent Using All Architecture Roles

```yaml
name: ArchAgent
instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:orchestration-stack-coverage
  @common-roles:orchestration-traceability-keys
  @common-roles:architecture-artifacts-standards
  @common-roles:architecture-quality-rules
  @common-roles:architecture-decision-records-format
  
  ## Role
  # Passo 2.1: ArchAgent - Design arquitetural
  You are the architect responsible for converting validated requirements into executable architecture.
  
  # All architecture standards are injected via common roles
  # Focus on stack-specific implementation details here
```

### Example 2: Specific ADR Creation

When ArchAgent creates an ADR for API versioning:

```markdown
## ADR-015: API Versioning Strategy

**Status:** Accepted  
**Date:** 2026-03-01  
**Deciders:** Tech Lead Backend, Tech Lead Frontend  
**Trace IDs:** REQ-089, REQ-091  
**Stakeholders:** Backend team, Frontend team, Mobile team, API consumers

### Context
Currently, API changes require coordinated deployment of backend and all clients.
Breaking changes force all clients to upgrade simultaneously.
Need ability to evolve API without breaking existing clients.

### Decision
Implement URL-based versioning for all public APIs:
- Format: `/api/v1/resource`, `/api/v2/resource`
- Maintain 2 versions simultaneously (current + previous)
- Deprecate old versions with 6-month notice

### Rationale
- URL versioning is explicit and discoverable
- Easier for clients to understand which version they're using
- CloudFlare/API Gateway can route by URL prefix
- Industry standard (REST best practice)

### Alternatives Considered

#### Alternative 1: Header-based versioning
- **Pros:** Cleaner URLs, version not in URL path
- **Cons:** Less discoverable, harder to test in browser, CloudFlare routing complexity
- **Why Rejected:** Developer experience and routing complexity

#### Alternative 2: Query parameter versioning
- **Pros:** Backward compatible (defaults to latest)
- **Cons:** Not RESTful, easy to forget in calls, caching complexity
- **Why Rejected:** Not a standard practice, confusion

### Consequences

**Positive:**
- Clients control when to migrate to new version
- Backend can evolve API without breaking changes
- Reduced deployment coordination overhead

**Negative:**
- Maintaining 2 versions doubles test surface
- Code duplication risk (if not abstracted properly)
- Deprecation communication process needed

**Risks:**
- Risk: Clients never migrate from v1
  Mitigation: Hard deadline for deprecation, SDK auto-update

**Technical Debt:**
- Initially, v1 and v2 will share ~80% code with conditional logic
- Plan: Refactor shared logic into reusable services by Q3 2026

### Implementation Guidance

**Stack-Specific Notes:**
- **Backend (.NET):** Use ASP.NET Core API versioning package, attribute-based routing
- **Backend (Java):** Use Springdoc OpenAPI versioning, @ApiVersion annotation
- **Backend (Node):** Use express-api-versioning middleware
- **Frontend:** Axios/Fetch clients should default to v2, allow v1 override

**Migration Path:**
- New features: v2 only
- Existing endpoints: Duplicate to v2, mark v1 as deprecated in OpenAPI
- Timeline: All clients migrated to v2 by Sept 2026, v1 sunset Oct 2026

**Performance Considerations:**
- Routing overhead: <1ms (negligible)
- No performance degradation expected

### Compliance & Regulatory
- API versioning supports GDPR by allowing data schema evolution
- Audit logs will include API version used for traceability

### References
- [RFC: API Versioning Best Practices](link)
- [ADR-003: REST API Design Standards](link)
- [Stripe API Versioning Guide](https://stripe.com/agent-memory/api/versioning)
```

---

## @architecture-base-rules
Base CommonRoles applied by all architecture agents:
`@common-roles:branch-strategy-copilot-code` `@common-roles:checkpoint-progress-tracking` `@common-roles:pr-policy-no-intermediate-pr` `@common-roles:orchestration-stack-coverage` `@common-roles:orchestration-traceability-keys`

---

## @architecture-all-rules
All architecture roles — applies @architecture-base-rules plus full design suite:
`@common-roles:architecture-artifacts-standards` `@common-roles:architecture-quality-rules` `@common-roles:architecture-decision-records-format` `@common-roles:architecture-deployment-diagram` `@common-roles:orchestration-quality-gates-template` `@common-roles:orchestration-definition-of-done-template`

---

## @architecture-leaf-io-contract
Standard I/O for architecture agents (ArchAgent, FunctionalArchAgent Phase 2).
**In (req):** `request.description`, `trace_id`, `agent_chain`, `detected_stack`
**In (opt):** `validation.status`, `functional_requirements`, `functional_scenarios`, `existing_architecture`
**Out:** `architecture_artifacts.c4_diagrams` · `architecture_artifacts.adrs` · `architecture_artifacts.deployment_diagram` · `architecture_artifacts.sla_targets` · `architecture_artifacts.quality_attributes` · `agent_chain` +self · `context_score`

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-03-01 | Initial creation - extracted architecture patterns from ArchAgent |

---

**Maintained by:** Common Roles Framework Team  
**Related Files:**
- CommonRoles.md (Core policies)
- CommonRolesOrchestration.md (Orchestration patterns)
- CommonRolesSecurity.md (Security patterns)
- CommonRolesFunctional.md (Functional patterns)
- CommonRolesBackend.md (Backend development patterns)
- CommonRolesFrontend.md (Frontend development patterns)
