import Comparison

/- Review supplement. No existence premise. A completion means a trace
   with the desired final bit. Quiet is the collection of passive bounds
   on the indicated prefix. -/
namespace Exclusion
open Window Window.Line
variable {R F : Type} [Line R]

structure Check (R F : Type) where
  a : R
  b : R
  faces : List F
  voltage : F → R → R
  limit : F → R
  quiet : R → Prop

variable (c : Check R F)
def Inside (u : R) :=
  ∀ t, Between c.a u t → ∀ f ∈ c.faces, c.voltage f t ≤ c.limit f

structure Tests (ok : Prop) : Prop where
  span : c.a ≤ c.b
  continuity : ∀ f ∈ c.faces, Crossings (c.voltage f)
  initial : ∀ f ∈ c.faces, c.voltage f c.a ≤ c.limit f
  passive : ∀ u, Between c.a c.b u → Inside c u → c.quiet u
  active : ∀ u, Between c.a c.b u → Inside c u → c.quiet u →
    (∀ f ∈ c.faces, c.voltage f u = c.limit f → False) ∧ (u = c.b → ¬ ok)

variable {c}
theorem excludes {ok : Prop} (h : Tests c ok) : ¬ ok := by
  have lines : Inside c c.b := by
    intro t ht f hf
    apply (total _ _).resolve_right
    intro hit
    obtain ⟨u,hu,⟨j,hj,eq⟩,good⟩ :=
      contact ht.1 h.continuity h.initial ⟨f,hf,hit⟩
    have time : Between c.a c.b u := ⟨hu.1,trans hu.2 ht.2⟩
    exact (h.active u time good (h.passive u time good)).1 j hj eq
  have time : Between c.a c.b c.b := ⟨h.span,refl _⟩
  exact (h.active c.b time lines (h.passive c.b time lines)).2 rfl

/-- At a specified allowed launch, no schedule supplies a trace reaching
    its target. This does not assert that any trace exists. -/
theorem noSuccess {Schedule Trace : Type}
    (runs good : Schedule → Trace → Prop)
    (check : Schedule → Trace → Check R F)
    (tests : ∀ s t, runs s t → Tests (check s t) (good s t)) :
    ¬ ∃ s t, runs s t ∧ good s t := by
  rintro ⟨s,t,ht,hg⟩
  exact excludes (tests s t ht) hg

#print axioms noSuccess
end Exclusion
