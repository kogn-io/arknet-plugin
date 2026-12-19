---
description: "Elicits DDD context-map relationships (Partnership, Shared Kernel, Customer-Supplier, Conformist, Anti-Corruption Layer, Open Host Service, Published Language, Separate Ways) between two already-existing Bounded Contexts, and records confirmed ones as arkddd:ContextRelationship resources via submit. Presents the relationship-type vocabulary and any already-recorded relationship as facts; the classification judgement stays with the user, same discipline as /arknet:bc-audit. Carries a second, write-free review mode that puts the elicitation's own question back to each recorded edge -- is the type re-derivable from the two contexts' material, does the direction match an asymmetric type, does anything carry the obligation the type implies -- plus the map-wide reading of how many distinct types are actually in use; the mode /arknet:store-review invokes for this resource type. A third mode, autonomous, runs that same classification test as a decision instead of a question, for a pair whose relationship arrives via a document with nobody to ask -- compact test and assumption-marking convention in `references/autonomous.md`. Trigger (also DE, since the user may phrase it in German): /arknet:context-map, 'map the bounded contexts', 'what's the relationship between these contexts', 'is this a shared kernel or a customer-supplier', 'record a context relationship', 'review the context map', 'is that really a shared kernel', 'classify this relationship, nobody to ask'; DE: 'erstelle die Context Map', 'welche Beziehung besteht zwischen diesen Kontexten', 'Context-Map-Beziehung erfassen', 'review die Context Map', 'klassifiziere das autonom, kein Rueckkanal'. NOT a greenfield 'which Bounded Contexts does your system need' interview -- requires at least two Bounded Contexts to already exist (resource_list on arkddd:BoundedContext); use /arknet:bc-audit first if the store holds fewer than two. NOT tactical design (Aggregate/Entity/ValueObject/DomainEvent) -- no tool surface for that yet."
---

# /arknet:context-map -- Bounded-Context Relationships

An **elicitation against an existing pair of contexts**, not a boundary-drawing
exercise. `/arknet:bc-audit` decides *where* the boundaries are; this skill
decides *how two already-drawn boundaries relate* -- upstream/downstream,
shared model, or no relationship at all. It never invents a Bounded Context
to fill a gap in the map; it only records relationships between contexts the
user already confirmed and recorded (`/arknet:bc-audit`).

Three modes. **Elicitation mode** (the default) works out the type for a
pair that has none recorded, and ends in a `submit` creating the
relationship. **Review
mode** takes the edges the store already holds and puts the elicitation's
own question back to each recorded answer, and writes nothing. **Autonomous
mode** runs elicitation mode's own judgement as a decision instead of a
question, for a pair whose relationship arrives via a document with nobody
to ask, and still ends in a `submit` -- see
`references/autonomous.md` for the compact version of the test and how the
resulting assumption gets marked. "Map these two contexts", "what's the
relationship" is the first; "review the context map", "is that really a
Shared Kernel", and any call from `/arknet:store-review` is the second; a
document stating or implying the relationship with nobody to confirm it is
the third.

## Precondition: at least two existing Bounded Contexts

Run `resource_list` on `arkddd:BoundedContext` first. Fewer than two
contexts means there is nothing to map yet -- stop and point the user at
`/arknet:bc-audit` (which also registers a second context that is already
agreed on and just needs recording) instead of inventing a context to
complete a pair.

## The tools

