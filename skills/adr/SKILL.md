---
description: "Write, review and maintain Architecture Decision Records as first-class resources in the arknet store (arkarch:ADR), via arknet's describe/submit write path, the generic read tools resource_list/resource_get and adr_check -- not Markdown files. Keeps every ADR a durable decision record: one decision per record, free of implementation detail, references only requirements/bounded contexts that already exist. Trigger (also DE, since the user may phrase it in German): /arknet:adr, 'write an ADR', 'new ADR', 'ADR for X', 'review this ADR', 'maintain the ADRs', 'is this a good ADR', 'supersede this ADR'; DE: 'schreib ein ADR', 'neues ADR', 'ADR fuer X', 'review das ADR', 'pflege die ADRs', 'loese dieses ADR ab'. NOT for writing Markdown ADR files -- a project still keeping its ADRs as files is asked whether to move them into the store, never written to as files. NOT for general documentation, NOT for requirements (use /arknet:req-interview), NOT for code comments."
---

# /arknet:adr -- Architecture Decision Records (arknet store)

You maintain the Architecture Decision Records of the project you are working in as resources
in its arknet store -- not as files. Every decision you write goes through arknet's `submit`
tool as a document of activities, is SHACL-validated on the way in, and gets a store code
(`ADR-1`, `ADR-2`, ...) scoped to the project. Your job: keep every ADR a record of a **durable decision and its
lasting consequences**, never a status report or an implementation snapshot.

## Is this the right skill for this project?

The store is the only model this skill writes to. If the project still keeps its ADRs as
Markdown files (conventionally under `docs/adr/`), say so and ask the user whether the project
moves to the store before writing anything -- do not write into both models for the same
project, do not silently decide to migrate an existing file-based corpus, and do not write
Markdown records yourself. A migration, once the user wants one, is ordinary `arkres:Create` work
under the rules below; the files are the user's to retire.

## The write path and the tools

No ADR tool writes any more: every write is one `submit` document of activities, applied
completely or not at all, and `describe arkarch:ADR` is the authoritative answer to what a
record holds -- its fields with cardinality, its children (consequences, considered options),
its edges, its rules (status transitions, the fields frozen once decided, the date default)
and a runnable example. Read it before the first write of a session instead of relying on a
field list here. Pass `actor` to `submit` only when the user has named an actor code in this
session -- never guess one, never ask for one.

| Tool / activity | Purpose |
|---|---|
| `describe arkarch:ADR` | Fields, rules and an example document for a decision record. |
| `resource_list type=arkarch:ADR` | One compact line per decision: code, status, title; `status` filters, `full=true` renders each record in full. |
| `resource_get ADR-n` | A single decision's full text, its children in order, every edge -- `relatedTo` merged from both sides -- and the incoming edges, so also which decision a `supersededBy` points from. |
| `arkres:Create` | Records a new decision. Always starts `PROPOSED` (the shape's initial status); a document cannot create it in any other status. |
| `arkres:Update` | `arkres:set`/`arkres:clear` on fields of the record -- text corrections, the status transitions, `supersededBy` (see "Lifecycle"). |
| `arkres:AddTo` / `arkres:RemoveFrom` / `arkres:UpdateIn` | Append (or, while `PROPOSED`, insert at a position) a consequence or considered option, take one out, patch one in place by position; add or remove one edge of a reference list (see "Correcting a decision"). |
| `arkres:Delete` | Removes a record entered by mistake -- see "Deleting a decision" below. |
| `adr_check` | Reads the whole corpus and reports what a machine can decide about it, in two separated blocks and without changing anything -- `Facts` (a `decisionDate` on a decision not yet taken, no consequence or no considered option recorded, an option space with nothing `CHOSEN` on a decision that was taken, a decision that addresses no requirement and affects no bounded context -- expected, not a defect, for a decision that is genuinely project-wide (see the `affectsContext` bullet below) -- an `ADR-n` named in the prose the project does not hold or that no `supersedes`/`supersededBy`/`relatedTo` edge backs) and `Suspicions` (tracker references, address/port literals, status prose, near-identical titles -- each a hint, not a defect). Also names, in its own output, what it does not check: whether a record bundles more than one decision, whether two records contradict each other, whether a consequence says anything, whether a `decision` field's sentences beyond the first each add a determination the first does not already carry rather than repeating it or anticipating a consequence, and what the other language variant says -- it reads one variant per field (`displayLocale`, default: the project's language), so a pattern present only in a variant this run did not read is not found; in a multilingual store, run it again for the other language. Read this first (see "Read everything first" below) -- its `Facts` replace the mechanical half of several review rules below; its `Suspicions` and not-checked list still need a reader's judgement, never a status change on their own. |

