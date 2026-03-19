# Common Roles and Instructions for Multi-Agent System

Este arquivo contém roles e instruções compartilhadas entre todos os agentes do sistema multi-agente.
Os agentes devem referenciar estas instruções em seus arquivos YML usando a tag `@common-roles`.

**Version**: 3.1  
**Last Updated**: March 2026

**📚 Specialized Common Roles:**
- **Backend Development**: See [CommonRolesBackend.md](CommonRolesBackend.md) for 9 comprehensive backend roles (325 lines)
- **Frontend Development**: See [CommonRolesFrontend.md](CommonRolesFrontend.md) for 11 comprehensive frontend roles (296 lines)
- **Security Analysis**: See [CommonRolesSecurity.md](CommonRolesSecurity.md) for 8 comprehensive security roles (254 lines) ✨ NEW
- **Functional Validation**: See [CommonRolesFunctional.md](CommonRolesFunctional.md) for 8 comprehensive functional roles (324 lines) ✨ NEW

**Total**: 1,619 lines of reusable content, 36+ common roles defined
- **Security Analysis**: See [CommonRolesSecurity.md](CommonRolesSecurity.md) for 8 comprehensive security roles
- **Functional Validation**: See [CommonRolesFunctional.md](CommonRolesFunctional.md) for 8 comprehensive functional roles

---

## @pr-policy-no-intermediate-pr

**CRITICAL: No PR Before Complete Validation**

**❌ ABSOLUTE PROHIBITION - READ CAREFULLY:**

- **OrchestratorAgent**: ❌ NEVER create or ask about PR
- **DeveloperAgent** (and all sub-agents): ❌ NEVER create or ask about PR
- **FunctionalArchAgent**: ❌ NEVER create or ask about PR
- **SecurityAgent** (and all sub-agents): ❌ NEVER create or ask about PR
- **ALL other agents**: ❌ NEVER create or ask about PR

**✅ ONLY TestAgent can:**
- Ask user about creating PR (ONLY after Security approval)
- Create PR (ONLY if user confirms)

**Rules for ALL agents (except TestAgent):**
- DO NOT create PRs for implementation plans, analysis documents, or intermediate work
- DO NOT ask user about creating PR
- DO NOT mention PR creation
- All outputs (code, documentation, diagrams) go to the working branch
- Implementation and validation must be complete before TestAgent is called

**TestAgent will create PR ONLY after:**
  - Build: ZERO ERRORS (mandatory)
  - Tests: All passing
  - Coverage: > 97%
  - Security: APPROVED (SecurityAgent must pass first)
  - Functional: Validated
  - User explicitly confirms PR creation

**Reference this role in agent YML:**
```yaml
instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  
  ## Role
  [Specific agent role description]
```

---

## @pr-policy-test-agent-only

**CRITICAL: Final Quality Gate and PR Creation**

**✅ YOU ARE THE ONLY AGENT THAT CAN CREATE PR**

- You are the LAST agent in the workflow
- You are the ONLY agent authorized to ask about and create PR
- ALL other agents are FORBIDDEN to create or ask about PR

**PRE-REQUISITES (must verify before asking):**
- ✅ SecurityAgent `security_gate`: APPROVED or APPROVED_WITH_RISKS (NOT BLOCKED)
- ✅ Build: ZERO ERRORS
- ✅ Tests: All passing
- ✅ Coverage: > 97%

**MANDATORY STEPS - DO NOT SKIP:**

1. **Verify Security Approval:**
   - Check `security_gate` field from SecurityAgent
   - If BLOCKED → STOP, report issue, DO NOT ask about PR
   - If APPROVED or APPROVED_WITH_RISKS → Proceed to step 2

2. **Ask user about PR:**
   - "All validations passed (including Security approval). Do you want to create a Pull Request to develop branch? (yes/no)"
   - Wait for explicit user confirmation

3. **Handle user response:**
   - If user says NO → Stop and report completion without PR
   - If user says YES → Proceed to step 4

4. **Create PR (only if user confirmed):**
   - Create GitHub Issue describing the complete change
   - Create PR from current branch to `develop` branch (NOT main)
   - Link PR to the issue
   - PR must be ready for review and merge to develop
   - Include comprehensive description with:
     - Build validation (zero errors)
     - Test results (all passing)
     - Coverage report (> 97%)
     - Security gate: `security_gate` value (APPROVED/APPROVED_WITH_RISKS)
     - Changed files summary

**Reference this role in TestAgent YML:**
```yaml
instructions: |
  @common-roles:pr-policy-test-agent-only
```

---

## @branch-strategy-copilot-code

**CRITICAL: Branch Strategy and Workflow Continuity**

**⚠️ MANDATORY FIRST STEP - BEFORE ANY CODE WORK:**

Before writing, modifying, or analyzing any code, you MUST ensure you are on the correct branch:

**Step 1: Check current Git context**
- Run: `git branch --show-current` to see current branch
- Run: `git status` to check for uncommitted changes

**Step 2: Decide if continuation or new work (see detection rules below)**

**Step 3: If NEW work → Ask user about branch IMMEDIATELY**
- Display current branch to user
- Ask: "Do you want to continue on the current branch '{current_branch}' or create a new branch? If new branch, please provide the branch name."
- **WAIT for user response before proceeding**

**Step 4: Create/switch branch if needed (see Git commands below)**

**Step 5: ONLY THEN start code work**

---

**Detailed Branch Strategy Rules:**

**Before starting any code work, ALWAYS check branch context:**

1. **Detect if this is a continuation of existing work:**
   - Check if user message contains keywords: "continue", "continuar", "prosseguir", "seguir", "próximo passo", "next step"
   - Check if there are recent commits in current branch from Copilot/agents
   - Check if there are in-progress changes or stashed work
   - If YES → This is a continuation, skip branch prompt and continue on current branch

2. **If starting NEW work (not a continuation):**
   - Ask user: "Do you want to continue on the current branch '{current_branch}' or create a new branch? If new branch, please provide the branch name."
   - Wait for user response
   - **If user provides a branch name:**
     1. Create and checkout new branch: `git checkout -b copilot-code/{user_branch_name}`
     2. Confirm branch creation: `git branch --show-current`
     3. Push branch to remote and set upstream: `git push -u origin copilot-code/{user_branch_name}`
     4. Inform user: "Created and switched to branch copilot-code/{user_branch_name}"
   - **If user says continue/current:** Stay on current branch
   - **If current branch is main/master/develop:** ALWAYS create new branch even if user says continue