| Tool | Role |
|---|---|
| `resource_list` (`type` = `arkddd:BoundedContext`, `arkddd:ContextRelationship`) | Read every registered Bounded Context first -- the pool of pairs this skill can map -- and every recorded relationship. A relationship has no business code and no label: it is listed under its IRI (or the prefixed name of it), which is also the handle `resource_get`, an `arkres:Update` and an `arkres:Delete` take; the compact line does not show its contexts or type, so list relationships with `full: true`. |
| `resource_get` | Read a context in full, including its incoming edges -- every `ContextRelationship` naming it as `upstream` or `downstream` -- or a relationship in full (its `upstream`, `downstream` and `relationshipType`), before proposing a new one. Takes up to 50 handles per call. |
| `describe arkddd:ContextRelationship` | The relationship's fields and the runnable example document. Read it before the first write of a run. |
| `submit` | The one write path. An `arkres:Create` of an `arkddd:ContextRelationship` with `arkddd:upstream`, `arkddd:downstream` (contexts named by code, `<BC-2>`) and `arkddd:relationshipType` records a confirmed relationship -- the store never judges which type applies. **An exact duplicate is refused:** a Create -- or an Update of type or direction -- that would leave two relationships with the same (upstream, downstream, relationshipType) triple rejects the whole document, and the rejection names the relationship already holding that triple. For a symmetric type (`Partnership`, `SharedKernel`, `SeparateWays`) the pair is unordered: `BC-2` -> `BC-1` is refused as a duplicate of a recorded `BC-1` -> `BC-2` of the same type, and the rejection names the recorded one with upstream and downstream swapped; for the five asymmetric types the reverse direction is a distinct relationship and passes. Step 2 below checks the recorded relationships of the pair in both directions before every write, so an existing one is surfaced and corrected instead of run into a refusal. Two different types between the same pair are two distinct relationships by design. A recorded relationship whose type or direction turns out wrong is corrected by an `arkres:Update` on that relationship resource (named by its IRI), setting `arkddd:relationshipType`, `arkddd:upstream` or `arkddd:downstream` -- none of them is immutable, so the resource keeps its IRI and `resource_history` shows the old and the new classification as two versions of it; a Delete plus a Create would start an unrelated resource and lose that history. An `arkres:Delete` of a relationship resource is only for a relationship that should not exist at all. Pass `actor` only when the user has named an actor code in this session -- never guess one, never ask for one. |
| `impact_analysis` | Optional context on either Bounded Context before or after linking -- what already references it -- but this tool does not itself propagate through the relationship just created; treat any ripple reasoning about the relationship as yours, not the tool's. |

The eight `arkddd:relationshipType` values: `arkddd:Partnership`,
`arkddd:SharedKernel`, `arkddd:CustomerSupplier`, `arkddd:Conformist`,
`arkddd:AnticorruptionLayer`, `arkddd:OpenHostService`,
`arkddd:PublishedLanguage`, `arkddd:SeparateWays` -- the classic
context-map vocabulary (Evans/Vernon). Presenting this list, and any
relationship already recorded for the pair, is as far as the
tools go; which value fits is a judgement call for the user, not something
any tool infers.

## Protocol

1. **Read the map.** `resource_list` on `arkddd:BoundedContext` for the
   full set of contexts. If the user
   named two contexts already, confirm both exist and pull their `BC-n` codes; if
   they named only a domain area, ask which two contexts they mean rather
   than guessing from a name fragment.
2. **Check what's already recorded.** `resource_get` on both contexts
   (their incoming edges list every relationship naming them), or
   `resource_list` on `arkddd:ContextRelationship` with `full: true` (at
   most 50 per call; follow the `offset` the answer names), before proposing anything new -- and again right before writing.
   `submit` refuses an exact duplicate (same upstream, downstream and
   type) and, for a symmetric type, the same pair the other way round,
   and a refusal fails the whole document -- this check is what turns a
   repeat into a question for the user. Read both directions of the pair:
   a `Partnership`, `SharedKernel` or `SeparateWays` already recorded
   with the two contexts the other way round is the same relationship.
   If a relationship already exists between this pair (in either
   direction), surface it and ask whether the user wants to record an
   *additional* edge (rare -- e.g. two contexts holding both a Shared Kernel and a separate Open Host Service
   for a different concern) or whether this is actually a correction to the
   existing one -- a correction is an `arkres:Update` of that relationship
   resource (type or direction), which keeps its IRI and history, not a
   Delete plus a Create.
3. **Elicit the relationship, one pair at a time.** Give your own read
   first, grounded in what the two contexts' `domainVision` and glossary
   terms actually say (never invented) -- e.g. "X calls Y's API and adapts
   its own model to whatever Y returns, which reads as Conformist to me
   because X has no leverage over Y's model" -- then ask the user to
   confirm, correct, or reject. One pair, one question, wait for the
   answer -- same pacing discipline as `/arknet:req-interview` and
   `/arknet:bc-audit`.