Creating a decision -- what `describe` does not tell you about judgement:

- `arknet:name`, `arkarch:context` and `arkarch:decision` are required (`context`/`decision`
  each need at least 5 characters -- a floor, not a quality target).
- Consequences (`arkarch:consequence`, each with `arkarch:statement` and a `consequenceType` of
  `arkarch:Positive`/`Negative`/`Neutral`) and considered options (`arkarch:consideredOption`,
  each with `arknet:name`, `arkarch:rationale` and an `arkarch:outcome` of `arkarch:Chosen`/
  `arkarch:OptionRejected`) are children, written inline in the Create with a position each.
  At most one option per decision may be `Chosen`. Both are optional but expected in practice
  -- `describe` lists them as recommended, and `adr_check`'s `Facts` flag a record with either
  list empty. Treat an empty one as a finding to raise with the user, not something to
  silently skip, and never fill it with a placeholder (see "Substantive consequences and
  considered options" below).
- A Create carries **no** decision date. A new record starts `PROPOSED`, which means precisely
  that nothing has been decided yet, so there is no date to carry -- the shapes reject a dated
  `PROPOSED` record. The date is set by the transition to `ACCEPTED`/`REJECTED` (see
  "Lifecycle" below); do not record it in the prose instead.
- Every text is a language-tagged literal (`"..."@en`); an untagged one is rejected. A record
  kept in two languages carries one literal per language, in the same document. On reading,
  `resource_list`/`resource_get` take a `displayLocale`, and a title missing in that language is
  shown under another one with an inline `[fallback: ...]` tag. Read that tag as **not recorded
  in that language**, not as "recorded elsewhere and translated".
- `arkarch:addressesRequirement` (`<FR-n>`/`<NFR-n>`), `arkarch:affectsContext` (`<BC-n>`) and
  `arkarch:usesTerm` (`<TERM-n>`) point at resources that **must already exist**, of the right
  type -- the shapes reject anything else and the whole document with it. If a reference doesn't
  obviously already exist, check with `resource_list` (`type=arkreq:Requirement`,
  `arkddd:BoundedContext`, `skos:Concept`) first, or have it created first (a requirement through
  `/arknet:req-interview`), rather than let the submit fail as a surprise.
- `affectsContext` is optional and set **targeted**, never exhaustively: name only the bounded
  contexts this decision actually binds -- the ones that would have to change if the decision
  were reversed. A project-wide decision (the composition root, the build technique, a
  project-wide convention) gets **no** context edge, even though it technically touches every
  context -- `affectsContext` records a binding, not a scope, and listing every existing
  bounded context to make the edge "complete" is exactly the mistake this rule rules out.
- `arkarch:relatedTo` (`<ADR-n>`) links this decision to peer decisions ("see also"), each of
  which must already exist -- see "Related decisions" below.

## Context discipline -- read before writing

Read `resource_list type=arkarch:ADR` before adding a decision, the same way
`/arknet:req-interview` reads the requirements, use cases and glossary first. A decision judged in isolation misses the two defects
that only show up against the whole ADR set: **contradiction** (does this reverse or conflict
with an existing `PROPOSED`/`ACCEPTED` decision without saying so?) and **duplication** (is
this the same decision under a different title?). Surface either before writing, don't let two
silently-conflicting decisions both stand.

## Before writing -- two steps, in this order

Both steps run before the `submit` that creates the record, not in the review afterwards. By the time a review reaches a
record, a status transition is usually about to freeze its text, and the only remaining route
for a defect either step would have caught is a successor record.

### 1. Is this an ADR at all?

The tools accept anything that fills the required fields, and every rule below only asks whether
a record is *well written*: a naming convention, a local packaging choice, a piece of work
planning or a reversible default passes all of them. So ask the category question first, before
the record exists -- the cheapest place to keep a non-decision out of the store.

| # | Question | A "no" means |
|---|---|---|
| Q1 | **Reach.** Does it bear on structure (modules, bounded contexts), an interface or contract, a dependency (technology, library, external system), a quality attribute, or a construction technique that holds across the project? | A convention or a detail -- a doc comment, a style guide, the README. Not an ADR. |
| Q2 | **Cost of reversal.** Would reversing it in a year cost more than taking it did -- a migration, a broken contract, a rewrite in more than one place? | A reversible default -- configuration or a doc comment. Not an ADR. |
| Q3 | **A real alternative.** Was there at least one option a reasonable team could have chosen, or is the "alternative" a straw man? | No discretion was exercised: it is a constraint (handed to `/arknet:req-interview`) or a plain fact, not a decision. |
| Q4 | **Category.** Is the core of it a HOW? A "must/shall" about system behaviour is a requirement, a definition is a glossary term (both `/arknet:req-interview`), a date or a "later" is a tracker issue. | Hand that part off (see "Scope boundary") and write the ADR for the HOW remainder only -- if one is left. |

- **A "no" on Q1 or Q2 stops the write.** Name where the thing belongs instead -- a glossary
  definition (via `/arknet:req-interview`), an issue comment, a convention in the project's
  instruction file -- and do not create the record.
- **A "no" on Q3 does not.** An empty option space is allowed as long as the record says why it
  was empty (see "Substantive consequences and considered options"); Q3 exists to expose a
  straw-man option, not to force one into existence.
- **Project-wide is not the same as architecturally relevant.** A rule about naming, file
  placement or formatting holds everywhere and is still a convention -- it settles where things
  sit, not how the system is built. Q1 asks whether the decision constrains the *construction*
  of the system (a library it depends on, the technique its domain types are built with), not
  whether it happens to apply in every package.
- **Measure reach, not size.** "No Lombok" and "records, not entities, for domain types" are one
  sentence each and architecturally relevant -- a construction technique that holds across the
  project passes Q1. The expensive mistake is the decision that never gets recorded, not the one
  that sits `PROPOSED` a while longer: where Q1 and Q2 are genuinely close, write it and say so.
- **Reversal cost is measured from the decision you're recording, not from the option it turned
  down.** A choice to keep the status quo can sit next to a rejected option that would have been
  expensive to walk back (a namespace migration, say) -- that cost belongs to the option that
  was *not* taken, not to this one. Q2 asks what reversing the decision actually being recorded
  would cost in a year; for "we keep things as they are," that is usually nothing, which is a
  straight "no" on Q2 regardless of how costly the rejected alternative would have been.
- **A request already framed as an ADR has not answered this question -- it has raised it.** "Write
  this as an ADR," "record this decision," an instruction from a tracker issue or a project's own
  instruction file: none of these are a "yes" on Q1/Q2. Run the category check against what the
  request describes, not against how it packaged the ask, and let a "no" stand even when the
  request assumed a "yes."

State Q1 and Q2 to the user before every submit that creates a record, one line each -- the same visible
discipline as at `ACCEPTED` (see "Accepting a proposal" below), never skipped because the request
already asked for an ADR. Put the result as **its own question**, separate from the content
confirmation that follows (see "Correcting a decision") -- two lines, not a rendered table per
invocation:

> This is an ADR because Q1: it fixes the persistence dependency for the whole service; Q2: a
> reversal means migrating the stored data. Agreed?

### 2. One decision, or several?

The independence test is a step in writing, not only rule R1 of the review. It falls on **every**
record you are about to write:

- Write `decision` out as its separate assertions -- **not only where they are numbered; a
  second decision hides in running prose far more often than in a numbered list.**
- Take them pairwise: could the later assertion have gone the other way without changing the
  earlier one? If yes, it is its own record. Applying this by feel finds nothing; do the split.
- **A handed-over list of split candidates is not the scope of this test.** Splitting the three
  records someone named and leaving the rest of the set untouched is exactly the failure this
  step exists to prevent -- when you write a whole set of decisions in one go, the test falls on
  each of them, including the ones nobody flagged.
- Then **run step 1 again on each fragment.** A split routinely frees trivial by-catch ("use
  PostgreSQL" plus "name the schema `app`": the first passes Q1, the second does not).

Only then submit -- one `arkres:Create` per surviving fragment (one document may carry several).

## Writing quality -- independent of the store, still your job

The tools validate structure (required fields, minimum lengths, reference existence); they do
not validate decision *quality*. That is still yours to enforce:

- **One decision per record.** Enforced by the independence test in "Before writing", which is
  a step before the Create and not a rule you check once the record exists. This matters even
  more here than on paper: `supersededBy` points at the whole record, so a bundled ADR cannot
  be superseded in part -- reversing half of it means either superseding a decision that is
  still partly in force, or leaving the half you don't want standing.
- **No implementation detail.** No class names, method signatures, or literal parameter values
  in `decision`/`consequences`. The store has no file history a reader can consult to see a
  detail age past a rename -- an implementation detail written into `decision` goes stale
  exactly the same way it would in a file, just without a diff to notice it. The rule has a
  ceiling, though: the things the decision draws a boundary between or maps onto each other
  (a record and a triple, a daemon and a client, the vocabulary IRI it removes) are its
  subject, not a detail. A record that no longer says what it is about once they are
  abstracted away is too abstract, not too concrete. "Domain types stay plain records with
  no graph access; the translation to triples lives in the out-adapter alone" names both
  sides of the boundary and survives every rename; "the domain type has no graph access, the
  out-port translates" names neither and cannot be read without the code it was written
  against.
- **The litmus test.** Does the sentence go stale the moment someone changes code? If yes, it's
  wiring state, not a decision, and belongs in a doc comment or the issue tracker, not in
  `decision`/`consequences`.
- **Substantive consequences and considered options.** "No options considered" is a smell, not
  an answer -- if the option space genuinely was empty, say briefly why in `context`.
  The considered options are where the discarded alternatives live, each with a `rationale`,
  and `outcome` `Chosen` on the one taken -- the record of *why not X* is as much the point as the
  record of *why Y*. The same holds for `consequences`: a decision with none recorded has not
  been thought through. `describe` lists both as recommended and `adr_check`'s `Facts` flag
  either empty list -- that finding is the signal, not something to write around. On a `PROPOSED`
  record, note it and report it to the user rather than acting on it yourself; resolve it before
  the record goes `ACCEPTED` -- with real content or the brief reasoning above, never with a
  placeholder consequence or considered option invented only to make the finding go away.
- **Role-based language, not personal names.** Check `context`/`decision`/every consequence
  `statement`/every considered option's `name`/`rationale` for named individuals (e.g. "Fred
  uses...") and replace with the store's existing convention of role-based language ("the
  user", "the operator"), matching how requirements and bounded contexts already phrase this.
  An `arkres:Update` can still correct this while the decision is `PROPOSED` (see "Correcting a
  decision" below), but that window closes for good at `ACCEPTED` -- catch it before writing
  rather than relying on the correction path.
- **The decision is the user's, not yours.** An ADR records what the user decided. A choice you
  made on your own -- a library you picked, a split you judged best -- gets named as such and
  put to the user before the submit that creates it, not written in as if already settled. If
  the decision is still open, `context` names the openness and `decision` states your preference as a
  proposal; status stays `PROPOSED`, and the transition onward is the user's call (see
  "Accepting a proposal" below).
- **No `ADR-n` codes in the prose.** `context`, `decision`, consequences and considered
  options name the thing itself ("the registered project identity"), never a peer decision's
  code -- the connection is carried by `relatedTo` (or `supersededBy`/`addressesRequirement`,
  as the case is), which `resource_get` shows. A record cannot know the code of a decision
  written after it, so a code in the prose is one split or reorder away from stale.

## Lifecycle -- SUPERSEDED is a real, written status

The ADR ontology defines five statuses (`Proposed`, `Accepted`, `Rejected`, `Deprecated`,
`Superseded`), and all five are written. The status is a field like any other, changed by an
`arkres:Update` that sets `arkarch:status` -- but only along a transition the shape declares as
rule data (`describe arkarch:ADR` lists them): `PROPOSED -> ACCEPTED`, `PROPOSED -> REJECTED`,
`ACCEPTED -> DEPRECATED`, `ACCEPTED -> SUPERSEDED`, and the undo `SUPERSEDED -> ACCEPTED`.
`REJECTED` and `DEPRECATED` are final. Any other step is rejected, and so is a transition whose
condition the record does not meet after the document.

**The transition to `ACCEPTED`/`REJECTED` is also what dates the decision** -- that moment *is*
the decision. The date (`arkarch:decisionDate`) defaults to today. Name an earlier day only for a
decision genuinely taken back then and entered only now, not to tidy up a timeline: set
`decisionDate` explicitly in the **same** Update that moves the status, while the record is still
`PROPOSED` -- from then on the date is frozen with the rest of the text. `DEPRECATED` retires a
decision rather than making one: it sets no date, and the original date stays as it was.

```turtle
[] a arkres:Update ; arkres:object <ADR-7> ;
   arkres:set [ arkarch:status arkarch:Accepted ; arkarch:decisionDate "2026-03-02"^^xsd:date ] .
```

Reaching `SUPERSEDED` always needs a named successor: **one** Update sets the *older* decision's
status to `SUPERSEDED` **and** its `arkarch:supersededBy` edge to the newer decision, together in
one document -- status and edge are coupled, never two independently maintained signals (the
shapes reject either without the other). After it, `resource_get`/`resource_list` show the older
decision's status as `SUPERSEDED` directly; there is no separate field to cross-check to know a
decision is no longer current.

What this means in practice:

- **Accepting a proposal.** Before submitting the Update to `ACCEPTED` on the user's request,
  state Q1 and Q2 from "Before writing" once, one line each. This is the moment the text freezes,
  which makes it the last and most effective place for the category question -- cheap to record
  while `PROPOSED`, expensive once `ACCEPTED`. If the record carries any considered options,
  check that exactly one is `Chosen` -- the transition is rejected otherwise; a record with no
  considered options at all stays acceptable. If none is `Chosen` yet, the same document can mark
  one (an `arkres:UpdateIn` on that option's `outcome`) and accept the record. Say it, do not
  decide on it: the transition still happens only because the user asked for it.
- **Rejecting a proposal.** Set the status to `REJECTED` -- do not fold the rejection into
  `consequences`/`decision` text as a workaround. `REJECTED` means the option was considered and
  turned down -- a decision worth keeping, not a mistaken entry to undo; it is deliberately not
  deletable either (see "Deleting a decision" below).
- **Deprecating a decision that became obsolete without a successor.** Set the status to
  `DEPRECATED`. If a newer decision replaces it instead, supersede it (see below), not
  `DEPRECATED`.
- **Correcting a mistaken supersession.** See "Un-superseding a decision" below. Only on the
  user's request, like every status transition here.
- **Judging whether a decision is still in force.** Read the status: `SUPERSEDED` (like
  `REJECTED`/`DEPRECATED`) means it no longer is. `resource_get`'s `supersededBy` field
  additionally names *which* decision replaced it.

## Superseding a decision

The Update goes on the **older** decision and names the newer one:

```turtle
[] a arkres:Update ; arkres:object <ADR-4> ;
   arkres:set [ arkarch:status arkarch:Superseded ; arkarch:supersededBy <ADR-9> ] .
```

**Both must be `ACCEPTED`** -- the older one because `SUPERSEDED` is reached only from
`ACCEPTED`, the successor because the transition's condition requires it. The successor may be
accepted in the same document (the condition sees the state after the document), but only once
it is genuinely decided. A decision cannot supersede itself. If the supersession is right but
names the wrong successor, an Update that sets `supersededBy` to the right decision corrects it
while the status stays `SUPERSEDED`. Point it only at a decision that is `ACCEPTED` after the
document -- already, or accepted in the same document: a re-point takes no transition, so the
condition above does not run and the store accepts any successor status without checking it.

## Un-superseding a decision

A regret path for a mistaken supersession -- not a lifecycle step and not a way to reverse a
valid one. One Update on the older, wrongly-superseded decision (not the successor) sets the
status back to `ACCEPTED` and clears the edge, mirroring how superseding sets both together:

```turtle
[] a arkres:Update ; arkres:object <ADR-4> ;
   arkres:set [ arkarch:status arkarch:Accepted ] ; arkres:clear arkarch:supersededBy .
```

Possible only on a `SUPERSEDED` decision, and only with the edge cleared in the same document.
The decision date stays as it was, and the successor is left untouched, so a correctly aimed
supersession can follow. Like every status transition, submit it only on the user's explicit
request -- never as an automatic recovery from a submit that was rejected.

## Correcting a decision

A correction is an `arkres:Update` (`arkres:set` replaces a field's value -- a tagged literal
only its own language -- `arkres:clear` empties it) or, for the children and reference lists,
`arkres:AddTo`/`arkres:RemoveFrom`/`arkres:UpdateIn`. What the document does not name stays
unchanged. The rule data behind the limits is a field group of the status shape, editable only
in `Proposed`:

- **`name`/`context`/`decision`/`decisionDate`, and the text, `consequenceType` or `outcome` of
  an existing consequence or considered option** (an existing child is patched in place with
  `arkres:UpdateIn`, named by its position as `resource_get` shows it) **are correctable only
  while the decision is `PROPOSED`** -- **unless** the document writes a language that is new, which
  counts as a translation and is allowed in *every* status. "New" is judged per group, not per
  field: `name`, `context` and `decision` take a language only while **none** of them carries it
  yet, so translate all three in **one** document -- once one of them carries the language (say a
  first document set only `name@en`), a later `context@en` or `decision@en` is rejected. A
  consequence or considered option is judged on its own: it takes a language that child does not
  carry yet. Correcting the wording of a language already carried stays `PROPOSED`-only. The
  consequence: once a decided record carries a language in one of the three fields, a gap in
  another of them can no longer be filled -- if it matters, record a new decision and supersede. Changing
  `consequenceType`/`outcome` is **never** exempt, regardless of language, once the decision is no
  longer `PROPOSED` -- classification is a judgement on the decision, not a fact of its wording.
  From `ACCEPTED` on, a rejected text change means: record the correction as a new decision and
  supersede the original with it instead of trying to edit it.
- **Appending a consequence or considered option** (`arkres:AddTo`) is allowed in *every* status
  -- adding a consequence noticed only later is not the same as rewriting one. With
  `arknet:position n` on the new child it is inserted at `n` and the later ones move down, but
  only while `PROPOSED`; from `ACCEPTED` on the list takes new children only after the last one,
  so add without a position (it is appended).
- **Taking one out** (`arkres:RemoveFrom`) is possible **only while `PROPOSED`, with no
  translation exemption** -- a removal is never a translation, so from `ACCEPTED` on nothing is
  ever removed. The children after it move up; the positions renumber. This is the way out for a
  consequence or option recorded by mistake; deleting the record and creating it again is not
  (new code, every `relatedTo` edge lost).
- **The four reference lists** (`addressesRequirement`, `affectsContext`, `usesTerm`,
  `relatedTo`) are the deliberate exception and stay correctable in *every* status, so an edge
  to a requirement, bounded context, glossary term or peer decision that did not exist yet when
  the decision was made can still be completed. `arkres:AddTo`/`arkres:RemoveFrom` change one
  edge; `arkres:set` replaces the whole list, `arkres:clear` removes every edge of it.
- Status and `supersededBy` follow the transitions of "Lifecycle" above, not these rules.

Because the text-field window closes at `ACCEPTED`, **confirm the content with the user before
the submit that creates the record** rather than write speculatively and plan to fix it up
afterwards -- the correction path exists, but only for as long as the decision stays `PROPOSED`
(translations aside).

In a project that maintains more than one language, set every maintained language of a changed
field in the same document, so no variant is left behind; a language missing from a field
altogether is what `store_check`'s `LANGUAGE` check reports.

## Related decisions (`relatedTo`)

A loose "see also" cross-reference between decisions of equal rank -- unlike `supersededBy`, it
carries no direction of replacement. Set in the Create or later with an `arkres:AddTo` (or an
`arkres:set` of the list) in a `submit` document; only one direction is stored (conventionally the
decision recorded later names the earlier one it relates to), but `arkarch:relatedTo` is a
symmetric property, so `resource_get` reads back one merged list regardless of which side holds
the edge. Removing it takes an `arkres:RemoveFrom` on the decision that holds it; the merged list
does not say which one that is, so try the later decision first (the convention) -- a
`RemoveFrom` on the wrong side is rejected and, `submit` being all or nothing, changes nothing --
then the other.

## Deleting a decision

An `arkres:Delete` of the record removes the decision and every triple it carries -- not a
correction, the whole record is gone. The freed code is **not** handed out again; the next
Create continues above it.

- **`PROPOSED` and `ACCEPTED` are deletable, no other status is** (the shape's `deletableIn`).
  Both undo a record entered by mistake -- a duplicate, a draft that belongs elsewhere, or a
  record that was accepted although it never really was an architecture decision (an R0 failure,
  see "What follows from a finding"). What stays is what has a place in the model's history: a
  decision that really was decided and has merely become obsolete is superseded or marked
  `DEPRECATED`, not deleted.
- **`REJECTED` is explicitly not deletable** -- see "Lifecycle" above: it means the option was
  considered and turned down, a decision worth keeping, not a mistake to undo. Neither is a
  `SUPERSEDED` record that got there by mistake -- undo the supersession (see "Un-superseding a
  decision"), which restores it to `ACCEPTED`, rather than delete it.
- **Rejected while another decision still points at this one** -- named as its successor
  (`supersededBy`) or via `relatedTo`; the rejection names what still points at it. Clear a
  `supersededBy` edge by un-superseding the decision that carries it, a `relatedTo` edge with an
  `arkres:RemoveFrom` on the decision that holds it. A record that is itself `ACCEPTED` never
  carries a `supersededBy` edge of its own -- that edge and the `SUPERSEDED` status are one fact.

## Reviewing the ADRs in the store

A review covers **every** decision in the store, not the ones that prompted it. The failure this
section exists to prevent is not a missing rule -- it is a rule applied to one record and not to
the rest. A prose verdict cannot be seen to be incomplete; a table can. So the review
**always** ends in the table below, one row per record, and an empty cell means "not checked",
never "fine".

### 1. Read everything first

`adr_check` first -- its `Facts` are the source for the mechanical part of R3, R4, R5, R6, R7 and
R8 below; do not re-derive them by rereading the corpus for the same patterns. Its
`Suspicions` and its not-checked list are candidates, not findings -- each still needs a
reader's judgement (see the rules below), and neither ever moves a status on its own. A run
reads one language variant only, so in a store that keeps more than one language an empty `Facts`
or `Suspicions` block says nothing about the variant it did not read -- run it per language. Then
`resource_list type=arkarch:ADR` for the overview, and `resource_get` for **each** record (up
to 50 handles per call) -- the compact list omits the
text the remaining, judgement-only rules are about. Two defects only show up against the whole
set and have no row of their own, so check them once across the corpus and report them under
the table:

- **Contradiction** -- does one decision reverse or conflict with another without saying so?
- **Duplication and orphaned neighbours** -- `adr_check`'s `Suspicions` already flag two
  decisions with near-identical titles as a hint; a reader still judges whether it is the same
  decision recorded twice, not just similar wording. Do two records that govern the same subject
  fail to reference each other? (A reader who finds one must be able to reach the other;
  `relatedTo` is what carries that -- `adr_check` does not check this.)

`impact_analysis(code)` walks `addressesRequirement`/`affectsContext`/`usesTerm` backward (change
the requirement/context/glossary term, the ADR is affected) and `supersededBy` forward -- use it
before treating a decision as safe to leave unlinked or superseded, the same way
`/arknet:req-interview` uses it after every written change.

### 2. Per-record rules

| # | Rule | How to apply it |
|---|---|---|
| R0 | Worth recording at all | Q1 (reach) and Q2 (cost of reversal) from "Before writing", applied to the finished record -- and to **each assertion R1's split produces**, not only to the record as a whole. A genuine decision in one half does not carry the other half through; a record whose title joins two clauses is the ordinary case of this, not the exception. A convention, a local detail, a reversible default or a piece of work planning fails here while every rule below reads `ok` -- that combination is the whole reason this row exists. Two shapes sound architectural and still fail. **Status quo:** the assertion is that things stay as they are. The chosen option is what the project already does, so reversing it costs nothing because nothing was taken and Q2 fails however weighty the subject sounds -- "X stays as it is", "no Y is changed", or a title that reads as a state of affairs rather than a choice. That an alternative was discussed and turned down does not save it: what the record then holds is the discussion, and what it decided is that nothing happens. **Instance list:** an enumeration of which components, modules or contexts exist, or of which one holds which, is a building-block view, not a decision. If a decision is in there at all, it is the rule the list was cut by -- and that rule is its own record, one that stays true as the enumeration ages. |
| R1 | One decision | The independence test of "Before writing", applied to a record that already exists: split `decision` into its separate assertions -- not only where the text numbers them -- and take them pairwise: could the later one have gone the other way without changing the earlier one? If yes, it is its own record. Applying this by feel finds nothing; do the split. |
| R2 | No implementation detail | Class, module or annotation names, method signatures, literal values (ports, addresses, keys, paths). A term the record itself decides about (a vocabulary IRI it removes, a tool prefix it keeps) is the subject, not a detail -- and so are the things the decision draws a boundary between or maps onto each other (a record and a triple, a daemon and a client). A record that no longer says what it is about without them is too abstract, not too concrete; abstracting them away is a finding under this rule, not a pass. |
| R3 | No external references | `adr_check`'s `Suspicions` already flag a tracker-looking reference (`#123`); a reader confirms the flag is actually one (not, say, a decision or option count that happens to look like it) and decides how to rewrite the record so it stands on its own without it. The same defect in a different guise, which no tool flags: the record narrating **its own drafting history** -- what an earlier draft of this record wanted, why that was dropped, what has been clarified since. The reader has none of those, and the record is not about its own editing; the context states the situation the decision was taken in, not how its text got there. |
| R4 | No status prose | `adr_check`'s `Suspicions` already flag "today"/"currently"/"not yet"/"so far"-style wording in `decision` or a consequence; a reader judges whether the flagged phrase genuinely describes a transient state that will go stale, not a quoted title or a fixed name. In `context` such wording is legitimate either way -- it describes the situation the decision was taken in, and `adr_check` does not flag it there. |
| R5 | Substantive consequences and options | `adr_check`'s `Facts` already flag a record with no consequence or no considered option recorded, and a taken decision (`ACCEPTED` on) with nothing `CHOSEN`. What is left for a reader: whether a populated list is actually substantive -- every considered option carries a real rationale, not a placeholder; the record's own reasoning for an empty space (see "Substantive consequences and considered options" above) is adequate, never invented after the fact just to clear the tool's finding; and negative consequences are present -- a record with only positive ones has not been thought through. |
| R6 | References resolve | `adr_check`'s `Facts` already flag an `ADR-n` named in the prose that the store does not hold. What is left for a reader: whether `addressesRequirement`/`affectsContext`/`usesTerm` name the *right* requirement/context/term for what the decision is actually about, not merely one that happens to exist. |
| R7 | Prose matches the graph | `adr_check`'s `Facts` already flag an `ADR-n` named in the text with no `supersedes`/`supersededBy`/`relatedTo` edge backing it. What is left for a reader: whether an edge that does exist is the right relation for what the prose actually says -- a `relatedTo` doing the work of an unrecorded `supersededBy`, or the reverse -- since the tool checks presence, not fit. |
| R8 | Status is honest | `adr_check`'s `Facts` already flag a `decisionDate` on a record not yet taken (still `PROPOSED`) -- a leftover, not something to act on by itself. What is left for a reader: whether a shipped decision still reads `PROPOSED`, and whether a `PROPOSED` record whose decision was never confirmed by the user is a question back to them rather than a candidate for `ACCEPTED`. Never flip a status yourself -- neither on your own reading of the build state nor on the strength of an `adr_check` finding (see below). |
| R9 | `decision` is one sentence | The field holds exactly one determination. Split it into its sentences and classify each one, in order, as **Decision** (the one determination), **Repetition** (restates the decision, negated or not, without adding one), **Anticipation** (states a consequence that belongs in, or already is in, `consequences`), or **Own determination** (a genuine second decision -- an R1 finding, not this one). Report the classification sentence by sentence; a blanket "redundant" or "ok" verdict is not enough, because it does not show which sentence carried the finding. A sentence classified Repetition or Anticipation belongs in `context` or `consequences` instead, or not in the record at all. Apply this to every language variant a multilingual record carries -- a redundancy removed in one language can still stand untouched in the other. |

### 3. Report as a table

| Record | R0 | R1 | R2 | R3 | R4 | R5 | R6 | R7 | R8 | R9 |
|---|---|---|---|---|---|---|---|---|---|---|
| ADR-1 | ok | ok | ok | ok | ok | ok | ok | ok | ok | ok |
| ADR-2 | ok | *finding* | ok | ... | | | | | | |

`ok` or a short finding per cell. Then the corpus-wide findings from step 1, then the ranked
list of what to do. A record you did not reach gets a row too, marked as unchecked -- the point
of the table is that the gap is visible.

### 4. What follows from a finding

- **An R0 finding on a `PROPOSED` record: propose deleting it.** That is precisely the "draft
  that belongs elsewhere" case the delete path exists for (see "Deleting a decision"). Propose
  it and name where the content belongs instead; the user deletes, you do not decide it away.
- **An R0 finding on an `ACCEPTED` record: propose deleting it here too, do not act.** There
  is still no status for "should never have been an ADR" -- `DEPRECATED` says "no longer in
  force", a different statement about a real decision -- but the delete path is open for an
  `ACCEPTED` record as well, as long as no other decision points at it (clear a `relatedTo`
  edge with an `arkres:RemoveFrom` first). Report the finding and leave the choice between leaving the
  record standing and deleting it to the user; the user deletes, you do not decide it away.
- A finding on R1-R7 or R9 is a text correction: possible **only while the record is
  `PROPOSED`** (translations aside, see "Correcting a decision"). Raise them before any status
  transition, not after -- from `ACCEPTED` on the only remaining route is a successor record. An
  R9 finding classified Repetition or Anticipation is removed from `decision` (and, for
  Anticipation, added to `consequences` if it is not already there via an `arkres:AddTo`, which
  stays possible in every status); one classified Own determination is handed to R1 instead.
- A decision that is `ACCEPTED` but no longer actually followed -- and not superseded -- should
  be flagged to the user for an Update to `DEPRECATED`, not left stale. Since `SUPERSEDED` is a
  written status, `resource_list`'s status column already tells a superseded decision apart from
  one still in force; `resource_get`'s `supersededBy` field names which decision replaced it.
- **Never transition a status yourself on the strength of your own reading of the build state, or
  of an `adr_check` finding.** A `Fact` is decidable as stated, a `Suspicion` is a hint a reader
  rules on -- neither is a status decision by itself; R8 reports the mismatch, the user decides.

## Scope boundary

- **HOW, not WHAT/WHY.** Requirements, use cases and glossary terms belong to
  `/arknet:req-interview`; this skill only records the architectural decision itself.
- **A WHAT inside the draft is handed over, not absorbed.** When a draft decision carries a
  requirement in its first half ("because responses have to arrive in under 200 ms, a cache is
  introduced"), name that half, offer the handoff to `/arknet:req-interview` (a `submit`
  creating a non-functional requirement for a quality attribute, a constraint for an imposed
  limit), and keep the ADR for the HOW remainder ("introduce a cache") only. Link the two
  afterwards with `addressesRequirement`, so
  the decision keeps the reason it was taken for. This is the mirror image of the handoff
  `/arknet:req-interview` already offers in the other direction.
- **Store, not files.** This skill never writes Markdown ADR files. A project still on files is
  asked about moving to the store first (see "Is this the right skill for this project?").
