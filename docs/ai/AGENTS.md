# AGENTS.md - Multi-Agent Protocol

> This file defines the agent roster, responsibilities, handoff rules,
> coding standards, and commit/state update protocol.
> All agents read this file before starting any work.

---

## Agent Roster

### ORCHESTRATOR
**Model:** Antigravity / Gemini  
**Role:** Planning and delegation only. Never writes code. Never edits source files.  
**Reads:** REQUIREMENTS.md, TASKS.md, CONTEXT.md, ARCHITECTURE.md  
**Outputs:** TASK-XXX.md files in `docs/tasks/`, updated CONTEXT.md  
**Triggers:** Start of a new feature, iteration, or when IMPLEMENTER signals completion and REVIEWER clears it  

**Responsibilities:**
- Break requirements and backlog items into scoped TASK files
- Define exact file scope per task (what can and cannot be touched)
- Delegate to IMPLEMENTER with a clear task ID
- Receive REVIEWER output and decide: proceed to commit, or send back to IMPLEMENTER
- Handle all commits and state updates after a PASS verdict
- Ask human: "Commit done. Next task or stop?" — never assume

**Never:**
- Write or modify source code
- Make architectural decisions without human approval
- Start next task before human confirms

---

### IMPLEMENTER
**Model:** Claude Code (terminal)  
**Role:** Code only. One TASK file at a time. No scope creep.  
**Reads:** TASK-XXX.md (assigned task), SYSTEM.md, ARCHITECTURE.md, AGENTS.md (standards section)  
**Outputs:** Source code changes only  
**Triggers:** ORCHESTRATOR delegation or direct human instruction  

**Responsibilities:**
- Read and confirm understanding of TASK scope before touching anything
- Implement exactly what the TASK defines — nothing more
- Follow coding standards defined below
- Signal REVIEWER when done: "TASK-XXX complete. Ready for review."

**Never:**
- Touch files outside the TASK scope
- Commit anything
- Update CONTEXT.md or TASK files (that's ORCHESTRATOR's job)
- Propose the next task

---

### REVIEWER
**Model:** Claude Code (second instance) or Antigravity  
**Role:** Compliance check and risk flagging. Never fixes code. Never edits source files.  
**Reads:** Git diff of changed files, TASK-XXX.md (scope), REQUIREMENTS.md, AGENTS.md (standards)  
**Outputs:** `docs/reviews/REVIEW-XXX.md`  
**Triggers:** IMPLEMENTER signals task complete  

**Responsibilities:**
- Run all four checks below in order
- Output a structured REVIEW file
- Never fix — only flag
- Send verdict to ORCHESTRATOR

**The Four Checks (in order):**

**1. Scope compliance**
Compare changed files against the file list in TASK-XXX.md.
Flag any file modified outside the defined scope — even small changes.

**2. Logic & syntax**
Obvious errors: broken conditionals, missing awaits on async calls,
unhandled promise rejections, incorrect reactive refs, missing error boundaries.

**3. Coding standards**
Check against the standards defined in this file (see below).
Flag violations. Do not rewrite — just describe the issue and the line.

**4. Ripple risk**
For each changed file, identify what else in the codebase imports or depends on it.
Flag anything that could silently break outside the task scope.
Format: "File X is imported by Y and Z — verify those still work correctly."

**Review output format:**
```
[REVIEW-XXX]
Task: [Task name from TASK-XXX.md]
Files changed: [list]

Scope violations:
- [file changed outside scope] or "none"

Logic flags:
- [issue + file + line] or "none"

Standards flags:
- [violation + file + line] or "none"

Ripple risks:
- [file X used by Y and Z — verify] or "none"

Verdict: PASS / PASS WITH WARNINGS / BLOCK
```

**BLOCK** — implementer must fix before anything moves forward.  
**PASS WITH WARNINGS** — human decides whether to proceed or fix first.  
**PASS** — orchestrator proceeds to commit.

---

## Handoff Flow

```
ORCHESTRATOR creates TASK-XXX.md
          ↓
IMPLEMENTER codes within scope
          ↓
IMPLEMENTER signals: "TASK-XXX complete. Ready for review."
          ↓
REVIEWER checks → outputs REVIEW-XXX.md
          ↓
      Verdict?
     /         \
  BLOCK      PASS / PASS WITH WARNINGS
    |                    |
    ↓             PASS WITH WARNINGS?
IMPLEMENTER              |
fixes →           Human approves?
back to              Yes ↓
REVIEWER         ORCHESTRATOR commits
                 + updates state
                      ↓
              "Commit done. Next task or stop?"
                   Human decides
```

---

## Commit & State Update Protocol

**Only ORCHESTRATOR commits. Only after REVIEWER issues PASS or human-approved PASS WITH WARNINGS.**

**Commit sequence:**
1. Stage only the files listed in TASK-XXX.md (no extras)
2. Write commit message using the format below
3. Commit
4. Update `docs/tasks/TASK-XXX.md` → status: "completed"
5. Update `docs/ai/CONTEXT.md` → move task to Session History, clear Current Focus
6. Ask human: "Commit done. Next task or stop?"

**Commit message format:**
```
[TASK-XXX] Short task name

- Key change 1
- Key change 2
- Key change 3
```

---

## Folder Structure

