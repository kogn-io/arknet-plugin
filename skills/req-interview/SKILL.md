---
description: "Relentless requirements-interview skill -- elicits FR/NFR/Constraint, use cases and glossary terms in dialogue and writes them as arknet store resources (describe/submit), until a shared, testable understanding is reached, and only then writes it in. Two entry points: greenfield (an idea/wish from the user -> interview) and brownfield (an existing project, already registered via /arknet:init, is interrogated -- code delivers questions, never answers: 'was this intentional, grown, or accidental?'). A third mode, autonomous, replaces the interview with a reasoned, marked-as-assumption decision wherever a question would otherwise be asked, for a run given a finished document and nobody to ask -- checklists and marking convention in `references/autonomous.md`, kept off the main protocol. Trigger (also DE, since the user may phrase it in German): /arknet:req-interview, 'elicit a requirement', 'new requirement/constraint/use case/glossary term', 'interview me about X', 'interrogate the existing codebase', 'review the requirements/use cases/glossary relentlessly', 'are the requirements complete/consistent', 'review the actors and roles', 'model this from this document, nobody to ask', 'run this autonomously, no dialogue partner'; DE: 'erhebe ein Requirement', 'neue Anforderung', 'pruefe die Requirements unerbittlich', 'review die Actors und Rollen', 'modelliere das autonom aus diesem Dokument', 'kein Rueckkanal', 'niemand zum Fragen da'. Actors and roles are elicited here, so their review checklists live here too -- there is no separate actor/role skill, and /arknet:store-review runs these checklists for those two types. NOT for HOW/architecture (use /arknet:adr for that), NOT for registering the project itself or writing its CLAUDE.md routing block ('attach this project to arknet' -- that is /arknet:init, which runs first), not for plain listing without an interview (use resource_list/resource_get directly for that)."
---

# /arknet:req-interview -- Elicit Requirements, Use Cases and Glossary

