# Autonomous mode -- no dialogue partner

This file stands on its own: the checklists below, plus the marking
convention, are everything a run needs once the write path itself
(`describe <type>` for the fields, `submit` for the document) is already
known from the MCP tools and `SKILL.md`'s "The artifacts and their tools".
It does not restate the interrogation
protocol in `SKILL.md` -- that protocol's pacing (one question at a time,
draft-then-confirm) does not apply here.

**When this applies:** a finished document -- a specification, a ticket, an
existing spec, a change notice -- is the source, and nobody is available to
answer a question. Greenfield or brownfield does not matter; the absence of
a return channel does.

**What stays exactly as in dialogue mode:**

- The precondition: the project must resolve to a project in the store
  (`project_list`). No match -> stop, write nothing, and hand back pointing
  at `/arknet:init` -- guessing a registration call is exactly as wrong here
  as in dialogue mode.
- Everything resolvable by research, the store, or the project's own
  documented ubiquitous language is resolved that way, never turned into an
  assumption for convenience. Only what dialogue mode would have put to the
  user as a scope/priority/shape question becomes an assumption here.
- The write order: roles and terms first, then requirements, then use
  cases -- dependency order, not elicitation order. Held onto without a
  dialogue partner, this is the one rule already shown to carry on its own.
- The ripple check after every written change (`impact_analysis`, then
  `text_search` for a wording change; `text_search` on each listed value
  before the write and the `ORPHAN` mentions of the written resource after
  it -- for a term also its own line, the resources that name it without
  the edge) -- unaffected by the absence of dialogue.

**The one substitution:** wherever the interrogation protocol says *ask the
user*, this mode makes a reasoned decision instead and marks it as an
assumption (see below). A shape question ("is this an actor or a role?",
"is this one use case or two?") is still resolved at a concrete draft, the
same way dialogue mode resolves it -- the draft is written with the disputed
field filled in as the best-supported reading; there is simply no
confirmation step afterward, and the disputed field's value is what gets
marked.

**Never a silent default.** A decision genuinely cannot be made from the
document at hand -- not "hard", genuinely absent -- do not invent one to
fill the field. Leave that one point out (skip the optional field, or hold
the whole item back) and name the gap in the run's report, rather than
write a guess wearing an assumption marker as cover.

## Marking an assumption

The store has no dedicated field for this yet (a structural gap, tracked
elsewhere, not something this convention works around by inventing a
field). Until it does, an assumption is marked in prose, in whichever field
already carries reasoning for that resource -- `rationale` for a
requirement, a trailing sentence in `statement` (constraint),
`description`, `goal` or `definition` where no dedicated reasoning field
exists -- and always as its
own sentence, never folded into the middle of a normative one. The
sentence starts with the literal marker `ASSUMPTION:`, so that a later,
resource-type-independent `text_search("ASSUMPTION:")` finds every one
this run left, regardless of which field or resource carries it. State
what was decided and why, in the same why-not-what tone as `rationale`:

> ASSUMPTION: the source document names no retry limit; treated as
> unranked (`arkreq:CouldHave`) pending confirmation.

Also name every assumption once more in the run's own report back to
whoever invoked it -- the field carries it in the store, the report carries
it to the reader who is not going to run `text_search` on spec. A run that
writes resources from a document and leaves no `ASSUMPTION:` sentence
anywhere has not decided anything without a dialogue partner; it has
decided silently, which is the failure this convention exists to prevent.

## Checklist per requirement

Linguistic-defect filter first (SOPHIST/Rupp):

- Passive voice / missing actor -- name the active subject.
- Nominalisation -- unfold the hidden process into steps, inputs, outcome.
- Incomplete comparative -- than what, measured how; make it checkable or
  drop it.
- Universal quantifier ("all"/"every"/"never"/"always") -- hunt the
  counter-case.
- Underspecified process word/condition ("on error, abort"; "if needed") --
  which error, then exactly what; which condition, decided by whom.

Then the quality attributes (ISO/IEC/IEEE 29148):

- Completeness -- missing scenarios, edge cases, actors/roles, failure/
  timeout paths?
- Unambiguity -- readable more than one way?
- Consistency -- conflicts with another requirement/use case/term (check
  against the `resource_list` listings, not in isolation)?
- Testability -- at least one objective acceptance criterion, not a
  restatement of the description?
- Rationale -- states *why*, not a restatement of *what*; missing is an
  `ASSUMPTION:` candidate, not a field left empty.
- Dependencies -- what does it presuppose/affect?
- Non-functional aspects -- performance, security, scalability, failure
  behaviour considered against the existing NFR set?
- Priority differentiation -- does it genuinely differ from the rest, or
  is `MustHave` a placeholder? What breaks if this is cut?