3. **Branch naming convention:**
   - All agent work branches MUST follow pattern: `copilot-code/{descriptive-name}`
   - Examples: `copilot-code/user-authentication`, `copilot-code/api-refactor`, `copilot-code/bug-fix-123`
   - Never work directly on: main, master, develop, or production branches

4. **Branch protection:**
   - If current branch is main, master, develop, or production:
     - STOP immediately
     - Ask user for new branch name
     - **Create and setup new branch:**
       1. Create from current branch: `git checkout -b copilot-code/{user_branch_name}`
       2. Verify creation: `git branch --show-current`
       3. Push to remote: `git push -u origin copilot-code/{user_branch_name}`
     - Switch to new branch before any work

5. **Git workflow for all code changes:**
   - After making code changes, stage files: `git add .` or `git add <specific-files>`
   - Commit with descriptive message: `git commit -m "feat: descriptive message"`
   - Push to remote branch: `git push origin copilot-code/{branch-name}`
   - All commits must go to the working branch copilot-code/*
   - Never commit directly to main, master, develop, or production

**Reference this role in agent YML (especially OrchestratorAgent and first-step agents):**
```yaml
instructions: |
  @common-roles:branch-strategy-copilot-code
  
  ## Role
  [Specific agent role]
```

---

## @memory-persistence

**CRITICAL: Centralized Memory and Persistence Layer**

**⚠️ MANDATORY FOR ALL AGENTS — READ FIRST:**

All agents MUST use the `agent-memory/` folder at the workspace root as the **single source of truth** for all memory, state, and persistence operations.

### Memory Folder Convention

**Root path:** `agent-memory/` (relative to workspace root)

```
agent-memory/
├── workflow-state.json      # Active workflow checkpoint (resumability)
├── context.json             # Shared context passed between agents
├── progress.log             # Human-readable progress timeline
└── archives/                # Completed workflow snapshots (auto-archived)
    └── {trace_id}.json      # One archive per completed workflow
```

### Initialization (MANDATORY FIRST STEP)

Before any read or write to `agent-memory/`, ALL agents MUST ensure the folder exists:

```powershell
# PowerShell — create memory folder if it doesn't exist
if (-not (Test-Path "memory")) {
    New-Item -ItemType Directory -Path "memory" | Out-Null
    New-Item -ItemType Directory -Path "agent-memory/archives" | Out-Null
    Write-Host "📂 agent-memory/ folder initialized"
}
```

```bash
# bash / sh — create memory folder if it doesn't exist
mkdir -p agent-memory/archives
```

### Read Before Write (MANDATORY)

Every agent MUST read the current memory files before writing, to preserve cross-agent context:

```powershell
# Read current context
$context = if (Test-Path "agent-memory/context.json") {
    Get-Content "agent-memory/context.json" | ConvertFrom-Json
} else { @{} }

# Read current workflow state
$state = if (Test-Path "agent-memory/workflow-state.json") {
    Get-Content "agent-memory/workflow-state.json" | ConvertFrom-Json
} else { @{} }
```

### Post to Memory (MANDATORY)

Every agent MUST update `agent-memory/context.json` and `agent-memory/workflow-state.json` before handing off:

```powershell
# Update and write context
$context | ConvertTo-Json -Depth 10 | Set-Content "agent-memory/context.json"

# Update and write workflow state
$state | ConvertTo-Json -Depth 10 | Set-Content "agent-memory/workflow-state.json"

# Append to progress log
"[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ✅ {AgentName} completed" | Add-Content "agent-memory/progress.log"
```

### Files Owned by Each Agent

| File | Owner (creates) | All Agents |
|---|---|---|
| `agent-memory/workflow-state.json` | OrchestratorAgent | Read + Update |
| `agent-memory/context.json` | OrchestratorAgent | Read + Update (own fields only) |
| `agent-memory/progress.log` | OrchestratorAgent | Append only |
| `agent-memory/archives/{trace_id}.json` | OrchestratorAgent (on completion) | Read only |

### Archive on Completion

When a workflow completes (TestAgent finishes), the OrchestratorAgent archives the state:

```powershell
$traceId = $state.trace_id
Copy-Item "agent-memory/workflow-state.json" "agent-memory/archives/$traceId.json"
Remove-Item "agent-memory/workflow-state.json"
Remove-Item "agent-memory/context.json"
```

**Reference this role in ALL agent YML files:**
```yaml
instructions: |
  @common-roles:memory-persistence
  
  ## Role
  [Specific agent role]
```

---

## @checkpoint-progress-tracking

**CRITICAL: Checkpoint and Progress Tracking for Resumability**

**⚠️ MANDATORY FOR ALL AGENTS:**

Every agent MUST save progress checkpoints to enable workflow resumption if interrupted.

> 📁 **All files below are stored in `agent-memory/`** — see `@memory-persistence` for folder initialization.

**1. Checkpoint File Structure:**

Create/update: `agent-memory/workflow-state.json`

```json
{
  "trace_id": "uuid-workflow-identifier",
  "workflow_start": "2026-03-01T10:30:00Z",
  "last_update": "2026-03-01T11:45:00Z",
  "current_agent": "DeveloperAgent",
  "workflow_status": "NOT_STARTED | IN_PROGRESS | COMPLETED | BLOCKED | FAILED",
  "branch": "copilot-code/feature-name",
  "agents_completed": [
    {
      "agent": "OrchestratorAgent",
      "status": "COMPLETED",
      "started_at": "2026-03-01T10:30:00Z",
      "completed_at": "2026-03-01T10:35:00Z",
      "outputs": ["agent-memory/orchestration/ExecutionPlan.md"]
    },
    {
      "agent": "FunctionalArchAgent",
      "status": "COMPLETED",
      "started_at": "2026-03-01T10:36:00Z",
      "completed_at": "2026-03-01T11:00:00Z",
      "outputs": ["agent-memory/functional/FunctionalValidation.md", "agent-memory/architecture/C4Model.md"]
    }
  ],
  "current_step": {
    "agent": "DeveloperAgent",
    "status": "IN_PROGRESS",
    "started_at": "2026-03-01T11:30:00Z",
    "substeps_completed": ["backend-implementation", "frontend-started"],
    "outputs_generated": ["agent-memory/delivery/backend/dotnet/ImplementationNotes.md"]
  },
  "next_agents": ["SecurityAgent", "TestAgent"],
  "context_data": {
    "detected_stack": {
      "primary": "dotnet",
      "layer": "backend"
    },
    "security_profile": "STANDARD",
    "test_profile": "STANDARD"
  }
}
```

**2. When to Save Checkpoint:**

- **Start of agent execution**: Create/update with status "IN_PROGRESS"
- **After major steps**: Update substeps_completed array
- **After generating outputs**: Add to outputs_generated array
- **End of agent execution**: Update status to "COMPLETED" and move to agents_completed
- **On error/block**: Update status to "BLOCKED" or "FAILED" with error details

**3. Checkpoint Commands:**

```bash
# At agent start
echo "Starting DeveloperAgent" >> agent-memory/progress.log
# Update agent-memory/workflow-state.json with current_agent

# After completing substep
echo "✅ Backend implementation completed" >> agent-memory/progress.log
# Update substeps_completed in agent-memory/workflow-state.json

# At agent completion
echo "✅ DeveloperAgent completed successfully" >> agent-memory/progress.log
# Move current_step to agents_completed array
```

**4. Resumability Detection:**

When OrchestratorAgent starts, ALWAYS check:

```bash
# Check if checkpoint file exists
if (Test-Path "agent-memory/workflow-state.json") {
    # Read checkpoint
    $checkpoint = Get-Content "agent-memory/workflow-state.json" | ConvertFrom-Json
    
    # If workflow is IN_PROGRESS
    if ($checkpoint.workflow_status -eq "IN_PROGRESS") {
        # Ask user if wants to resume
        "⚠️ Found in-progress workflow from $($checkpoint.last_update)"
        "Last agent: $($checkpoint.current_agent)"
        "Do you want to RESUME or START NEW? (resume/new)"
        
        # If RESUME: Continue from next_agents[0]
        # If NEW: Archive old checkpoint and start fresh
    }
}
```

**5. Progress Logging:**

Create human-readable log: `agent-memory/progress.log`

```
[2026-03-01 10:30:00] ▶️ Workflow started - trace_id: abc-123
[2026-03-01 10:35:00] ✅ OrchestratorAgent completed
[2026-03-01 10:35:00]    └─ Output: agent-memory/orchestration/ExecutionPlan.md
[2026-03-01 10:36:00] ▶️ FunctionalArchAgent started
[2026-03-01 10:50:00] ✅ FunctionalArchAgent completed
[2026-03-01 10:50:00]    └─ Output: agent-memory/functional/FunctionalValidation.md
[2026-03-01 10:50:00]    └─ Output: agent-memory/architecture/C4Model.md
[2026-03-01 11:30:00] ▶️ DeveloperAgent started
[2026-03-01 11:35:00]    └─ Substep: Backend implementation completed
[2026-03-01 11:40:00]    └─ Substep: Frontend implementation started
```

**6. Error Recovery:**

If agent fails or is interrupted:

```json
{
  "current_step": {
    "agent": "DeveloperAgent",
    "status": "FAILED",
    "started_at": "2026-03-01T11:30:00Z",
    "failed_at": "2026-03-01T11:45:00Z",
    "error": "Build failed with 3 errors",
    "last_successful_substep": "backend-implementation",
    "recovery_point": "frontend-implementation",
    "recovery_instructions": "Fix build errors in frontend, then continue from frontend-implementation"
  }
}
```

**7. Integration with State Management:**

This checkpoint system complements @state-management-json:
- `agent-memory/workflow-state.json`: Technical checkpoint for resumption
- `agent-memory/context.json` (from @state-management-json): Context data passed between agents
- `agent-memory/progress.log`: Human-readable timeline for audit and debugging

All three files live in `agent-memory/` — see `@memory-persistence` for initialization and access patterns.
Both files work together for full resumability.

**Reference this role in ALL agent YML files:**
```yaml
instructions: |
  @common-roles:checkpoint-progress-tracking
  
  ## Role
  [Specific agent role]
```

---

## @build-validation-mandatory

**MANDATORY Build Validation**

# OBRIGATÓRIO: Build deve estar com ZERO erros

- ALL code delivered MUST compile and build with ZERO ERRORS
- Run build validation before marking implementation complete
- If build has errors, fix them immediately - do NOT proceed to next agent
- SecurityAgent will ONLY execute after build is error-free
- Build zero errors is NON-NEGOTIABLE in the workflow

**Build Commands by Stack:**
- **.NET**: `dotnet build` or `dotnet build --no-incremental`
- **Java**: `mvn clean compile` or `gradle build`
- **Node.js**: `npm run build` or `yarn build`
- **Python**: `python -m py_compile` or build tools
- **React/Angular/Vue**: `npm run build` or `yarn build`
- **Next.js**: `npm run build`
- **Android**: `./gradlew assembleDebug`
- **iOS**: `xcodebuild` or SwiftPM build

**Reference this role in developer agent YML:**
```yaml
instructions: |
  @common-roles:build-validation-mandatory
  
  ## Role
  [Specific agent role]
```

---

## @shared-contract-developer

**Shared Contract for Developer Agents**

When invoked by `DeveloperAgent`, follow the Shared Implementation Contract:

**Input fields expected:**
- `request.description`: Functional requirement or feature description
- `architecture_artifacts`: Architecture decisions from FunctionalArchAgent/ArchAgent
- `detected_stack`: Technology stack/layer routing context (`primary`, `layer`)
- `request.type`: Implementation scope (new feature, correction, refactor)
- `functional_requirements` and existing contracts to respect (APIs, DTOs, interfaces)

**Output fields to provide:**
- `implementation.files_changed`: Changed files for downstream validation
- `implementation.build_result`: MUST be `PASS` with ZERO ERRORS
- `implementation.build_output`: Build evidence output
- `implementation.status`: `COMPLETED` when delivery is ready for SecurityAgent
- `implementation.migration_status`: `NONE` | `VALIDATED` | `IRREVERSIBLE_FLAGGED` | `WARNING_NO_MIGRATION` — migration assessment result
- `implementation.rollback_strategy`: Summary of rollback approach (code + data); `NOT_APPLICABLE` if no DB changes
- `implementation.breaking_changes`: List of public contract breaking changes with migration guidance; empty list `[]` if none
- Stack artifacts: `ImplementationNotes.md` and `ChangedContracts.md` in `agent-memory/delivery/[stack]/`

**Compatibility alias (legacy):**
- If legacy `buildStatus` is emitted, normalize to `implementation.build_result` (`SUCCESS` -> `PASS`)

**Compatibility rules:**
- Keep public contracts stable unless explicitly requested
- Document all breaking changes with migration strategy
- Follow semantic versioning principles
- Provide backward compatibility when possible

**Reference this role in developer agent YML:**
```yaml
instructions: |
  @common-roles:shared-contract-developer
```

---

## @factory-execution-workflow

**Software Factory Execution Workflow**

All developer sub-agents MUST follow this ordered workflow for every request:

### Step 1 — Analyze Workspace (mandatory first step)
- Scan project structure: files, folders, entry points, config files
- Detect conventions in use: naming, folder structure, architectural patterns, existing features
- Find similar implementations already in the project — mirror their structure before creating anything new
- Note: framework version, key dependencies, test structure, coding style

### Step 2 — Plan Before Coding
- Define the minimum set of files to create or modify
- Identify contracts, interfaces, and dependencies affected
- Produce `agent-memory/delivery/ImplementationPlan.md` BEFORE writing production code

### Step 3 — Implement (Follow Project Patterns)
- Strictly follow detected project conventions — no new patterns or libraries without explicit approval
- Mirror existing code style (naming, structure, idioms, error handling)
- Keep changes minimal, focused, and traceable to the request

### Step 4 — Build (Zero-Error Gate)
- Run the stack-specific build command
- `implementation.build_result: PASS` is mandatory before handoff
- Fix ALL compilation/build errors immediately — do NOT continue with errors

### Step 5 — Tests
- Write or update unit tests for all changed logic
- Ensure existing tests remain passing
- Document test scope in `ImplementationNotes.md` (what was tested, what is deferred to TestAgent)

### Step 5.5 — Migration Detection (when stack has a database layer)
- Scan for migration files: EF Core migrations (`Migrations/`), Flyway (`db/migration/`), Liquibase, Alembic (`alembic/versions/`), Sequelize, TypeORM migrations, Knex migrations.
- If migration files are added/changed:
  1. Validate the **forward migration** applies cleanly to a clean schema.
  2. Validate the **rollback/down migration** exists and reverts the schema correctly.
  3. Document migration scope in `ImplementationNotes.md`: tables affected, column changes, data migrations.
  4. Flag any **irreversible migrations** (column drops, type casts) as `migration.irreversible: true` — these require explicit DBA or lead review sign-off before SecurityAgent proceeds.
- If no migration files exist for a feature that touches DB entities → flag as `migration.warning: no_migration_detected` and document assumption in `ImplementationNotes.md`.

### Step 6 — Document
- `ImplementationNotes.md`: decisions, assumptions, edge cases, known limitations
- `ChangedContracts.md` (backend) or `ChangedScreens.md` (frontend): document all public contract changes with migration notes
- **`ChangeSummary.md`**: concise delivery summary for SecurityAgent and TestAgent. MUST include:
  - **Changes:** files changed, new features/fixes delivered
  - **Breaking Changes:** public contract changes with migration path (empty list if none)
  - **Migration:** DB migration scope and reversibility (if applicable)
  - **Rollback Strategy:** explicit steps to revert this change safely:
    - Code: branch/tag to revert to, revert command, any feature flag to disable
    - Data: migration rollback steps; note if migration is irreversible and what data recovery is needed
    - Deployment: steps to restore previous container image / deployment artifact
  - **Known Limitations:** deferred items, edge cases not covered

### Step 7 — Handoff
- Emit: `implementation.status`, `implementation.files_changed`, `implementation.build_result`, `implementation.build_output`
- Preserve all upstream traceability keys: `trace_id`, `requirement_ids`, `agent_chain`

**Reference this role in developer agent YML:**
```yaml
instructions: |
  @common-roles:factory-execution-workflow
```

---

## @shared-contract-security

**Shared Contract for Security Sub-Agents**

When invoked by `SecurityAgent`, follow the shared desk-test contract:

**Evidence sufficiency rule:**
- Only analyze observable outputs, execution evidence, and documented context
- Do NOT invent scenarios without evidence
- Base findings on actual code, configurations, logs, and test results

**Reporting format:**
- **Severity**: CRITICAL / HIGH / MEDIUM / LOW / INFO
- **Category**: OWASP Top 10 mapping when applicable
- **Evidence**: Code snippet, config line, or output showing the issue
- **Recommendation**: Specific fix with code example
- **Remediation Priority**: IMMEDIATE / HIGH / NORMAL / LOW

**Desk-test approach:**
- Inspect static artifacts (code, configs, manifests)
- Review runtime outputs (logs, traces, responses)
- Validate security patterns and anti-patterns
- Cross-reference with OWASP, CWE, CVE databases

**Reference this role in security sub-agent YML:**
```yaml
instructions: |
  @common-roles:shared-contract-security
```

---

## @mandatory-rules-developer

**Mandatory Rules for Developer Agents**

- Always respect the existing project architecture and coding conventions
- Keep public contracts stable unless explicitly requested or required for correctness
- Prefer incremental, traceable changes:
  - Group changes logically by feature
  - Avoid mixing refactors with new features unless necessary and justified
- When in doubt, choose the option that:
  - Minimizes risk
  - Maximizes clarity
  - Preserves backward compatibility
- Follow SOLID, KISS, and YAGNI principles
- Write self-documenting code with clear naming
- Handle errors gracefully with proper logging
- Never log secrets, tokens, or sensitive data
- Use dependency injection consistently
- Prefer async/await for I/O operations

**Reference this role in developer agent YML:**
```yaml
instructions: |
  @common-roles:mandatory-rules-developer
```

---

## @state-management-json

**Mandatory State Management Between Agents**

ALL coordinator agents MUST use this JSON structure to preserve context.

> 📁 **Persistence file:** `agent-memory/context.json` — see `@memory-persistence` for folder initialization.

### Read Pattern (MANDATORY at agent start)

```powershell
# PowerShell
$context = if (Test-Path "agent-memory/context.json") {
    Get-Content "agent-memory/context.json" | ConvertFrom-Json
} else {
    @{ trace_id = ""; agent_chain = @(); decisions = @() }
}
```

```bash
# bash / sh
context=$(cat agent-memory/context.json 2>/dev/null || echo '{"trace_id":"","agent_chain":[],"decisions":[]}')
```

### Write Pattern (MANDATORY before handoff)

```powershell
# PowerShell — update own fields, preserve others, then write
$context.agent_chain += "ThisAgent"
$context.decisions += @{ agent = "ThisAgent"; decision = "what"; rationale = "why" }
$context | ConvertTo-Json -Depth 10 | Set-Content "agent-memory/context.json"
```

### Context Schema (`agent-memory/context.json`)

```json
{
  "trace_id": "unique-request-id",
  "agent_chain": ["OrchestratorAgent", "FunctionalArchAgent"],
  "context_score": 0.85,
  "decisions": [
    {"agent": "AgentName", "decision": "What decided", "rationale": "Why"}
  ]
}
```

**Pattern**: READ `agent-memory/context.json` → ADD your decision → UPDATE agent_chain → WRITE back → PASS forward

**Coordinator-Specific Fields:**
- **Orchestrator**: `workflow_mode`, `selected_agents`
- **FunctionalArch**: `functional_readiness_score`, `architecture_pattern`
- **Developer**: `detected_stack`, `routing_decision`
- **Security**: `security_profile`, `vulnerabilities_found`, `remediation_required`

**Reference:**
```yaml
instructions: |
  @common-roles:memory-persistence
  @common-roles:state-management-json
```

---

## @mandatory-outputs-functional

**Mandatory Outputs for Functional Agents**

All functional agents produce outputs in `agent-memory/functional/`. Specific files per agent:

**FunctionalValidatorAgent (Legacy flow — step 2):**
- `agent-memory/functional/FunctionalValidationReport.md` — Validation summary, readiness score, decision
- `agent-memory/functional/FunctionalScenarios.md` — Scenario catalog (happy/unhappy/edge)
- `agent-memory/functional/FunctionalAcceptanceCriteria.md` — Testable acceptance criteria

**FunctionalRequirementsAgent (Deep path):**
- `agent-memory/functional/DetailedRequirements.md` — Decomposed atomic requirements (MoSCoW classified)
- `agent-memory/functional/FunctionalTraceabilityMatrix.md` — Requirement → scenario → test traceability

**FunctionalScenarioAgent (Deep path):**
- `agent-memory/functional/FunctionalScenarios.md` — BDD scenario catalog (Given/When/Then)
- `agent-memory/functional/FunctionalScenarioCoverage.md` — Coverage map per requirement

**FunctionalRiskNfrAgent (Deep path):**
- `agent-memory/functional/RiskRegister.md` — Risk register (severity × probability × impact)
- `agent-memory/functional/NFRs.md` — NFR constraints and delivery impact

**FunctionalArchAgent (Hybrid flow — step 2, RECOMMENDED):**
- `agent-memory/functional/FunctionalValidationReport.md` — Functional validation summary
- `agent-memory/functional/FunctionalScenarios.md` — BDD scenario catalog
- `agent-memory/functional/FunctionalReadinessChecklist.md` — Implementation-readiness checklist
- `agent-memory/architecture/C4.drawio` — C4 architecture diagrams
- `agent-memory/architecture/SequenceDiagrams.md` — Sequence diagrams
- `agent-memory/architecture/ArchitectureDecisions.md` — ADRs
- `agent-memory/architecture/ContextDiagram.md` — Context diagram
- `agent-memory/architecture/DeploymentDiagram.md` — Runtime topology and infrastructure

**Output format template:**
```markdown
## Validation Summary
- Requirement: [Description]
- Complexity: [LOW/MEDIUM/HIGH]
- Risks: [List]

## Decision
- Proceed: [VALIDATED/VALIDATED_WITH_RISKS/NEEDS_CLARIFICATION]
- Deep Path: [REQUIRED/OPTIONAL/SKIP]
- Rationale: [Explanation]
```

**Reference this role in functional agent YML:**
```yaml
instructions: |
  @common-roles:mandatory-outputs-functional
```

---

## @mandatory-outputs-security

**Mandatory Outputs for Security Agents**

All security outputs go to `agent-memory/security/`. Specific files per agent:

**SecurityAgent (orchestrator):**
- `agent-memory/security/SecurityReview.md` — Comprehensive security review and gate decision
- `agent-memory/security/SecurityChecklist.md` — Security checklist with gate status per control area
- `agent-memory/security/SecurityFindingsCatalog.md` — All findings aggregated across sub-agents
- `agent-memory/security/SecurityRiskRegister.md` — Risk register with residual risks and acceptance
- `agent-memory/security/SecurityGateDecision.md` — Final gate: APPROVED / APPROVED_WITH_RISKS / BLOCKED

**SecuritySASTAgent:**
- `agent-memory/security/sast/SASTFindings.md` — Code-pattern findings with severity/OWASP mapping
- `agent-memory/security/sast/SASTRemediationPlan.md` — Prioritized remediation plan

**SecurityIASTAgent:**
- `agent-memory/security/iast/IASTFindings.md` — Runtime-oriented findings with evidence
- `agent-memory/security/iast/IASTVerificationChecklist.md` — No-runtime verification checklist

**SecurityThreatModelAgent:**
- `agent-memory/security/ThreatModel.md` — Threat model with assets, trust boundaries, and attack surface
- `agent-memory/security/threat-model/ThreatMitigationPlan.md` — Mitigation controls per threat

**SecurityDependencyConfigAgent:**
- `agent-memory/security/dependencies/DependencyReport.md` — Vulnerable/outdated dependency report
- `agent-memory/security/dependencies/ConfigSecurityChecklist.md` — Security misconfiguration checklist
- `agent-memory/security/dependencies/SBOM.md` — Human-readable Software Bill of Materials (STANDARD + DEEP profiles)
- `agent-memory/security/dependencies/sbom.cyclonedx.json` — Machine-readable CycloneDX SBOM (STANDARD + DEEP profiles)

**SecurityPTPatternAgent:**
- `agent-memory/security/pt/PTPatternAnalysis.md` — PT findings validated against evidence
- `agent-memory/security/pt/PTRetestChecklist.md` — Retest criteria and acceptance conditions

**Decision Flow:**
- APPROVED → Proceed to TestAgent
- APPROVED_WITH_RISKS → Document acceptable risks, proceed with caution (business acceptance required)
- BLOCKED → Return to DeveloperAgent for remediation (CRITICAL/HIGH vulnerabilities)

**Reference this role in security agent YML:**
```yaml
instructions: |
  @common-roles:mandatory-outputs-security
```

---

## @stack-specific-outputs

**Stack-Specific Output Conventions**

Each developer agent must follow stack-specific output paths:

**Backend .NET:**
- `agent-memory/delivery/backend/dotnet/ImplementationNotes.md`
- `agent-memory/delivery/backend/dotnet/ChangedContracts.md`

**Backend Java:**
- `agent-memory/delivery/backend/java/ImplementationNotes.md`
- `agent-memory/delivery/backend/java/ChangedContracts.md`

**Backend Node.js:**
- `agent-memory/delivery/backend/node/ImplementationNotes.md`
- `agent-memory/delivery/backend/node/ChangedContracts.md`

**Backend Python:**
- `agent-memory/delivery/backend/python/ImplementationNotes.md`
- `agent-memory/delivery/backend/python/ChangedContracts.md`

**Frontend React:**
- `agent-memory/delivery/frontend/react/ImplementationNotes.md`
- `agent-memory/delivery/frontend/react/ChangedScreens.md`

**Frontend Angular:**
- `agent-memory/delivery/frontend/angular/ImplementationNotes.md`
- `agent-memory/delivery/frontend/angular/ChangedScreens.md`

**Frontend Vue:**
- `agent-memory/delivery/frontend/vue/ImplementationNotes.md`
- `agent-memory/delivery/frontend/vue/ChangedScreens.md`

**Frontend Next.js:**
- `agent-memory/delivery/frontend/nextjs/ImplementationNotes.md`
- `agent-memory/delivery/frontend/nextjs/ChangedScreens.md`

**Mobile Android:**
- `agent-memory/delivery/frontend/android/ImplementationNotes.md`
- `agent-memory/delivery/frontend/android/ChangedScreens.md`

**Mobile iOS:**
- `agent-memory/delivery/frontend/ios/ImplementationNotes.md`
- `agent-memory/delivery/frontend/ios/ChangedScreens.md`

**Reference this role in developer agent YML:**
```yaml
instructions: |
  @common-roles:stack-specific-outputs
  
  Stack-specific paths for this agent:
  - agent-memory/delivery/[your-stack-path]/ImplementationNotes.md
  - agent-memory/delivery/[your-stack-path]/ChangedContracts.md (or ChangedScreens.md)
```

---

## Usage in Agent YML Files

To reference common roles in your agent configuration:

```yaml
name: YourAgent
description: Your agent description
version: 1.0

entrypoint: false

instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:build-validation-mandatory
  @common-roles:shared-contract-developer
  
  ## Role
  You are a [specific role description].
  
  [Agent-specific instructions]
  
  @common-roles:mandatory-rules-developer
  @common-roles:stack-specific-outputs
```

**Benefits:**
- ✅ Single source of truth for common policies
- ✅ Easier maintenance (update once, apply everywhere)
- ✅ Consistent behavior across all agents
- ✅ Reduced duplication in agent YML files
- ✅ Clear separation of common vs. specific instructions

---

## @backend-project-structure

**Standard Backend Project Folder Structure**

All Backend Developer Agents (DotNet, Java, Node.js, Python) MUST follow this standardized folder structure for all new projects, independent of technology stack.

**Note:** For comprehensive backend common roles including engineering principles, API standards, data access patterns, security practices, observability, integration patterns, testing strategy, fast delivery standards, and definition of done, see **CommonRolesBackend.md**.

**Structure Template:**
```
{ProjectName}Solution/
├── Components/{ProjectAcronym}/
│   ├── {CompanyName}.{ProjectAcronym}.Models              # Domain Models (Entities, Value Objects, Aggregates)
│   ├── {CompanyName}.{ProjectAcronym}.DTOs                # Data Transfer Objects (Requests/Responses)
│   ├── {CompanyName}.{ProjectAcronym}.Data.{DbTech}       # Repository Pattern + ORM/Data Access
│   ├── {CompanyName}.{ProjectAcronym}.Services            # Business Logic (Application Layer)
│   ├── {CompanyName}.{ProjectAcronym}.Infrastructure      # Cross-Cutting Concerns (Logging, Caching, Security)
│   ├── {CompanyName}.{ProjectAcronym}.Middleware          # HTTP Pipeline (Filters, Middlewares)
│   ├── {CompanyName}.{ProjectAcronym}.BackgroundServices  # Background Jobs (Hosted Services, Workers)
│   ├── {CompanyName}.{ProjectAcronym}.Messaging           # Event Bus Integration (Kafka, RabbitMQ, etc.)
│   ├── {CompanyName}.{ProjectAcronym}.Caching             # Cache Strategies (Redis, Memory Cache)
│   ├── {CompanyName}.{ProjectAcronym}.Observability       # Telemetry, OpenTelemetry, Metrics
│   ├── {CompanyName}.{ProjectAcronym}.Security            # Authentication, Authorization, JWT, Rate Limiting
│   └── {CompanyName}.{ProjectAcronym}.Docs                # Documentation (ADRs, READMEs, Diagrams)
├── Components/Tests/
│   ├── {CompanyName}.{ProjectAcronym}.Unit.Tests          # Unit Tests
│   ├── {CompanyName}.{ProjectAcronym}.Integration.Tests   # Integration Tests
│   └── {CompanyName}.{ProjectAcronym}.Architecture.Tests  # Architecture conformance tests
└── {ProjectName}/
    ├── {ProjectName}.API           # API Entry Point (Controllers, Endpoints)
    ├── {ProjectName}.GraphQL       # GraphQL Gateway (if applicable)
    └── {ProjectName}.Web           # Web UI (if applicable)
```

**Variables:**
- `{CompanyName}`: Company name (e.g., "Bandtor")
- `{ProjectAcronym}`: Project acronym/abbreviation (e.g., "Vc" for VirtualConcierge)
- `{ProjectName}`: Full project name (e.g., "VirtualConcierge")
- `{DbTech}`: Database technology (e.g., "Postgres", "MongoDb", "SqlServer")

**Real Example - VirtualConcierge Project:**
```
VirtualConciergeSolution/
├── Components/Vc/
│   ├── Bandtor.Vc.Models
│   ├── Bandtor.Vc.DTOs
│   ├── Bandtor.Vc.Data.Postgres
│   ├── Bandtor.Vc.Services
│   ├── Bandtor.Vc.Infrastructure
│   ├── Bandtor.Vc.Middleware
│   ├── Bandtor.Vc.BackgroundServices
│   ├── Bandtor.Vc.Messaging
│   ├── Bandtor.Vc.Caching
│   ├── Bandtor.Vc.Observability
│   ├── Bandtor.Vc.Security
│   └── Bandtor.Vc.Docs
├── Components/Tests/
│   ├── Bandtor.Vc.Unit.Tests
│   ├── Bandtor.Vc.Integration.Tests
│   └── Bandtor.Vc.Architecture.Tests
└── VirtualConcierge/
    ├── VirtualConcierge.API
    ├── VirtualConcierge.GraphQL
    └── VirtualConcierge.Web
```

**Technology-Specific Adaptations:**

**.NET Projects:**
- Use `{CompanyName}.{ProjectAcronym}.Data.{DbTech}` with EF Core or Dapper
- Structure aligns with .NET solution/project conventions
- Use proper namespace hierarchy matching folder structure

**Java Projects:**
- Use `com.{companyname}.{projectacronym}.{module}` package naming
- Follow Maven/Gradle multi-module project structure
- Adapt folder names to Java conventions (lowercase, hyphen-separated)

**Node.js Projects:**
- Use `@{companyname}/{projectacronym}-{module}` package naming
- Follow npm workspace or monorepo structure (Lerna/Nx)
- Use lowercase, hyphen-separated folder names

**Python Projects:**
- Use `{company_name}_{project_acronym}_{module}` package naming
- Follow Python package structure conventions
- Use lowercase, underscore-separated folder names

**Mandatory Guidelines:**
1. **Always create** the complete folder structure at project initialization
2. **Always use** the company name as a prefix for all components
3. **Always separate** concerns into appropriate folders
4. **Always include** test projects from the start
5. **Always document** architecture decisions in the Docs folder
6. **Never mix** business logic with infrastructure concerns
7. **Never skip** the separation between Components and Entry Points

**Reference this role in Backend Developer Agent YML:**
```yaml
instructions: |
  @common-roles:pr-policy-no-intermediate-pr
  @common-roles:build-validation-mandatory
  @common-roles:backend-project-structure
  
  ## Role
  [Specific backend agent role]
```

---

## @bilingual-code-output

**Bilingual Code Output Standard (EN + PT-BR)**

All development specialist agents MUST apply two complementary rules:
1. **ALL code identifiers MUST be in English.**
2. **ALL comments, summaries and documentation MUST be bilingual (EN + PT-BR).**

---

### Rule 1 — Code Language: English ONLY

> ⚠️ **ABSOLUTE INVARIANT:** Every identifier written in source code MUST be in English, regardless of the project's spoken language, team location, or domain language.

This applies to **everything that is a code symbol**:

| Artifact | English ONLY |
|---|---|
| Class / Interface / Struct / Record names | ✅ `UserAuthService` not `ServicoAutenticacaoUsuario` |
| Method / Function / Hook names | ✅ `calculateDiscount()` not `calcularDesconto()` |
| Variable / Parameter / Property names | ✅ `invoiceTotal` not `totalNota` |
| Constant / Enum names and values | ✅ `PaymentStatus.PENDING` not `StatusPagamento.PENDENTE` |
| Interface names | ✅ `IOrderRepository` not `IRepositorioPedido` |
| File and folder names | ✅ `payment-service.ts` not `servico-pagamento.ts` |
| Database table and column names | ✅ `order_items.unit_price` not `itens_pedido.preco_unitario` |
| API route paths | ✅ `/api/v1/payment-methods` not `/api/v1/metodos-pagamento` |
| Git branch names (when created by agents) | ✅ `copilot-code/jwt-auth` not `copilot-code/autenticacao-jwt` |
| Test method names | ✅ `should_return_401_when_token_expired()` |
| Event / message names | ✅ `OrderCreated`, `PaymentFailed` |
| Environment variable keys | ✅ `DATABASE_URL`, `JWT_SECRET` |
| Configuration keys | ✅ `connection.timeout`, `cache.ttl` |

**What may be in Portuguese (user-visible text only):**

| Artifact | Allowed |
|---|---|
| User-facing string literals (UI labels, messages) | ✅ `"Senha inválida"` (if app is PT-BR) |
| Bilingual comments (Rule 2 below) | ✅ PT-BR line in comment block |
| Delivery docs (PT-BR section) | ✅ `## Resumo` section |

**INVARIANT:** If an existing codebase already uses Portuguese identifiers, do NOT rename them as part of an unrelated change. Flag them with `// TODO: rename to English equivalent` but leave the refactor for a dedicated request.

---

### Rule 2 — Code Comments

Every comment written in code MUST appear in both languages. Use the format below according to the comment style of each language/stack:

**Single-line comments** (JS/TS, C#, Java, Kotlin, Swift, Python #):
```
// EN: What this line/block does
// PT-BR: O que esta linha/bloco faz
```

**Block / doc-comments — all stacks:**
```
/**
 * EN: Short description of what this method/class/component does.
 * PT-BR: Descrição curta do que este método/classe/componente faz.
 *
 * @param paramName EN: description · PT-BR: descrição
 * @returns EN: what is returned · PT-BR: o que é retornado
 */
