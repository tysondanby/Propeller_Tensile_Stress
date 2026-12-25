# Run with: julia --project=. test/runtests.jl
using Test
include("load_functions.jl")
load_functions(joinpath(@__DIR__, "..", "main.jl"))

@testset "Propeller_Tensile_Stress" begin
    R, rho, tipspeed = 0.2, 1240.0, 200.0
    omega = tipspeed / R
    uniform = (R, r -> 0.02, r -> 0.003)
    rs, sigma, A = getstresspoints(uniform, (rho, 62e6, tipspeed); npts = 250)
    exact = @. rho * omega^2 * (R^2 - rs^2) / 2       # uniform rotating bar
    @test maximum(abs, sigma .- exact) < 0.005 * exact[1]
    # stress goes with tip speed squared and with density, and not with the size of the section
    _, faster, _ = getstresspoints(uniform, (rho, 62e6, 2tipspeed))
    @test faster ≈ 4 .* sigma
    _, thicker, _ = getstresspoints((R, r -> 0.04, r -> 0.006), (2rho, 62e6, tipspeed))
    @test thicker ≈ 2 .* sigma
    # the shape functions pass through their three points
    f(x) = biquadraticfit(x, 0.0, 1.0, 0.3, 3.0, 1.0, 2.0)
    @test (f(0.0), f(0.3), f(1.0)) == (1.0, 3.0, 2.0)

    # free tip
    @test sigma[end] == 0
    # the yield strength sets the safety factor; together with the cases above, every input acts on an output
    @test safetyfactor(sigma, 62e6) ≈ 62e6 / sigma[1]
    _, longer, _ = getstresspoints((1.1R, r -> 0.02, r -> 0.003), (rho, 62e6, tipspeed))
    @test longer ≈ sigma                               # same tip speed: stress does not depend on radius
    _, tapered, _ = getstresspoints((R, r -> 0.02 - 0.05r, r -> 0.003), (rho, 62e6, tipspeed))
    @test tapered[1] < sigma[1]
end
