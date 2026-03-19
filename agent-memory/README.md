# agent-memory/

**EN:** This folder is the centralized memory and persistence layer for all agents in the multi-agent system.  
**PT-BR:** Esta pasta é a camada centralizada de memória e persistência para todos os agentes do sistema multi-agente.

---

## Files / Arquivos

| File / Arquivo | Owner | Purpose (EN) | Finalidade (PT-BR) |
|---|---|---|---|
| `workflow-state.json` | OrchestratorAgent | Active workflow checkpoint for resumability | Checkpoint do workflow ativo para retomada |
| `context.json` | OrchestratorAgent | Shared context passed between all agents | Contexto compartilhado passado entre os agentes |
| `progress.log` | All agents (append) | Human-readable execution timeline | Timeline de execução legível por humanos |
| `archives/{trace_id}.json` | OrchestratorAgent | Completed workflow snapshots | Snapshots de workflows concluídos |

---

## Rules / Regras

- **EN:** All agents MUST read before write to preserve cross-agent context.  
  **PT-BR:** Todos os agentes DEVEM ler antes de escrever para preservar o contexto entre agentes.

- **EN:** Never delete `workflow-state.json` mid-workflow; only archive it on completion.  
  **PT-BR:** Nunca delete `workflow-state.json` durante um workflow; apenas arquive ao concluir.

- **EN:** Each agent updates only its own fields in `context.json`; never overwrite the full file.  
  **PT-BR:** Cada agente atualiza apenas seus próprios campos em `context.json`; nunca sobrescreva o arquivo inteiro.

---

## Governed by / Governado por

`@common-roles:memory-persistence` in [agents/shared/CommonRoles.md](../agents/shared/CommonRoles.md)