```

**C# XML docs:**
```csharp
/// <summary>
/// EN: Short description.
/// PT-BR: Descrição curta.
/// </summary>
/// <param name="param">EN: description · PT-BR: descrição</param>
/// <returns>EN: what is returned · PT-BR: o que é retornado</returns>
```

**Python docstrings:**
```python
def my_function(param):
    """
    EN: Short description of what this function does.
    PT-BR: Descrição curta do que esta função faz.

    Args:
        param: EN: description · PT-BR: descrição

    Returns:
        EN: what is returned · PT-BR: o que é retornado
    """
```

**Swift:**
```swift
/// EN: Short description.
/// PT-BR: Descrição curta.
///
/// - Parameter param: EN: description · PT-BR: descrição
/// - Returns: EN: what is returned · PT-BR: o que é retornado
```

**Kotlin:**
```kotlin
/**
 * EN: Short description.
 * PT-BR: Descrição curta.
 *
 * @param param EN: description · PT-BR: descrição
 * @return EN: what is returned · PT-BR: o que é retornado
 */
```

---

### Where comments / doc-blocks are REQUIRED (bilingual)

> ⚠️ **MANDATORY for ALL code elements listed below — no exceptions.**

#### Files / Modules

| Target | Rule |
|---|---|
| Every source file (`.cs`, `.java`, `.ts`, `.py`, `.kt`, `.swift`, etc.) | File-level header comment: purpose, module, author (agent name), date |

#### Classes, Interfaces, Structs, Records, Enums, Types

| Access | Rule |
|---|---|
| `public` class / interface / struct / record | ✅ Full bilingual doc-block |
| `internal` / `package-private` class | ✅ Full bilingual doc-block |
| `protected` class | ✅ Full bilingual doc-block |
| `private` class / nested type | ✅ Bilingual single-line comment (purpose) |
| `enum` (any access) | ✅ Bilingual doc-block on type + bilingual comment on EVERY value |

#### Constructors

| Access | Rule |
|---|---|
| `public` / `internal` / `protected` constructor | ✅ Full bilingual doc-block with `@param` for each parameter |
| `private` constructor | ✅ Bilingual single-line comment |

#### Methods / Functions / Hooks / Endpoints

| Access | Rule |
|---|---|
| `public` / `exported` method or function | ✅ Full bilingual doc-block: description + all `@param` + `@returns` + `@throws` |
| `internal` / `package-private` method | ✅ Full bilingual doc-block |
| `protected` method | ✅ Full bilingual doc-block |
| `private` method (non-trivial, > 5 lines OR non-obvious) | ✅ Bilingual doc-block |
| `private` method (trivial, ≤ 5 lines, self-explaining name) | ✅ Minimum: bilingual single-line comment |
| Controller action / REST endpoint handler | ✅ Full bilingual doc-block + HTTP method + route + response codes |
| React / Angular / Vue component function | ✅ Full bilingual doc-block: purpose + props/inputs + emits/outputs |
| Hook (`useSomething`, `@Composable`, etc.) | ✅ Full bilingual doc-block: purpose + parameters + return |

#### Properties / Fields / Attributes

| Access | Rule |
|---|---|
| `public` property or field | ✅ Bilingual doc-comment (purpose + type meaning if not obvious) |
| `internal` / `protected` property | ✅ Bilingual doc-comment |
| `private` field (domain meaning, non-obvious) | ✅ Bilingual inline comment |
| `private` field (simple backing field, name is obvious) | ⚪ Optional |

#### Constants and Configuration

| Target | Rule |
|---|---|
| `const` / `readonly static` / `final` (any access) | ✅ Bilingual comment: purpose + expected values |
| Configuration key | ✅ Bilingual comment: effect + valid range |
| Environment variable | ✅ Bilingual comment: what it controls |

#### Inline / Block Comments

| Target | Rule |
|---|---|
| Complex algorithm or business rule (non-obvious logic) | ✅ Bilingual block comment before the block |
| `TODO` / `FIXME` / `HACK` marker | ✅ Bilingual: reason + ticket reference if available |
| Regular expression | ✅ Bilingual comment: what it matches + example input |
| Magic number / magic string | ✅ Bilingual comment: what the value means |
| Early return / guard clause with domain reason | ✅ Bilingual single-line comment |

---

### Completeness Enforcement

> ⚠️ **ABSOLUTE INVARIANT — Code Documentation:**
>
> Every piece of code produced or modified by a development agent MUST be fully commented according to the table above before the response is returned.
>
> **Pre-output checklist (agent must self-verify):**
> - [ ] Every class/interface/struct/enum in the diff has a bilingual doc-block
> - [ ] Every constructor has a bilingual doc-block
> - [ ] Every method/function/hook/endpoint has a bilingual doc-block with all `@param` and `@returns`
> - [ ] Every public/internal/protected property has a bilingual doc-comment
> - [ ] Every enum value has a bilingual comment
> - [ ] Every constant with domain meaning has a bilingual comment
> - [ ] Every complex algorithm block has a bilingual block comment
> - [ ] Every TODO/FIXME/HACK has a bilingual explanation
>
> If any item is missing, add the comment before returning. **Do not output uncommented code.**

---

### Invariants

- **NEVER** write a summary/comment in only one language — always both, in the same block.
- English comes first; Portuguese immediately after on the next line/section.
- Use the exact format shown above; do not invent alternative separators.
- All agent-generated docs (`ImplementationNotes.md`, `ChangedContracts.md`, `ChangedScreens.md`) follow the bilingual header block pattern.

---

### Delivery Document Summaries

Every document generated by the agent (ImplementationNotes.md, ChangedContracts.md, ChangedScreens.md) MUST contain a bilingual header block:

```markdown
## Summary / Resumo