- Type classification -- FR vs. NFR vs. Constraint, see the test below.
- Enumeration lives once, in a term -- a list of three or more values,
  fields or states is named via a term and linked (`arkreq:usesTerm` in
  the create, `arkres:AddTo` on an existing resource -- an `arkres:Update`
  setting it replaces every link), not repeated; `text_search` each value
  before writing; link only a term whose definition names the values,
  create the term first if none does. The rule
  about the values (what they allow, forbid or trigger, mappings,
  transitions, invariants) stays in the requirement with its acceptance
  criteria -- only the vocabulary moves.
- Prose reference to another requirement ("as in FR-3") -- the
  second-best form, since arknet writes no requirement-to-requirement edge;
  prefer a shared term where the two share vocabulary, and name any
  remaining prose reference as such in the run's report, not silently. It is
  not an assumption, so it carries no `ASSUMPTION:` marker.

**FR vs. NFR vs. Constraint, one test:** could the project decide
otherwise? No, and the statement names who/what imposes it (law, contract,
platform, budget, organisation) -> Constraint. Yes, and it is a gradable
quality property -> NFR. Yes, and it is a functional behaviour -> FR. A
binary-phrased acceptance criterion is not itself evidence for Constraint --
self-set NFRs are phrased binary too, for testability.

## Checklist per use case

Cockburn completeness:

- Trigger clear? Primary/supporting role correct and already registered
  (the role created before the use case) -- the function driving it, not just
  whichever carrier happens to call it.
- Goal-in-context in one sentence, no technical how.
- Main flow (main steps) gaplessly numbered, each step a testable state
  transition.
- Alternative/exception flows (extensions) -- empty run, partial
  failure, timeout, abort considered?
- `realises` link -- at least one step fulfils an existing FR/NFR? A
  missing link is an `ASSUMPTION:` candidate ("no requirement in the
  document covers this step; use case recorded standalone"), not a link
  invented to avoid the gap.
- Title differentiation -- reads as the role's broader goal, not the
  linked requirement's title carried over verbatim.
- Enumeration lives once, in a term -- steps, extensions and pre-/post-
  conditions name the term and link it via `usesTerm`; they do not repeat
  its list of values, fields or states.

## Checklist per glossary term

- Unambiguous against existing terms (`resource_list` on `skos:Concept`
  first) -- no hidden
  synonym or homonym?
- Unambiguous against established external meaning, even with no local
  hit -- does the label already carry an industry-standard connotation
  this definition would silently contradict?
- Definition precise enough for two independent readers to land on the
  same thing?
- Actually an actor or a role, not a term (see the actor/role checklist)?
- Duplication against a related term -- re-derive a shared fact via
  cross-reference rather than re-enumerating it in a second definition (or
  in a requirement or use case: the enumeration lives in one term only).
- Rule-free -- the definition says what the values / fields / states are
  and mean, not what they allow, forbid or trigger; those rules go into a
  requirement with acceptance criteria. A definition declaring itself the
  only home of a rule ("the steps live only here") is the give-away.
- Implementation-free -- no system/software/storage technology named.
- Architecture-decision-free -- no source-of-record, persistence choice,
  tenancy model, or trigger/ownership statement smuggled into what the
  word *means*. How it is built -> ADR; what the system does ->
  requirement.
- Config-free -- no concrete, dated value the document elsewhere marks as
  changeable.
- External vocabulary (`skos:exactMatch`, `skos:closeMatch`) -- record a
  mapping only when the source document names the external concept's IRI;
  never derive, construct or guess one. `exactMatch` when the external
  concept means the same and could replace the term, `closeMatch` when it
  stands in for it only in some contexts. Unless the document itself states
  which of the two applies, the choice is an `ASSUMPTION:` sentence in the
  `definition`.

## Checklist per actor

- Carrier, not function -- exists whether or not the project models it
  (person, organisation, system), answers "what is it", not "what does it
  do here".
- Type correct (`HumanActor`/`SystemActor`/`LegalActor`/`GroupActor`) --
  no in-place fix once written, so get it right before the create; a
  wrong-typed actor found later is an `ASSUMPTION:` note plus a named
  correction path (`arkres:Delete` + fresh `arkres:Create`, after clearing
  every `filledBy` that names it and restoring those occupancies), not a
  silent leave-as-is. Price the path in the same note, since nobody is
  there to ask: the replacement carries a new code -- the old `ACTOR-n`
  stays taken and is never reissued -- so the run's own earlier notes
  naming the old actor are part of the correction. Cheap while the actor
  is still unwired, close to prohibitive once roles lean on it -- say
  which of the two it is.
- Occupies a role, or is deliberately free-standing (an external system
  worth recording on its own)?
- Distinct from every other actor already written this run.

## Checklist per role

- Anti-rigid function, not a proper name -- survives a change of
  occupant?
- Named by at least one use case (`primaryRole`/`supportingRole`) -- a
  role with no driving use case in the document is not written in on
  spec.
- Distinct from every other role already written this run.
- `filledBy` stated where the document names a carrier, left empty and
  marked as such where it does not -- not silently assumed unfilled
  without saying so was a choice.
- `description` states the responsibility, not a restatement of the name.
