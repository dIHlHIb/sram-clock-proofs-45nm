import Comparison

/- The physical state S may include all fixed device choices. Each physical
   step transports that state. R is instantiated by the reals. -/
namespace Duty
open Window Window.Line
variable {A S R F : Type} [DecidableEq A] [Line R]

inductive Command (A : Type) where
  | read (a : A)
  | write (a : A) (b : Bool)
  | idle
abbrev Word (A : Type) := A → Bool

def address (anchor : A) : Command A → A
  | .idle => anchor
  | .read a | .write a _ => a

def newBit (old : Bool) : Command A → Bool
  | .write _ b => b
  | _ => old

def update (w : Word A) : Command A → Word A
  | .write a b => fun i => if i = a then b else w i
  | _ => w

def report (w : Word A) : Command A → List Bool
  | .read a => [w a]
  | _ => []

def spec (w : Word A) : List (Command A) → Word A × List Bool
  | [] => (w, [])
  | c :: cs =>
    let z := spec (update w c) cs
    (z.1, report w c ++ z.2)

theorem selected (a : A) (w : Word A) (c : Command A) :
    update w c (address a c) = newBit (w (address a c)) c := by
  cases c <;> simp [update,address,newBit]

theorem other (a : A) (w : Word A) (c : Command A) (i : A)
    (h : i ≠ address a c) : update w c i = w i := by
  cases c <;> simp_all [update,address]

/-- Each row sees just its own subsequence of writes. -/
def changes (i : A) : List (Command A) → List Bool
  | [] => []
  | .write a b :: cs => if i = a then b :: changes i cs else changes i cs
  | _ :: cs => changes i cs

def lastBit (b : Bool) : List Bool → Bool
  | [] => b
  | c :: cs => lastBit c cs

theorem latest (w : Word A) (i : A) (cs : List (Command A)) :
    (spec w cs).1 i = lastBit (w i) (changes i cs) := by
  induction cs generalizing w with
  | nil => rfl
  | cons c cs ih =>
    change (spec (update w c) cs).1 i = _
    rw [ih]
    cases c with
    | read | idle => rfl
    | write a b =>
      by_cases e : i = a <;> simp [changes,update,e,lastBit]

structure Frame (A R F : Type) where
  start : R
  stop : R
  line : F → R → R
  guard : F → R
  faces : List F
  passive : A → Bool → R → Prop
  kept : A → Bool → Prop
  reads : List Bool

variable (h : Frame A R F)
def UpTo (t : R) := Between h.start h.stop t
def Lines (u : R) :=
  ∀ t, Between h.start u t → ∀ f ∈ h.faces, h.line f t ≤ h.guard f
def Quiet (i : A) (b : Bool) (u : R) :=
  ∀ t, Between h.start u t → h.passive i b t

structure Circuit (A S R F : Type) where
  anchor : A
  reset : S → Prop
  stores : S → A → Bool → Prop
  trace : S → Command A → Frame A R F → S → Prop

variable (D : Circuit A S R F)
def Ready (w : Word A) (x : S) := D.reset x ∧ ∀ i, D.stores x i (w i)
def Background (h : Frame A R F) (c : Command A) (w : Word A) (u : R) :=
  ∀ i, i ≠ address D.anchor c → Quiet h i (w i) u
def Preserved (w : Word A) (c : Command A) (h : Frame A R F) :=
  ∀ i, (∀ b, c ≠ .write i b) → h.kept i (w i)

/-- Local obligations. The off proof only assumes line bounds on the
    truncated interval. The active proof sees passive envelopes on that
    same interval, including its right endpoint. -/
structure Local : Prop where
  launch : ∀ {x c h y}, D.trace x c h y → D.reset x →
    h.start ≤ h.stop ∧ (∀ f ∈ h.faces, Crossings (h.line f)) ∧
    (∀ f ∈ h.faces, h.line f h.start ≤ h.guard f)
  off : ∀ {x c h y i b}, D.trace x c h y → i ≠ address D.anchor c →
    D.stores x i b → ∀ u, UpTo h u → Lines h u →
    Quiet h i b u ∧ (u = h.stop → D.stores y i b ∧ h.kept i b)
  active : ∀ {x c h y} (w : Word A), D.trace x c h y → D.reset x →
    D.stores x (address D.anchor c) (w (address D.anchor c)) →
    ∀ u, UpTo h u → Lines h u → Background D h c w u →
    (∀ f ∈ h.faces, h.line f u = h.guard f → False) ∧
    (u = h.stop →
      D.reset y ∧ D.stores y (address D.anchor c) (newBit (w (address D.anchor c)) c) ∧
      h.reads = report w c ∧
      ((∀ b, c ≠ .write (address D.anchor c) b) →
       h.kept (address D.anchor c) (w (address D.anchor c))))