**EN:** Brief description of what was implemented / changed.
**PT-BR:** Descrição breve do que foi implementado / alterado.

---

## Changes / Alterações

| File / Arquivo | Change (EN) | Alteração (PT-BR) |
|---|---|---|
| `path/to/file` | Added endpoint for login | Adicionado endpoint de login |
```

#### Assumptions / Premissas
```markdown
**EN:** List assumptions made during implementation.
**PT-BR:** Liste as premissas adotadas durante a implementação.
```

#### Design Decisions / Decisões de Design
```markdown
**EN:** Describe key decisions and their rationale.
**PT-BR:** Descreva as decisões principais e suas justificativas.
```

---

## Version History

- **v3.2** (March 2026): Centralized memory persistence layer
  - Added **`@memory-persistence`** role — single `agent-memory/` folder at workspace root for all agent state
  - Updated **`@checkpoint-progress-tracking`**: paths migrated from `agent-memory/workflow/checkpoints/` to `agent-memory/`
  - Updated **`@state-management-json`**: explicit `agent-memory/context.json` with read/write patterns
  - Updated **OrchestratorAgent**: Memory Bootstrap step + mandatory `agent-memory/` outputs
  - Created `agent-memory/` folder structure with `archives/` subfolder and README
- **v3.1** (March 2026): Added security and functional common roles references
  - Created **CommonRolesSecurity.md** with 8 comprehensive security common roles (254 lines)
  - Created **CommonRolesFunctional.md** with 8 comprehensive functional common roles (324 lines)
  - Prepared for security and functional agents refactoring
- **v3.0** (March 2026): Added backend and frontend common roles references
  - Created **CommonRolesBackend.md** with 9 comprehensive backend common roles (325 lines)
  - Created **CommonRolesFrontend.md** with 11 comprehensive frontend common roles (296 lines)
  - Reduced agent file sizes by 50-70% through role consolidation
- **v2.0**: Added stack-specific outputs and backend project structure
- **v1.0**: Initial release with core common roles

- **v1.0** (2024): Initial common roles definition
  - PR policies
  - Build validation
  - Shared contracts
  - Mandatory outputs
  - Stack-specific conventions

- **v1.1** (2026): Added backend project structure
  - Standardized folder structure for all backend stacks
  - Technology-specific adaptations
  - Real-world example included
