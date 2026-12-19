# arknet plugin

A Claude Code plugin for [arknet](https://github.com/kogn-io/arknet) -- DDD
architecture models that machines understand. This repository ships the
Claude Code integration (skills + distribution MCP config) only; the model
store and its tools live in the `arknet` MCP server, a separate project with
its own release cycle.

## Table of Contents

- [Skills](#skills)
  - [`/arknet:init`](#arknetinit)
  - [`/arknet:adr`](#arknetadr)
  - [`/arknet:req-interview`](#arknetreq-interview)
  - [`/arknet:bc-audit`](#arknetbc-audit)
  - [`/arknet:context-map`](#arknetcontext-map)
  - [`/arknet:health-check`](#arknethealth-check)
  - [`/arknet:store-review`](#arknetstore-review)
- [Requirements](#requirements)
- [Installation](#installation)
- [Configuration](#configuration)
- [Compatibility check](#compatibility-check)
- [Project anchor report](#project-anchor-report)
- [Routing block check](#routing-block-check)
- [Export freshness nudge](#export-freshness-nudge)
- [Getting started](#getting-started)
- [MCP Tools](#mcp-tools)
  - [Projects](#projects)
  - [Writing: `describe` and `submit`](#writing-describe-and-submit)
  - [Name who writes (optional)](#name-who-writes-optional)
  - [Reading](#reading)
  - [Architecture decision check](#architecture-decision-check)
  - [Traceability and analysis](#traceability-and-analysis)
  - [Generic store access](#generic-store-access)
- [Contributing](#contributing)
- [License](#license)

## Skills

### `/arknet:init`

A **one-time onboarding skill** for a project that is about to use arknet.
Two jobs, and the first is the reason it exists.

It appends a short **routing block** to the project's own `CLAUDE.md`
(creating the file if there is none): this project's architecture model --
requirements, use cases, glossary, bounded contexts, ADRs, constraints --
lives in the arknet store, not in files, and is maintained through the
`/arknet:*` skills. Without that sentence a session only finds out where the
model lives once a skill trigger happens to fire; before that it writes a
`docs/adr/0001-....md` and no one notices. The block also tells a session to
read the architecture decisions in the store before it proposes where code
goes or where a module boundary lies, so a structural proposal is checked
against accepted ADRs before the architecture tests have to catch it. Its
text lives in one file, `skills/init/routing-block.md`, which the skill
writes verbatim. The block carries nothing the
store already holds (label, languages, anchor, description -- a copy
drifts), no tool lists, no version numbers, and deliberately no export path:
an export is a snapshot out of the store, never a source for it. It is
wrapped in an HTML-comment marker pair so a later run recognises and replaces
it in place instead of appending a second copy, and it never touches the rest
of the file -- Claude Code's built-in `/init` may run before or after, in
either order. An opening marker that carries an edition attribute
(`<!-- arknet:init edition=<name> -->`) marks a block another edition's setup
wrote and keeps current; `/arknet:init` leaves such a block untouched and
says so. The block belongs to the plugin: after a plugin update a
`SessionStart` hook reports a block that no longer matches the installed
plugin's wording (see [Routing block check](#routing-block-check)).

Second, it makes the current directory **resolve to the right project** in the
store. That is a choice between three tools, not one call: `project_add` for a
genuinely new project, `project_attach_anchor` when the same project is
already registered under another directory (a git worktree, a second
checkout, another IDE workspace), and `project_adopt` for a dataset that
already holds data but no registration. The wrong one does not fail --
`project_add` from a worktree silently creates a *second* project, which
only `project_delete` from another directory removes again -- while the
right one, called naively, does: `project_attach_anchor` resolves the
project through the caller's own anchor and needs `callerAnchor` from a
directory that is not registered yet. The skill proposes the case it reads
from `project_list` and lets the user confirm it before writing. For a
project that already resolves, it shows the state and offers
`project_update` -- in particular for an absent `languages` set, without
which `store_check`'s language check reports `LANGUAGE: not checked` and is
silently off.

An optional last step explains how to **name who writes**: the code of an
actor from the project's own register, passed as the `actor` parameter of
`submit` (see "Name who writes" under [MCP Tools](#mcp-tools)). It never
guesses a code, never creates an actor for it and never writes the code into
any file.

Same dialogue discipline as `/arknet:req-interview`: one question at a time,
each with the skill's own proposal attached (label from the repository name,
languages from the languages the project's docs are actually written in),
never a blank prompt.

### `/arknet:adr`

Maintains Architecture Decision Records as first-class resources in the arknet
store (`arkarch:ADR`), via arknet's `describe`/`submit` write path, the
generic read tools (`resource_list`/`resource_get`) and `adr_check` -- not
Markdown files. Keeps every ADR a record of a
durable decision and its lasting consequences -- never a status report, never
an implementation snapshot.

**The decision is the user's, not the agent's.** A choice the agent made on
its own -- a library it picked, a split it judged best -- is named as such
and put to the user before the `submit` that creates it, not written in as if already settled.
An open decision keeps `arkarch:context` naming the openness and `decision`
stating the agent's preference as a proposal, status `PROPOSED`; a
`PROPOSED` record whose decision the user never confirmed is a question
back to the user, not a candidate for `ACCEPTED`.

**"Is this an ADR at all?" comes before "is this a good ADR?"** Four
questions run ahead of the `submit` that creates the record: reach (structure, a contract, a dependency,
a quality attribute, or a construction technique that holds across the
project), cost of reversal, whether a real alternative existed, and whether
the core is a HOW at all -- a "must/shall" about system behaviour is a
requirement, a definition is a glossary term, a "later" is a tracker issue. A
"no" on reach or cost of reversal stops the write and names where the thing
belongs instead -- a glossary definition, an issue comment, a convention in
the project's instruction file; the criterion is reach, not size, so "no
Lombok" is one sentence and still an architecture decision. A request that
already asks to "write this as an ADR" has not answered the question, it has
raised it -- the check runs against what is being recorded, not against how
the request framed it, and a "no" stands even against an explicit ask. A
draft that carries a requirement in its first half hands that half to
`/arknet:req-interview`
(a `submit` creating the requirement or constraint) and keeps the ADR for the HOW remainder, linked
back via `addressesRequirement`. Linking a decision to a bounded context
(`affectsContext`) follows the same targeting discipline: only a context the
decision actually binds gets the edge, never every context that happens to
exist, and a genuinely project-wide decision -- the composition root, the
build technique, a project-wide convention -- gets no context edge at all,
even though it technically touches every context.

The same check is **R0 of the review**, ahead of R1-R9, and it falls on each
assertion the independence test splits out, not only on the record as a whole:
a genuine decision in one half does not carry the other half through. Two
shapes sound architectural and still fail it -- an assertion that things stay
as they are (nothing was taken, so nothing costs anything to reverse) and an
enumeration of which components or contexts exist, which is a building-block
view; the decision, if there is one, is the rule the list was cut by. A record
that fails R0 is proposed for an `arkres:Delete` -- a `PROPOSED` one, and an `ACCEPTED` one no
other decision points at. There is no status for "should never have been an
ADR" (`DEPRECATED` says something else), and the deletion stays the user's
call. And it is stated once more before the `submit` that moves a decision to
`ACCEPTED`, the moment its text freezes.

**One decision per record**, still enforced by discipline rather than the
store -- and before the write rather than in the review afterwards: the
independence test -- "could a point have gone the other way without changing
the point before it?" -- splits `decision` into its separate assertions, and
each surviving fragment becomes its own `arkres:Create` activity. It falls on every
record written, not only on the ones someone flagged as candidates.
Superseding points at the whole record, so a bundled decision cannot be
superseded in part. Implementation detail -- class names, signatures, literal
parameter values -- is kept out of `decision`/`consequences` for the same
reason files were kept clean of it: a rename should never falsify a decision.

**`decision` holds exactly one sentence, the determination itself.** The
review classifies every further sentence against the first: a **Repetition**
(restates the decision, negated or not), an **Anticipation** (states a
consequence that belongs in, or already is in, `consequences`), or a genuine
**Own determination**, which is a second decision and an R1 finding, not
this one. Reported sentence by sentence, never as a single "redundant"
verdict, because a blanket verdict does not show which sentence carried the
finding -- and applied to every language variant a multilingual record
carries, since a redundancy cleared in one language can stand untouched in
the other.

**`SUPERSEDED` is a real, written status.** The status moves only along the
transitions `describe arkarch:ADR` declares: `PROPOSED -> ACCEPTED`,
`PROPOSED -> REJECTED`, `ACCEPTED -> DEPRECATED`, `ACCEPTED -> SUPERSEDED` and
the undo `SUPERSEDED -> ACCEPTED`. The step to `SUPERSEDED` always needs a
named successor, so one `arkres:Update` sets the status and the
`supersededBy` edge together, in one document; the successor must be
`ACCEPTED` -- accepting it in the same document counts. Judging whether a
decision is still in force is therefore a plain
status read again; `resource_get`'s `supersededBy` field additionally names
which decision replaced it. A mistyped supersession has a narrow regret path
back: an `arkres:Update` that sets the status to `ACCEPTED` and clears
`supersededBy`, accepted only on a `SUPERSEDED` decision, leaving the named
successor untouched -- a correction, never a way to reverse a valid
supersession.

**Corrections are narrower than they look.** An `arkres:Update` corrects text fields
(name, context, decision, decision date, consequences, considered options)
only while a decision is `PROPOSED` -- from `ACCEPTED` on, what stays writable is
its reference lists (`addressesRequirement`/`affectsContext`/`usesTerm`/`relatedTo`),
a further language none of name, context and decision carries yet (a
translation, not a correction -- judged for the three together, so translate
them in one document; a consequence or considered option is judged on its
own), and a consequence or considered option *appended* to what is
already recorded. The `PROPOSED` window applies to taking a consequence or
considered option out again (`arkres:RemoveFrom`), with no
translation exemption.
An `arkres:Delete` removes a decision entered by mistake -- a `PROPOSED` one, or an
`ACCEPTED` one no other decision points at -- but explicitly not a `REJECTED`
one: "considered and rejected" is itself a decision worth keeping. The skill
still confirms content with the user before writing, rather than relying on
the correction window.

**No `ADR-n` codes in the prose.** A peer decision is connected via
`relatedTo` (or `supersededBy`/`addressesRequirement`), never by naming its
code inside `arkarch:context`/`decision`/consequences/considered options -- a
record cannot know the code of a decision written after it.

**A review starts with `adr_check`, not a manual reread for patterns.** Its
`Facts` block covers the mechanical part of several review rules (tracker
references, status prose, unresolved `ADR-n` mentions, missing edges, empty
consequence/option lists, nothing `CHOSEN`, a stray `decisionDate`); the
skill only judges what the tool cannot -- whether a flagged pattern is
actually a defect, whether a record bundles more than one decision, whether
two records contradict each other, whether a consequence says anything,
whether a `decision` field's sentences beyond the first each add a
determination the first does not already carry.
`Suspicions` and the tool's own not-checked list are candidates for that
judgement, never findings to act on directly, and neither ever triggers a
status change by itself.

### `/arknet:req-interview`

A relentless requirements-interview skill. Elicits functional/non-functional
requirements, constraints, use cases, and glossary terms in dialogue --
against arknet's store (`describe`/`submit`, read back with
`resource_list`/`resource_get`), not markdown tables -- until a shared, testable understanding is reached. Two
entry points: greenfield (an idea or wish) and brownfield (interrogate an
existing codebase and let the code raise questions). Either way the project
has to resolve to a project in the store first -- if it does not, the skill
stops and points at `/arknet:init` rather than guessing a registration call.

The same skill also runs a **full-set audit**: on a phrasing like "review the
requirements relentlessly" or "are they complete/consistent", it first runs
`store_check` (`checks=["ORPHAN", "ROLE_TERM_DUPLICATE"]`) together with
`trace_matrix` as a mandatory automated pass -- surfacing dangling links and
orphaned terms that a content read alone would miss. `ORPHAN`'s mentions
list -- text naming a term without its backing edge -- is the exception:
its word-boundary match also catches an everyday word used in its ordinary
sense, so the interviewer weighs each source on a term's line instead of
treating the line as a fact. `ROLE_TERM_DUPLICATE`, run in the same call,
reports every role carrying the same name as a glossary term, a report and
never a rejection, since the two resource types stay independent. It then
walks the entire store (requirements, use cases, glossary, actors, roles) one
item at a time against a fixed checklist: the SOPHIST/Rupp linguistic-defect
filter (passive voice without an actor, nominalisation, incomplete
comparatives, universal quantifiers, underspecified conditions), the
ISO/IEC/IEEE 29148 quality attributes (completeness, unambiguity,
consistency, testability, dependencies, priority differentiation), and --
for glossary terms -- implementation-free, architecture-decision-free,
rule-free and config-free definitions; an enumeration of values, fields or
states lives in exactly one term, which requirements and use cases
reference instead of repeating it. Actors and roles are elicited here, so
their review checklists live here too rather than in a skill of their own:
an actor is read as a *carrier* (is its type right -- an update cannot
change one, so correcting it means an `arkres:Delete` plus a fresh
`arkres:Create` under a new code, once every `filledBy` naming it is cleared and
with those occupancies restored afterwards; does a role occupy it; is it
distinct from the other actors, which no tool checks), a role as an
anti-rigid *function* (does the name survive a change of occupant; does any
use case name it, per `role_usecase_matrix`; is it distinct from the other
roles; is its occupancy deliberately open rather than simply never asked
about). It interrogates the user on every gap it finds.

A third mode, **autonomous**, is for exactly the case dialogue cannot cover:
a finished document (a spec, a ticket, a change notice) and nobody to ask.
It keeps every rule above -- write order, the project precondition, the
ripple check -- and replaces only the questions with a reasoned decision,
marked as an assumption (`ASSUMPTION: ...`, in whichever field already
carries reasoning, so a later `text_search` finds every one) rather than a
silent pick. The full checklists and the marking convention live on their
own in `skills/req-interview/references/autonomous.md`, so a run in this
mode does not have to carry the dialogue protocol along to use them.

### `/arknet:bc-audit`

Audits an already-filled requirements/use-case/glossary store for
emergent Bounded Context candidates -- it is an **audit**, never a
greenfield "which contexts does your system need" interview. Bounded
Context boundaries are meant to emerge from language collisions already
present in a filled store, not be drawn on a blank whiteboard before
the domain vocabulary exists.

Reads `role_usecase_matrix` (which use cases share a role) and
`term_cooccurrence` (which glossary terms are named together, and which
never are) as raw, unclustered data -- the same "facts in, judgement stays
with the agent and the user" discipline `store_check`/`trace_matrix`
already apply in `/arknet:req-interview`. Every cluster found this way is
then tested for a language break before it becomes a candidate: does the
same fact or concept get different rules on each side of the split? A
clustering that traces only to who is responsible for it, which module it
lives in, or how much data passes through it -- with no such rule
difference -- is reported as an observation without a context proposal,
not presented for confirmation. Candidates that do clear the test are
presented one at a time, own assessment first naming the language break;
the skill then asks whether it is a deliberate boundary or a coincidental
clustering, and only on confirmation does it write a Bounded Context
(one `submit` creating the context with its terms: `arkddd:ubiquitousLanguageTerm` for a term of its
language, `arkddd:delimitsTerm` for a term the context only delimits itself against),
followed by an `impact_analysis` ripple check.

That is **candidate mode**. The skill carries a second, write-free **review
mode** for a boundary the store already holds -- the mode
`/arknet:store-review` invokes, and the one a phrasing like "review the
recorded contexts" selects. Three of its rules are decidable from the store
alone: does the context carry any language term -- an `arkddd:ubiquitousLanguageTerm` edge,
not a `delimitsTerm` one (without one,
nothing says which language falls inside the boundary), does any
`ContextRelationship` touch it (as `upstream` or `downstream`), and is its `subdomainType`
(`CoreDomain`/`SupportingDomain`/`GenericDomain`) consistent with what its
`domainVision` claims -- a finding the user corrects with an `arkres:Update`. The other three are
the reading: the language break re-found from the store alone, the same
responsibility/module/data-volume exclusion candidate mode applies, and a
`domainVision` that states what holds inside the boundary rather than
enumerating what the context contains. Across the set it also reports a term
linked to two contexts and a term in none. Out of scope: tactical design
(Aggregate/Entity/Value Object/Domain Event), which has no tool surface
yet, and context-map relationship types (Partnership/Anti-Corruption
Layer/...), which `/arknet:context-map` covers instead.

### `/arknet:context-map`

Elicits the DDD context-map relationship (Partnership, Shared Kernel,
Customer-Supplier, Conformist, Anti-Corruption Layer, Open Host Service,
Published Language, Separate Ways) between two **already-existing** Bounded
Contexts and records confirmed ones as `arkddd:ContextRelationship` resources
(one `submit`). Companion to
`/arknet:bc-audit`: that skill decides *where* a boundary sits, this one
decides *how* two already-drawn boundaries relate.

Reads `resource_list`/`resource_get` as facts -- the pool of contexts to pair, and any
relationship already recorded for a pair (`resource_list` on `arkddd:ContextRelationship`) -- before
proposing anything; the classification judgement stays with the user, same
discipline as `/arknet:bc-audit`. For the five asymmetric relationship types
(`CustomerSupplier`, `Conformist`, `AnticorruptionLayer`,
`OpenHostService`, `PublishedLanguage`) it also confirms which context is
upstream and which is downstream before writing -- upstream being the
context whose model changes the other has to absorb, never decided by data
flow alone (for Customer-Supplier: the supplier, even though it plans
around the customer's needs); for the three symmetric
ones (`Partnership`, `SharedKernel`, `SeparateWays`) it says plainly that
the `upstream`/`downstream` fields are bookkeeping only, not a real
asymmetry. `submit` refuses a second relationship with the exact same
(upstream, downstream, relationshipType) triple, and for a symmetric type
also the same pair recorded the other way round; the skill checks the
recorded relationships of the pair in both directions first, so a repeat
becomes a question instead of a refused document. A recorded relationship is corrected (type or direction)
with an `arkres:Update` of that relationship resource, which keeps its IRI
and history, and removed with an `arkres:Delete` of it.

Like `/arknet:bc-audit`, it carries a second, write-free **review mode** for
the edges already recorded -- the elicitation's own question put back to each
answer given. Per edge: can the type be re-derived from the two contexts'
domain visions and terms, and which neighbouring type was ruled out; does the
direction match, for the five asymmetric types; does anything in the store
carry the obligation the type implies (an `AnticorruptionLayer` a
translation layer, a `SharedKernel` a jointly-owned model, a
`PublishedLanguage` a published one); and does the type distinguish this
pair from any other. Across the map it counts the distinct types actually in
use -- every edge carrying the same type is the map's characteristic
failure, a map that says the same thing everywhere distinguishing nothing.
Out of
scope: drawing or judging where a Bounded Context boundary sits
(`/arknet:bc-audit`'s job) and tactical design, which has no tool surface
yet.

A third mode, **autonomous**, runs the review mode's own four rules as a
decision instead of a question, for a relationship arriving via a document
with nobody to confirm it: a type that cannot be re-derived from the
material is not written at all rather than defaulted to `Partnership`, and
a direction is decided and marked where the material answers, even weakly,
which side has to absorb the other's model changes -- where only data flow
or nothing at all points a way, the edge is not written and the pair is
reported as unresolved. A `ContextRelationship`
carries no prose field, so the assumption is marked in the run's own report
back, never smuggled into a context's `domainVision`. Compact test and
marking form in `skills/context-map/references/autonomous.md`.

### `/arknet:health-check`

A **read-only triage layer** for vague overall-status questions -- "is
everything okay?", "is the model consistent?", "anything left to do?" -- that
name no specific concern and therefore match none of the skills above by
name. It never writes to the store and never runs an interrogation dialogue
itself; it reads the existing fact-tools and routes on to the pass that
actually reviews what the findings point at.

Reports two kinds of finding, always visibly separated: **hard facts** --
`store_check`'s `ORPHAN` check (`checks=["ORPHAN"]`) for its
orphaned-requirements, unreferenced-terms and unbound-constraints lists,
`trace_matrix` (untraced requirements), `resource_list` on `arkarch:ADR` filtered to `PROPOSED`
(decisions still open -- open, not waiting to be accepted: `/arknet:adr`
weighs a record's right to exist before its status, and deleting one is a
legitimate outcome while it is still `PROPOSED`), and `adr_check`'s `Facts`
block (what is mechanically decidable about the ADR corpus) -- stated
plainly, no judgement needed; and **hints** -- a Bounded Context with no
`ContextRelationship` recorded (`resource_list` on `arkddd:BoundedContext` against
`arkddd:ContextRelationship`), `ORPHAN`'s mentions list (terms named in text without a
backing edge -- its word-boundary match is deliberately left unsharpened,
because a wrong edge costs more than a missed one, so it recurs on an
everyday word used in its ordinary sense as often as on a real gap), and
`adr_check`'s `Suspicions`/not-checked list, each phrased as a question
("worth a look?"), never as a defect on par with an orphaned requirement or
a `Fact` -- and never as a proposed status change. `text_search` (a
project-wide substring search over every literal) is the same kind of hint,
reached for on demand to check a specific wording rather than run on every
pass. Every finding then names the same next step -- `/arknet:store-review`,
the pass that applies each resource type's reader-level rules -- rather than
a different specialist skill per finding; only a single resource the user
wants dealt with now, or a write, goes straight to the owning skill. The
triage never starts that pass or any dialogue itself.

Deliberately out of scope for now: a staleness signal for `/arknet:bc-audit`
(reading `role_usecase_matrix`/`term_cooccurrence` for collisions that
emerged "since the last audit run") -- neither tool carries a timestamp, and
a store-size heuristic would fake a precision the store cannot back up.

### `/arknet:store-review`

The **full review pass** over a project's store: every rule the model has,
run in one go, returned as one report. The review rules live on two levels,
and before this skill only one of them ran on a single call -- the
mechanical level in the tools (`adr_check`, `store_check`,
`trace_matrix`), one call each and complete; the reader level in the
specialist skills, running only when somebody invokes that one skill for
that one resource type. A review that has to be assembled from three separate
invocations is a review that is quietly skipped in parts.

Five rules carry it. The **mechanical level runs first and its findings are
facts** -- carried into the report as the tools reported them, never
re-derived, with each tool's own not-checked list kept as the boundary the
reader level has to cover. The **reader level runs per resource type and
always ends in a table**, one row per resource, one column per rule of that
type's review mode; an empty cell means "not checked", never "fine", so an
incomplete review is visible as incomplete. **The reviewer is never the
author**: each type's review runs in its own subagent, briefed with the
quoted rules and the resource codes and explicitly not with the reasoning,
drafts or prior verdicts of the session that wrote them -- an agent that
argued for a wording finds nothing wrong with it. **Findings stay in the
report**: no write tool of any kind is called, and the report goes where the
user says (a file, or a comment on an issue they name), never posted on the
skill's own initiative. And the **gaps are reported as gaps** -- the reader
level's review modes are unevenly developed, so every report carries a
coverage table naming which resource types were reviewed, what each mode does
*not* reach, and what a reader would still have to do by hand. Every resource
type the store holds has a reader-level mode today -- Bounded Context and
context relationship in the review modes of `/arknet:bc-audit` and
`/arknet:context-map`, actor and role in the checklists of
`/arknet:req-interview` -- so the coverage table's job is now the reach of
each mode rather than a list of types nobody reviews. The rule outlives that:
where a type has no review mode at all, no rule set is improvised for it; it
is reported as unreviewed.

## Requirements

- [Claude Code](https://claude.com/claude-code)
- A running arknet MCP server, reachable at `127.0.0.1:47331`. The plugin
  does not start or manage the server -- see the [arknet
  README](https://github.com/kogn-io/arknet#mcp-server) for how to run the
  daemon (Docker image recommended).

## Installation

```
/plugin marketplace add hauschel-ai-tools/claude-code-marketplace
/plugin install arknet@hauschel-plugins
```

## Configuration

The plugin ships a distribution `.mcp.json` that points Claude Code at the
arknet daemon over Streamable HTTP:

```json
{
  "mcpServers": {
    "arknet": {
      "type": "http",
      "url": "http://127.0.0.1:47331/mcp",
      "headers": {
        "X-Arknet-Project-Anchor": "${PWD}"
      }
    }
  }
}
```

The `X-Arknet-Project-Anchor` header routes each call to the arknet project
anchored at your current session's start directory -- the daemon is shared
across all projects on the machine, one project per repository.

The distribution file deliberately carries no `X-Arknet-Actor` header: an
actor code only counts in the project that assigned it, so the skills pass
it per call as the `actor` parameter of `submit`, and only when the user
names one in the session (see "Name who writes" under
[MCP Tools](#mcp-tools)).

## Compatibility check

This plugin and the arknet MCP server release independently, so a skill can
occasionally expect a tool, or a tool parameter, that an older connected
server doesn't have yet. The plugin ships a generated snapshot of what the
server offered when it was last checked (`hooks/arknet-tools-baseline.json`,
one line per tool with its sorted parameters, refreshed by hand from a
repo checkout -- see `CONTRIBUTING.md`), and a `SessionStart` hook compares
the live server against it for every tool a shipped skill's `SKILL.md`
actually names, warning if a tool or one of its parameters has gone missing
-- naming the affected skill so you know to update the arknet-mcp daemon
rather than wonder why a skill is failing. It runs on startup, on
`--resume` and after `/clear` -- the three points at which the session
either connects afresh or continues from an empty context that no longer
carries an earlier warning. Context compaction and a forked session keep
that context, so they are left out rather than repeating a warning the
session already has. The check is silent otherwise: no server reachable,
or everything present, produces no extra output.

## Project anchor report

A second, separate `SessionStart` hook reports which registered arknet
project the current directory resolves to as an anchor -- "this directory
resolves to project X", or, if no registered project has this directory as
an anchor, that it has no project and a pointer at `/arknet:init`, plus a
hint if a parent directory is a registered anchor of some project (you
probably started in a subdirectory of it). This matters because a git
worktree or a second checkout of an already-registered project is not
itself a registered anchor, and a plain `project_add` from there would
silently create a second project that only `project_delete`, called
from another directory, removes again. Seeing the resolved label (or its
absence) makes the missing anchor visible before that mistake happens.

It runs on startup, on `--resume`, after `/clear` and after context
compaction -- one point more than the compatibility check above, because
what it reports is orientation information rather than a warning: its value
depends on the line still being in front of the session. `/clear` empties
the context outright, and compaction keeps the context only as a rewritten
summary, from which a one-line orientation note can fall out without
anything about the anchor having changed -- so both repeat it. A forked
session takes its context along verbatim, so that case is left out, same
as for the compatibility check. The check is silent otherwise: no
server reachable, or the response is malformed, produces no extra output.

## Routing block check

A third `SessionStart` hook compares the routing block `/arknet:init` wrote
into the project's `CLAUDE.md` (the one in the session directory if it holds
a block, else the one at the root of its git checkout) with `skills/init/routing-block.md` of
the installed plugin -- everything from the opening to the closing marker,
ignoring line endings, trailing whitespace and markers quoted inside fenced
code. If they differ it prints one
line asking you to re-run `/arknet:init`. A hand-edited block counts as out
of date too: the block belongs to the plugin, and project-specific rules go
in `CLAUDE.md` outside the markers, where a re-run never touches them. It
runs at the same points as the compatibility check (startup, `--resume`,
`/clear`) and needs no server. It is silent when the block is current, when
there is no `CLAUDE.md` or no block, and when the block carries an edition
attribute -- that block is another edition's to maintain. For contributors:
any change to `routing-block.md`, a typo fix included, makes the hook report
the block as out of date in every attached project after the next plugin
update, so batch wording changes rather than trickling them in.

## Export freshness nudge

If your project keeps a reproducible export of the arknet store in the
working tree (a directory holding a `.trig` full dump, as produced by
`project_export`) for readers without a running server, that snapshot goes
stale the moment the store is written again. A `Stop` hook watches for this:
once per session, if a store-writing arknet tool (`submit`, `project_update`,
and so on) was called -- recognised only on an MCP server whose name contains
`arknet`, since `submit` alone is a generic tool name -- and such an export directory is found
in the project, it adds a one-line reminder to regenerate the snapshot
before committing. The check is silent otherwise -- no write tool called, no
export directory found, or the nudge already fired this session produces no
extra output. The export mechanism itself (script, path convention) is not
part of this plugin; the hook only discovers an existing `.trig` snapshot,
it does not create one.

## Getting started

Once the daemon is running and the plugin is installed and configured (see
above), start Claude Code from your project's directory -- that directory is
the anchor every call is routed by. Session start reports which project (if
any) that directory resolved to, see [Project anchor
report](#project-anchor-report).

**Onboard the project, once:**

```
/arknet:init
```

It decides which registration call this directory actually needs
(`project_add`, `project_adopt` or `project_attach_anchor`), asks for the
label, the default language, the set of languages the model will be
maintained in and an optional description -- one question at a time, each
with its own proposal -- and appends the routing block to your project's
`CLAUDE.md` that tells every later session the model lives in the store, not
in files.

Then start the actual work with the skill, not with the raw tools:

```
/arknet:req-interview
```

Tell it what you want to build, in a sentence. It interviews you -- one
question at a time, always with its own suggested answer attached so you are
deciding from a position, not a blank prompt -- until a requirement, constraint,
use case or glossary term is testable and unambiguous. Only then does it write
anything (a `submit` of `arkres:Create` activities behind the scenes;
you see the resulting codes, e.g. `FR-1`, `TERM-3`, `UC1`, not the raw calls).
A shortened example:

```
> /arknet:req-interview
> I want librarians to be able to check a book back in.

Skill: Before "check in" -- is "loan" already a term in your glossary, or
  should this interview define it? [...]
You:   Define it: a loan is ...
Skill: Got it -- TERM-1 "Loan". Now, "check in": what should happen if the
  book is returned damaged, or after the due date? [...]
[... interview continues, one question at a time ...]
Skill: Written: FR-1 "Close a loan when its book is returned" (done-when:
  loan marked returned with a condition, or a named failure reason), UC1
  "Check in a book" realising FR-1. No ripple into the existing set.
```

Once something is in the store, see it rendered as a model rather than as
triples:

```
store_overview
```

returns a compact digest plus the path to a self-contained HTML report
(requirements with their acceptance criteria, use cases with their flow, the
glossary, bounded contexts).

Later, three more entry points build on the same store:

- `/arknet:adr` -- once a HOW decision needs recording (which datastore/
  library/pattern, and why), not part of the requirements interview.
- Asking the req-interview skill to **"review the requirements/use cases/
  glossary relentlessly"** re-runs it as a full-set audit instead of an
  intake: it checks structural gaps (`store_check`/`trace_matrix`) and then
  every item against a fixed linguistic and ISO 29148 quality checklist --
  useful once the store has grown past a handful of entries.
- `/arknet:bc-audit` -- once the store holds enough requirements/use
  cases/terms for language collisions to emerge, audits it for Bounded
  Context candidates instead of asking you to draw boundaries on a blank
  whiteboard. See below for the full protocol.
- `/arknet:context-map` -- once at least two Bounded Contexts exist, elicits
  how they relate (Partnership, Customer-Supplier, Anti-Corruption Layer,
  ...) and records the confirmed relationship. See below for the full
  protocol.
- Asking either of those two to **"review the recorded contexts"** or
  **"review the context map"** runs its write-free review mode over what the
  store already holds, instead of eliciting something new -- the same modes
  `/arknet:store-review` runs for those two resource types.
- `/arknet:health-check` -- for a vague "is everything okay?"/"what's the
  status?" question that names none of the above by itself. Reads the same
  fact-tools (`store_check`, `trace_matrix`, `adr_check`,
  `resource_list`) and routes on, instead of making you know which skill to pick
  first.
- `/arknet:store-review` -- the full review pass the triage routes to: the
  mechanical checks plus each resource type's reader-level rules in one go,
  one table per type, run by subagents that did not write what they review.
  Writes nothing; the report is yours to act on. Worth running before a set
  of records is accepted or a release is cut.

## MCP Tools

arknet manages DDD architecture models -- requirements, use cases, a
ubiquitous-language glossary, and bounded contexts -- as an RDF/SKOS store with
SHACL write validation. All writes are validated against arknet's shapes;
unknown or ambiguous references (e.g. a role or actor code that does not
exist yet) are rejected with a didactic error rather than silently accepted.
Reads go through `resource_list`/`resource_get`; every write is a `submit`
document (see "Writing" below).

### Projects

A project is what an anchor -- your session's start directory, sent as the
`X-Arknet-Project-Anchor` header -- resolves to; every other tool below
operates inside the project the call comes from. Prefer `/arknet:init` over
calling these directly: three of them can register a project, only one of
them is right in a given situation. A stray project from a wrong
`project_add` can be removed with `project_delete` (from another directory);
a wrong `project_attach_anchor` or `project_adopt` has no undo tool, and
`project_delete` there would remove the real project or the adopted data.

- `project_list` -- every registered project with its anchors, default
  language, maintained languages and description, plus the datasets in the
  store that no project claims yet (the candidates for `project_adopt`).
- `project_add` -- register a new project (`label`, optional
  `defaultLanguage`, optional `languages`, optional `description` with its
  `language` tag). The calling directory becomes the project's first anchor;
  the optional `anchor`/`anchorType` are only for clients that cannot supply
  one.
- `project_adopt` -- claim an existing, unregistered dataset (`datasetId` as
  `project_list` reports it, plus a `label`) as the project this call comes
  from -- for data written before projects were registered, or restored from
  a backup. The dataset keeps its identity and its data.
- `project_attach_anchor` -- attach a further `anchor` to the caller's
  project, for a second directory working on the same project (a git
  worktree, another checkout, another IDE workspace). This, not
  `project_add`, is the call from a second directory -- and from there it
  needs `callerAnchor` (an anchor the project already has), because the
  caller's own directory does not resolve to any project yet.
- `project_update` -- correct the caller's project: `description` (+
  `language`), `defaultLanguage`, and `languages`, the set the project
  undertakes to maintain its model in. `languages` is the target state
  `store_check` compares against, and `defaultLanguage` has to be one of its
  members; passing an empty list removes the set, omitting it leaves it
  untouched.
- `project_rename` -- change the project's human-readable `label`. Identity
  and anchors are unaffected.
- `project_delete` -- remove a registered project completely: registry entry,
  all its anchors and its dataset with the whole model and revision history.
  Named explicitly by id or label (`project`) as `project_list` shows them;
  the project the call itself comes from is refused, so a stray project is
  removed from a session in another directory. A project that still holds
  model resources or revisions needs `confirm=true` -- without it the call is
  refused and names what would be lost. Also removes an unregistered dataset
  by its id. Cannot be undone.
- `project_export` -- back up the store as a timestamped `.trig` file (with
  provenance, self-description and a trailing export-metadata graph naming
  the server version, build time, export time and every shipped ontology
  module's version) into the server's export directory. Exports every
  registered project by default; `projectOnly` narrows it to the project
  this call addresses. `projectAnchor` selects that project explicitly but
  is only accepted together with `projectOnly=true` -- a full export
  addresses no single project, so the call is rejected rather than the
  anchor ignored. No matching import/restore tool yet.

### Writing: `describe` and `submit`

The model -- requirements, constraints, use cases, glossary terms, bounded
contexts with their context relationships, architecture decision records,
actors and roles -- is written through one pair of tools. No resource type has
tools of its own.

- `describe` -- without a type: the resource types of the store and the
  activity classes a document can use. With a type (a prefixed name such as
  `arkreq:FunctionalRequirement`, or a full IRI): its fields with cardinality
  and value range, the edges it carries and receives, its rules (status
  transitions, fields fixed after a decision, defaults) and a runnable example
  document. The skills point at `describe` instead of copying field lists, so
  they cannot drift from the shapes.
- `submit` -- applies one Turtle document of activities, completely or not at
  all, in one transaction. The answer lists every created, updated and
  deleted resource with its IRI and business code; a rejection names what
  failed and changes nothing. Parameters: `document`, the optional
  `projectAnchor`, and the optional `actor` (see "Name who writes" below).

A document is a set of activities, each a node typed with an activity class
whose `arkres:object` is the resource it acts on:

- `arkres:Create` -- a new resource, written as a blank node with its type and
  fields; the server mints its IRI and business code (`FR-1`, `TERM-3`, `UC2`).
- `arkres:Update` -- `arkres:set` replaces field values (a language-tagged
  literal replaces only its own language), `arkres:clear` empties a field; a
  status changes only along a declared transition.
- `arkres:AddTo` / `arkres:RemoveFrom` -- add or remove one value of a field
  with several values, such as an edge to a glossary term or a consequence of
  a decision.
- `arkres:UpdateIn` -- change one child of an ordered list in place (a step,
  an acceptance criterion, a consequence), named by its position.
- `arkres:Delete` -- remove a resource; rejected while another resource still
  points at it. The business code stays taken.

An existing resource is named by its business code as a relative IRI, such as
`<FR-12>` or `<TERM-4>`. Text in a multilingual field carries a language tag
(`"..."@de`): an untagged literal is rejected, a second language is a second
literal under its own tag, and a tagged `arkres:set` replaces only that
language. The types a document can create are `arkreq:FunctionalRequirement`,
`arkreq:NonFunctionalRequirement`, `arkreq:TechnicalConstraint`,
`arkreq:BusinessConstraint`, `arkreq:RegulatoryConstraint`, `arkreq:UseCase`,
`skos:Concept` (a glossary term), `arkddd:BoundedContext`,
`arkddd:ContextRelationship`, `arkarch:ADR`, `arkact:HumanActor`/`SystemActor`/
`LegalActor`/`GroupActor` and `arkact:Role`; the type of a resource stays as
created. Rules worth knowing before writing: linking a term or constraint that
is already linked is rejected, an unknown predicate is rejected, a Delete with
a dangling edge is rejected, and a second context relationship with the same
(upstream, downstream, type) triple is rejected, naming the first -- for
`Partnership`, `SharedKernel` and `SeparateWays` also one with upstream and
downstream swapped.

An actor and a role are separate resources: the actor is the carrier (a
person, an organisation, a piece of software), the role the named function it
acts in, filled through `arkact:filledBy`. A use case binds to a role
(`arkreq:primaryRole`/`supportingRole`), never directly to an actor.

A minimal document:

```turtle
[] a arkres:Create ; arkres:object _:t .
_:t a skos:Concept ; skos:prefLabel "Order"@en ; skos:definition "A customer's request to buy."@en .
```

The skills describe *when* to write and *what* to confirm first; the document
shape per type is `describe`'s answer.

### Name who writes (optional)

A write through `submit` can name the actor it comes from: the business code
of an actor in the project's own actor register, such as `ACTOR-3`, passed as
the optional `actor` parameter of `submit`. The server records that actor as
the creator of every history entry the write adds; `resource_history` shows
it per entry, or `actor not given`, together with the
client software the MCP handshake named (`clientInfo`).

- Find the code with `resource_list` on `arkact:Actor`; never guess one and
  never create an actor just to have one to name. A code that names no actor
  of the project rejects the write.
- No parameter means no actor: the write is applied, its entries carry no
  creator.
- A code counts only in the project that assigned it. The skills pass it on
  a `submit` only when the user has named a code in the running session; they
  never ask for one, and the plugin never writes it into `CLAUDE.md` or any
  other file. `/arknet:init` can look the code up as an optional step.
- The server also reads an `X-Arknet-Actor` header (the parameter wins for
  one call). That is a service option the plugin does not use: its
  `.mcp.json` applies to every project, and carrying the header from a
  project-local configuration means registering the daemon a second time --
  two full tool sets in one session.
- The code is self-reported and verified by nobody, like the anchor.

### Reading

- `resource_list` -- the resources of the project, one compact line each (code,
  type, label, status), for one `type` (a resource class as prefixed name or
  label, subclasses included, e.g. `arkreq:Requirement`, `arkreq:Constraint`,
  `arkact:Actor`, `arkarch:ADR`) or, without `type`, for all of them. `status`
  filters; `full=true` renders each resource as `resource_get` does. A
  compact listing shows at most 200 lines and names the offset that continues
  it. A label that fell back to another language than `displayLocale` carries
  an inline `[fallback: ...]` tag, so a gap in the kept language does not
  look like a present translation.
- `resource_get` -- one or more resources of any type (up to 50 handles: a
  business code, a full IRI or a prefixed name), rendered from their shapes:
  fields, owned children in order, every edge, and the incoming edges. Takes
  `displayLocale` and `allLanguages`. A deleted resource answers with when it
  was deleted and its last published fields.
- `text_search`, `store_overview`, `store_check`, `trace_matrix`,
  `impact_analysis` and the other analysis tools are described below.

### Architecture decision check

- `adr_check` -- check the whole corpus and report what is mechanically
  decidable, without changing anything: `Facts` (a `decisionDate` on a
  decision not yet taken, no consequence/no considered option recorded, an
  option space with nothing `CHOSEN` on a decision that was taken, a
  decision addressing no requirement and affecting no bounded context --
  expected, not a defect, for a decision that is genuinely project-wide, an
  `ADR-n` in the prose the project does not hold or no edge backs) and
  `Suspicions` (tracker references, address/port literals, status prose,
  near-identical titles -- each a hint, not a defect). Names, in its own
  output, what it does not check: bundled decisions, contradiction between
  records, whether a consequence has substance, whether the other language
  variant carries the same pattern. It reads one language variant per field
  (`displayLocale`, falling back to the project's default language): a
  pattern present only in a variant this run did not read is not found, so
  in a store kept in more than one language the check has to be run for
  each language separately.

### Traceability and analysis

- `trace_matrix` -- for every requirement: which glossary terms it uses and
  which use case(s) realise it. `withTerms=false` drops the term lines and
  keeps the realising use cases -- much shorter on a large store.
- `impact_analysis` -- what is transitively affected if a given requirement,
  term, use case or architecture decision changes.
- `role_usecase_matrix` -- raw bipartite view: which use cases each role
  appears in (`primaryRole`/`supportingRole`), which roles each use case
  names, and which actors occupy each role (`filledBy`). No clustering or
  judgement -- data for `/arknet:bc-audit`.
- `term_cooccurrence` -- which glossary terms are named together in the same
  requirement/use-case text, and which never are -- raw data for spotting a
  homonym (same term, different meaning per context) vs. a true duplicate.
- `text_search` -- free-text, case-insensitive substring search over every
  literal in the project, across every field and language tag. Finds a
  prose mention `impact_analysis` cannot see, since that tool only follows
  a fixed set of edges: a mention with no backing `usesTerm`/
  `addressesRequirement`/... edge is invisible to it. Each hit names the
  resource it was found under, the matched field, and a short snippet;
  a hit on a step or acceptance criterion is reported under its owning use
  case or requirement instead.

### Generic store access

- `store_overview` -- workspace-wide digest (resource/triple/type counts, one
  line per resource) plus two self-contained HTML pages written to disk: the
  developer report and a specification-style report for business readers.
- `store_check` -- check this project's stored model against what it
  declares about itself; read-only, changes and refuses nothing. `checks`
  selects which checks to run (a list of names, omit or pass an empty list
  to run all -- today there are four). `LANGUAGE` reports every field
  carrying at least one language-tagged value but not one for each language
  `project_update`'s `languages` declares, one row per resource and field
  naming the missing tags; with no declared `languages` set there is no
  target state to compare against, so it reports `LANGUAGE: not checked`
  instead of a clean result. `ROLE_TERM_DUPLICATE` reports every role and
  glossary term that carry the same name, compared case-insensitively and
  trimmed across every language variant of the role's name against the
  term's label -- a report only, never a rejection, since the two resource
  types stay independent of each other. `STEP_ACCEPTANCE` reports every
  main-flow use-case step that no acceptance criterion stands behind, along
  the two-hop backwards path step -> `arkreq:realises` -> requirement ->
  `acceptanceCriterion` (the criterion hangs off the requirement, not off the
  step), and keeps its two cases in two tables: a step realising no
  requirement at all is a missing edge, a step whose realised requirements
  carry no criterion is an incomplete requirement. Extension steps are out of
  scope rather than reported, and that limit travels in the check's own
  output. `ORPHAN` reports every orphaned artifact: a requirement no use case
  realises, a glossary term never referenced (by a requirement, a use case,
  a bounded context's ubiquitous language, or another term's broader or
  related term), a requirement's, use case's, bounded context's or
  architecture decision's text naming a term without the matching edge
  (`usesTerm`/`primaryRole`/`supportingRole`/ubiquitous-language term), or a
  term's own definition naming another term without a broader or related
  edge -- and a constraint that no requirement or use case is bound by. What
  `ORPHAN` does not see: the text-mention match is literal and whole-word,
  not stem-based, so it also flags an everyday word used in its ordinary
  sense -- a hit there is a reading hint for a human, not a finding that
  demands an edge. Its text-mention hits come as two lists -- gaps, and
  weak hits downgraded to hints -- each one line per term with its sources
  grouped by field set; `withMentions=false` replaces both with one sentence
  and keeps every count. A future check joins this same list rather than
  arriving as a new tool, so `checks` is where to look for one later.
- `orphan_check` -- deprecated alias for `store_check` with
  `checks=["ORPHAN"]` alone; kept only so an existing caller keeps working.
- `resource_history` -- the versions the model view leaves out for one
  resource: when it was created and last changed, and every entry the
  versioning recorded for it, oldest first -- a publish naming a
  content-addressed version, or the tombstone of a delete. Each entry names
  the actor its write named, or `actor not given`, and the client software a
  `submit` came from. Every write publishes a version at once; there is no
  separate publish step. An empty history is not an error: a resource written
  past the tools has none.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Please also read our
[Code of Conduct](CODE_OF_CONDUCT.md) and [Security Policy](SECURITY.md).

## License

[Apache License 2.0](LICENSE).
