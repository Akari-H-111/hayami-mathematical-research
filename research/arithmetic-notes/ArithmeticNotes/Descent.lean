import Std

/-!
Exact recovery from foundations/selmer-descent in Math_Research_Archive_Local.
Sources: SelmerFiniteCore.lean (d8f6fa97a0b6be6943d49920a644f3c29ed8395cbf58b8bfe2ad99c11a3dfd26),
PolynomialIsogeny.lean (7b12bf0f413bfa3f4b3b223166cd98563b8b4f0b39f4556d335a02cd3a2d66a4),
and KummerPolynomialCore.lean (971031eb77b8dae1e8665b43a02a7c6a4a653c70fd47e78be648b1a95e19ec47).
The statements concern integer polynomials, a finite quotient, and congruences.
-/

namespace ArithmeticNotes.Descent

theorem velu_identity (B t : Int) :
    (t + B) * (t - 8 * B)^2 - (t + 4 * B)^3 + 27 * B * t^2 = 0 := by
  grind

def cubic (a b c U V W : Int) : Int := a*U^3 + b*V^3 + c*W^3

def coverX (a b U V : Int) : Int := -36*a*b*U*V

def coverY (a b U V : Int) : Int := 108*a*b*(b*V^3-a*U^3)

def coverH (a b c : Int) : Int := 108*a*b*c

theorem cover_factorization (a b c U V W : Int) :
    coverY a b U V ^ 2 - coverX a b U V ^ 3 - coverH a b c ^ 2 * W^6 =
      (108*a*b)^2 * (a*U^3+b*V^3-c*W^3) * cubic a b c U V W := by
  unfold coverY coverX coverH cubic
  grind

theorem cover_preserves_equation (a b c U V W : Int)
    (h : cubic a b c U V W = 0) :
    coverY a b U V ^ 2 = coverX a b U V ^ 3 + coverH a b c ^ 2 * W^6 := by
  have hf := cover_factorization a b c U V W
  rw [h] at hf
  grind

theorem cover_label_identity (a b c U V W : Int) :
    coverY a b U V - coverH a b c * W^3 - (a*b^2)*(6*V)^3 =
      -108*a*b*cubic a b c U V W := by
  unfold coverY coverH cubic
  grind

theorem cover_label_on_cubic (a b c U V W : Int)
    (h : cubic a b c U V W = 0) :
    coverY a b U V - coverH a b c * W^3 = (a*b^2)*(6*V)^3 := by
  have hf := cover_label_identity a b c U V W
  rw [h] at hf
  grind

theorem cube_pullback_identity (b k x y : Int) :
    (y-k)^3 - (y*(x^3-8*b)-3*k*x^3) =
      (y-3*k)*(y^2-x^3-b) + (3*y-k)*(k^2+3*b) := by
  grind

theorem cube_pullback_on_curve (b k x y : Int)
    (hc : y^2 = x^3+b) (hk : k^2 = -3*b) :
    (y-k)^3 = y*(x^3-8*b)-3*k*x^3 := by
  have hf := cube_pullback_identity b k x y
  grind

def phiX (b X Z : Int) : Int := X*(X^3+4*b*Z^3)
def phiY (b X Y Z : Int) : Int := Y*(X^3-8*b*Z^3)
def phiZ (X Z : Int) : Int := X^3*Z

theorem phi_factorization (b X Y Z : Int) :
    phiY b X Y Z ^ 2 * phiZ X Z - phiX b X Z ^ 3 + 27*b*phiZ X Z ^ 3 =
      X^3*(X^3-8*b*Z^3)^2*(Y^2*Z-X^3-b*Z^3) := by
  unfold phiX phiY phiZ
  grind

-- The raw polynomial triple vanishes at the projective point at infinity.
theorem phi_base_point (b : Int) :
    (1 : Int)^2*0 = 0^3+b*0^3 ∧
      phiX b 0 0 = 0 ∧ phiY b 0 1 0 = 0 ∧ phiZ 0 0 = 0 := by
  simp [phiX, phiY, phiZ]

abbrev F3 := Fin 3
abbrev V3 := (F3 × F3) × F3
abbrev V2 := F3 × F3

def add3 (x y : V3) : V3 := ((x.1.1+y.1.1, x.1.2+y.1.2), x.2+y.2)
def add2 (x y : V2) : V2 := (x.1+y.1, x.2+y.2)
def q (x : V3) : V2 := (x.1.1+x.1.2, x.1.1+x.2)
def generator : V3 := ((2,1),1)
def zero3 : V3 := ((0,0),0)
def zero2 : V2 := (0,0)

def inputs : List V3 :=
  (List.finRange 3).flatMap fun i =>
    (List.finRange 3).flatMap fun j => (List.finRange 3).map fun k => ((i,j),k)

theorem inputs_complete : ∀ x : V3, x ∈ inputs := by
  simp only [Prod.forall]
  decide
theorem inputs_nodup : inputs.Nodup := by
  decide
theorem inputs_card : inputs.length = 27 := by
  decide

theorem q_preserves_addition : ∀ x y : V3, q (add3 x y) = add2 (q x) (q y) := by
  simp only [Prod.forall]
  decide

theorem q_kernel_exact : ∀ x : V3,
    q x = zero2 ↔ x = zero3 ∨ x = generator ∨ x = add3 generator generator := by
  simp only [Prod.forall]
  decide

theorem q_surjective : ∀ y : V2, ∃ x : V3, q x = y := by
  simp only [Prod.forall, Prod.exists]
  decide

theorem q_image_card : (inputs.map q).eraseDups.length = 9 := by
  decide

theorem q_fiber_card : ∀ y : V2,
    (inputs.filter fun x => decide (q x = y)).length = 3 := by
  simp only [Prod.forall]
  decide

theorem q_fibers_are_translation_orbits : ∀ x y : V3,
    q x = q y ↔ x = y ∨ x = add3 y generator ∨
      x = add3 y (add3 generator generator) := by
  simp only [Prod.forall]
  decide

def finitePair (x y : V2) : F3 := x.1*y.1+x.2*y.2

theorem finite_pair_right_nondegenerate : ∀ y : V2,
    (∀ x : V2, finitePair x y = 0) → y = zero2 := by
  simp only [Prod.forall]
  decide

theorem generator_two_certificate :
    (4^3+4*2^3+15*2^3 : Nat) = 216 ∧
      (3*4^2 : Nat) = 48 ∧ 216 % 27 = 0 ∧ 216 % 81 ≠ 0 ∧
      48 % 3 = 0 ∧ 48 % 9 ≠ 0 ∧ (3 : Nat) > 2*1 := by
  decide

theorem generator_three_certificate :
    (3*1^3+8^3+20*2^3 : Nat) = 675 ∧
      (3*8^2 : Nat) = 192 ∧ 675 % 27 = 0 ∧ 675 % 81 ≠ 0 ∧
      192 % 3 = 0 ∧ 192 % 9 ≠ 0 ∧ (3 : Nat) > 2*1 := by
  decide

theorem unit_cubes_mod_nine : ∀ u : Fin 9,
    u.val % 3 ≠ 0 → u.val^3 % 9 = 1 ∨ u.val^3 % 9 = 8 := by
  decide

end ArithmeticNotes.Descent
