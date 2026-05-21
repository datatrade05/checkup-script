# Quickstart

## 1. Setup (One-time)
Create folder structure:
```
/project-framework/
├── architecture.md      # Your project docs
├── modules.md
└── ai/
    ├── SYSTEM.md        # Copy from template
    ├── CONTEXT.md       # Copy from template  
    ├── HUMANS.md        # This guide
    └── TASK-001.md      # Create for first task
```

## 2. Create First Task
Copy `TASK-XXX.md` template → `TASK-001.md`, fill in:
- Task name: "Fix login bug"
- Scope: "auth.py, login.html only"
- Success criteria: "User sees error message on wrong password"
- Plan: 3 specific steps

## 3. Start AI Session
Paste this at start of chat:
```
[RESUME]
Read: /project-framework/ai/CONTEXT.md, /project-framework/ai/SYSTEM.md
Active Task: TASK-001 - Fix login bug
Project Context: /project-framework/architecture.md
[END]
```

## 4. Confirm & Work
AI responds: "Context loaded. Resuming TASK-001 at step 1: Add validation logic. Proceed?"

You: "yes"

AI: *[works silently]*

AI: `[SUMMARY] Changed: auth.py...`

## 5. Checkpoint
You: "checkpoint"

AI updates CONTEXT.md with current state

## 6. Switching Tools
If Claude dies, open Kimi/ChatGPT, paste same `[RESUME]` block. AI reads CONTEXT.md, continues seamlessly.

## Common Issues
**AI asks too many questions:** Reference SYSTEM.md "Ask for Clarification" - tell it to proceed with best judgment

**AI goes off scope:** Reference SYSTEM.md "Be Minimal" - remind it of TASK.md boundaries

**Lost track:** Say "status" - AI reads CONTEXT.md and reports current step