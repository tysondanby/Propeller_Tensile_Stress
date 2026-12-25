using Plots
function quadraticfit(r,y1,x1,c,y2,x2)
    num = (x1/x2)*(c-y2) + (x2/x1)*(y1-c)
    b = num/(x2-x1)
    a = ( -b*x1 - c + y1 ) / (x1^2)
    return a*r^2 + b*r +c
end

function halfquadraticfit(x,x1,y1,x2,y2)
    h = y1-y2
    L = x2-x1
    return h*(1-((x-x1)^2)/(L^2)) + y2
end

function biquadraticfit(x,x1,y1,x2,y2,x3,y3)
    if x < x2
        return halfquadraticfit(x,x2,y2,x1,y1)
    else
        return halfquadraticfit(x,x2,y2,x3,y3)
    end
end

function getstresspoints(geometry,params; npts = 250)
    R, chordexpresison, avgthicknessexpresison = geometry
    rho, sigma_y, tipspeed = params
    omega = tipspeed/R    
    dr = R/(npts-1)
    rs = collect(0:dr:R)
    As = @. chordexpresison(rs)*avgthicknessexpresison(rs)

    dFs = @. rho*As*rs*(omega^2)*dr
    #dFs[1] = dFs[1]/2 Taken care of in the sum step
    dFs[end] = dFs[end]/2

    Fs = similar(rs)
    for i = 1:1:(length(Fs)-1)
        Fs[i] = sum(dFs[i:end]) - dFs[i]/2
    end
    Fs[end] = 0.0                      # nothing lies outboard of the tip

    sigmas = @. Fs / As

    return rs, sigmas,As
end

safetyfactor(sigmas, sigma_y) = sigma_y / maximum(sigmas)

R = 0.1651

rootchord = 0.015
tipchord = 0.0105
maxchord = 0.035
rmaxchord = 0.047

rootavgthickness = 0.0095
tipavgthickness = 0.001
maxavgthickness = 0.0095
rmaxavgthickness = 0.001

rho = 1240.0
sigma_y = 62000000.0
tipspeed = 200.0

function chordexpression(r) 
    return biquadraticfit(r,0.0,rootchord,rmaxchord,maxchord,R,tipchord) 
end
function avgthicknessexpression(r) 
    return biquadraticfit(r,0.0,rootavgthickness,rmaxavgthickness,maxavgthickness,R,tipavgthickness) 
end

geometry = R, chordexpression, avgthicknessexpression
params = rho, sigma_y, tipspeed

rs, sigmas,As = getstresspoints(geometry,params)
println("peak tensile stress $(round(maximum(sigmas) / 1e6; digits = 1)) MPa, safety factor ",
        round(safetyfactor(sigmas, sigma_y); digits = 1), " (tension only: no bending or fatigue)")

p = plot(rs,sigmas/1000000,ylims = (0,1.3*maximum(sigmas)/1000000),ylabel = "Stress (MPA)", xlabel = "Distance from Hub (m)")