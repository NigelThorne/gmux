# Project-Scoped Subproject Workstreams Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Let users launch `gmux --subproject <name> -- pi` and group sessions under named workstreams within their automatically matched project; child Gmux sessions inherit the workstream only when they resolve to the same parent project.

**Architecture:** Preserve the existing project matcher and project ownership model. Add the subproject as a runner launch directive and transient registration fact, then persist it on the existing session-to-project placement. This keeps subproject membership scoped to the primary project, preserves it through resume, drops it when a session rematches to a different project, and avoids a second project catalog.

**Tech Stack:** Go (gmux runner/daemon/SQLite), TypeScript/Preact web UI, Vitest, Go test.

---

### Task 1: Parse and propagate a subproject launch directive

**Files:**
- Modify: `cli/gmux/cmd/gmux/cli.go`
- Modify: `cli/gmux/cmd/gmux/run.go`
- Modify: `cli/gmux/internal/session/state.go`
- Modify: `cli/gmux/internal/ptyserver/ptyserver.go`
- Test: `cli/gmux/cmd/gmux/cli_test.go`
- Test: `cli/gmux/cmd/gmux/run_test.go`
- Test: `cli/gmux/internal/session/state_test.go`

**Step 1:** Add parser tests for `gmux --subproject fix_123 -- pi`, rejection of an empty value, and preservation of child arguments.

**Step 2:** Run the targeted CLI test and verify the new parser tests fail because the flag is unknown.

**Step 3:** Add `subproject` to the command/run-directive/session-state configuration. Parse it as a global run-only flag, inherit `GMUX_SUBPROJECT` only when no explicit flag is supplied, and expose it in runner `/meta` JSON. Set `GMUX_SUBPROJECT` in the child environment so nested Gmux launches inherit it.

**Step 4:** Run the targeted CLI and runner tests; verify they pass.

### Task 2: Persist subproject on project placements

**Files:**
- Modify: `services/gmuxd/internal/centralstore/migrations/00001_initial_schema.sql` (or new migration)
- Modify: `services/gmuxd/internal/centralstore/internal/db/query.sql`
- Regenerate: `services/gmuxd/internal/centralstore/internal/db/query.sql.go`
- Modify: `services/gmuxd/internal/centralstore/domain.go`
- Modify: `services/gmuxd/internal/centralstore/register.go`
- Modify: `services/gmuxd/internal/centralstore/catalogreplace.go`
- Test: `services/gmuxd/internal/centralstore/register_test.go`
- Test: `services/gmuxd/internal/centralstore/catalogreplace_test.go`

**Step 1:** Write failing tests proving a runner registration stores a subproject on its matched placement, an ordinary re-registration preserves it, a catalog rematch to another project clears it, and inherited subprojects are dropped when the parent belongs to a different project.

**Step 2:** Run the focused centralstore tests and verify the feature assertions fail.

**Step 3:** Add nullable/empty `subproject` storage to placements and generated queries. Carry it through placement rewriting and registration. Preserve it only while the placement stays in the same project. Consult the parent placement when a runner marks its subproject as inherited.

**Step 4:** Run the focused centralstore tests and verify they pass.

### Task 3: Project the value to clients and display sections

**Files:**
- Modify: `services/gmuxd/internal/snapshot/wire/wire.go`
- Modify: `services/gmuxd/internal/snapshot/wire/convert.go`
- Modify: `apps/gmux-web/src/types.ts`
- Modify: `apps/gmux-web/src/projects.ts`
- Modify: `apps/gmux-web/src/sidebar.tsx`
- Test: `services/gmuxd/internal/snapshot/wire/convert_test.go`
- Test: `apps/gmux-web/src/projects.test.ts`
- Test: `apps/gmux-web/src/sidebar*.test.ts` (or a new focused component/model test)

**Step 1:** Write failing projection/model tests for project-scoped buckets: `fix_123` groups two sessions, `fix_234` remains separate, and untagged sessions remain in the project’s default section.

**Step 2:** Run focused tests and verify the feature assertions fail.

**Step 3:** Add `subproject` to the session wire contract and web `Session` type. Derive ordered subgroup sections per project folder, preserving existing family nesting and ordering inside each section. Render a compact subproject heading only for named sections; untagged sessions retain the current project-level list.

**Step 4:** Run focused tests and verify they pass.

### Task 4: Integrate and verify

**Files:**
- Modify: `apps/website/src/content/docs/reference/cli.md`
- Modify: `apps/website/src/content/docs/using-the-ui.md`

**Step 1:** Document the flag, inheritance behavior, same-parent-project guard, and default untagged section.

**Step 2:** Run targeted Go and web tests, then `npm run lint`, `npm run check`, and `npm test`.

**Step 3:** Record the known macOS baseline failures in `apps/gmux-web/src/keybinds.test.ts` separately if still present; ensure no new failures occur.

**Step 4:** Commit as atomic conventional commits, push `feat/subprojects`, and open a pull request against `main`.
