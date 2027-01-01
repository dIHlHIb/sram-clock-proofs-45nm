import Comparison
namespace Charge
open Window Window.Line

/- The two signs of each dynamic wire are distinct elements of I.
   All values here are for the actual fixed shunts. -/
variable {I R : Type} [Line R]
structure Band (I R : Type) where
  ids : List I
  a : R
  b : R
  x : I → R → R
  q : I → R → R
  guard : I → R
  peak : I → R
  cut : I → R
  seed : I → R
  finish : I → R
  exit : I → R
  cost : I → R → R → R

variable (s : Band I R)
def Safe (t : R) :=
  ∀ i ∈ s.ids, s.x i t ≤ s.guard i ∧ s.q i t ≤ s.peak i
def Stay (t : R) := ∀ u, Between s.a t u → Safe s u

/-- cut is the charge ceiling on the part under the voltage cut.
    For a full-rate step it can be chosen below all the charges.
    cost is the signed rate ceiling times the actual duration. -/
structure Tests : Prop where
  order : s.a ≤ s.b
  regularV : ∀ i ∈ s.ids, Crossings (s.x i)
  regularQ : ∀ i ∈ s.ids, Crossings (s.q i)
  start : ∀ i ∈ s.ids, s.x i s.a ≤ s.guard i ∧ s.q i s.a ≤ s.seed i ∧
    s.seed i ≤ s.peak i
  wall : ∀ t, Between s.a s.b t → Safe s t → ∀ i ∈ s.ids,
    s.x i t = s.guard i → False
  project : ∀ i ∈ s.ids, Safe s s.b → s.q i s.b ≤ s.finish i → s.x i s.b ≤ s.exit i
  flow : ∀ i ∈ s.ids, ∀ t, Between s.a s.b t → Stay s t →
    ∀ u, Between s.a t u → (∀ v, Between u t v → s.cut i ≤ s.q i v) →
    s.q i t ≤ s.q i u + s.cost i u t
  prefixBound : ∀ i ∈ s.ids, ∀ t, Between s.a s.b t →
    (¬ s.peak i ≤ s.cut i) ∧ (¬ s.peak i ≤ s.seed i + s.cost i s.a t) ∧
    ∀ u, Between s.a t u → ¬ s.peak i ≤ s.cut i + s.cost i u t
  exitBound : ∀ i ∈ s.ids, s.cut i ≤ s.finish i ∧
    s.seed i + s.cost i s.a s.b ≤ s.finish i ∧
    ∀ u, Between s.a s.b u → s.cut i + s.cost i u s.b ≤ s.finish i

variable {s}
theorem suffix (h : Tests s) {i : I} (hi : i ∈ s.ids) {t : R} (ht : Between s.a s.b t)
    (good : Stay s t) : s.q i t ≤ s.cut i ∨ s.q i t ≤ s.seed i + s.cost i s.a t ∨
    ∃ u, Between s.a t u ∧ s.q i t ≤ s.cut i + s.cost i u t := by
  rcases total (s.q i t) (s.cut i) with lt | ge
  · exact .inl lt
  right
  by_cases e : ∃ v, Between s.a t v ∧ s.q i v ≤ s.cut i
  · obtain ⟨v,hv,low⟩ := e
    obtain ⟨u,hu,eq,active⟩ := (h.regularQ i hi).last hv.2 low ge
    have time : Between s.a t u := ⟨trans hv.1 hu.1,hu.2⟩
    have gain := h.flow i hi t ht good u time active
    rw [eq] at gain
    exact .inr ⟨u,time,gain⟩
  · have active (v) (hv : Between s.a t v) : s.cut i ≤ s.q i v :=
      (total _ _).resolve_right (fun l => e ⟨v,hv,l⟩)
    exact .inl (trans (h.flow i hi t ht good _ ⟨refl _,ht.1⟩ active)
      (mono (h.start i hi).2.1 (refl _)))

theorem joint (h : Tests s) : Stay s s.b := by
  let fs := s.ids.map (Sum.inl (β := I)) ++ s.ids.map (Sum.inr (α := I))
  let y : I ⊕ I → R → R := Sum.elim s.x s.q
  let g : I ⊕ I → R := Sum.elim s.guard s.peak
  have left (i : I) : Sum.inl i ∈ fs ↔ i ∈ s.ids := by simp [fs]
  have right (i : I) : Sum.inr i ∈ fs ↔ i ∈ s.ids := by simp [fs]
  have cv : ∀ k ∈ fs, Crossings (y k) := by
    intro k hk
    cases k with
    | inl i => exact h.regularV i ((left i).mp hk)
    | inr i => exact h.regularQ i ((right i).mp hk)
  have init : ∀ k ∈ fs, y k s.a ≤ g k := by
    intro k hk
    cases k with
    | inl i => exact (h.start i ((left i).mp hk)).1
    | inr i =>
      have r := h.start i ((right i).mp hk)
      exact trans r.2.1 r.2.2
  intro t ht
  have no : ¬ ∃ k ∈ fs, g k ≤ y k t := by
    intro bad
    obtain ⟨u,hu,⟨k,hk,eq⟩,all⟩ := contact ht.1 cv init bad
    have ok : Stay s u := fun v hv i hi =>
      ⟨all v hv (.inl i) ((left i).mpr hi),all v hv (.inr i) ((right i).mpr hi)⟩
    have tm : Between s.a s.b u := ⟨hu.1,trans hu.2 ht.2⟩
    cases k with
    | inl i => exact h.wall _ tm (ok u ⟨hu.1,refl _⟩) i ((left i).mp hk) eq
    | inr i =>
      have hi := (right i).mp hk
      have hit : s.peak i ≤ s.q i u := by
        change s.q i u = s.peak i at eq
        rw [eq]
        exact refl _
      obtain ⟨small,full,tail⟩ := h.prefixBound i hi u tm
      rcases suffix h hi tm ok with l|b|⟨v,hv,r⟩
      · exact small (trans hit l)
      · exact full (trans hit b)
      · exact tail v hv (trans hit r)
  have bound (k) (hk : k ∈ fs) : y k t ≤ g k :=
    (total _ _).resolve_right (fun bad => no ⟨k,hk,bad⟩)
  intro i hi
  exact ⟨bound (.inl i) ((left i).mpr hi),bound (.inr i) ((right i).mpr hi)⟩

theorem step (h : Tests s) : Stay s s.b ∧
    ∀ i ∈ s.ids, s.q i s.b ≤ s.finish i ∧ s.x i s.b ≤ s.exit i := by
  have good := joint h
  have tm : Between s.a s.b s.b := ⟨h.order,refl _⟩
  refine ⟨good,?_⟩
  intro i hi
  have budget : s.q i s.b ≤ s.finish i := by
    obtain ⟨small,full,tail⟩ := h.exitBound i hi
    rcases suffix h hi tm good with l|b|⟨v,hv,r⟩
    · exact trans l small
    · exact trans b full
    · exact trans r (tail v hv)
  exact ⟨budget,h.project i hi (good _ tm) budget⟩

#print axioms step
end Charge
