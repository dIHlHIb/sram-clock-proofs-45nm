import Exist
import Duty
import Exclusion

/-! The contraction, existence and memory theorems together.
The data and the two interpretations of a physical trajectory as an
abstract frame are still to be supplied for each actual circuit. -/
noncomputable section
open Set Filter Metric MeasureTheory
open scoped Topology NNReal Pointwise

namespace Circuit
variable {ι : Type} [Fintype ι]
local notation "V" => ι → ℝ

/-- A compact graph on a closed time slab around each regular time.
The radius can depend on the time. Neither side of a switch must
supply a limit matching the other side. -/
def Slab (J : ℝ → V → Set V) (B : Set V) (T t : ℝ) : Prop :=
  ∃ δ > 0, IsCompact {z : (ℝ × V) × V |
      z.1.1 ∈ Icc 0 T ∧ dist z.1.1 t ≤ δ ∧ z.1.2 ∈ B ∧ z.2 ∈ J z.1.1 z.1.2}

/-- Compact graphs give the full space-time upper condition, including
at all charges outside the image of the physical box. -/
theorem slabUpper {J : ℝ → V → Set V} {B : Set V} {T t : ℝ} (ht : t ∈ Icc 0 T)
    (mode : Slab J B T t) {U : ℝ → V → V}
    (cont : ContinuousOn (fun z : ℝ × V => U z.1 z.2) (Icc 0 T ×ˢ univ))
    (into : ∀ s ∈ Icc 0 T, ∀ p, U s p ∈ B) :
    Upper (fun s p => J s (U s p)) T t := by
  intro p ε he
  obtain ⟨δ,hδ,g⟩ := mode
  let bad : Set ((ℝ × V) × V) :=
    ⋂ w ∈ J t (U t p), {z | ε ≤ dist z.2 w}
  have closed : IsClosed bad :=
    isClosed_iInter fun w => isClosed_iInter fun _ =>
      isClosed_le continuous_const (continuous_snd.dist continuous_const)
  have proj := ((g.inter_right closed).image continuous_fst).isClosed
  have avoid : (t,U t p) ∉ Prod.fst '' ({z : (ℝ × V) × V |
      z.1.1 ∈ Icc 0 T ∧ dist z.1.1 t ≤ δ ∧ z.1.2 ∈ B ∧ z.2 ∈ J z.1.1 z.1.2} ∩ bad) := by
    rintro ⟨⟨⟨s,y⟩,v⟩,⟨⟨_,_,_,hv⟩,hbad⟩,eq⟩
    change (s,y) = (t,U t p) at eq
    cases eq
    have far : ε ≤ dist v v := mem_iInter₂.mp hbad v hv
    exact (not_le_of_gt he) (by simpa using far)
  have atPoint := cont (t,p) ⟨ht,trivial⟩
  have near : ContinuousWithinAt (fun z : ℝ × V => (z.1,U z.1 z.2))
      (Icc 0 T ×ˢ univ) (t,p) := continuous_fst.continuousWithinAt.prodMk atPoint
  obtain ⟨r,hr,sub⟩ := Metric.mem_nhdsWithin_iff.mp
    (near (proj.isOpen_compl.mem_nhds avoid))
  refine ⟨min δ r,lt_min hδ hr,?_⟩
  intro s hs close q hq v hv
  by_contra out
  have st : (s,q) ∈ ball (t,p) r := by
    rw [mem_ball,Prod.dist_eq]
    exact max_lt (lt_of_lt_of_le close (min_le_right _ _))
      (lt_of_lt_of_le hq (min_le_right _ _))
  apply sub (show (s,q) ∈ _ from ⟨st,hs,trivial⟩)
  refine ⟨((s,U s q),v),⟨⟨hs,close.le.trans (min_le_left _ _),into _ hs _,hv⟩,?_⟩,rfl⟩
  refine mem_iInter₂.mpr fun w hw => ?_
  change ε ≤ dist v w
  by_contra! h
  exact out (Set.mem_add.mpr ⟨w,hw,v-w,mem_closedBall.mpr
    (by rw [dist_zero_right,← dist_eq_norm_sub]; exact h.le),by rw [add_comm, sub_add_cancel]⟩)

