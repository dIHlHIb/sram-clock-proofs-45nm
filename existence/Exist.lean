import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Analysis.BoundedVariation
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Module.Convex
import Mathlib.Tactic.Linarith
/-!
# Finite-time existence by directed finite Euler grids

No mesh estimates: the grid eventually contains any *fixed* pair of times.
Convex tests on its chords survive a pointwise cluster limit. We obtain
both the continuous Peano theorem and a closed convex inclusion version.
-/
noncomputable section
open Set Filter Metric
open scoped Topology NNReal

namespace Circuit
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
variable {T : ℝ} {x₀ : E} {g : ℝ → E → E} {K : ℝ≥0}

/-- Every chord of the grid passes every convex test satisfied by
all velocities at left endpoints of its constituent steps. -/
private def Grid (g : ℝ → E → E) (s : Finset ℝ) (u : ℝ → E) : Prop :=
  ∀ a ∈ s, ∀ b ∈ s, a < b → ∀ D : Set E, Convex ℝ D →
    (∀ t ∈ s, a ≤ t → t < b → g t (u t) ∈ D) → slope u a b ∈ D

private lemma appendGrid {s : Finset ℝ} {u : ℝ → E} {b c : ℝ}
    (h : Grid g s u) (hb : b ∈ s) (hm : ∀ t ∈ s, t ≤ b) (hbc : b < c) :
    ∃ v, Grid g (insert c s) v ∧ ∀ t ∈ s, v t = u t := by
  classical
  let v := Function.update u c ((c - b) • g b (u b) + u b)
  have eq : ∀ t ∈ s, v t = u t :=
    fun t ht => Function.update_of_ne ((hm t ht).trans_lt hbc).ne _ _
  have step : slope v b c = g b (v b) := by
    rw [slope_def_module, eq b hb, show v c = _ from Function.update_self _ _ _,
      add_sub_cancel_right, inv_smul_smul₀ (sub_ne_zero.mpr hbc.ne')]
  refine ⟨v, ?_, eq⟩
  intro a ha d hd had D hD test
  have hdle : d ≤ c := by
    rcases Finset.mem_insert.mp hd with rfl | hd
    · exact le_rfl
    · exact (hm d hd).trans hbc.le
  have ha' := (Finset.mem_insert.mp ha).resolve_left (had.trans_le hdle).ne
  have old (e : ℝ) (he : e ∈ s) (hae : a < e) (hed : e ≤ d) : slope v a e ∈ D := by
    have aux := h a ha' e he hae D hD (by
      intro t ht hat hte
      rw [← eq t ht]
      exact test t (Finset.mem_insert_of_mem ht) hat (hte.trans_le hed))
    simpa only [slope_def_module, eq e he, eq a ha'] using aux
  rcases Finset.mem_insert.mp hd with rfl | hd
  · have last : slope v b d ∈ D := step ▸ test b (Finset.mem_insert_of_mem hb) (hm a ha') hbc
    rcases (hm a ha').eq_or_lt with rfl | hab
    · exact last
    rw [← sub_div_sub_smul_slope_add_sub_div_sub_smul_slope v a b d]
    exact hD (old b hb hab hbc.le) last
      (div_nonneg (sub_nonneg.mpr hab.le) (sub_nonneg.mpr had.le))
      (div_nonneg (sub_nonneg.mpr hbc.le) (sub_nonneg.mpr had.le))
      (by rw [← add_div, sub_add_sub_cancel', div_self (sub_ne_zero.mpr had.ne')])
  · exact old d hd had le_rfl

private lemma makeGrid (g : ℝ → E → E) (x₀ : E) (s : Finset ℝ)
    (hs : ∀ t ∈ s, 0 < t) : ∃ u, Grid g (insert 0 s) u ∧ u 0 = x₀ := by
  classical
  induction s using Finset.induction_on_max with
  | h0 =>
    refine ⟨fun _ => x₀, ?_, rfl⟩
    intro a ha b hb hab
    simp at ha hb
    exact (hab.ne (ha.trans hb.symm)).elim
  | step c s hc ih =>
    obtain ⟨u, hu, h0⟩ := ih fun t ht => hs t (Finset.mem_insert_of_mem ht)
    have hn := Finset.insert_nonempty (0 : ℝ) s
    have hmax := Finset.max'_mem _ hn
    have hlt : (insert 0 s : Finset ℝ).max' hn < c := by
      rcases Finset.mem_insert.mp hmax with he | he
      · rw [he]
        exact hs c (Finset.mem_insert_self _ _)
      · exact hc _ he
    obtain ⟨v, hv, heq⟩ := appendGrid hu hmax (fun t ht => Finset.le_max' _ t ht) hlt
    rw [Finset.insert_comm] at hv
    exact ⟨v, hv, (heq 0 (Finset.mem_insert_self _ _)).trans h0⟩

private def times (T : ℝ) (s : Finset ℝ) := insert 0 (s.filter (· ∈ Ioc 0 T))

private lemma inside (hT : 0 ≤ T) {s : Finset ℝ} {t : ℝ} (ht : t ∈ times T s) :
    t ∈ Icc 0 T := by
  rcases Finset.mem_insert.mp ht with rfl | h
  · exact ⟨le_rfl, hT⟩
  exact Ioc_subset_Icc_self (Finset.mem_filter.mp h).2

private lemma eventuallyTime {t : ℝ} (ht : t ∈ Icc 0 T) :
    ∀ᶠ s : Finset ℝ in atTop, t ∈ times T s := by
  filter_upwards [eventually_ge_atTop ({t} : Finset ℝ)] with s hs
  rcases ht.1.eq_or_lt with he | he
  · exact Finset.mem_insert.mpr (.inl he.symm)
  exact Finset.mem_insert_of_mem (Finset.mem_filter.mpr
    ⟨hs (Finset.mem_singleton_self _), he, ht.2⟩)

private lemma gridLip (hT : 0 ≤ T) (hg : ∀ t ∈ Icc 0 T, ∀ x, ‖g t x‖ ≤ K)
    {s : Finset ℝ} {u : ℝ → E} (hu : Grid g (times T s) u)
    {a b : ℝ} (ha : a ∈ times T s) (hb : b ∈ times T s) :
    dist (u a) (u b) ≤ K * dist a b := by
  wlog h : b < a generalizing a b
  · rcases (not_lt.mp h).eq_or_lt with he | he
    · simp [he]
    rw [dist_comm, dist_comm a]
    exact this hb ha he
  have hsl := hu b hb a ha h _ (convex_closedBall 0 K) fun t ht _ _ =>
    mem_closedBall.mpr (by rw [dist_zero_right]; exact hg _ (inside hT ht) _)
  rw [mem_closedBall, dist_zero_right] at hsl
  rw [dist_eq_norm_sub, ← (show (a - b) • slope u b a = u a - u b from sub_smul_slope u b a), norm_smul, dist_eq_norm_sub, mul_comm (K : ℝ)]
  exact mul_le_mul_of_nonneg_left hsl (norm_nonneg _)

private lemma boundedGrid (hT : 0 ≤ T) (hg : ∀ t ∈ Icc 0 T, ∀ x, ‖g t x‖ ≤ K)
    (x₀ : E) (s : Finset ℝ) :
    ∃ u, Grid g (times T s) u ∧ u 0 = x₀ ∧ ∀ t, u t ∈ closedBall x₀ (K * T) := by
  classical
  obtain ⟨u, hu, h0⟩ := makeGrid g x₀ (s.filter (· ∈ Ioc 0 T)) fun _ ht =>
    (Finset.mem_filter.mp ht).2.1
  let v := fun t => if t ∈ times T s then u t else x₀
  have eq (t) (ht : t ∈ times T s) : v t = u t := if_pos ht
  have hz : (0 : ℝ) ∈ times T s := Finset.mem_insert_self _ _
  refine ⟨v, ?_, (eq 0 hz).trans h0, ?_⟩
  · intro a ha b hb hab D hD test
    have aux := hu a ha b hb hab D hD (by
      intro t ht h1 h2
      rw [← eq t ht]
      exact test t ht h1 h2)
    simpa only [slope_def_module, eq a ha, eq b hb] using aux
  · intro t
    by_cases ht : t ∈ times T s
    · rw [eq t ht, mem_closedBall, ← h0]
      have h := inside hT ht
      refine (gridLip hT hg hu ht hz).trans (mul_le_mul_of_nonneg_left ?_ K.coe_nonneg)
      rw [dist_zero_right, Real.norm_of_nonneg h.1]
      exact h.2
    · rw [show v t = x₀ from if_neg ht]
      exact mem_closedBall_self (mul_nonneg K.coe_nonneg hT)

/-- The limit obeys every closed convex constraint on velocities valid
near the given space-time point, on all sufficiently short chords. -/
def Chords (g : ℝ → E → E) (T : ℝ) (u : ℝ → E) : Prop :=
  ∀ t ∈ Icc 0 T, ∀ D : Set E, IsClosed D → Convex ℝ D →
    (∃ r > 0, ∀ s ∈ Icc 0 T, dist s t < r → ∀ y, dist y (u t) < r → g s y ∈ D) →
    ∀ᶠ s in 𝓝[Icc 0 T \ {t}] t, slope u t s ∈ D

private lemma gridTest {s : Finset ℝ} {u : ℝ → E} (hu : Grid g s u)
    {a b : ℝ} (ha : a ∈ s) (hb : b ∈ s) (hne : a ≠ b)
    {D : Set E} (hD : Convex ℝ D)
    (test : ∀ t ∈ s, dist t a ≤ dist b a → g t (u t) ∈ D) :
    slope u a b ∈ D := by
  rcases lt_or_gt_of_ne hne with h | h
  · apply hu a ha b hb h D hD
    intro t ht h1 h2
    apply test t ht
    rw [Real.dist_eq, Real.dist_eq, abs_of_nonneg (sub_nonneg.mpr h1),
      abs_of_nonneg (sub_nonneg.mpr h.le)]
    exact sub_le_sub_right h2.le _
  rw [slope_comm]
  apply hu b hb a ha h D hD
  intro t ht h1 h2
  apply test t ht
  rw [Real.dist_eq, Real.dist_eq, abs_of_nonpos (sub_nonpos.mpr h2.le),
    abs_of_nonpos (sub_nonpos.mpr h.le)]
  exact neg_le_neg (sub_le_sub_right h1 _)

variable [FiniteDimensional ℝ E]

/-- Existence of a Lipschitz curve obeying all local closed convex tests.
The sampled vector field need only be bounded. -/
theorem eulerLimit (hT : 0 ≤ T) (hg : ∀ t ∈ Icc 0 T, ∀ x, ‖g t x‖ ≤ K) (x₀ : E) :
    ∃ u, u 0 = x₀ ∧ LipschitzOnWith K u (Icc 0 T) ∧ Chords g T u := by
  classical
  choose u hu h0 hball using boundedGrid hT hg x₀
  have compact : IsCompact {v : ℝ → E | ∀ t, v t ∈ closedBall x₀ (K * T)} :=
    isCompact_pi_infinite fun _ => isCompact_closedBall _ _
  obtain ⟨x, _, hx⟩ := compact.exists_mapClusterPt (u := u) (f := atTop)
    (le_principal_iff.mpr (mem_map.mpr (Eventually.of_forall hball)))
  let l := comap u (𝓝 x) ⊓ (atTop : Filter (Finset ℝ))
  haveI : l.NeBot := neBot_inf_comap_iff_map'.mpr hx
  have lim := tendsto_pi_nhds.mp (show Tendsto u l (𝓝 x) from
    tendsto_comap.mono_left inf_le_left)
  have hit {t : ℝ} (ht : t ∈ Icc 0 T) : ∀ᶠ s in l, t ∈ times T s :=
    (eventuallyTime ht).filter_mono inf_le_right
  refine ⟨x, tendsto_nhds_unique (lim 0) (tendsto_const_nhds.congr (
      fun s => (h0 s).symm)), LipschitzOnWith.of_dist_le_mul ?_, ?_⟩
  · intro a ha b hb
    apply le_of_tendsto ((lim a).dist (lim b))
    filter_upwards [hit ha, hit hb] with s sa sb
    exact gridLip hT hg (hu s) sa sb
  intro a ha D hclosed hconv test
  obtain ⟨r, hr, test⟩ := test
  let δ := r / 2 / ((K : ℝ) + 1)
  have hK := K.coe_nonneg
  have hd : 0 < δ := div_pos (half_pos hr) (by linarith)
  have he : ((K : ℝ) + 1) * δ = r / 2 :=
    mul_div_cancel₀ _ (by linarith : (K : ℝ) + 1 ≠ 0)
  apply Metric.mem_nhdsWithin_iff.mpr
  refine ⟨δ, hd, ?_⟩
  rintro b ⟨hb, hbt, hba⟩
  have hdist : dist b a < δ := hb
  have hsmall : (K : ℝ) * dist b a + dist b a < r / 2 := by
    rw [← he, ← add_one_mul]
    exact mul_lt_mul_of_pos_left hdist (by linarith)
  have hn := mul_nonneg hK (dist_nonneg (x := b) (y := a))
  change slope x a b ∈ D
  rw [slope_def_module]
  apply hclosed.mem_of_tendsto ((lim b).sub (lim a) |>.const_smul ((b-a)⁻¹))
  filter_upwards [hit ha, hit hbt, Metric.tendsto_nhds.mp (lim a) (r/2) (half_pos hr)]
    with s sa sb near
  rw [← slope_def_module]
  apply gridTest (hu s) sa sb (Ne.symm hba) hconv
  intro t ht hta
  apply test t (inside hT ht) (by linarith)
  refine (dist_triangle _ (u s a) _).trans_lt ?_
  have hstep := (gridLip hT hg (hu s) ht sa).trans (mul_le_mul_of_nonneg_left hta hK)
  linarith [dist_nonneg (x := b) (y := a)]

open MeasureTheory
open scoped Pointwise

/-- Upper semicontinuity in space and time at all states of this time slice. -/
def Upper (F : ℝ → E → Set E) (T t : ℝ) : Prop :=
  ∀ x, ∀ ε : ℝ, 0 < ε → ∃ r > 0, ∀ s ∈ Icc 0 T, dist s t < r → ∀ y,
    dist y x < r → F s y ⊆ F t x + closedBall 0 ε

/-- Differential inclusions. Discontinuities in time are allowed on a null
set. Values at exceptional times still need a bounded choice. -/
theorem inclusion (F : ℝ → E → Set E) (x₀ : E) (hT : 0 ≤ T)
    (hne : ∀ t ∈ Icc 0 T, ∀ x, ∃ v ∈ F t x, ‖v‖ ≤ K)
    (hreg : ∀ᵐ t : ℝ, t ∈ Ioo 0 T →
      Upper F T t ∧ ∀ x, IsCompact (F t x) ∧ Convex ℝ (F t x)) :
    ∃ u, u 0 = x₀ ∧ LipschitzOnWith K u (Icc 0 T) ∧
      ∀ᵐ t : ℝ, t ∈ Ioo 0 T → ∃ v ∈ F t (u t), HasDerivAt u v t := by
  classical
  have pick (t : ℝ) (x : E) : ∃ v, t ∈ Icc 0 T → v ∈ F t x ∧ ‖v‖ ≤ K := by
    by_cases ht : t ∈ Icc 0 T
    · obtain ⟨v,hv⟩ := hne t ht x
      exact ⟨v, fun _ => hv⟩
    exact ⟨0, fun h => False.elim (ht h)⟩
  choose g hg using pick
  obtain ⟨u, hu, lip, chord⟩ := eulerLimit hT
    (g := g) (K := K) (fun t ht x => (hg t x ht).2) x₀
  refine ⟨u, hu, lip, ?_⟩
  filter_upwards [lip.ae_differentiableWithinAt_of_mem_real, hreg] with t hd hr ht
  obtain ⟨up, hc⟩ := hr ht
  obtain ⟨compact, conv⟩ := hc (u t)
  have hti : t ∈ Icc 0 T := Ioo_subset_Icc_self ht
  have hdt := (hd hti).hasDerivWithinAt
  refine ⟨_, ?_, hdt.hasDerivAt (Icc_mem_nhds ht.1 ht.2)⟩
  haveI : (𝓝[Icc 0 T \ {t}] t).NeBot := by
    rw [diff_eq, nhdsWithin_inter_of_mem (mem_nhdsWithin_of_mem_nhds (Icc_mem_nhds ht.1 ht.2))]
    infer_instance
  rw [← compact.isClosed.closure_eq, Metric.mem_closure_iff]
  intro ε he
  have aux := chord t hti _
    (compact.add (isCompact_closedBall 0 (ε/2))).isClosed (conv.add (convex_closedBall _ _)) (by
      obtain ⟨r, hr, h⟩ := up (u t) (ε/2) (half_pos he)
      exact ⟨r, hr, fun s hs hst y hy => h s hs hst y hy (hg s y hs).1⟩)
  obtain ⟨w, hw, z, hz, eq⟩ := Set.mem_add.mp
    ((compact.add (isCompact_closedBall 0 (ε/2))).isClosed.mem_of_tendsto
      (hasDerivWithinAt_iff_tendsto_slope.mp hdt) aux)
  refine ⟨w, hw, ?_⟩
  rw [← eq, dist_eq_norm_sub, add_sub_cancel_left]
  rw [mem_closedBall, dist_zero_right] at hz
  exact hz.trans_lt (half_lt_self he)

omit [NormedSpace ℝ E] [FiniteDimensional ℝ E] in
/-- First exit argument for any continuous path. -/
theorem stay {D : Set E} {u : ℝ → E} (hu : ContinuousOn u (Icc 0 T))
    (safe : ∀ b ∈ Icc 0 T, (∀ t ∈ Ico 0 b, u t ∈ interior D) → u b ∈ interior D) :
    ∀ t ∈ Icc 0 T, u t ∈ interior D := by
  intro t ht
  by_contra bad
  have hc : IsCompact (Icc 0 T ∩ u ⁻¹' (interior D)ᶜ) :=
    isCompact_Icc.of_isClosed_subset
      (hu.preimage_isClosed_of_isClosed isClosed_Icc isOpen_interior.isClosed_compl)
      inter_subset_left
  obtain ⟨b, ⟨hb, hout⟩, hmin⟩ := hc.exists_isLeast ⟨t, ht, bad⟩
  apply hout
  apply safe b hb
  intro a ha
  by_contra h
  exact (not_le_of_gt ha.2) (hmin (show a ∈ _ from ⟨⟨ha.1,ha.2.le.trans hb.2⟩, h⟩))

/-- A positive horizon is not required. The prefix test is an a priori
bound up to possible *first contact*, with no equation after that time. -/
def Barrier (C : E ≃L[ℝ] E) (f : ℝ → E → E) (T : ℝ) (x₀ : E) (D : Set E) : Prop :=
  ∀ b ∈ Icc 0 T, ∀ u : ℝ → E, u 0 = x₀ → ContinuousOn u (Icc 0 b) →
    (∀ t ∈ Ico 0 b, u t ∈ interior D ∧
      ∃ v, C v = f t (u t) ∧ HasDerivWithinAt u v (Icc 0 b) t) → u b ∈ interior D

/-- Peano with a verified constant inverse and an arbitrary compact trap.
Specialize E to a finite real coordinate space and C to a matrix acting
as a continuous linear equivalence. No state Lipschitz constant needed. -/
theorem constantCapacitance (C : E ≃L[ℝ] E) (f : ℝ → E → E) (x₀ : E)
    {D : Set E} (hT : 0 ≤ T) (hD : IsCompact D)
    (hf : ContinuousOn (fun z : ℝ × E => f z.1 z.2) (Icc 0 T ×ˢ D))
    (safe : Barrier C f T x₀ D) :
    ∃ u : ℝ → E, u 0 = x₀ ∧ ContinuousOn u (Icc 0 T) ∧
      ∀ t ∈ Icc 0 T, u t ∈ interior D ∧
        ∃ v, C v = f t (u t) ∧ HasDerivWithinAt u v (Icc 0 T) t := by
  classical
  let w := fun z : ℝ × E => C.symm (f z.1 z.2)
  have hw : ContinuousOn w (Icc 0 T ×ˢ D) := C.symm.continuous.comp_continuousOn hf
  obtain ⟨A, hA⟩ := (isCompact_Icc.prod hD).exists_bound_of_continuousOn hw
  let L : ℝ≥0 := ⟨max A 0, le_max_right _ _⟩
  let v := fun t x => if x ∈ D then w (t,x) else (0 : E)
  have bound : ∀ t ∈ Icc 0 T, ∀ x, ‖v t x‖ ≤ L := by
    intro t ht x
    by_cases h : x ∈ D
    · exact (show v t x = _ from if_pos h) ▸
        ((hA (t,x) ⟨ht,h⟩).trans (le_max_left A 0))
    · simp only [v, if_neg h, norm_zero]
      exact L.coe_nonneg
  obtain ⟨u, hu, lip, test⟩ := eulerLimit hT bound x₀
  have diff (t) (ht : t ∈ Icc 0 T) (hi : u t ∈ interior D) :
      HasDerivWithinAt u (w (t,u t)) (Icc 0 T) t := by
    rw [hasDerivWithinAt_iff_tendsto_slope, Metric.tendsto_nhds]
    intro ε he
    have hd := hw (t,u t) ⟨ht,interior_subset hi⟩
    obtain ⟨δ,hδ,near⟩ := Metric.continuousWithinAt_iff.mp hd _ (half_pos he)
    obtain ⟨r,hr,sub⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hi)
    have h := test t ht _ isClosed_closedBall (convex_closedBall (w (t,u t)) (ε/2)) (by
      refine ⟨min δ r, lt_min hδ hr, ?_⟩
      intro s hs hst y hy
      have hyD : y ∈ D := sub (lt_of_lt_of_le hy (min_le_right _ _))
      rw [show v s y = w (s,y) from if_pos hyD, mem_closedBall]
      exact (near (x := (s,y)) ⟨hs,hyD⟩ (by
        rw [Prod.dist_eq]
        exact max_lt (lt_of_lt_of_le hst (min_le_left _ _))
          (lt_of_lt_of_le hy (min_le_left _ _)))).le)
    exact h.mono fun s hs => (mem_closedBall.mp hs).trans_lt (half_lt_self he)
  have all := stay (D := D) lip.continuousOn (by
    intro b hb pre
    have sub := Icc_subset_Icc_right (a := (0 : ℝ)) hb.2
    apply safe b hb u hu (lip.continuousOn.mono sub)
    intro t ht
    exact ⟨pre t ht, _, C.apply_symm_apply _, (diff t (sub (Ico_subset_Icc_self ht))
      (pre t ht)).mono sub⟩)
  exact ⟨u, hu, lip.continuousOn, fun t ht =>
    ⟨all t ht, _, C.apply_symm_apply _, diff t ht (all t ht)⟩⟩

#print axioms constantCapacitance
#print axioms inclusion

/-- Total-charge formulation. Only charges have prescribed derivatives. -/
structure Balance (Q : ℝ → E → E) (J : ℝ → E → Set E) (K : ℝ≥0)
    (b : ℝ) (x₀ : E) (x p : ℝ → E) : Prop where
  start : x 0 = x₀
  volts : ContinuousOn x (Icc 0 b)
  charge : ∀ t ∈ Icc 0 b, Q t (x t) = p t
  speed : LipschitzOnWith K p (Icc 0 b)
  kcl : ∀ᵐ t : ℝ, t ∈ Ioo 0 b → ∃ v ∈ J t (x t), HasDerivAt p v t

/-- A clamped inverse need only recover charges at interior voltages.
The first-contact premise consumes a *closed prefix*, including its endpoint.
J is the set of joint stamped conductive inflows. -/
theorem chargeExist (Q U : ℝ → E → E) (J : ℝ → E → Set E)
    {B : Set E} (hT : 0 ≤ T) (h₀ : x₀ ∈ interior B)
    (hQ : ContinuousOn (fun z : ℝ × E => Q z.1 z.2) (Icc 0 T ×ˢ B))
    (hU : ContinuousOn (fun z : ℝ × E => U z.1 z.2) (Icc 0 T ×ˢ univ))
    (rangeU : ∀ t ∈ Icc 0 T, ∀ p, U t p ∈ B)
    (init : U 0 (Q 0 x₀) = x₀)
    (inv : ∀ t ∈ Icc 0 T, ∀ p, U t p ∈ interior B → Q t (U t p) = p)
    (hne : ∀ t ∈ Icc 0 T, ∀ y ∈ B, ∃ v ∈ J t y, ‖v‖ ≤ K)
    (hreg : ∀ᵐ t : ℝ, t ∈ Ioo 0 T →
      Upper (fun s p => J s (U s p)) T t ∧ ∀ y ∈ B, IsCompact (J t y) ∧ Convex ℝ (J t y))
    (wall : ∀ b ∈ Icc 0 T, ∀ x p, Balance Q J K b x₀ x p →
      (∀ t ∈ Icc 0 b, x t ∈ B) → x b ∈ interior B) :
    ∃ x p, Balance Q J K T x₀ x p ∧ ∀ t ∈ Icc 0 T, x t ∈ interior B := by
  obtain ⟨p, hp, lip, curr⟩ := inclusion (fun t q => J t (U t q)) (Q 0 x₀) hT
    (K := K) (fun t ht q => hne t ht _ (rangeU t ht q))
    (hreg.mono fun t h ht => ⟨(h ht).1, fun q =>
      (h ht).2 _ (rangeU t (Ioo_subset_Icc_self ht) q)⟩)
  let x := fun t => U t (p t)
  have hx : x 0 = x₀ := by simp only [x,hp,init]
  have hbnd : ∀ t ∈ Icc 0 T, x t ∈ B := fun t ht => rangeU _ ht _
  have hxc : ContinuousOn x (Icc 0 T) :=
    hU.comp (continuousOn_id.prodMk lip.continuousOn) (fun t ht => ⟨ht,trivial⟩)
  have hqc : ContinuousOn (fun t => Q t (x t)) (Icc 0 T) :=
    hQ.comp (continuousOn_id.prodMk hxc) (fun t ht => ⟨ht,hbnd t ht⟩)
  have all := stay (D := B) hxc (by
    intro b hb pre
    rcases hb.1.eq_or_lt with he | he
    · rw [← he,hx]
      exact h₀
    have sub := Icc_subset_Icc_right (a := (0 : ℝ)) hb.2
    refine wall b hb x p ⟨hx,hxc.mono sub,?_,lip.mono sub,?_⟩ fun t ht => hbnd t (sub ht)
    · have hc := (hqc.sub lip.continuousOn).preimage_isClosed_of_isClosed
        isClosed_Icc (isClosed_singleton (x := (0 : E)))
      have hs : Ico 0 b ⊆ Icc 0 T ∩ (fun t => Q t (x t) - p t) ⁻¹' {(0 : E)} := by
        intro t ht
        have h := sub (Ico_subset_Icc_self ht)
        exact ⟨h, sub_eq_zero.mpr (inv t h _ (pre t ht))⟩
      have hlim := closure_minimal hs hc
      rw [closure_Ico he.ne] at hlim
      exact fun t ht => sub_eq_zero.mp (hlim ht).2
    · exact curr.mono fun t h ht => h ⟨ht.1,ht.2.trans_le hb.2⟩)
  exact ⟨x,p,⟨hx,hxc,fun t ht => inv t ht _ (all t ht),lip,curr⟩,all⟩

#print axioms chargeExist

/- A direct fixed point argument on the compact voltage box. -/
section Fixed
variable {A X : Type*} [MetricSpace A] [MetricSpace X]
private theorem paramFixed {B : Set X} {S : Set A} {k : ℝ} (hk : k < 1)
    (bc : IsCompact B) (b₀ : B.Nonempty) (f : A → X → X)
    (self : ∀ a ∈ S, MapsTo (f a) B B)
    (hc : ∀ a ∈ S, ContinuousOn (f a) B)
    (ha : ∀ x ∈ B, ContinuousOn (fun a => f a x) S)
    (shrink : ∀ a ∈ S, ∀ x ∈ B, ∀ y ∈ B, dist (f a x) (f a y) ≤ k * dist x y) :
    ∃ u : A → X, ContinuousOn u S ∧ ∀ a ∈ S, u a ∈ B ∧
      f a (u a) = u a ∧ ∀ y ∈ B, f a y = y → u a = y := by
  classical
  have pick (a : A) : ∃ x ∈ B, a ∈ S → f a x = x := by
    by_cases h : a ∈ S
    · have hdist : ContinuousOn (fun x => dist (f a x) x) B :=
        continuous_dist.comp_continuousOn ((hc a h).prodMk continuousOn_id)
      obtain ⟨x,hx,m⟩ := bc.exists_isMinOn b₀ hdist
      refine ⟨x,hx,fun _ => ?_⟩
      by_contra ne
      have small := (shrink a h _ (self a h hx) x hx).trans_lt
        (mul_lt_of_lt_one_left (dist_pos.mpr ne) hk)
      exact (not_le_of_gt small) (m (self a h hx))
    obtain ⟨x,hx⟩ := b₀
    exact ⟨x,hx,fun ha => (h ha).elim⟩
  choose u hu fix using pick
  refine ⟨u, ?_, ?_⟩
  · intro a hs
    apply Metric.continuousWithinAt_iff.mpr
    intro ε he
    obtain ⟨δ,hδ,near⟩ := Metric.continuousWithinAt_iff.mp (ha _ (hu a) a hs)
      _ (mul_pos (sub_pos.mpr hk) he)
    refine ⟨δ, hδ, ?_⟩
    intro b hb hab
    have close : dist (f b (u a)) (u a) < (1-k)*ε := by
      have r := near hb hab
      rw [fix a hs] at r
      exact r
    have tri := dist_triangle (f b (u b)) (f b (u a)) (u a)
    have bound := (tri.trans_lt
      (add_lt_add_of_le_of_lt (shrink b hb _ (hu b) _ (hu a)) close))
    rw [fix b hb] at bound
    apply lt_of_mul_lt_mul_left _ (sub_pos.mpr hk).le
    linarith only [bound]
  · intro a h
    refine ⟨hu a, fix a h, ?_⟩
    intro y hy eq
    by_contra ne
    have small := (shrink a h (u a) (hu a) y hy).trans_lt
      (mul_lt_of_lt_one_left (dist_pos.mpr ne) hk)
    rw [fix a h, eq] at small
    exact (lt_irrefl _ small)

end Fixed

section Box
variable {ι : Type*} [Fintype ι]
local notation "V" => ι → ℝ

/-- Voltage reconstruction from the interval row test. It suffices to
bound the Lipschitz factor of x ↦ x - α Q(t,x) on the voltage box. -/
theorem boxInverse (l r : V) (hlr : l ≤ r) (Q : ℝ → V → V)
    (hQ : ContinuousOn (fun z : ℝ × V => Q z.1 z.2) (Icc 0 T ×ˢ Icc l r))
    {α k : ℝ} (hα : α ≠ 0) (hk : k < 1)
    (row : ∀ t ∈ Icc 0 T, ∀ x ∈ Icc l r, ∀ y ∈ Icc l r,
      dist (x - α • Q t x) (y - α • Q t y) ≤ k * dist x y) :
    ∃ U : ℝ → V → V,
      ContinuousOn (fun z : ℝ × V => U z.1 z.2) (Icc 0 T ×ˢ univ) ∧
      (∀ t ∈ Icc 0 T, ∀ p, U t p ∈ Icc l r) ∧
      (∀ t ∈ Icc 0 T, ∀ x ∈ Icc l r, U t (Q t x) = x) ∧
      (∀ t ∈ Icc 0 T, ∀ p, U t p ∈ interior (Icc l r) → Q t (U t p) = p) := by
  let P := fun x : V => fun i => min (max (x i) (l i)) (r i)
  have pc : Continuous P := continuous_pi fun i =>
    ((continuous_apply i).max continuous_const).min continuous_const
  have pl (x y : V) : dist (P x) (P y) ≤ dist x y := by
    apply (dist_pi_le_iff dist_nonneg).mpr
    intro i
    apply le_trans _ (dist_le_pi_dist x y i)
    have h : LipschitzWith 1 (fun y : ℝ => min (max y (l i)) (r i)) := by
      simpa using (LipschitzWith.id.max (LipschitzWith.const (l i))).min (LipschitzWith.const (r i))
    simpa only [P, NNReal.coe_one, one_mul] using h.dist_le_mul (x i) (y i)
  let F := fun z : ℝ × V => fun x : V => P (x - α • Q z.1 x + α • z.2)
  let S : Set (ℝ × V) := Icc 0 T ×ˢ univ
  have fs (z) (_ : z ∈ S) : MapsTo (F z) (Icc l r) (Icc l r) :=
    fun x _ => ⟨fun i => le_min (le_max_right _ _) (hlr i), fun i => min_le_right _ _⟩
  have fc (z) (hz : z ∈ S) : ContinuousOn (F z) (Icc l r) := by
    have h : ContinuousOn (Q z.1) (Icc l r) := hQ.comp
      (continuousOn_const.prodMk continuousOn_id) (fun _ hx => ⟨hz.1,hx⟩)
    exact pc.comp_continuousOn ((continuousOn_id.sub (h.const_smul α)).add continuousOn_const)
  have fa (x) (hx : x ∈ Icc l r) : ContinuousOn (fun z => F z x) S := by
    have h : ContinuousOn (fun z : ℝ × V => Q z.1 x) S := hQ.comp
      (continuous_fst.continuousOn.prodMk continuousOn_const) (fun _ hz => ⟨hz.1,hx⟩)
    exact pc.comp_continuousOn ((continuousOn_const.sub (h.const_smul α)).add
      (continuous_snd.continuousOn.const_smul α))
  obtain ⟨u,cu,fix⟩ := paramFixed hk isCompact_Icc (nonempty_Icc.mpr hlr) F fs fc fa (by
    intro z hz x hx y hy
    refine (pl _ _).trans ?_
    rw [dist_add_right]
    exact row z.1 hz.1 x hx y hy)
  refine ⟨fun t p => u (t,p), cu, fun t ht p => (fix (t,p) ⟨ht,trivial⟩).1, ?_, ?_⟩
  · intro t ht x hx
    apply (fix (t,Q t x) ⟨ht,trivial⟩).2.2 _ hx
    change P (x - α • Q t x + α • Q t x) = x
    rw [sub_add_cancel]
    exact funext fun i => by simp only [P, max_eq_left (hx.1 i), min_eq_left (hx.2 i)]
  · intro t ht p hi
    let x := u (t,p)
    have he : P (x - α • Q t x + α • p) = x := (fix (t,p) ⟨ht,trivial⟩).2.1
    change x ∈ interior (Icc l r) at hi
    rw [← pi_univ_Icc, interior_pi_set finite_univ] at hi
    apply funext
    intro i
    have iv := hi i trivial
    change x i ∈ interior (Icc (l i) (r i)) at iv
    rw [interior_Icc] at iv
    have hc := congrFun he i
    simp only [P, Pi.add_apply, Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at hc
    have hlt : max (x i - α * Q t x i + α * p i) (l i) < r i :=
      (min_lt_iff.mp (hc.trans_lt iv.2)).resolve_right (lt_irrefl _)
    rw [min_eq_left hlt.le] at hc
    have hgt := (lt_max_iff.mp (iv.1.trans_eq hc.symm)).resolve_right (lt_irrefl _)
    rw [max_eq_left hgt.le] at hc
    change Q t x i = p i
    exact mul_left_cancel₀ hα (by linarith only [hc])

#print axioms boxInverse
end Box

namespace Controls

private lemma reciprocal (t : ℝ) (ht : t < 1) :
    HasDerivAt (fun s : ℝ => (1-s)⁻¹) (((1-t)⁻¹)^2) t := by
  have hn : 1 - t ≠ 0 := sub_ne_zero.mpr ht.ne'
  have h : ContinuousAt (fun s : ℝ => (1-s)⁻¹ * (1-t)⁻¹) t :=
    ((continuousAt_const.sub continuousAt_id).inv₀ hn).mul continuousAt_const
  rw [hasDerivAt_iff_tendsto_slope, pow_two]
  apply (h.tendsto.mono_left nhdsWithin_le_nhds).congr'
  filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (gt_mem_nhds ht)]
    with s hs hst
  have hs1 : 1 - s ≠ 0 := sub_ne_zero.mpr (show s < 1 from hst).ne'
  have hs2 : s - t ≠ 0 := sub_ne_zero.mpr hs
  rw [slope_def_module, smul_eq_mul]
  field_simp

/-- Starting at one, x'=x² defeats every compact barrier at T=1. -/
theorem blowup (D : Set ℝ) (hc : IsCompact D) :
    ¬ Barrier (ContinuousLinearEquiv.refl ℝ ℝ) (fun _ x => x^2) 1 1 D := by
  intro h
  obtain ⟨M,hM⟩ := hc.exists_bound_of_continuousOn continuousOn_id
  let a := |M| + 2
  have ha : 1 < a := by dsimp [a]; linarith [abs_nonneg M]
  have ha0 : 0 < a := zero_lt_one.trans ha
  let b := 1 - a⁻¹
  have hb : 0 ≤ b := sub_nonneg.mpr (inv_le_one_of_one_le₀ ha.le)
  have hb1 : b < 1 := sub_lt_self 1 (inv_pos.mpr ha0)
  let u : ℝ → ℝ := fun t => (1-t)⁻¹
  have hu : ContinuousOn u (Icc 0 b) := fun t ht =>
    (reciprocal t (ht.2.trans_lt hb1)).continuousAt.continuousWithinAt
  have all := stay (D := D) hu (by
    intro c hc pre
    apply h c ⟨hc.1,hc.2.trans hb1.le⟩ u (by simp [u])
      (hu.mono (Icc_subset_Icc_right hc.2))
    intro t ht
    exact ⟨pre t ht, _, rfl, (reciprocal t
      (ht.2.trans_le hc.2 |>.trans hb1)).hasDerivWithinAt⟩)
  have eq : u b = a := by simp [u,b]
  have le := hM _ (interior_subset (all b ⟨hb,le_rfl⟩))
  rw [id_eq,eq,Real.norm_of_nonneg ha0.le] at le
  dsimp [a] at le
  linarith [le_abs_self M]

def jump (x : ℝ) : ℝ := if x ≤ 0 then 1 else -1

/-- A single-valued jump fails even the upper-semicontinuity test
at every interior time. Convexifying at zero would change the law. -/
theorem discontinuous (t : ℝ) (ht : t ∈ Icc (0:ℝ) 1) :
    ¬ Upper (fun _ x => {jump x}) 1 t := by
  intro h
  obtain ⟨r,hr,near⟩ := h 0 1 zero_lt_one
  have pos := half_pos hr
  have hdist : dist (r/2) 0 < r := by
    rw [dist_zero_right,Real.norm_of_nonneg pos.le]
    exact half_lt_self hr
  obtain ⟨w, hw, v, hv, eq⟩ := Set.mem_add.mp
    (near t ht (by simpa) _ hdist (mem_singleton (jump (r/2))))
  rw [mem_singleton_iff] at hw
  rw [hw, jump, if_pos le_rfl, jump, if_neg (not_le_of_gt pos)] at eq
  rw [mem_closedBall, dist_zero_right, Real.norm_eq_abs, abs_le] at hv
  linarith [hv.1]

/-- For C=[0] and f=1 even the equation at a single time is impossible. -/
theorem singular :
    (¬ ∃ C : ℝ ≃L[ℝ] ℝ, ∀ x, C x = 0) ∧ ¬ ∃ v : ℝ, 0*v = 1 := by
  constructor
  · rintro ⟨C,h⟩
    exact zero_ne_one (C.injective ((h 0).trans (h 1).symm))
  · simp

#print axioms blowup
#print axioms discontinuous
#print axioms singular
end Controls
end Circuit
