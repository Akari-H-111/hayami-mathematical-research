import ArithmeticNotes.Bilinear
import ArithmeticNotes.BilinearReconstruction
import Mathlib.Algebra.Group.Idempotent

/-! The two Leibniz identities for the difference observation over a commutative ring. -/

namespace BilinearRecovery

variable {K : Type*} [CommRing K]

/-- The original bilinear observation extended to commutative rings. -/
def ringObservation : (K × K) →ₗ[K] (K × K) →ₗ[K] K :=
  let diff := (AlgHom.fst K K K).toLinearMap - (AlgHom.snd K K K).toLinearMap
  diff.smulRight diff

theorem ringObservation_apply (a b : K × K) :
    ringObservation a b = δ a * δ b := rfl

def FirstLeibniz (L R : K × K → K) : Prop := ∀ a b c : K × K,
  ringObservation (a * b) c = L a * ringObservation b c + R b * ringObservation a c

def SecondLeibniz (L R : K × K → K) : Prop := ∀ a b c : K × K,
  ringObservation a (b * c) = R c * ringObservation a b + L b * ringObservation a c

/-- Testing just the first identity at `c = e` suffices since `δ e = 1`. -/
theorem productRule_of_first_at_e {L R : K × K → K}
    (h : ∀ a b, ringObservation (a * b) e =
      L a * ringObservation b e + R b * ringObservation a e) : ProductRule L R := by
  intro a b
  simpa [ringObservation_apply, δ, e] using h a b

theorem firstLeibniz_iff_productRule (L R : K × K → K) :
    FirstLeibniz L R ↔ ProductRule L R := by
  constructor
  · exact fun h => productRule_of_first_at_e (fun a b => h a b e)
  · intro h a b c
    simp only [ringObservation_apply, h a b, add_mul, mul_assoc]

/-- The other identity similarly recovers the rule by testing at `a = e`. -/
theorem secondLeibniz_iff_productRule (L R : K × K → K) :
    SecondLeibniz L R ↔ ProductRule L R := by
  constructor
  · intro h b c
    simpa [ringObservation_apply, δ, e, add_comm] using h e b c
  · intro h a b c
    simp only [ringObservation_apply, h b c, mul_add]
    ac_rfl

theorem leibniz_iff_productRule (L R : K × K → K) :
    FirstLeibniz L R ∧ SecondLeibniz L R ↔ ProductRule L R := by
  rw [firstLeibniz_iff_productRule, secondLeibniz_iff_productRule, and_self]

/-- Reconstruction requires no additivity or multiplicativity of the given functions. -/
theorem leibniz_iff_reconstruction (L R : K × K → K) :
    FirstLeibniz L R ∧ SecondLeibniz L R ↔ L = left (L e) ∧ R = right (L e) :=
  (leibniz_iff_productRule L R).trans (productRule_iff L R)

/-- Specialization to the field-valued characters in `Bilinear`. -/
theorem compatible_iff_productRule {F : Type*} [Field F] (L R : Character F) :
    Compatible L R ↔ ProductRule L R := by
  rw [← leibniz_iff_productRule]
  exact ⟨fun h => ⟨fun a b c => (h a b c).1, fun a b c => (h a b c).2⟩,
    fun h a b c => ⟨h.1 a b c, h.2 a b c⟩⟩

/-- An idempotent makes the reconstructed left action an algebra homomorphism. -/
def leftAlgHom (α : K) (h : IsIdempotentElem α) : (K × K) →ₐ[K] K where
  toFun := left α
  map_zero' := by simp [left, δ]
  map_one' := by simp [left, δ]
  map_add' := by intro a b; simp [left, δ]; ring
  map_mul' := (multiplicative_iff_of_defect (left_defect α)).mpr (by rw [pow_two]; exact h)
  commutes' := by intro r; simp [left, δ]

/-- The same idempotent gives the complementary right action. -/
def rightAlgHom (α : K) (h : IsIdempotentElem α) : (K × K) →ₐ[K] K where
  toFun := right α
  map_zero' := by simp [right, δ]
  map_one' := by simp [right, δ]
  map_add' := by intro a b; simp [right, δ]; ring
  map_mul' := (multiplicative_iff_of_defect (right_defect α)).mpr (by rw [pow_two]; exact h)
  commutes' := by intro r; simp [right, δ]

/-- Evaluation of the left character at `e` classifies ordered strict solutions. -/
def strictSolutionsEquiv (K : Type*) [CommRing K] :
    {p : ((K × K) →ₐ[K] K) × ((K × K) →ₐ[K] K) //
      FirstLeibniz p.1 p.2 ∧ SecondLeibniz p.1 p.2} ≃ {α : K // IsIdempotentElem α} where
  toFun p := ⟨p.val.1 e, by
    change p.val.1 e * p.val.1 e = p.val.1 e
    rw [← map_mul, show (e : K × K) * e = e by ext <;> simp [e]]⟩
  invFun α := ⟨(leftAlgHom α.val α.property, rightAlgHom α.val α.property),
    (leibniz_iff_productRule _ _).mpr (productRule α.val)⟩
  left_inv p := by
    obtain ⟨hl, hr⟩ := (leibniz_iff_reconstruction _ _).mp p.property
    apply Subtype.ext
    exact Prod.ext (AlgHom.ext fun a => (congrFun hl a).symm)
      (AlgHom.ext fun a => (congrFun hr a).symm)
  right_inv α := by
    apply Subtype.ext
    change left α.val e = α.val
    simp [left, δ, e]

end BilinearRecovery
