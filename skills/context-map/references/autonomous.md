# Autonomous mode -- no dialogue partner

**When this applies:** a document already states or implies how two
existing Bounded Contexts relate, and nobody is available to confirm the
classification. This mode runs elicitation mode's own judgement as a
decision instead of a question; it does not carry the elicitation
protocol's pacing (one pair, one question, wait for the answer) along --
that mechanic does not apply here.

**What stays exactly as in elicitation mode:**

- The precondition: at least two Bounded Contexts must already exist
  (`resource_list` on `arkddd:BoundedContext`). Fewer than two -> stop, write nothing, hand back pointing at
  `/arknet:bc-audit` -- inventing a context to complete a pair is exactly
  as wrong here as in elicitation mode.
- The evidence: `domainVision`, linked glossary terms, and the
  requirements/use cases that cross the pair -- never invented,
  regardless of how plausible a type looks without it.
- Direction: for the five asymmetric types (`CustomerSupplier`,
  `Conformist`, `AnticorruptionLayer`, `OpenHostService`,
  `PublishedLanguage`), `upstream` is still the side the other
  depends on, decided by `SKILL.md`'s direction test (whose model change
  the other has to absorb), never by data flow alone -- for
  `CustomerSupplier` that is the supplier, even where it plans around the
  customer's needs; for the three symmetric ones the relationship's
  upstream/downstream pair is still bookkeeping, never a real asymmetry
  to report.
- The write itself: an `arkres:Create` of an `arkddd:ContextRelationship`
  through `submit`, after checking the relationships already recorded for
  the pair in both directions -- `submit` refuses a second Create of the
  same (upstream, downstream, type) triple, and for a symmetric type
  (`Partnership`, `SharedKernel`, `SeparateWays`) also the same pair the
  other way round, and a refusal fails the whole document, so a document
  restating an existing relationship would lose every other write it
  carries. A relationship already recorded is reported as such, not
  written again.

**The one substitution:** the review mode's own four rules (see
`SKILL.md`) double as the *decision* test here, run before the write
instead of after it:

- Re-derivable (C1) -- name, from the two contexts' material, what makes
  this type fit rather than a neighbour, and which neighbour was ruled
  out.
- Direction (C2) -- for an asymmetric type, which side has to absorb the
  other's model changes (the downstream one); who hands data to whom does
  not answer this.
- Obligation (C3) -- does anything in the material already carry what the
  type commits the pair to (a translation layer, a jointly-owned model, a
  published, documented model)?
- Distinguishes the pair (C4) -- would the chosen type fit any pair that
  merely exchanges data, or does it say something specific about *this*
  one?

A "no" on C1 is not a reason to fall back to a default type (`Partnership`
is not a safe default): if no material lets you name a fit, do not write
the relationship at all -- report the pair as unresolved and name what
material is missing, the same way elicitation mode would surface an open
question rather than guess. Where C1 does clear, but C2's direction is
only weakly answered by the material, decide from the signal that bears on
the change question (whose model the other has to absorb) and mark it.
Data flow alone is not such a signal: where it is all the material
offers, or the material offers no direction signal at all, do not write
the edge -- report the pair as unresolved, naming the change question
nobody answered, exactly as for a "no" on C1.

## Marking an assumption

An `arkddd:ContextRelationship` carries no prose field -- unlike a requirement's
`rationale` or a term's `definition`, there is nowhere on the edge itself
to attach why a type was chosen. Do **not** work around this by writing the
reasoning into either context's `domainVision`: a relationship-to-another-
context statement there is exactly the "component description instead of
domain meaning" failure `/arknet:bc-audit`'s review mode (rule B6) already
flags, autonomous or not.

Instead, mark every autonomous classification in the run's own report back
to whoever invoked it -- one line per edge written, naming the type, for
an asymmetric type the direction together with what answers the change
question (whose model the other has to absorb -- data flow alone does
not), and the neighbour ruled out, in the same form as elsewhere:

> ASSUMPTION: OrderManagement / Billing recorded as
> `CustomerSupplier` (OrderManagement upstream) -- direction: Billing's
> use cases build on OrderManagement's order model and must follow when it
> changes, never the reverse; type: a requirement records Billing's needs
> (invoice-relevant order fields) as an input OrderManagement's planning
> commits to meeting, which rules out `Conformist` (a conformist downstream has no
> say in the upstream model), and no shared-ownership or translation-layer
> evidence points to `SharedKernel` or `AnticorruptionLayer`.

A run that writes relationships from a document and reports only
"the map is now filled in" has classified without a dialogue partner and
left no trace of why -- report the reasoning every time, not only when
asked.