4. **Resolve direction, but only where the type has one.**
   `CustomerSupplier`, `Conformist`, `AnticorruptionLayer`,
   `OpenHostService`, and `PublishedLanguage` are asymmetric, so
   confirm which side is which before writing, using the
   direction test below. `Partnership`, `SharedKernel`, and `SeparateWays`
   are symmetric in DDD terms; the relationship still requires an
   `upstream`/`downstream` pair for these, so say so plainly to
   the user ("the store needs an order for bookkeeping, but neither side
   leads here") rather than implying a real asymmetry that isn't there.
5. **On confirmation, write it in.** One `submit` document with an
   `arkres:Create` of the relationship carrying the confirmed type and
   direction (shape from `describe arkddd:ContextRelationship`). Report
   back the resulting relationship in plain language (e.g. "recorded:
   OrderManagement is upstream of Billing via Open Host Service"), not the
   raw document.

## Direction test: which side is upstream

`upstream` is the context whose model the other one depends on:
when it changes its model, the downstream context has to absorb the
change, and the reverse does not hold. `downstream` is the one that
depends -- its success hangs on what upstream does. This one definition
holds for all five asymmetric types; what differs between them is how
much leverage downstream has over upstream:

| Type | Upstream | Downstream's leverage over upstream's model |
|---|---|---|
| `CustomerSupplier` | the supplier | Real but negotiated: the customer's needs enter upstream's planning and priorities, and upstream commits to meeting them. Upstream adapting its plans *to* downstream is what makes this type -- it does not reverse the direction. |
| `Conformist` | the context whose model is adopted | None: downstream takes the model as is. |
| `AnticorruptionLayer` | the context whose model is translated | None it relies on: downstream protects its own model with a translation layer. |
| `OpenHostService` | the context offering the protocol | Only as one of many consumers of a protocol upstream defines. |
| `PublishedLanguage` | the context whose model is expressed in the published language | Only as one of many readers: downstream reads a documented language it does not shape. Where the language is an external standard neither context owns, upstream is the side that translates its own model into the language, downstream the side that reads it. |

Ask the change question, not the flow question: "if A changes how it
models this, does B have to change? And the other way round?" The side
that does not have to follow is upstream. "Follow" means a context
changing its own *model* -- its terms, rules and structure. Adjusting plans,
priorities or deadlines to the other side is not following in this
sense, and neither is a supplier extending its own model because the
customer asked for it -- that negotiated extension is the supplier still
setting the model, now with the customer's needs in it, and it is exactly
what `CustomerSupplier` describes. A supplier that schedules around its
customer's order deadline, or adds a field the customer requested, still
sets the model the customer works with. Who hands data to whom, who
calls whom, and whose deadline comes first are *not* direction evidence
on their own -- data can flow either way along an upstream/downstream
edge (a downstream context pushing commands to upstream through an
interface upstream defines), so a direction justified by data flow alone is
unfounded. Use flow only as a lead for the change question, never as its
answer.

Where the answer is "B has to follow A, but A plans around or extends
its model for what B needs", that is `CustomerSupplier` with A upstream.
Where A has to follow B, B is upstream, whatever the data flow says.
Where both have to follow each other, the pair is not asymmetric -- look
at `SharedKernel` (a jointly owned model part) or `Partnership` instead
of picking a direction. Where neither has to follow, but the two
coordinate their changes and succeed or fail together, that is
`Partnership` too -- not a `CustomerSupplier` with an arbitrary
direction. Where neither has to follow and neither depends on the other
at all, that is `SeparateWays`, or no edge. Never record an edge
whose stated justification contradicts this definition (e.g. "upstream
here only means 'supplies to'") -- either the justification or the
direction is wrong, and the mismatch is a question for the user.

## Review mode: the edges the store already holds

Elicitation asks which type fits. Review asks whether the type recorded
*does* fit -- the same question, put to an answer already given. The
evidence is the same material elicitation works from and nothing else: the
two contexts' `domainVision`, their linked glossary terms, and the
requirements and use cases that cross the pair. A type that cannot be
re-derived from that material is a finding, whatever conversation produced
it originally.

Read `resource_list` on `arkddd:ContextRelationship` (`full: true`; at most
50 per call -- follow the `offset` the answer names until nothing is left
out) for every recorded relationship and `resource_list` on
`arkddd:BoundedContext` for the contexts, then `resource_get` on each
context in a pair whose relationship you are testing, plus `resource_list`
on `skos:Concept`, `arkreq:Requirement` and `arkreq:UseCase` (`full:
true`) as the material -- a use case that crosses the pair usually shows it
in a step rather than in its goal line, and the compact listing shows no
steps.

Four rules. The review table has one row per recorded relationship -- not
per context pair: two edges between the same pair are two rows -- and one
column per rule. The table below defines the rules, it is not the output.

| # | Rule | A finding reads |
|---|---|---|
| C1 | **The type is re-derivable.** Can you name, from the two contexts' domain visions and terms, what makes *this* type fit rather than a neighbouring one? Say which neighbour you ruled out and why. | The type cannot be grounded in the material -- report which type the material *does* suggest, as an observation, not as a correction to apply. A cell reading `ok` with no ruled-out neighbour behind it is not evidence the rule ran. |
| C2 | **Direction matches the type.** For the five asymmetric types (`CustomerSupplier`, `Conformist`, `AnticorruptionLayer`, `OpenHostService`, `PublishedLanguage`): is `upstream` genuinely the context the other depends on, by the direction test above (whose model change does the other have to absorb)? A direction whose only grounding is data flow fails the rule. | Direction reversed -- the map then reads the power relationship backwards, which is the one thing a context map exists to show. Or direction unfounded: nothing in the material answers the change question, only data flow does -- report it as unresolved, not as reversed, since the recorded side may still turn out right. For the three symmetric types the cell states that the order is bookkeeping and stops there; a reversal is not a finding for them. |
| C3 | **The type carries its own obligation.** Each type implies work: `AnticorruptionLayer` an actual translation layer, `SharedKernel` a jointly-owned model and the coordination it takes, `PublishedLanguage` a published, documented model the downstream reads. Does anything in the store carry that obligation? | The type is recorded but nothing in the store backs what it commits the project to -- an aspiration filed as a fact. |
| C4 | **Not a restatement of "they talk to each other".** Does the recorded type distinguish this pair from any other pair, or would it fit every pair equally? | A type chosen because two contexts exchange data at all, rather than because of how their models relate. Usually shows up with the corpus-wide finding below. |

Two findings only exist across the whole map -- report them separately,
outside the table:

- **Type uniformity.** Count the distinct `relationshipType` values in use.
  Every edge carrying the same type is the map's characteristic failure: a
  map that says the same thing everywhere distinguishes nothing, and the
  type was most likely picked once and repeated. Report the count as the
  fact it is (`13 edges, 1 distinct type`), then the reading. A small store
  where two edges share a type is not that finding -- do not inflate it.
- **Justification uniformity.** Where the same reasoning was given for
  every edge, the reasoning was not made per pair. This is visible even
  where the types differ.

An unrelated context -- one no edge touches at all -- is
`/arknet:bc-audit`'s B2, not a row here: this mode reviews edges that
exist, and B2 covers the ones that do not.

Review mode **writes nothing** -- no `submit` of any kind, not even to
reverse a direction C2 shows is backwards. Correcting a relationship is
elicitation mode's `arkres:Update` of that relationship, on the user's
decision, in a later turn.

## Autonomous mode: no dialogue partner

Same precondition, same evidence, same tools as elicitation mode -- only
the pacing is gone, because there is nobody to pace with. Run review
mode's four rules (C1-C4, see above) as the decision test before writing
instead of after: a type that cannot be re-derived from the two contexts'
material (C1) is not written at all, never defaulted to `Partnership` to
have something on record; the same holds for direction -- where the
material answers the change question (C2) only weakly, the direction is
decided from that signal and marked, but where data flow is the only
signal, or there is none at all, the edge is not written and the pair is
reported as unresolved.

An `arkddd:ContextRelationship` carries no prose field, so the assumption behind a type
choice cannot live on the edge itself -- and it does not belong in either
context's `domainVision` either, which is exactly the component-description
failure `/arknet:bc-audit`'s review mode (rule B6) already rules out for
that field. It is marked instead in the run's own report back to whoever
invoked it, one line per edge, naming the type, the direction with the
answer to the change question behind it (never data flow alone), and the
neighbour ruled out. See `references/autonomous.md` for the compact test
and the marking form.

## Scope boundary

- **No tactical design.** Aggregate, Entity, Value Object, Domain Event --
  none of it belongs here, and none of it has a tool surface yet.
- **No boundary-drawing.** If the user wants to discuss whether two
  contexts should exist at all, or where a boundary should sit, that is
  `/arknet:bc-audit`'s job -- this skill only maps relationships between
  contexts that already exist.
