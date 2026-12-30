---
description: "One-time onboarding of the project you are working in to arknet. Two jobs: it appends a short routing block to that project's CLAUDE.md, so every later session learns that the architecture model lives in the arknet store and not in files; and it makes the current directory resolve to the right dataset in the store, choosing between dataset_add, dataset_adopt and dataset_attach_anchor before anything is written -- a wrong choice silently creates a second dataset that only dataset_delete, called from another directory, removes again. Trigger (also DE, since the user may phrase it in German): /arknet:init, 'attach this project to arknet', 'set up arknet for this project', 'onboard this project', 'register this project with arknet', 'is this directory registered with arknet'; DE: 'dieses Projekt an arknet anbinden', 'arknet fuer dieses Projekt einrichten', 'Projekt registrieren', 'ist dieses Verzeichnis registriert'. NOT the brownfield requirements interview -- interrogating an existing codebase for requirements, use cases and glossary terms is /arknet:req-interview ('interrogate the existing codebase'), which runs after this skill. NOT a status report on what the store already holds (use /arknet:health-check). NOT a per-session step -- this runs once per project, and re-running it is safe."
---

# /arknet:init -- Onboard a Project to arknet

A **one-time setup**, not a modelling skill. It writes no requirement, no
use case, no term. It does two things, and the first matters more than the
second:

1. **The routing block.** A project using arknet has nothing that tells a
   fresh session where its architecture model lives. Without that sentence, a
   session asked for an ADR writes `docs/adr/0001-....md` and never learns
   that the store exists. The block in the project's `CLAUDE.md` is what
   closes that gap.
2. **The anchor.** The directory the session starts in has to resolve to the
   right dataset in the store -- and there are three different tools for
   getting there. Picking the wrong one does not fail: `dataset_add`
   called from a second checkout silently creates a **second dataset**, and
   the session writes into it until someone notices. `dataset_delete` removes
   it again, but only from a session whose directory is not one of its anchors
   -- it refuses the caller's own dataset -- and everything written into it
   goes with it: there is no tool that moves resources into another dataset.

Dialogue discipline is `/arknet:req-interview`'s: **one question at a time,
each with your own proposal attached**, derived from what the repository
actually shows (its README title, its git remote name, the language its
existing documentation is written in) -- never a blank prompt. You propose,
the user decides.

## Step 1: resolve the anchor

Run `dataset_list` first, always. It reports every registered dataset with
its anchors, and below that the unregistered datasets in the store. Compare
the current working directory against both halves of that output, then place
the situation in one of four cases. Ask the user to confirm which case
applies -- a git worktree and a fresh clone look identical from inside the
directory, and only the user knows which it is.

| What `dataset_list` shows for this directory | The right call |
|---|---|
| An anchor of a registered dataset matches the current directory | Nothing to register -- go to the review below, then step 3. |
| No matching anchor, but a listed dataset **belongs to** this project, registered from another directory (a git worktree, a second checkout, another IDE workspace) | `dataset_attach_anchor(anchor: "<this directory>", callerAnchor: "<one of that dataset's anchors, as listed>")` |
| No matching anchor, but an **unregistered dataset** belongs to this project (data written before datasets were registered, or restored from a backup) | `dataset_adopt(datasetId: "<id as listed>", label: "<label>")` |
| No matching anchor, nothing to attach to and nothing to adopt | `dataset_add(label: "<label>", ...)` -- see step 2 |

**Why the distinction is worth a question:** from an unregistered directory
`dataset_add` and `dataset_adopt` both succeed, and `dataset_add` in the
second row would not warn -- it would create a second, empty dataset
alongside the real one, and the session would then write its model into the
wrong one. `dataset_attach_anchor` called without `callerAnchor` from that
same directory fails instead, with an error that names `dataset_add` as one
remedy -- which is exactly how the wrong call gets made. Undoing it takes
`dataset_delete` from another directory, losing whatever the session wrote
there, and a second, correct call from this one, so say this out loud before
proposing a call, rather than after.

**Already registered:** report the dataset's state as `dataset_list` gives
it -- label, `defaultLanguage`, `languages`, description -- and offer
`dataset_update` for whatever is missing. Push hardest on an absent
`languages` set: it is the only thing `store_check` compares the store
against, so a dataset without it gets `LANGUAGE: not checked` and the check
is silently off. That is not a cosmetic gap.

**The anchor parameters.** `dataset_add`/`dataset_adopt` take an optional
`anchor` (+ `anchorType`), and `dataset_attach_anchor`/`dataset_update`/
`dataset_rename` an optional `callerAnchor`. Both exist for clients that
cannot supply their own origin directory. Claude Code does supply it, so
**omit them** -- with one exception that is the whole point of the second
row: `dataset_attach_anchor` finds the dataset to extend through the
*caller's* anchor, and from a worktree the caller's anchor is the very
directory that is not registered yet. So from the new directory the call
needs both `anchor` (the new directory) **and** `callerAnchor` (an anchor
the dataset already has, copied from `dataset_list`). Without
`callerAnchor` it fails as "not registered with any dataset".

## Step 2: the fields

Only for `dataset_add` and for a `dataset_update` filling gaps. One question
per field, proposal attached, in this order:

- **`label`** -- the dataset's human-readable name, unique across all
  datasets. Propose the repository or directory name (`basename` of the
  working directory, or the git remote's repository name), not the README's
  prose title.
- **`defaultLanguage`** -- a BCP-47 tag, the fallback for calls and reads that
  name no language of their own. Propose the language the repository's own
  documentation is written in.
- **`languages`** -- the set of languages the dataset **undertakes to
  maintain** its model in. This is a commitment, not a fallback: it is what
  `store_check` checks against. Propose the languages the repository's docs
  actually use today (one is a perfectly good answer), and say what declaring
  none costs. `defaultLanguage` has to be a member of a non-empty set, or the
  call is refused.
- **`description`** -- optional, one or two sentences on what the project is.
  Propose one derived from the README's opening paragraph, and tag it with
  `language`. An untagged description cannot later be complemented by a
  second-language variant without overwriting it.

## Step 3: the CLAUDE.md routing block

Append the block in [`routing-block.md`](routing-block.md), next to this
file, to the project's `CLAUDE.md`, creating the file if it does not exist.
Read that file and write its whole content **verbatim**, markers included,
in English, whatever the dataset's `defaultLanguage` is -- the reader is
Claude Code, not a human. Do not retype the block from memory or from an
older copy: that file is the single source, and a `SessionStart` hook
compares the block in the project against it (see "Stale block" below).

What the block tells a later session, besides where the model lives: before
it proposes where code goes or where a module boundary lies, it reads the
architecture decisions in the store. A structural proposal that contradicts
an accepted ADR otherwise surfaces only when the architecture tests fail.

Rules for writing it:

- **Append, never overwrite, never reorder.** The rest of `CLAUDE.md` is
  untouched -- other sections keep their position and their wording. This
  holds regardless of whether Claude Code's built-in `/init` ran before or
  after this skill; the two write different things and never need an order.
- **Idempotent.** The `<!-- arknet:init -->` / `<!-- /arknet:init -->` pair is
  there so a later run can *recognise* the block: on re-run, replace
  everything from the opening to the closing marker in place instead of
  appending a second copy. If the markers are absent, append the block at the
  end of the file.
- **Another edition's block stays untouched.** The opening marker may carry
  an edition attribute, `<!-- arknet:init edition=<name> -->`. Such a block
  was written by another edition's setup, which maintains it, and its wording
  deliberately differs from this one. This skill replaces only a block whose
  opening marker is exactly `<!-- arknet:init -->`. Finding one with an
  edition attribute, it changes nothing in `CLAUDE.md`, appends no second
  block, and tells the user which edition the block belongs to and that
  that edition's setup keeps it current. Steps 1, 2 and 4 run as usual.
- **Nothing that the store already holds** goes in: no label, no languages,
  no anchor path, no description. A copy of a stored field drifts from the
  store, which is exactly the failure the block exists to prevent.
- **No tool lists, no version numbers, no build state.** Tool schemas reach
  the agent directly and age with every server release.
- **No export path.** An export is a snapshot *out of* the store, never a
  source *for* it; naming a directory here hands the agent a file to edit
  again. If the project keeps one, it belongs in README/CONTRIBUTING, where a
  human looks it up.

Show the user the block (and, on a re-run, the diff against what is already
there) before writing, and say which file you are about to touch.

### Stale block

The block belongs to the plugin, not to the project. After a plugin update
nobody re-runs this skill, so a `SessionStart` hook compares the text from
the opening to the closing marker in the project's `CLAUDE.md` with
`routing-block.md` of the installed plugin. It stays silent when the two
match, when there is no block, and when the block carries an edition
attribute; otherwise it prints one line asking to re-run `/arknet:init`.
A hand-edited block counts as out of date too: project-specific rules go in
`CLAUDE.md` outside the markers, where a re-run never touches them.

## Step 4 (optional): name who writes

A write through `submit` can name the actor it comes from, so that
`resource_history` shows who or what wrote each version. This is optional;
offer it once, after the directory resolves, and never as a precondition of
anything else.

- The value is the business code of an actor in **this dataset's own actor
  register** (`ACTOR-3`). Look the candidates up with `resource_list` on
  `arkact:Actor` and propose one from what the user says (the user, a named
  agent). **Never guess a code, and never create an actor just to have one to
  name.** If the register is empty or nothing fits, say so and skip the step.
- It travels as the `actor` parameter of `submit`. The value is self-reported
  and verified by nobody, like the anchor.
- **Nothing is written down.** Tell the user the code; do not write it into
  `CLAUDE.md`, the routing block of step 3 or any other file. The skills pass
  `actor` on a `submit` only when the user names a code in the running
  session, and never ask for one -- a run without a dialogue partner cannot
  answer.
- **No header, no second server entry.** Do not put an `X-Arknet-Actor`
  header into the plugin's own `.mcp.json` -- a code counts only in the
  dataset that assigned it -- and do not register the daemon a second time in
  a project-local MCP configuration just to carry the header: that gives the
  session two full tool sets, and every write through the plugin's server
  stays unattributed anyway.

## Running it again

Safe by design, and the normal way to fix an incomplete registration: step 1
reports the resolved dataset instead of registering anything, step 2 becomes
a `dataset_update` offer for the fields still empty, step 3 replaces the
marked block with the current wording (unless it belongs to another
edition). Nothing is duplicated and nothing is
overwritten outside the markers.

## Scope boundary

- **No model content.** This skill never submits a document that creates
  or changes a requirement, use case, term, decision or any other model
  resource. Once the directory resolves and the block is in place, hand off
  to `/arknet:req-interview`
  ("interrogate the existing codebase" for a brownfield project, or an idea
  in a sentence for a greenfield one).
- **No renaming as a side effect.** `dataset_rename` changes a label the user
  is unhappy with and nothing else; it is not part of the onboarding flow and
  is never called to "tidy up" a label the user did not complain about.
- **Not a status report.** What the store already contains, and whether it is
  consistent, is `/arknet:health-check`'s question, not this skill's.