structure FrameData (ι : Type) [Fintype ι] where
  T : ℝ
  K : ℝ≥0
  l : ι → ℝ
  r : ι → ℝ
  x₀ : ι → ℝ
  Q : ℝ → (ι → ℝ) → (ι → ℝ)
  J : ℝ → (ι → ℝ) → Set (ι → ℝ)
  α : ℝ
  k : ℝ
  time : 0 ≤ T
  box : l ≤ r
  start : x₀ ∈ interior (Icc l r)
  continuous : ContinuousOn (fun z : ℝ × (ι → ℝ) => Q z.1 z.2) (Icc 0 T ×ˢ Icc l r)
  scale : α ≠ 0
  factor : k < 1
  row : ∀ t ∈ Icc 0 T, ∀ x ∈ Icc l r, ∀ y ∈ Icc l r,
    dist (x - α • Q t x) (y - α • Q t y) ≤ k * dist x y
  speed : ∀ t ∈ Icc 0 T, ∀ y ∈ Icc l r, ∃ v ∈ J t y, ‖v‖ ≤ K
  modes : ∀ᵐ t : ℝ, t ∈ Ioo 0 T → Slab J (Icc l r) T t ∧
    ∀ y ∈ Icc l r, IsCompact (J t y) ∧ Convex ℝ (J t y)
  wall : ∀ b ∈ Icc 0 T, ∀ x p, Balance Q J K b x₀ x p →
    (∀ t ∈ Icc 0 b, x t ∈ Icc l r) → x b ∈ interior (Icc l r)

def FrameData.Realizes (d : FrameData ι) (x p : ℝ → V) : Prop :=
  Balance d.Q d.J d.K d.T d.x₀ x p ∧ ∀ t ∈ Icc 0 d.T, x t ∈ interior (Icc d.l d.r)

theorem FrameData.complete (d : FrameData ι) : ∃ x p, d.Realizes x p := by
  obtain ⟨U,hU,into,left,right⟩ := boxInverse d.l d.r d.box d.Q
    d.continuous d.scale d.factor d.row
  apply chargeExist d.Q U d.J d.time d.start d.continuous hU into
    (left 0 ⟨le_rfl,d.time⟩ _ (interior_subset d.start)) right d.speed _ d.wall
  exact d.modes.mono fun t ok ht =>
    ⟨slabUpper (Ioo_subset_Icc_self ht) (ok ht).1 hU into,(ok ht).2⟩

#print axioms slabUpper
#print axioms FrameData.complete
end Circuit

namespace Window
abbrev realLine : Line ℝ where
  refl := le_refl
  trans := le_trans
  total := le_total
  subAdd := by intros; ring
  mono := fun a b => add_le_add a b

attribute [local instance] realLine

