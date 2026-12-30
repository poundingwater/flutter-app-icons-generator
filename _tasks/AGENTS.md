# 🤖 AGENTS.md — Task Planning (`_tasks/`)

> Rules for creating todo task files. Read together with the root `AGENTS.md`.
> Nested rules here take precedence on conflict.

## Layout

- **Location:** `_tasks/<feature-name>/` (kebab-case). Finished features move to `_tasks/_archive/`.
- **Files:** one file per task, named `todo_<N>_<kebab-name>.md`, with `N` starting at 1 in execution order.
- **No `README.md`** in a feature folder. The numbers give the order, and each task states its own dependencies.
- Older folders may use a different layout. Leave them alone. These rules apply to new tasks.

## Task file template

```md
# <N>. <Title>

**Depends on:** <task numbers, or "None.">

## Summary

<1–3 sentences: what and why.>

## Files

- <paths touched, relative to repo root or service>

## Steps

- [ ] <concrete, verifiable step>

## Acceptance

- <observable outcomes>
```

## Content rules

- Each task is independently readable.
- Name real files, functions and services. Check that every referenced path exists before writing. Do not invent paths.
- Split a task that spans services. Order cross-service tasks by dependency.
- Record measurements and decisions in the task file that produced them.
- Steps must follow the service rules: the 200-line limit, UPPERCASE enum values, and so on.
