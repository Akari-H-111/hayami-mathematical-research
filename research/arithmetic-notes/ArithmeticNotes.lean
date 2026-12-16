import ArithmeticNotes.Bilinear
import ArithmeticNotes.BilinearReconstruction
import ArithmeticNotes.BilinearObservation
import ArithmeticNotes.ExceptionalFiber
import ArithmeticNotes.ExceptionalDifferential
import ArithmeticNotes.ExceptionalQuadratic
import ArithmeticNotes.Descent
import ArithmeticNotes.DescentSplit
import ArithmeticNotes.DescentThirdObservation
import ArithmeticNotes.Periods
import ArithmeticNotes.Reachability
import ArithmeticNotes.Towers
import ArithmeticNotes.Cyclotomic.Endpoint
import ArithmeticNotes.Cyclotomic.Values
import ArithmeticNotes.Cyclotomic.Saturation
import ArithmeticNotes.Cyclotomic.Weights
import ArithmeticNotes.Cyclotomic.GridWitness
import ArithmeticNotes.Cyclotomic.GridMinimum
import ArithmeticNotes.Cyclotomic.PlusOneWitness
import Lean.Util.CollectAxioms

open Lean in
run_cmd do
  let env ← getEnv
  for item in env.header.imports do
    if item.module == `Init || item.module == `Lean.Util.CollectAxioms then continue
    let some idx := env.getModuleIdx? item.module | throwError "Missing module {item.module}"
    let mut count : Nat := 0
    for decl in env.header.moduleData[idx.toNat]!.constants do
      if decl.isTheorem || decl.isDefinition || decl.isAxiom then
        let axioms ← collectAxioms decl.name
        for ax in axioms do
          unless #[`propext, `Classical.choice, `Quot.sound].contains ax do
            throwError "{decl.name} depends on {ax}"
        count := count + 1
    if count == 0 then throwError "No declarations found in {item.module}"
    logInfo m!"{item.module}: checked dependencies of {count} declarations"
