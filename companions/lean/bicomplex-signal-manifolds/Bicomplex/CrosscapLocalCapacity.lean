import Bicomplex.CrosscapCapacity
import Bicomplex.CrosscapNeighborhood

namespace Bicomplex
open scoped Topology

theorem crosscap_capacity_eq_zero {U : Set (ℝ × ℝ)} (hU : U ∈ 𝓝 (0 : ℝ × ℝ)) :
    crosscapCapacity U = 0 :=
  crosscap_capacity_eq_zero_of_support (crosscap_dyadic_tsupport_subset hU)

end Bicomplex