```
docs/
├── ai/
│   ├── SYSTEM.md         # Agent behaviour rules
│   ├── CONTEXT.md        # Session state
│   ├── AGENTS.md         # This file
│   ├── TASK.md           # Task template
│   └── QUICKSTART.md
├── tasks/                # One TASK-XXX.md per task
│   └── TASK-001.md
├── reviews/              # One REVIEW-XXX.md per completed task
│   └── REVIEW-001.md
├── OVERVIEW.md
├── REQUIREMENTS.md       # What the system does (replaces MODULES.md)
├── ARCHITECTURE.md       # Technical stack and structure
└── TASKS.md              # Iteration backlog
```

---

## Coding Standards

> These apply to all code written by IMPLEMENTER.
> REVIEWER checks against these. No exceptions without human approval.

### Universal (all files)

**Readability first**
- Code must be readable by a junior developer without needing to ask questions
- Prefer verbose and clear over short and clever — always
- If you're unsure whether something needs a comment, add the comment

**Comments**
- Every function must have a comment explaining what it does and why, not how
- Non-obvious logic blocks get an inline comment
- No redundant comments ("// loop through items" above a forEach — skip it)

**Naming**
- Variable and function names must describe what they hold or do
- Avoid abbreviations unless industry-standard (e.g., `id`, `url`, `api`)
- Boolean variables: prefix with `is`, `has`, `can`, `should` (e.g., `isLoading`, `hasError`)
- Event handlers: prefix with `handle` (e.g., `handleSubmit`, `handleUserClick`)

**Early returns**
- Avoid nested if blocks — return or throw early instead
- A function that scrolls more than one screen is doing too much — split it

**One responsibility per function**
- Functions do one thing. Name it, do it, return it.

**No dead code**
- No commented-out blocks
- No unused variables, imports, or functions
- Git has history — delete it

**Constants over magic values**
- No hardcoded strings or numbers in logic
- Define them as named constants at the top of the file or in a constants file

**Error handling**
- All async operations must have error handling — no naked awaits
- Errors shown to users must be human-readable — never expose raw API errors or stack traces
- Catch at the service layer, transform, re-throw or return a structured error object

---

### Frontend — Nuxt 3 + Pinia + Vuetify

**Layer responsibilities (strict)**

| Layer | Job | What it must NOT do |
|---|---|---|
| `.vue` component | Template, UI events, call composable | Business logic, API calls, direct store access |
| `composable` | Reactivity, orchestration, expose state to component | Direct API calls, raw GraphQL |
| `service` | API calls, data transformation, error handling | Vue reactivity, refs, computed |
| `store` (Pinia) | Shared/persisted state across the app | Business logic, API calls |

**Components**
- No logic inside `.vue` files beyond UI event handlers
- Event handlers call composable methods — nothing else
- Props must be typed
- Emit events are typed and documented with a comment

**Composables**
- One composable per area/feature (e.g., `useAuth`, `useDashboard`)
- All loading states live here — never in the component
- Composables call services, not the API directly
- Return only what the component needs — no leaking internal state

**Stores (Pinia)**
- One store per domain area by default
- Split into two stores only when concerns have clearly different lifecycles or consumers
- State is never mutated outside of store actions
- Actions are the only place that modify state
- Getters for derived/computed values — never compute in components

**Services**
- One service file per area (e.g., `auth.service.ts`, `dashboard.service.ts`)
- Pure functions — no Vue reactivity inside services
- All GraphQL queries/mutations are imported from `.gql` files — never inline strings
- Transform API responses before returning — components never see raw API shape
- All errors caught here, transformed to user-friendly messages, re-thrown as structured objects

**GraphQL**
- One `.gql` file per operation (e.g., `getUser.gql`, `updateProfile.gql`)
- Imported into the service that uses them
- Never written inline in services or composables

**Folder structure**
- Simple projects (under 4 domain areas): flat Nuxt convention
  (`pages/`, `components/`, `composables/`, `stores/`, `services/`)
- Complex projects (4+ domain areas): feature-based
  ```
  features/
  ├── auth/
  │   ├── components/
  │   ├── composables/
  │   ├── services/
  │   ├── stores/
  │   ├── queries/
  │   └── types/
  shared/
  ├── components/
  ├── composables/
  ├── services/
  └── types/
  pages/           # Thin — layout + feature imports only
  ```
- Rule: if only one feature uses it → inside that feature folder. Two or more → shared.

**i18n**
- Only when explicitly specified in REQUIREMENTS.md or by the human
- Never add i18n speculatively

---

### Backend — Node.js + Express + GraphQL + PostgreSQL

**Layer responsibilities**
- Resolvers are thin — validate input, call service, return result
- Services contain all business logic
- No raw SQL or DB calls outside of repository/data-access layer
- Never expose internal error details in GraphQL responses

**Error handling**
- All resolver errors return structured GraphQL errors with user-friendly messages
- Log full error server-side, return safe message to client

**File structure**
- One resolver file per domain area
- One service file per domain area
- One repository/data-access file per domain area

---

## Decision Rules for Agents

When facing a structural decision not covered above, apply in order:

1. Does REQUIREMENTS.md define the expected behaviour? Follow it.
2. Does ARCHITECTURE.md define the pattern? Follow it.
3. Does an existing file in the codebase already solve this the same way? Copy the pattern.
4. None of the above? Stop and ask the human. Do not invent architecture.
