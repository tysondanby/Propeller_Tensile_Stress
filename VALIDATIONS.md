# Validation report: Propeller_Tensile_Stress

Tiers: 1 self-consistency, 2 empirical rules and formulas, 3 public test cases, 4 internal test cases (none yet).
Results below were run on 2026-12-25 on the `review-fixes` branch. The repository is archived (see README.md).

The tip tension was not zero (half an element's pull was left there); that was the whole of the error reported earlier.

## Summary

| Model | Tier | Main evidence | Error against tolerance | Blocks the next tier |
|---|---|---|---|---|
| Centrifugal tensile stress along the blade (`getstresspoints`) | 2 | exact rotating uniform bar; scales with density and tip speed squared | round-off (under 1e-12 of root stress), allowed 0.5 % | A published spin test or a finite-element benchmark of a tapered blade |

## How to run

    julia --project=. test/runtests.jl          # tier 1, seconds
    julia --project=. validation/run_all.jl

## Uniform rotating bar (tier 2)

**What is tested.** The summation along the blade against the closed-form stress of a bar of constant section.

**Method.** R = 0.2 m, 1240 kg/m^3, tip speed 200 m/s, constant chord and thickness, 25 to 1000 points.

**Reference.** stress(r) = rho omega^2 (R^2 - r^2) / 2, from the force balance of the part of the bar outside r.

**Result.** Exact to round-off from 25 to 1000 points: the summation is the trapezoidal rule, exact for a uniform bar. A tapered blade has a discretisation error that this case does not measure.

![Uniform rotating bar (tier 2)](validation/figures/uniform_bar.png)

**Tolerance.** 0.5 % of the root stress at 250 points, far below the uncertainty of printed-part strength.

**Not covered.** Bending from thrust, the real cross-section shape (area is taken as chord times mean thickness), hub details, fatigue, temperature.
