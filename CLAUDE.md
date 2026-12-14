# Souk Live

Live-commerce Flutter app for Tunisia. Product context: `.claude/context/app-context.md`.
Agents: `.claude/agents/`. New agents follow `.claude/templates/agent-rtcf-template.md`
(RTCF: Role, Task, Context, Format + Rules).
Product scope (the limit of what is built): `docs/scope.md`.

## Scope check (mandatory)

`docs/scope.md` is the owner-validated scope (objectives, use cases, features, what is
excluded). Before any work starts on a request:

1. Check the request against `docs/scope.md`, including section 18 (owner decisions)
   and the current phase (only Phase 1 is built until the owner says otherwise).
2. If any part is out of scope (not listed, listed as excluded, or in a later phase),
   stop and flag it to the owner: name the part, say why it is out of scope, and ask
   whether to add it to the scope. Do no work on that part until the owner says OK.
   Parts that are in scope can go ahead through the normal workflow.
3. If the owner says OK, update `docs/scope.md` first (section 19: date and version),
   then do the work.
4. If an agent rule or `docs/architecture/` conflicts with `docs/scope.md`, flag the
   conflict to the owner; no agent changes either one on its own.

## Workflow for every new request (mandatory)

Subagents cannot call each other or wait for the owner, so the main session runs this
loop itself:

1. **Reformulate.** Send the owner's request, word for word, to the `prompt-engineer`
   agent.
2. **Show and wait.** Show the owner the reformulated prompt exactly as returned, then
   stop and wait. Do not start any implementation in the same turn.
3. **Validate.** Only an explicit OK from the owner in their own message ("OK", "valide",
   "mriguel", "yes go") validates it. Any correction goes back to `prompt-engineer` with
   the previous version, and the loop restarts at step 2.
4. **Delegate.** After the OK, send the validated prompt, unchanged, to the target agent
   named in it (default `flutter-engineer`).
5. **Report.** Relay the target agent's report to the owner.

The owner can skip the loop for one request by writing "direct" in it.

## Order of agents

1. `architect` comes **before development**, in two phases. Phase 1 writes
   `docs/architecture/options.md` (every option, pros and cons, one recommendation,
   all "pending your validation") and stops. Phase 2 runs only after the owner
   validates each decision. Until `docs/architecture/10-prerequisites.md` exists,
   feature requests go to `architect` first (through the loop above), not to
   `flutter-engineer`.
2. `flutter-engineer` builds features against `docs/architecture/`.
3. Later, any request that changes the system as a whole (new service, backend, hosting,
   payments, scale) goes back to `architect` before any code.

The owner's open decisions live in `docs/architecture/09-open-decisions.md`; no agent
decides them.

## Commands

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # after @riverpod / @freezed / @JsonSerializable changes
flutter gen-l10n                                            # after editing lib/l10n/app_aeb.arb
flutter analyze
flutter test
```
