import P6Verify
import Lean.Elab.Command
import Lean.Util.CollectAxioms

/-!
Compile-time logical integrity verifier (`P6VerifyCheck`):
Inspects every declaration in `P6Verify.*` inside the Lean 4 kernel environment and enforces:
1. Zero project-declared `axiom`s (`0` hidden assumptions).
2. Zero `sorryAx` (`0` incomplete proofs).
3. Axiom dependencies restricted strictly to Lean 4's standard foundation
   `[propext, Quot.sound, Classical.choice]`.
4. At least `18` substantive hand-written public theorems across the `P6Verify` submodules.
-/

open Lean Elab Command in
def isCompilerAuxThmName (n : Name) : Bool :=
  n.isInternalDetail || n.hasMacroScopes ||
  n.components.any fun c =>
    match c with
    | .anonymous => false
    | .str _ s =>
      s.startsWith "_" || s.startsWith "eq_" || s.startsWith "brecOn" || s.startsWith "ibelow" ||
      s == "sizeOf_spec" || s == "ofNat_ctorIdx"
    | .num _ _ => true

open Lean Elab Command in
run_cmd do
  let allowed := [`propext, `Quot.sound, `Classical.choice]
  let env ← getEnv
  let mut totalKernelThms := 0
  let mut userWrittenThms := 0
  for (name, _) in env.constants.toList do
    let some idx := env.getModuleIdxFor? name | continue
    let modName := env.header.moduleNames[idx]!
    unless (`P6Verify).isPrefixOf modName do continue
    let kind := getOriginalConstKind? env name
    if kind == some .axiom then
      throwError "unexpected axiom declared in P6Verify: {name}"
    if kind == some .thm then
      totalKernelThms := totalKernelThms + 1
      unless isCompilerAuxThmName name do
        userWrittenThms := userWrittenThms + 1
    for dep in ← collectAxioms name do
      unless allowed.contains dep do
        throwError "theorem {name} depends on disallowed axiom {dep}"
  if userWrittenThms < 18 then
    throwError "expected >= 18 user-written P6Verify theorems, found {userWrittenThms}"
  logInfo m!"P6VerifyCheck OK: verified {userWrittenThms} hand-written theorems ({totalKernelThms} total kernel theorem constants; 0 sorry, 0 custom axioms)."
