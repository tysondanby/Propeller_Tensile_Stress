# julia --project=. validation/run_all.jl
using Plots
include(joinpath(@__DIR__, "..", "test", "load_functions.jl"))
load_functions(joinpath(@__DIR__, "..", "main.jl"))
R, rho, tipspeed = 0.2, 1240.0, 200.0
omega = tipspeed / R
exact(r) = rho * omega^2 * (R^2 - r^2) / 2
errors = Float64[]
ns = [25, 50, 100, 250, 500, 1000]
for n in ns
    rs, s, _ = getstresspoints((R, r -> 0.02, r -> 0.003), (rho, 62e6, tipspeed); npts = n)
    push!(errors, maximum(abs, s .- exact.(rs)) / exact(0.0))
    println("npts = $n: largest error ", round(100 * errors[end]; sigdigits = 3), " % of the root stress")
end
rs, s, _ = getstresspoints((R, r -> 0.02, r -> 0.003), (rho, 62e6, tipspeed))
mkpath(joinpath(@__DIR__, "figures"))
p1 = plot(rs ./ R, exact.(rs) ./ 1e6; label = "exact uniform bar", xlabel = "r / R", ylabel = "stress [MPa]")
scatter!(p1, rs[1:10:end] ./ R, s[1:10:end] ./ 1e6; label = "this script")
p2 = plot(ns, 100 .* errors; marker = :circle, label = "", xscale = :log10, yscale = :log10,
          xlabel = "number of points", ylabel = "largest error [% of root]")
savefig(plot(p1, p2; size = (900, 350), margin = 5Plots.mm), joinpath(@__DIR__, "figures", "uniform_bar.png"))