variable {D} {h : Frame A R F}
theorem cycle (law : Local D) {x y : S} {c : Command A} {w : Word A}
    (real : D.trace x c h y) (init : Ready D w x) :
    Ready D (update w c) y ∧ h.reads = report w c ∧ Preserved w c h := by
  obtain ⟨span,cont,start⟩ := law.launch real init.1
  have active := law.active w real init.1 (init.2 _)
  have background (u) (hu : UpTo h u) (ok : Lines h u) : Background D h c w u :=
    fun i hi => (law.off real hi (init.2 i) u hu ok).1
  have all : Lines h h.stop := by
    intro t ht f hf
    apply (total _ _).resolve_right
    intro bad
    obtain ⟨u,hu,⟨g,hg,eq⟩,ok⟩ :=
      contact ht.1 cont start ⟨f,hf,bad⟩
    have valid : UpTo h u := ⟨hu.1,trans hu.2 ht.2⟩
    exact (active u valid ok (background u valid ok)).1 g hg eq
  have last : UpTo h h.stop := ⟨span,refl _⟩
  obtain ⟨reset,store,out,keep⟩ :=
    (active h.stop last all (background _ last all)).2 rfl
  have idle (i : A) (e : i ≠ address D.anchor c) :=
    (law.off real e (init.2 i) _ last all).2 rfl
  refine ⟨⟨reset,?_⟩,out,?_⟩
  · intro i
    by_cases e : i = address D.anchor c
    · rw [e,selected]
      exact store
    · rw [other _ _ _ _ e]
      exact (idle i e).1
  · intro i safe
    by_cases e : i = address D.anchor c
    · subst i
      exact keep safe
    · exact (idle i e).2

inductive Run (C : Circuit A S R F) :
    S → List (Command A) → List (Frame A R F) → S → Prop where
  | done (x) : Run C x [] [] x
  | step {x y z c cs f fs} : C.trace x c f y → Run C y cs fs z →
      Run C x (c :: cs) (f :: fs) z

def Intact (w : Word A) : List (Command A) → List (Frame A R F) → Prop
  | [], [] => True
  | c :: cs, f :: fs => Preserved w c f ∧ Intact (update w c) cs fs
  | _, _ => False

/-- A single law for every finite prefix, any initial word, all orders,
    including idle, repeated writes, and different selected rows. -/
theorem memory (law : Local D) {x y : S} {cs : List (Command A)}
    {fs : List (Frame A R F)} (hist : Run D x cs fs y)
    {w : Word A} (init : Ready D w x) :
    Ready D (spec w cs).1 y ∧ fs.flatMap Frame.reads = (spec w cs).2 ∧
    Intact w cs fs := by
  induction hist generalizing w with
  | done => exact ⟨init,rfl,True.intro⟩
  | step link _ ih =>
    obtain ⟨join,out,keep⟩ := cycle law link init
    obtain ⟨endState,log,rest⟩ := ih join
    refine ⟨endState,?_,keep,rest⟩
    rw [List.flatMap_cons,out,log]
    rfl

theorem read_after (law : Local D) {x y z : S} {cs : List (Command A)}
    {fs : List (Frame A R F)} (hist : Run D x cs fs y)
    {w : Word A} (init : Ready D w x) {i : A} (read : D.trace y (.read i) h z) :
    h.reads = [lastBit (w i) (changes i cs)] := by
  have h1 := (cycle law read (memory law hist init).1).2.1
  rw [h1,report,latest]

theorem blocked {Schedule : Type} (circuit : Schedule → Circuit A S R F)
    (w : Word A) (i : A) (b : Bool)
    (exampleTrace : ∀ s, ∃ x y f,
      Ready (circuit s) w x ∧ (circuit s).trace x (.write i b) f y ∧
      ¬ (circuit s).stores y i b) : ¬ ∃ s, Local (circuit s) := by
  rintro ⟨s,law⟩
  obtain ⟨x,y,f,init,link,bad⟩ := exampleTrace s
  have ok := (cycle law link init).1.2 i
  simp only [update,if_pos rfl] at ok
  exact bad ok

#print axioms memory
#print axioms read_after
#print axioms blocked
end Duty