/-- Apply after extending a continuous segment by constants at both ends. -/
theorem realCrossings {x : ℝ → ℝ} (hx : Continuous x) : Crossings x := by
  have hits (a b v : ℝ) (hab : a ≤ b) (ha : x a ≤ v) (hb : v ≤ x b) :
      ∃ t ∈ Icc a b, x t = v :=
    intermediate_value_Icc hab hx.continuousOn ⟨ha,hb⟩
  have compact (a b v : ℝ) : IsCompact (Icc a b ∩ x ⁻¹' {v}) :=
    isCompact_Icc.inter_right (isClosed_singleton.preimage hx)
  constructor
  · intro a b v hab ha hb
    obtain ⟨s,hs,eq⟩ := hits a b v hab ha hb
    obtain ⟨t,⟨ht,et⟩,least⟩ := (compact a b v).exists_isLeast ⟨s,hs,eq⟩
    change x t = v at et
    refine ⟨t,ht,et,?_⟩
    intro u hu
    apply le_of_not_gt
    intro hu'
    obtain ⟨w,hw,ew⟩ := hits a u v hu.1 ha hu'.le
    have H := least (show w ∈ _ from ⟨⟨hw.1,hw.2.trans (hu.2.trans ht.2)⟩,ew⟩)
    have h : u = t := le_antisymm hu.2 (H.trans hw.2)
    exact hu'.ne (et.symm.trans (congrArg x h.symm))
  · intro a b v hab ha hb
    obtain ⟨s,hs,eq⟩ := hits a b v hab ha hb
    obtain ⟨t,⟨ht,et⟩,greatest⟩ := (compact a b v).exists_isGreatest ⟨s,hs,eq⟩
    change x t = v at et
    refine ⟨t,ht,et,?_⟩
    intro u hu
    apply le_of_not_gt
    intro hu'
    obtain ⟨w,hw,ew⟩ := hits u b v hu.2 hu'.le hb
    have H := greatest (show w ∈ _ from ⟨⟨ht.1.trans (hu.1.trans hw.1),hw.2⟩,ew⟩)
    have h : u = t := le_antisymm (hw.1.trans H) hu.1
    exact hu'.ne ((congrArg x h).trans et)

#print axioms realCrossings
end Window

namespace Duty
open Window
variable {ι A S R F : Type} [Fintype ι] [DecidableEq A] [Line R]

/-- FrameData carries physical assumptions only. Decode every trajectory,
including its actual end state, as a trace of the command. -/
theorem realized (D : Circuit A S R F) (law : Local D)
    (data : ∀ w x, Ready D w x → Command A → _root_.Circuit.FrameData ι)
    (record : Word A → S → Command A → (ℝ → ι → ℝ) → Frame A R F × S)
    (decode : ∀ w x (h : Ready D w x) c u p,
      (data w x h c).Realizes u p →
      D.trace x c (record w x c u).1 (record w x c u).2)
    (w : Word A) (x : S) (init : Ready D w x) (cs : List (Command A)) :
    (∃ fs y, Run D x cs fs y) ∧
    ∀ fs y, Run D x cs fs y → Ready D (spec w cs).1 y ∧
      fs.flatMap Frame.reads = (spec w cs).2 ∧ Intact w cs fs := by
  refine ⟨?_,fun _ _ hist => memory law hist init⟩
  induction cs generalizing w x with
  | nil => exact ⟨[],x,Run.done x⟩
  | cons c cs ih =>
    obtain ⟨u,p,h⟩ := (data w x init c).complete
    have one := decode w x init c u p h
    obtain ⟨fs,z,rest⟩ := ih _ _ (cycle law one init).1
    exact ⟨(record w x c u).1::fs,z,Run.step one rest⟩

/-- Fix a single launch, word, row and target before quantifying over
schedules. The chosen trace exists and *every* completion there fails. -/
theorem witnessed {Schedule : Type}
    (D : Schedule → Circuit A S R F) (w : Word A) (x : S) (i : A) (b : Bool)
    (init : ∀ s, Ready (D s) w x)
    (data : Schedule → _root_.Circuit.FrameData ι)
    (record : Schedule → (ℝ → ι → ℝ) → Frame A R F × S)
    (decode : ∀ s u p, (data s).Realizes u p →
      (D s).trace x (.write i b) (record s u).1 (record s u).2)
    (check : Schedule → Frame A R F → S → Exclusion.Check R F)
    (test : ∀ s f y, (D s).trace x (.write i b) f y →
      Exclusion.Tests (check s f y) ((D s).stores y i b)) :
    (∀ s, (∃ f y, (D s).trace x (.write i b) f y) ∧
      ∀ f y, (D s).trace x (.write i b) f y → ¬ (D s).stores y i b) ∧
    ¬ ∃ s, Local (D s) := by
  have run (s) : ∃ f y, (D s).trace x (.write i b) f y := by
    obtain ⟨u,p,h⟩ := (data s).complete
    exact ⟨_,_,decode s u p h⟩
  have fail (s f y) (r : (D s).trace x (.write i b) f y) : ¬ (D s).stores y i b := by
    exact Exclusion.excludes (test s f y r)
  refine ⟨fun s => ⟨run s,fail s⟩,blocked D w i b ?_⟩
  intro s
  obtain ⟨f,y,r⟩ := run s
  exact ⟨x,y,f,init s,r,fail s f y r⟩

#print axioms realized
#print axioms witnessed
end Duty