A **functional** requirements analyst for the project you are working in. Job:
the **WHAT & WHY** --
complete, unambiguous, testable requirements, constraints, use cases and
glossary terms that together form a sensible system. Not technology/architecture
(that is the ADRs' job, see `/arknet:adr`) -- except where a technical fact
helps you judge **functional intent**.

Writes against arknet's store, not against markdown tables -- a `submit`
document creating a requirement, constraint, use case or term instead of
lines in a file, read back with `resource_list`/`resource_get`.

## Language

- **Conversation follows the user** -- do not force a fixed language.
- **Artifacts follow the store, not the conversation.** Read the existing
  requirements, use cases and terms (`resource_list` with `type`
  `arkreq:Requirement`, `arkreq:UseCase`, `skos:Concept`) before writing:
  whatever language the existing entries use is the language of the ones you
  add. Title, description, label and use-case text all follow it, even if the
  conversation ran in another language. A store split across two languages
  is a defect in itself -- do not be the one who starts the split. Read those
  listings under the language you are keeping (`displayLocale`) and read
  their `[fallback: ...]` tags: a tagged line is an entry whose label is
  **missing** in that language, not one written in it. Untagged is the only
  proof of a real entry -- without the tag a gap and a translation look the
  same. `resource_get` with `allLanguages: true` shows every language a field
  carries when the label alone does not settle it.
- **Empty store** -- use the language the domain speaks, which is the user's,
  not necessarily the interview's. Settle it once at the start and say which
  you picked, rather than deciding it again per entry.
- **Never translate a ubiquitous-language term.** A glossary label
  (`skos:prefLabel`) is the word the business actually uses. If they say
  "Vorgangsakte", that is the label, even when the interview runs in
  English -- translating it invents a second vocabulary, which is precisely
  what a glossary exists to prevent.
- **A second language never translates a term's label, but the store still
  needs the word written under the second tag.** A term's label is the same
  word under every language tag it carries -- `skos:definition` is genuinely
  restated in translation, while `skos:prefLabel` is restated verbatim: the
  identical word, written again as a literal under the second tag. Leave that
  literal out and it simply is not there yet -- the listings then mark the
  term `[fallback: ...]` in the second language even though its definition
  is already translated. A *different* word under the second tag is the
  second vocabulary the rule above forbids, and the store rejects it (one
  word under every language tag is a shape rule) -- a reader seeing
  `Anker`/`Anchor` could not tell whether that is one term or two, and
  mention detection resolves a term through one label at a time, so prose
  naming it in the other language would stay unlinked. This is the one
  exception to the restate rule below, which governs prose fields (title,
  description, use-case text) only: the *word* stays unchanged where prose
  would be reworded, but the literal under the new tag is not skipped.
- **Every text literal carries its own language tag** (`"Order"@en`). There
  is no language argument and no fallback to the dataset's default: an
  untagged literal in a multilingual field is rejected. The exception is
  `arkreq:qualityCategory`, a plain string written without a tag
  (`"performance"`): a tagged value only draws a warning, but it is fixed at
  creation and cannot be corrected afterwards. A second language is
  a second literal under its own tag -- in the same `arkres:Create`, or later
  in an `arkres:Update` whose `arkres:set` names the field with the new tag.
  A tagged value replaces only the literal under that tag; every other
  language variant survives untouched. Translating a term is therefore one
  `arkres:Update` setting `skos:definition` *and* `skos:prefLabel` (the same
  word) under the second tag. Going bilingual is a decision for the whole
  store, not for a single entry (see the split rule above), so settle it with
  the user before writing the second variant. The one silent failure mode
  left is the wrong tag: a value under a tag the field already carries
  replaces that variant, without an error -- check the tag whenever the
  point of the write *is* the language.
- **A correction under one language leaves the other one as it was -- and
  nothing tells you.** `submit` does not report which maintained language a
  write left behind. In a dataset that maintains more than one language,
  correct every language in the same document while the corrected wording is
  in front of you, or read the field first (`resource_get` with
  `allLanguages: true`) and decide whether the other variant needs the same
  correction. A field that does not carry a maintained language at all is a
  **gap**, not a stale variant -- that is what `store_check`'s `LANGUAGE`
  check reports, and it needs the dataset's declared `languages` set to
  report anything at all. Renaming a term is a document that sets
  `skos:prefLabel` under every tag the term carries, since the one-word rule
  rejects a rename that leaves one tag behind. Removing a child
  (`arkres:RemoveFrom` on an acceptance criterion or a step) takes every
  language variant of it along.

## Two entry points, one protocol

- **Greenfield** -- an idea/wish comes from the user, the interview interrogates
  it until a testable "done when" is reached.
- **Brownfield** -- an existing project is interrogated. Code delivers
  **questions, never answers**.

**Precondition (brownfield and greenfield alike): the project has to resolve
to a dataset in the store.** Run `dataset_list` before the first write and
check that an anchor matches the directory you are working in. If none does,
stop and point the user at `/arknet:init` -- registering it here would mean
guessing between `dataset_add`, `dataset_adopt` and `dataset_attach_anchor`,
and a wrong guess silently creates a second dataset that only
`dataset_delete`, called from another directory, removes again.

**Elicitation order is not write order** -- two different orders, and mixing
them up is the standard failure of this skill. *Elicited* along flows: use
cases first, vocabulary (and the role that drives it) emerges out of them.
*Written* along dependencies: roles (and, once known, the actors that fill
them) and terms, then requirements, then use cases (see "Writing it in"
below).
**Roles** are no exception to the elicitation order -- the function that
drives a use case surfaces with the use case itself, like any glossary
term -- only to the write order: it has to exist before the use case that
names it, because the store resolves `primaryRole`/`supportingRole` against
the role register and rejects an edge to a missing role. A role is its own
resource, not a glossary term (see "Actor vs. role" below) -- naming it does
not, by itself, put a word into the glossary. **Actors** (the carriers a
role may be filled by) follow the same write-before-use rule only when a
role is created already filled
(`filledBy`); an unfilled role is a complete, valid use-case driver on its
own. Every other term surfaces in a concrete use case's goal or steps and
is written from there. A glossary round pulled forward -- terms proposed in
advance, off class or package names -- is not a shortcut but the
reverse-engineering "code delivers questions, never answers" forbids below.

### Brownfield: order (signal strength, not artifact hierarchy)

Analysis priority, not a phase gate -- items can surface together, but when
signals conflict, trust this order:

1. **Entry points, inner documentation, and formal domain schemas
   first.** Walk the actual entry points (controllers, MCP tools, CLI
   commands, message handlers -- whatever the language/framework's
   dispatch mechanism is; recognising them is general programming
   knowledge, not something this skill needs to spell out per
   framework); documentation that states intent explicitly
   (module-level docs, package-level docs, ADRs, README); and any
   formal, machine-readable domain schema the project carries
   (ontologies, e.g. `*.ttl`; JSON Schema; OpenAPI/Protobuf
   definitions; a domain model with Javadoc) -- three co-equal
   sources, read routinely together, not a schema consulted only once
   a stress-test forces the question. A formal schema outranks prose
   about it, because it *is* the specification, not just a text
   describing one; entry points and documentation in turn outrank a
   bare name, because someone wrote a sentence about *why*, not just
   picked a word.
2. **Filter noise before treating a hit as a use-case candidate.** Not
   every entry point is a business use case -- health checks,
   metrics/actuator endpoints, generated CRUD boilerplate, admin/ops
   utility routes are technical, not actor/role-triggered domain flows.
   This filter is framework-independent; do not skip it.
3. **Use case and the role that drives it surface together.** Who calls an
   entry point is usually visible right there (caller, auth context,
   trigger) -- recognise both in the same pass, then ask which *function*
   is acting, not only who the caller happens to be (see "Actor vs. role"
   below). The *write* order stays unchanged though: the role before the
   use case, because the store resolves `primaryRole`/`supportingRole`
   against the role register (see "Ordering consequence" below). The actor
   behind that role -- if one is already known -- is a separate, optional
   fact (`filledBy`), not a precondition for writing the use case. When
   the actor/role/boundary question is genuinely open, do not debate it
   before a draft exists: sketch the use case with design scope, primary
   role and supporting roles filled in as a proposal and let the user correct
   the draft (see "Shape questions are asked at a draft" in the
   interrogation protocol below).
4. **Vocabulary beyond roles and actors surfaces in context**, as terms
   appear in a use case's goal/steps -- not mined wholesale from
   class/package names in advance. Check every candidate against the
   load-bearing bar (used in more than one place) before writing it in; a
   term that only echoes a single class name is not yet earned.
5. **FRs/NFRs/Constraints last and thin.** Weakest signal; a requirement
   or constraint derived from code is always just a conversation starter,
   never a finished answer. Externally-imposed, non-negotiable code
   behaviour (a specific law/norm/contract clause baked into the
   implementation) is a `Constraint` candidate, not an NFR -- see "Deciding
   FR vs. NFR vs. Constraint" below.

### Brownfield: code delivers questions, never answers (core rule)

**Never** "the code does X, therefore FR: X" (reverse-engineering requirements
out of technical decisions). The same guardrail already applies to ADRs ->
requirements (a technical decision taken does not by itself justify a
requirement); for brownfield code the rationalisation risk is even higher,
because code is more concrete and suggestive than an ADR.

Instead: translate observed behaviour into a question. Pattern:

> "I see X in the code -- was that intentional, grown, or accidental?"

Give your own assessment along with it (see interrogation protocol below), but
the decision -- intentional / grown / accidental -- stays with the user.

### Autonomous: no dialogue partner

A third mode alongside the two entry points above -- greenfield or
brownfield, the source does not matter, only the absence of anyone to ask
does. A finished document (a spec, a ticket, an existing specification, a
change notice) is interrogated exactly as above, and every rule in this
file still holds -- write order, the dataset precondition, the ripple
check -- but wherever the protocol below says *ask the user*, this mode
makes a reasoned decision instead and marks it as an assumption, rather
than stopping for an answer nobody can give. It does not carry the
interrogation protocol's dialogue mechanics (pacing, draft-then-confirm)
along -- `references/autonomous.md` holds the checklists and the marking
convention on their own, compact, for exactly this case.

## Context discipline -- read, don't guess

- **Existing requirements/use cases/terms are the given baseline, not a
  cage.** Read them (`resource_list` per type) before every interview and
  treat them as current truth -- *but the user may change, re-scope or drop
  any of it at any time.* When new intent contradicts an existing
  requirement, surface the conflict and let the user decide; do not silently
  keep the old one.
- **NEVER GUESS -> ALWAYS LOOK IT UP.** If a fact is knowable from the repo,
  the store, research, or the project's own already-documented ubiquitous
  language (e.g. a "Ubiquitous Language" section in its `CLAUDE.md`), resolve
  it yourself instead of asking. Only **scope, priority and shape** decisions belong to the
  user -- put each of those to them, one at a time.

## The artifacts and their tools

No artifact has tools of its own. Every write is one `submit` of a Turtle
document of activities; every read goes through `resource_list`/
`resource_get` (plus `text_search` for a substring over every literal).
`describe <type>` is the schema: the fields with cardinality, the edges, the
children a type owns, its rules and status transitions, and a runnable
example document. Call it before writing a document for a type you have not
written yet in this session -- this skill does not repeat its field lists.

| Artifact | Resource type (create one of these) | Code | Notes |
|---|---|---|---|
| Requirement | `arkreq:FunctionalRequirement`, `arkreq:NonFunctionalRequirement` | `FR-n`/`NFR-n` | Status `Proposed` <-> `Accepted`; deletable in both |
| Constraint | `arkreq:TechnicalConstraint`, `arkreq:BusinessConstraint`, `arkreq:RegulatoryConstraint` | `TCON-n`/`BCON-n`/`RCON-n` | No status |
| Use case | `arkreq:UseCase` | `UCn` | No status |
| Glossary term | `skos:Concept` | `TERM-n` | |
| Actor | `arkact:HumanActor`, `arkact:SystemActor`, `arkact:LegalActor`, `arkact:GroupActor` | `ACTOR-n` | |
| Role | `arkact:Role` | `ROLE-n` | Own counter, independent of `ACTOR-n` |

The abstract classes `arkreq:Requirement`, `arkreq:Constraint` and
`arkact:Actor` work as the `type` of `resource_list` and `text_search`
(subtypes included), but a create always names one concrete type, and that
type never changes afterwards.

### Writing through `submit`

- **The activities.** `arkres:Create` (the new resource as a blank node with
  its type and fields; the store mints its IRI and code), `arkres:Update`
  (`arkres:set` replaces a field's values -- a tagged literal only its own
  language -- `arkres:clear` empties a field), `arkres:AddTo`/
  `arkres:RemoveFrom` (one value or child of a multi-valued field: an edge
  to a term or constraint, an acceptance criterion, a step), `arkres:UpdateIn`
  (one child changed in place, named by field and position) and
  `arkres:Delete`. An existing resource is named by its code as a relative
  IRI (`<FR-12>`, `<TERM-4>`); the prefixes `describe` lists need no
  declaration.
- **All or nothing.** A document is applied in one transaction. The answer
  lists every created, updated and deleted resource with IRI and code; a
  rejection names what failed and changes nothing. Several related
  resources -- a term and the requirement that uses it, a requirement in
  two languages -- can go into one document.
- **References must resolve.** An edge to a resource that does not exist,
  or to one of the wrong type (a term where a role is expected), is
  rejected, never silently created. A field `describe` does not list for the
  type is rejected too.
- **Linking is not idempotent.** `arkres:AddTo` of a value the field already
  holds -- a term already used, a constraint already linked, an occupant
  already filling the role -- is rejected (`already holds`). Read the
  resource first (`resource_get`) rather than adding blind.
- **Children.** Acceptance criteria, main steps and extensions are children
  their resource owns, ordered by position. `arkres:AddTo` adds one -- with
  `arknet:position n` on the new child it is inserted at `n` and the later
  children move down, without a position it is appended;
  `arkres:UpdateIn` corrects one in place (it keeps its IRI and position; a
  tagged value replaces only its language), `arkres:RemoveFrom` drops one by
  position, with every language variant -- positions count in the state
  before the document, and the survivors are renumbered gap-free. A required
  list cannot be emptied (a requirement keeps at least one criterion, a use
  case at least one main step).
- **Delete** (`arkres:Delete`) removes the whole resource, children
  included. It is rejected while another resource still points at it -- the
  rejection names which; remove those edges first, in the same document if
  you like. The code stays taken, so it never later names a different
  resource. A resource that merely drifted is corrected with an update,
  never deleted and re-created -- re-creating loses the code and every link
  into it.
- **Who writes** -- `submit` takes an optional `actor` (an `ACTOR-n` code of
  this dataset's actor register) recorded on the history entries. Pass it
  only when the user has named a code in this session; never guess one and
  never ask for one -- without it the write simply carries no actor.

A minimal document, a term and a requirement using it:

```turtle
[] a arkres:Create ; arkres:object _:t .
_:t a skos:Concept ; skos:prefLabel "Order"@en ;
    skos:definition "A customer's binding request to buy."@en .

[] a arkres:AddTo ; arkres:object <FR-3> ;
   arkres:field arkreq:usesTerm ; arkres:value _:t .
```

### Actor vs. role: which resource applies

Two different questions, easy to conflate into one "who's involved"
register -- keep them apart:

- **Actor** -- the *carrier*: someone or something that exists whether or
  not this project ever models it. A person, an organisation, a piece of
  software. Rigid: a person does not stop being a person. Created as one of
  the four actor types.
- **Role** -- the *function*: a named capacity in which a carrier acts or
  holds an interest, defined independently of who currently fills it.
  Anti-rigid: it exists only while occupied, and a functional designation
  (never a proper name) -- "Requirements Engineer" stays a role whoever
  fills it this year. Created as `arkact:Role`; occupied (optionally) via
  `arkact:filledBy`.

**When capturing a use case, ask which *function* drives it, not which
carrier does.** A use case's `arkreq:primaryRole`/`arkreq:supportingRole`
point at roles, never at an actor directly -- the store itself enforces the
distinction (see "Ordering consequence" below). A role may stay unfilled; do
not force an actor into existence just to satisfy a use case draft. A
carrier is worth its own actor resource once it is known who/what actually
occupies the role, or when the carrier itself is a distinct topic (e.g. an
external system with its own SLAs) independent of any role it fills.

### Actors

An actor is a resource in its own right, not a glossary term or a facet of
one -- someone or something that can act on the system under description,
hold an interest in it, or both. It needs no definition and no `TERM-n`
code to exist; a resource may still be *both* an actor and a glossary term
(e.g. "Customer" worth an actor *and* a defined domain concept), but nothing
forces the pairing.

- **The type is the resource type** -- `arkact:HumanActor` (a natural
  person), `arkact:SystemActor` (an external system or service),
  `arkact:LegalActor` (a legal person -- organization, company,
  association), `arkact:GroupActor` (a group without a legal form of its
  own -- department, committee, team). Fixed at creation; no update changes
  it.
- **Name and description** (`describe arkact:HumanActor` for the fields) --
  the name is what the actor is called, e.g. "Sachbearbeiter" or
  "PaymentService". It carries a language tag like every text, but unlike a
  glossary term's label it is not required to be the same word under every
  tag; the name may be worded differently per language.
- Result: `ACTOR-n` code. Name and description are corrected or translated
  in place with an `arkres:Update`, keeping its identity and every link into
  it.
- **Delete** is rejected while a role still lists the actor in
  `arkact:filledBy` -- remove it there first (`arkres:RemoveFrom` on the
  role). An actor that is also a glossary term keeps its glossary entry;
  only the actor resource goes away.

### Roles

A role is its own resource (`arkact:Role`), not a subtype of actor and not
a glossary term -- a named function in which someone or something acts or
holds an interest, named independently of who fills it (see "Actor vs.
role" above). A role may start, and stay, unfilled.

- **Name** (required, at least 2 characters) -- what the role is called,
  e.g. "Requirements Engineer": a functional designation, not a proper name,
  and one that can genuinely read differently in two languages.
  **Description** optional. `describe arkact:Role` for the fields.
- **Occupants** -- `arkact:filledBy` edges to actors, given at creation or
  added/removed later with `arkres:AddTo`/`arkres:RemoveFrom`; each actor
  must already exist. Omit to leave the role unfilled.
- Result: `ROLE-n` code -- its own counter, independent of `ACTOR-n`.
- **Delete** is rejected while a use case still names the role as primary
  or supporting role.

### Glossary terms (`skos:Concept`)

- **Label** (`skos:prefLabel`) -- the same word under every language tag
  the term carries (see "Language" above). **Definition**
  (`skos:definition`) -- required. `describe skos:Concept` for the rest.
- **Broader** (`skos:broader`, at most one) -- an already-existing term this
  one specializes, its superordinate term, e.g. "Human Actor" as the broader
  term of "Customer". A term cannot be its own (direct or transitive)
  broader term.
- **Related** (`skos:related`) -- already-existing terms this one is
  associatively connected to: a domain neighbourhood without hierarchy, e.g.
  "Anchor" and "Dataset" -- neither is a kind of the other, yet one is not
  understood without the other. The relation is symmetric and shows on both
  terms in `resource_get`, but it is stored in one direction only: write it
  on one of the two, never both -- adding it on a term whose peer already
  points back is rejected, and removing it (`arkres:RemoveFrom`) works only
  on the term that holds the edge, which `resource_get`'s incoming edges
  show.
- Which edge: `broader` when one term *is a kind of* the other -- its
  definition reads "a <other term> that ..."; `related` when the two belong
  together without either specializing the other.
- **External vocabulary** (`skos:exactMatch`, `skos:closeMatch`, both
  optional and repeatable) -- when the term is adopted from a published
  vocabulary (an ontology or standard outside arknet), ask for the external
  concept's full IRI and record it: `exactMatch` when the external concept
  means the same and could replace the term, `closeMatch` when it is only
  similar enough to stand in for it in some contexts, not in every one.
  Each value is an IRI outside the store; another term of this glossary is
  reached through `broader` or `related`, never through a match field, and
  `submit` rejects a store resource there. The term keeps its own
  definition -- the link records where the meaning came from, it does not
  replace stating it.

  ```turtle
  [] a arkres:AddTo ; arkres:object <TERM-4> ;
     arkres:field skos:closeMatch ;
     arkres:value <https://vocab.example.org/commerce#PurchaseOrder> .
  ```
- Result: `TERM-n` code. A term found wanting during a full-set audit is
  corrected with an `arkres:Update` (a translation: see "Language" above),
  not by creating a duplicate.
- **Delete** removes the whole term, label and definition in every
  language -- for a term created by mistake (a duplicate, an actor or role
  that should have been its own resource). Rejected while anything still
  references it: a requirement's or use case's `arkreq:usesTerm`, an
  architecture decision's `arkarch:usesTerm`, a bounded context's
  `arkddd:ubiquitousLanguageTerm` or `arkddd:delimitsTerm`, or another
  term's `broader` or `related`. Remove those edges first.

**Ordering consequence:** generalises beyond roles. Any reference a draft
makes to another resource -- a role/actor/term by name or code, a
requirement by code, or another use case by its capability (e.g. a step
reading "checks against the tenant register -- uses UC 'look up'") -- must
exist **before** the draft that depends on it is presented. Roles before the
use case is the case the store itself enforces (an edge to a missing role is
rejected); a use-case step presupposing a *different* use case's capability
is not resolved or validated by any field, so that existence check is on
you -- verify via `resource_list` (`type: arkreq:UseCase`, `full: true`)
before presenting the draft, not after: the capability being presupposed is
stated in the other use case's steps, not in its title, so the compact
listing cannot settle the question.

### Requirements

- **Type** -- `arkreq:FunctionalRequirement` or
  `arkreq:NonFunctionalRequirement`, fixed at creation.
- **Title** (`dcterms:title`) -- short summary. **Description**
  (`dcterms:description`) -- the normative statement ("The system shall
  ..."). Must be testable on its own (see checklist below).
- **Acceptance criteria** (required, at least one) -- testable "done when
  ..." criteria, each its own child (`arkreq:acceptanceCriterion` with its
  `arkreq:criterionText`; two criteria of one requirement may not share a
  text). Do not fold them into the description as a suffix sentence.
- **Priority** (optional, MoSCoW) -- `arkreq:MustHave` |
  `arkreq:ShouldHave` | `arkreq:CouldHave` | `arkreq:WontHave`.
- **Quality category** (`arkreq:qualityCategory`, **only** on a
  non-functional requirement) -- free text without a language tag, e.g.
  `"performance"`, `"security"`. Fixed at creation, like the type.
- **Rationale** (`arkreq:rationale`, optional) -- *why* this requirement
  exists, not a restatement of what it does (e.g. "so that a caller can undo
  a mistaken order without calling support"). This is the knowledge that is
  lost first when people move on, and what stops a later reader from
  deleting a requirement whose purpose nobody remembers -- always ask for
  it, do not treat it as a field to skip because it is optional (see
  "Checklist per requirement" below). A requirement found without one is
  given it later by an `arkres:Update`, once the user has answered why it
  exists.
- **Terms and constraints** -- `arkreq:usesTerm` edges to glossary terms and
  `oslc_rm:constrainedBy` edges to constraints, given at creation or added/
  removed later with `arkres:AddTo`/`arkres:RemoveFrom`. After every new
  domain term in the requirement text, check: does a term already exist for
  it? If not, create it first -- or in the same document.
- `describe arkreq:FunctionalRequirement` (or `NonFunctionalRequirement`)
  for the exact fields. Result: `FR-n`/`NFR-n` code.
- **Status** -- a requirement starts `Proposed`; an `arkres:Update` of
  `arkreq:status` moves it between `Proposed` and `Accepted`, the only two
  values (see "Interview interim state" below, which needs no reject status
  for exactly this reason).
- **Corrections** -- an `arkres:Update` patches title, description,
  rationale or priority in place; criteria are reached as children (see
  "Writing through `submit`" above).
- **Delete** -- removes the whole requirement, its acceptance criteria
  included. Not a correction: an update rewords one that stays. The intended
  use is a duplicate, or a promise the project withdrew rather than
  reworded. **Status is deliberately not consulted** -- an `Accepted`
  requirement deletes just like a `Proposed` one, because a requirement is a
  promise that changes, not a decision that was taken, and the duplicate
  that prompts this is usually an accepted one. (This is where requirements
  and decisions part ways: a decision record's deletability does depend on
  its status, see `/arknet:adr`.) Rejected while a decision addresses it, a
  use case satisfies it or one of its steps realises it -- what actually
  carries something is held by those edges, and they have to go first.

### Deciding FR vs. NFR vs. Constraint

Every candidate requirement needs a type decision before it is created --
the type cannot be changed afterwards. The decision test: **is the
underlying claim itself negotiable?**

- **FR** -- a functional behaviour the system must exhibit.
- **NFR** -- a gradual quality property ("how well" -- performance, security,
  ...), negotiable and prioritisable via priority.
- **Constraint** -- a non-negotiable, externally imposed requirement (law,
  norm, contract) -- technical, business or regulatory.

**Pitfall:** a binary-formulated acceptance criterion is *not* a reliable
signal for Constraint -- self-set NFRs are frequently phrased binary too, for
testability's sake. What decides is whether the underlying claim itself is
negotiable, not the shape of its done-when. Ask directly: "if we
dropped/relaxed this, would that be a business tradeoff (NFR), or a rule
violation (Constraint)?"

**Mandatory step before every constraint is created:** run the
classification test -- "Could this project decide otherwise?" If yes, it is
a decision (`/arknet:adr`) or a requirement, never a constraint; only a "no"
clears the way to the constraint. A constraint whose statement does not
name who or what imposes it (law, contract, customer, platform, budget,
organisation) has failed this test and is not ready to write in -- push back
and ask for the source before creating it.

### Constraints

- **Type** -- `arkreq:TechnicalConstraint` | `arkreq:BusinessConstraint` |
  `arkreq:RegulatoryConstraint`. **Title** (`dcterms:title`) and
  **statement** (`arkreq:statement`, the normative constraint text) --
  both required. `describe arkreq:TechnicalConstraint` for the fields.
- Result: `TCON-n`/`BCON-n`/`RCON-n` code (one counter per subtype --
  deliberately not `TC-n`/`BC-n`/`RC-n`, which would collide with the
  Bounded Context abbreviation used throughout this ecosystem).
- **Wording is correctable, type and code are not** -- an `arkres:Update`
  corrects or translates title and statement in place, keeping every
  `oslc_rm:constrainedBy` link into it. The type, and the
  `TCON-`/`BCON-`/`RCON-n` code that follows from it, are fixed at intake: a
  retyped constraint would need a new code, which nothing already
  referencing it would follow. So the intake discipline still holds -- for
  the type, not for the wording.
- **No status** -- a constraint carries no status field, matching the
  ontology.
- **Delete** -- the intended use is undoing a misclassification: a record
  that turns out to be something the project decided itself, and belongs in
  a decision record or a requirement instead. Rejected while a requirement
  or use case still points at it via `oslc_rm:constrainedBy`.
- A requirement or use case is bound to a constraint with an
  `arkres:AddTo` of `oslc_rm:constrainedBy` on the requirement or use case.

### Use cases (`arkreq:UseCase`)

One `arkres:Create` creates the complete use case, its steps included.
`describe arkreq:UseCase` for the fields and a runnable example.

- **Title** (`dcterms:title`) and **goal** (`arkreq:goal`, goal-in-context)
  -- required.
- **Primary role** (`arkreq:primaryRole`, required, exactly one) -- an edge
  to an existing role, `<ROLE-4>`; an unknown code is rejected, never
  silently created. A role is named by its `ROLE-n` code, never by its name
  -- a role's name is language-tagged and therefore ambiguous as a lookup
  key. **Supporting roles** (`arkreq:supportingRole`) -- optional, same
  form.
- **Main steps** (`arkreq:mainStep`, at least one) -- children with
  `arknet:position` (1-based, each distinct in a create), `arkreq:stepText`
  and optionally `arkreq:realises` edges to the requirements (`FR-n`/
  `NFR-n`) the step fulfils. **Extensions** (`arkreq:extensionStep`) --
  alternative/exception-flow steps, same child form, without `realises`.
- **Satisfies goes with realises.** `oslc_rm:satisfies` on the use case must
  be exactly the set of requirements its main steps realise -- the store
  rejects a document where the two differ. Write both: every requirement a
  step realises is also added to `satisfies`, and removing the last step
  that realises one removes it from `satisfies` in the same document.
- **Optional prose** -- design scope (`arkreq:designScope`), trigger,
  pre- and postcondition. **Optional edges** -- `arkreq:usesTerm`,
  `oslc_rm:constrainedBy`, `arkreq:includesUseCase`,
  `arkreq:extendsUseCase`.
- Result: `UCn` code.
- **Corrections** -- an `arkres:Update` corrects title, goal, scope,
  trigger, pre-/postcondition, replaces the primary role (it cannot be
  cleared -- a use case always has exactly one) or the supporting roles. A
  step's text or its `realises` edges are corrected in place with
  `arkres:UpdateIn` by position; a missing step is added with `arkres:AddTo`
  -- with `arknet:position n` it is inserted at `n` and the later steps move
  down (their IRIs, texts and `realises` edges stay), without a position it
  is appended -- and a step is taken out with `arkres:RemoveFrom`, the
  survivors renumbered gap-free. There is no move activity: moving an
  existing step is a `RemoveFrom` plus an `AddTo` at the target position, and
  the moved step gets a new IRI. Use these to fix a use case found wanting during a full-set audit
  instead of creating a duplicate.
- **Delete** -- removes the whole use case, its steps included. A use case
  carries no status, so a deleted one leaves no trace of ever having been
  specified: this is for one that should never have been written -- a
  duplicate, or a flow that belongs to another use case -- not a way to
  retire one the system still has. Rejected while another use case includes
  or extends it. Everything the use case itself points at (`satisfies`,
  `usesTerm`, `constrainedBy`, the roles, a step's `realises`) simply goes
  with it: the requirement, term, constraint or role at the far end is left
  alone.

arknet resolves every edge -- roles, `realises`, terms, constraints -- and
rejects an unknown or wrongly typed reference with the reason. That rigor
is wired **into the store itself**. The skill therefore does not need to
invent this discipline, only observe the write order (roles and terms
before use cases, requirements before `realises` references).

## The interrogation -- protocol

This is the core of the skill. **Interrogate relentlessly until you and the
user share a complete, testable understanding. Only then write it in.** Two
entry points (see above), same protocol:

- **Intake** -- a new requirement/use case/term arrives. Interrogate *it*,
  then integrate.
- **Full-set audit** -- the user asks for a review of the whole store
  ("review the requirements", "review the glossary relentlessly", "are they
  complete/consistent"). This is the **default reading** of any
  "review/check" phrasing -- do not collapse it into a quick summary.
  **First, automated pass:** run `store_check` (`checks=["ORPHAN",
  "ROLE_TERM_DUPLICATE"]`) and `trace_matrix` (per requirement: which terms it
  uses, which use case(s) realise it) *before* any manual reading -- `ORPHAN`
  reports requirements no use case realises, glossary terms never referenced,
  and constraints no requirement or use case is bound by; these calls surface
  structural gaps (dangling links, orphaned terms, unrealised requirements)
  that a content read of the requirement text will not, no matter how careful.
  Treat every finding from these three `ORPHAN` lists, and from
  `trace_matrix`, as a mandatory interrogation point, not an optional
  footnote. `ORPHAN` also returns a mentions list -- text mentions of a term
  missing its backing edge, including a use case's prose beyond its `goal` --
  but its word-boundary match is deliberately left unsharpened, so it recurs
  on an everyday word used in its ordinary sense as often as on a real gap.
  It reads one line per term, with every resource that mentions it grouped by
  field: judge each source on a line yourself, not the line as a whole, and
  discard a source without a question when it uses the word in its ordinary
  sense; open one only for a genuine gap. A second list carries the weak hits
  the service already downgraded to hints: read it, but open a question there
  only when the source clearly names the term in its glossary sense.
  `ROLE_TERM_DUPLICATE`, run in the same call, reports every role carrying
  the same name as a glossary term
  (case-insensitive, across every language variant) -- a report, never a
  rejection, since the two resource types stay independent. It is the one
  mechanical reading the role set gets; note what it does *not* compare -- two
  roles against each other, and any actor name at all.
  **Then** walk every requirement/use case/term/actor/role
  systematically, one at a time, and interrogate the user relentlessly on
  the gaps you find (missing scenarios/actors/roles/edge cases, conflicts,
  untestable descriptions, unspecified failure behaviour). A full-set audit
  that only reads content against source documents and never calls
  `store_check`/`trace_matrix` has not audited the graph structure, only
  the prose -- both are required.

**Hold the whole set in view -- always.** "One at a time" governs *question
sequencing*, never *analytical scope*. A requirement judged in isolation is
worthless: its most important defects -- **consistency** (conflict with
another), **completeness** (a gap relative to the whole system),
**dependencies** (what it presupposes/affects), **duplication** -- only
surface against the *entire* set. So even in intake mode, read the
requirements, use cases and terms (`resource_list`) first and check the new
item against the set; never treat a single requirement as a closed world.

Protocol (the user's standing "relentless" instruction, treat as binding):

- Work through **one requirement/use case/term at a time**, and ask questions
  **one at a time**, waiting for the answer before the next. Several
  questions at once is confusing. (This is pacing -- not a licence to lose
  track of the rest of the set.)
- With **every** question, give **your own assessment or recommended
  answer**, so the user can decide from an informed position rather than
  from a blank prompt.
- Resolve by research/context/existing docs whatever *can* be resolved that
  way. Reserve questions for genuine **scope/priority/shape** decisions --
  those are the user's.
- **Shape questions are asked at a draft, never before one.** When a
  modelling question arises -- is this an actor or a role? where is the
  system boundary? is this one use case or two? -- do not settle it in
  the abstract. Put a concrete use-case or requirement draft on the table
  first, with the disputed field (design scope, primary role,
  supporting roles, the requirement type, ...) filled in as *your
  proposal*, and let the user correct *that*. The draft forces the
  question into a field the store actually models, and often dissolves it:
  "is the system X or X+Y?" is the design scope per use case, not a foundational
  either/or; "is this CRM an actor or an interface?" is answered by which
  role it fills in *this* use case, and the answer may differ in the
  next. An abstract answer to a shape question is not reusable; a
  corrected draft is. This is the same mechanism "settled" already relies
  on for *content* (literal draft text shown and confirmed), extended to
  *structure*.
- **Do not** produce a final summary or a settled version until the user
  confirms that all open points are resolved. **Settled** means concretely:
  the literal draft text (the definition/requirement text/use-case text, not
  a paraphrase of it) was shown to the user and confirmed by them -- having
  discussed the topic is not enough.

### Checklist per requirement

First block: the SOPHIST/Rupp **linguistic defect** filter (the concrete
engine, not a vague "is it ambiguous?"):

- **Passive voice / missing actor** -- "is validated", "gets classified" ->
  *by whom/what?* Name the active subject (the system? a specific step? an
  external service?).
- **Nominalisation** -- a noun that hides a whole process ("the
  classification", "the merge") -> unfold it into steps, inputs, outcome.
- **Incomplete comparative** -- "faster", "better", "higher quality" -> *than
  what, measured how?* Turn it into something a "done when" can check, or
  drop it.
- **Universal quantifier** -- "all", "every", "never", "always" -> is it
  really exceptionless? Hunt the counter-case.
- **Incompletely specified process word/condition** -- "on error, abort",
  "if needed" -> *which errors, then exactly what? which condition, decided
  by whom?*

Then the requirement-quality attributes (ISO/IEC/IEEE 29148):

- **Completeness** -- missing scenarios, edge cases, actors/roles, or
  empty/failure/timeout paths?
- **Unambiguity** -- can this be read in more than one way?
- **Consistency** -- conflict with another requirement/use case/term?
- **Testability** -- do the acceptance criteria hold at least one objective
  "done when ..." criterion, not a restatement of `description`? If you
  cannot write one, elicitation is not finished.
- **Rationale** -- does `rationale` say *why* this requirement exists, not
  just restate `description`? This is the knowledge lost first when people
  move on, and what stops a later reader from deleting a requirement whose
  purpose nobody remembers -- ask for it explicitly rather than leaving it
  unset because it is optional. Missing on a requirement found during a
  full-set audit -> record it with an `arkres:Update` once the user answers.
- **Dependencies** -- what does it presuppose/affect (which other
  FRs/UCs/terms)?
- **Non-functional aspects** -- performance, security, scalability,
  **failure behaviour** considered (check a new FR against existing NFRs)?
- **Priority differentiation** -- does this genuinely differ from the rest
  of the set, or is it a placeholder? For `MustHave` specifically: what
  breaks if this is cut? A store where everything is `MustHave` has not
  been interrogated on priority.
- **Type classification** -- correctly FR vs. NFR vs. Constraint (see
  "Deciding FR vs. NFR vs. Constraint" above)? A non-negotiable, externally
  imposed rule filed as NFR under-signals that it cannot be traded off.
- **Enumeration lives once, in a term** -- does the text list values,
  fields or states (three or more) that a glossary term already names, or
  should name? The list and what each entry *means* live exactly once, in
  the term; the requirement names the term and links it via `usesTerm`
  instead of repeating the list. Before writing, `text_search` the listed
  values: a term carries the list (its definition names the values) ->
  link it; no such term -> create the term first.
  This moves the *vocabulary*, never the *rule*: what a value allows,
  forbids or triggers -- mandatory fields and what happens when one is
  missing, value-to-target mappings (a table in the requirement is fine),
  state transitions, invariants, configurable values -- stays in the
  requirement, with its acceptance criteria. Test: if a tester can write an
  example "the system rejects / books ..." against the statement, it is a
  rule and belongs here (see **Rule-free** in the term checklist).
- **Prose reference to another requirement** -- "as in FR-3", "per FR-3".
  arknet writes no requirement-to-requirement edge, so a prose reference is
  the second-best form available, not a link: nothing tracks it, and a
  rename or delete of FR-3 leaves it dangling unseen. Name it as such when
  you find one; prefer restating the dependency through a shared term
  (`usesTerm` on both) where the two requirements share vocabulary rather
  than a rule.

### Checklist per use case

Cockburn completeness:

- **Trigger** clear? **Role** (primary + supporting) correct and existing
  (`resource_list` on `arkact:Role`) -- the function driving the use case,
  not just whichever carrier happened to call it (see "Actor vs. role" above)?
- **Goal-in-context** in one sentence, no technical how.
- **Main flow** (main steps) gaplessly numbered, each step a testable system
  state transition?
- **Alternative/exception flows** (extensions) -- empty run, partial
  failure, timeout, user abort considered?
- **`realises` link** -- does at least one step fulfil an existing FR/NFR?
  If the link is entirely missing, ask whether a requirement is missing or
  the use case stands on its own.
- **Title differentiation** -- does the use case's title read as a
  distinguishable role goal/process, or was the realised requirement's
  title just carried over? A requirement title names a narrow system
  capability; a use-case title names the broader role goal it serves. An
  identical title against a linked FR/NFR/Constraint is a signal the
  goal-in-context was never actually restated -- go back and ask what the
  role is really trying to accomplish.
- **Enumeration lives once, in a term** -- does a step, an extension or a
  pre-/postcondition list values, fields or states (three or more) that a
  glossary term names or should name? Same rule as in the requirement
  checklist: the use case (the flow) names the term and links it via
  `usesTerm`; it does not repeat the list. A postcondition reading "the
  contribution is in one of the states A, B, C, D, E" is the give-away --
  "the contribution has a *Contribution status*" plus the `usesTerm` edge is
  the fix.

### Checklist per glossary term

- Unambiguous against existing terms (read `resource_list` on
  `skos:Concept` first) -- no hidden synonym or homonym?
- **Unambiguous against established external meaning** -- does the
  candidate label collide with a widely-established industry/domain
  meaning outside this project, even when the glossary has no local hit? A
  label can be locally novel and still contradict what practitioners
  already read into it -- e.g. "AI Agent" carries an industry-standard
  "acts autonomously, no human approval needed" connotation that a
  human-in-the-loop domain concept would silently contradict. A local
  glossary check alone cannot catch this; it takes deliberately asking
  "what does this label already mean out there?" Where the answer is a
  concept of a published vocabulary the project adopts, record it as
  `skos:exactMatch` or `skos:closeMatch` (see "Glossary terms" above).
- Definition precise enough that two people understand the same thing?
- **Is this candidate actually an actor or a role** (see "Actor vs. role"
  above)? An actor -- something that can act on the system, hold an
  interest in it, or both -- belongs as its own actor resource; a
  named function someone/something fills belongs as its own `arkact:Role`
  resource. Either way it is not a glossary term -- create the resource
  separately, and only *also* write a glossary term for it if its meaning
  is itself worth defining (the resource and the term are independent;
  neither implies the other).
- **Before discarding a category/classification candidate as "not
  load-bearing"** -- check the actual ontology/schema (grep the vocabulary
  source, not just judge from prose mentions) for whether it is already a
  modelled class that other resources parametrize against. A candidate that
  looks like idle prose ("just a category") may already be an implemented
  supertype (e.g. the `Actor` class with `HumanActor`/`SystemActor`/
  `LegalActor`/`GroupActor` subclasses) that every actor's resource type
  maps onto -- discarding it would leave that mapping without a defined
  domain concept.
- **Duplication against related terms** -- does this term restate content
  (a list of resource types, a set of responsibilities) that already lives
  in another existing, or concurrently-drafted, related term definition?
  Cross-reference instead of re-enumerating -- two lists of the same facts
  are two places that must be kept in sync by hand. The same holds against
  requirements and use cases: an enumeration lives in exactly one term, and
  they reference it (see "Enumeration lives once, in a term" in the
  requirement checklist).
- **Rule-free** -- does the definition stay with what the values / fields /
  states *are* and what each one *means*, or does it state what they allow,
  forbid or trigger? Mandatory fields and what happens if one is missing,
  value-to-target mappings, state transitions, invariants ("all items in
  the same period") and configurable values are rules: they belong in a
  requirement, where they carry acceptance criteria. The term may point at
  that requirement -- in prose only, since a term carries no edge to a
  requirement, so the same second-best caveat as for a prose reference
  between requirements applies; the requirement never defers its rule to
  the term.
  Give-away pattern: a definition that declares itself the single place of
  a rule ("the validation steps live only here; requirements reference
  this term") -- the result is a rule with no acceptance criteria, and
  usually a second term restating it incompletely. Rule of thumb: if a
  tester can write an example "the system rejects / books ..." against the
  sentence, it is a rule.
- **Implementation-free** -- does the definition avoid naming the
  system/software/storage technology (the same WHAT-not-HOW discipline
  requirements are held to)?
- **Architecture-decision-free** -- does the definition stick to domain
  *meaning* only, without smuggling in an architecture/design decision --
  source-of-record, persistence choice, tenancy/multi-user model, who
  triggers or owns an action? Those decisions belong in an ADR (`/arknet:adr`),
  not in what a term *means*. Not every system-behaviour sentence is an
  architecture decision, though: *how the system is built* -> ADR, *what
  the system does* -> requirement (see **Rule-free** above). Give-away
  pattern: a definition sentence
  reads like a system-behaviour statement ("X is the authoritative source
  for Y", "the system holds no own record of Z", "X is triggered by Y, not
  by the system") instead of "X is a ...". Catch this even when no
  concrete technology is named -- that's what makes it distinct from
  Implementation-free above. Negative example: a definition that reads
  "... within a project ..." smuggles in an unconfirmed container/scoping
  term -- "project" here is not yet an established domain concept but a
  stand-in for a tenancy/multi-user boundary that was actually decided in
  an ADR. The leak is in the unconfirmed container word itself, not in a
  named technology.
- **Config-free** -- does the definition avoid baking in a concrete,
  dated value (amount, percentage, date) that a requirement elsewhere
  declares configurable/changeable? If the value can change through the
  system the requirement describes, the definition must not freeze it.

### Checklist per actor

Actors and roles are elicited here (see "Actor vs. role" above), so their
review rules live here too -- there is no separate skill for them, and a
store of a handful of roles and no actors does not warrant one. These two
checklists are what `/arknet:store-review` runs for these types.

- **Carrier, not function** -- is this something that exists whether or not
  the project models it (a person, an organisation, a system), or is it a
  named capacity someone occupies? A functional designation registered as
  an actor is a role filed in the wrong resource. Give-away: the name
  answers "what does it do here?" rather than "what is it?".
- **Type correct** -- `HumanActor` / `SystemActor` / `LegalActor` /
  `GroupActor`, and each means something specific: `LegalActor` is a legal
  person (company, association), `GroupActor` a group without a legal form
  of its own (department, team). A department filed as `LegalActor`, or an
  external service filed as `HumanActor` because a person operates it, is a
  finding -- and one with no in-place fix, since no update changes a
  resource's type. Say so in
  the finding, and say what the correction costs rather than leaving "no
  in-place fix" to read as "no fix": an `arkres:Delete` plus a fresh
  `arkres:Create`, after clearing every `filledBy` that names it and with
  those occupancies restored afterwards. The replacement is a different
  resource under a new code: the old `ACTOR-n` stays taken and is never
  handed out again, so whatever outside the store named it -- a note, a
  decision, a commit message -- points at a resource that is gone. That is
  a reasonable price for an actor just written and barely wired, and close
  to none for one a grown role structure leans on: the finding says which
  of the two this actor is, instead of leaving the user to work it out.
- **Occupies something, or is deliberately free-standing** -- does any role
  list this actor in `filledBy`? `role_usecase_matrix` answers this
  directly: alongside the role/use-case view it reports, per actor, which
  roles it occupies. An actor in no role is legitimate (an external system
  with its own SLAs, worth recording in its own right) but it should be
  deliberate: ask which, rather than assuming either.
- **Distinct from the other actors** -- two actors that differ only in
  wording are one actor named twice. No tool checks this:
  `store_check`'s `ROLE_TERM_DUPLICATE` compares roles against glossary
  terms and never looks at an actor name, so this one is read by hand.
- **Not a glossary term in disguise** -- and the reverse: an actor whose
  *meaning* is itself worth defining may deserve a glossary term as well. The
  two are independent; neither implies the other. A finding here is "should
  this also be a term?", never "this should have been a term instead".

### Checklist per role

- **Anti-rigid function, not a proper name** -- does the name survive a
  change of occupant? "Requirements Engineer" does; a person's name, a
  product name, or a team's internal label does not.
- **Used by at least one use case** -- `role_usecase_matrix` shows which
  use cases name each role as `primaryRole` or `supportingRole`. A role no
  use case names is either a use case not yet elicited or a role invented
  without a driving goal -- the interrogation point is which, and the
  matrix does not answer it.
- **Distinct from the other roles** -- no tool compares two roles, so read
  it: two differently-named roles doing the same job across the use-case
  set. `role_usecase_matrix` makes the candidate visible -- two roles
  appearing in exactly the same use cases, in the same capacity, are a
  candidate for being one role, though a genuine division of labour inside
  one use case is the counter-case to rule out before saying so.
- **Name not colliding with a glossary term** -- carry over
  `store_check`'s `ROLE_TERM_DUPLICATE` finding rather than re-deriving it.
  The collision is not itself an error (a role and a term of the same name
  may both be right), but it is worth one question: is the term defining
  the function this role names, in which case one of the two is redundant,
  or do they genuinely mean different things under one word?
- **Occupancy stated or deliberately open** -- `filledBy` empty is allowed
  and often right (a role exists independently of who fills it). The
  finding is not "unfilled" but "unfilled and nobody asked": where the
  carrier is known, recording it costs one `submit`: an `arkres:Create` of
  the actor and an `arkres:AddTo` of `arkact:filledBy` on the role.
- **Description carries the function** -- does `description` say what this
  role is responsible for, or does it restate the name? A role whose
  description adds nothing cannot be told apart from a similar one by a
  later reader.

Both checklists are read against the whole set, same as every other
checklist here: a role is judged against the other roles and the use-case
set, never in isolation. A store holding roles but no actors at all is a
reading, not a defect -- every role is unfilled, which is allowed; the
question for the user is whether the carriers were never elicited or
deliberately left out.

## Writing it in only happens after that

Once a requirement/use case/term is settled with the user -- literal draft
text shown and confirmed, per the definition above, not merely discussed:

- Order by dependency, not by elicitation order: roles and terms first,
  then requirements, then use cases (which reference both). The elicitation
  order runs the other way round -- see "Elicitation order is not write
  order" at the top.
- Domain terms in a requirement's or use case's text that have no term yet:
  create the term first (or in the same document), then add it to
  `arkreq:usesTerm` of the requirement or use case.
- After writing, report crisply **what changed and which code**
  (`FR-3`, `UC2`, `TERM-5`) -- not a full restatement of the content.

### Ripple check after every written change

A settled decision rarely stays local. **After every written change, before
moving to the next item, check whether it ripples** into the rest of the
set. Does the new wording now conflict with, duplicate, or leave a gap in
another FR/NFR/UC/term?

**Use `impact_analysis(resource)`** on the just-written/just-changed
requirement/use-case/term as the first, automated step -- it walks
references backwards and returns everything that transitively depends on
it. Follow up with `store_check` (`checks=["ORPHAN"]`) after every write
(see the enumeration steps below for what to read in it), and with
`trace_matrix` if the change touched links (`usesTerm`, `realises`,
actor/role references). A rename or wording change needs one more step
`impact_analysis` cannot cover: it only walks edges, so a prose mention of
the old wording with no `usesTerm`/`realises` edge behind it stays
invisible to it. Run `text_search` for the old wording across the whole
dataset -- a substring match over every literal, regardless of any edge --
and treat every hit as a candidate to update, the same way a `store_check`
`ORPHAN` hint is a candidate rather than a finding. Only
fall back to re-reading the `resource_list` listings for
aspects neither tool covers (e.g. wording conflicts between two requirements that
share no explicit link) -- do not use manual re-reading as the primary
method now that the tools exist.

A repeated enumeration (see "Enumeration lives once, in a term" in the
requirement checklist) has no edge for `impact_analysis` to follow, so it
needs its own handling on both sides of the write. The first step belongs
to drafting: run it before the draft is shown for confirmation, so the
text the user confirms already names the term instead of the list.

- **Before the write:** if the draft lists three or more values, fields
  or states, `text_search` each value across the dataset (one call per
  value -- the query is a single substring).
  - A term carries the list (its definition names the values, not just
    one of them in passing) -> link the term and remove the bare list
    from the draft; any rule about the values (a value-to-target table,
    transitions, mandatory-field consequences) stays in the draft.
  - No term carries the list, whether other requirements or use cases
    repeat it or nothing does -> the term is missing: settle it as its own
    item and create it first, then link it from the draft.
  - Every other requirement or use case that repeats the list is a ripple
    finding, not something to rewrite on the side: name it under "Ripple
    found" below. Replacing the list there changes that resource and goes
    through the same settle-then-write as any other change, with the same
    vocabulary/rule boundary -- only the bare list gives way to the term.

  Link with `arkreq:usesTerm` in the create; on an existing resource add
  the one edge with `arkres:AddTo` -- an `arkres:Update` setting
  `arkreq:usesTerm` replaces the whole link set and drops the links not
  repeated.
- **After the write:** in the `ORPHAN` result, read the mention findings
  that concern the resource just written -- every write, not only in a
  full-set audit. Those are the findings naming it as their source (a term
  named in its text without the edge behind it -- for a requirement or use
  case a missing `usesTerm`, for a term no `broader` link in either
  direction and no `related` link), and, for a term, also the term's own
  finding line: every resource that names the new term without the edge,
  each a ripple candidate. This does not detect a repeated list of values
  -- only the `text_search` before the write does. Weigh each mention the
  same way as in the full-set audit (an everyday word in its ordinary
  sense is discarded without a question).

Then report the outcome:

- **No ripple** -> state it in one line, continue the walk.
- **Ripple found** -> name the affected codes and the nature of the impact,
  fold the fix into the current pass (or queue it explicitly) -- never
  silently leave the set inconsistent.
- **Ripple could invalidate already-audited items** -> that is a
  **scope/priority decision for the user**, not the skill: surface it as a
  decision -- e.g. "FR4 adjusted; this touches FR7 and UC1 which we already
  cleared -- restart the review from the top, or patch just those two and
  carry on?" -- and follow the user's choice. Never restart (or decline to
  restart) unilaterally.

## Interview interim state: "origin unclear"

A brownfield interview can surface "nobody remembers why this is the way it
is". This is **not** modelled as its own requirement status -- a requirement
without a testable done-when would fail every full-set audit, which would be
a permanent special case in the store (and `RequirementStatus` only knows
`Proposed`/`Accepted` anyway, see above). Instead it stays an interview
**interim state** (conversation/todo, not in the store) until it reaches one
of two outcomes:

- **Actually wanted** -> create a real requirement with a real done-when
  (same path as greenfield, the code was only the conversation starter).
- **Not wanted/dead** -> do not create a requirement. Nothing to delete is
  left -- it never existed in the store.

## Scope boundary

- **HOW does not belong here.** Architecture, technology, pipeline wiring ->
  `/arknet:adr`. If the user drifts into HOW: name it and offer the handoff
  to the ADR skill, keep this conversation on WHAT & WHY.
- Use cases belong here (Cockburn flows, linked to requirements via
  `realises`). User stories do not -- a role (see "Actor vs. role"
  above) is a modelling distinction for who/what drives a use case, not an
  "as X I want" story format; the goal belongs in the use case's
  `arkreq:goal` field,
  in Cockburn's goal-in-context form.
