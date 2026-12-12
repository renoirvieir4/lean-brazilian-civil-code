import BrLaw.Cases

/-! Boundary examples and negative controls checked by `lake test`. -/

namespace BrLaw.Cases.Tests

open Reasoning

example : Prescription.period ⟨none, 12⟩ = .missing .classification := by decide
example : Prescription.period ⟨some .general, 9⟩ = .ok ⟨"205", "", 10, 1⟩ := by decide
example : Prescription.period ⟨some .rent, 3⟩ = .ok ⟨"206", "p3/I", 3, 0⟩ := by decide
example : Prescription.period ⟨some .founders, 1⟩ = .ok ⟨"206", "p3/VII/a", 3, 2⟩ := by decide

example : Penalty.excess ⟨100, 100, none, .pending⟩ = .blocked .withinPrincipal := by decide
example : Penalty.excess ⟨100, 101, none, .pending⟩ = .ok .prohibition := by decide
example : Penalty.reduction ⟨100, 50, some false, .pending⟩ = .review .excess := by decide
example : Penalty.reduction ⟨100, 50, some true, .pending⟩ = .ok .duty := by decide
example : Penalty.reduction ⟨100, 50, none, .affirmed⟩ = .ok .duty := by decide

example : Notice.notice ⟨.week, some false, .denied, .denied⟩ = .ok .fourDays := by decide
example : Notice.notice ⟨.other, some false, .denied, .denied⟩ = .review .gap := by decide
example : Notice.notice ⟨.monthOrMore, some false, .denied, .affirmed⟩ = .review .overlap := by decide
example : Notice.notice ⟨.other, some true, .pending, .pending⟩ = .blocked .stipulated := by decide

private def parcel : Possession.Facts := ⟨5, some false, .affirmed⟩
private def urban (area : Nat) := Possession.Route.urban area (some false) (some true) (some false)

example : Possession.check parcel (urban 250) = .ok () := by decide
example : Possession.check parcel (urban 251) = .blocked .area := by decide
example : Possession.check { parcel with publicProperty := none } (urban 250) = .missing .publicProperty := by decide
example : Possession.check parcel (.rural 500000 (some false) (some true) .affirmed) = .ok () := by decide
example : Possession.check parcel (.rural 500001 (some false) (some true) .affirmed) = .blocked .area := by decide
example : Possession.check parcel (.ordinary .affirmed .affirmed (some true) (some true) .pending) =
    .ok () := by decide
example : Possession.check { parcel with creditedYears := 15 } (.extraordinary none .pending) =
    .ok () := by decide

-- An actual catalog citation and controls on one hypothetical act.
private def cited : Catalog.Application := ⟨"413", "", 0, some .affirmed, some .denied⟩

set_option maxRecDepth 100000 in
example : Catalog.evaluate cited = .ok .duty := by decide +kernel

example : Catalog.gate { cited with exception := none } = .missing .exception := by decide
example : Catalog.gate { cited with trigger := none, exception := some .affirmed } =
    .blocked .exception := by decide
example : audit (ρ := String) [.ok .duty, .ok .permission] = .ok true := by decide
example : audit (ρ := String) [.ok .duty, .ok .prohibition] = .ok false := by decide
example : audit [.missing "scope", .ok .permission, .ok .prohibition] = .ok false := by decide
example : audit [.review "scope", .ok .permission] = .review "scope" := by decide
example : audit [.blocked "exception", .ok .prohibition] = .ok true := by decide

end BrLaw.Cases.Tests
