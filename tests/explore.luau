-- Prints how the coupe handles. Not a test: for tuning. lune run tests/explore, or lune run tests/explore 1 for the first of Setups
local roblox=require("@lune/roblox") local CFrame,Vector3=roblox.CFrame,roblox.Vector3
local load = require("./load")
local W = load("tests/world")
local args = require("@lune/process").args
local setup = args[1] and load("src/Setups")[tonumber(args[1])].changes
local function go(kmh, change) local w = W.new({ kmh = kmh, change = change, setup = setup }); w:run(0.3, { throttle = 0.25, steer = 0 }); return w end
local function f(x) return string.format("%6.1f", x) end
do local w=W.new({ setup = setup }); local t=0; local a,b
 while t<40 do w:step({throttle=1,steer=0},60); t+=1/60; if not a and w:kmh()>=100 then a=t end; if not b and w:kmh()>=150 then b=t end end
 print("0-100",a,"0-150",b,"top",w:kmh(),"drift off line deg",w:heading()) end
do local w=go(100); local p=w.body.cframe.Position; local s=w:kmh(); while w:kmh()>1 do w:step({throttle=0,brake=1,steer=0},60) end; print("brake",f(s),"->0 m",(w.body.cframe.Position-p).Magnitude,w:heading()) end
for _,v in {60,80,110} do local w=go(v); local t=0; while math.abs(w.body.spin.Y)<math.rad(5) and t<1 do w:step({throttle=.25,steer=1},60) t+=1/60 end; print("turn-in",v,t) end
print("steady full lock, light throttle: most slide, speed, yaw")
for _,v in {50,70,90,120} do local w=go(v); local m=w:run(3,{throttle=.4,steer=1}); print(v,f(m),f(w:slip()),f(w:kmh()),f(math.deg(w.body.spin.Y))) end
print("full throttle + full lock 3s, then release 2s")
for _,v in {40,55,70,90,110} do local w=go(v); local m=w:run(3,{throttle=1,steer=1}); local s=w:slip(); local h=w:heading(); w:run(2,{throttle=.3,steer=0}); print(v,"most",f(m),"end",f(s),"after",f(w:slip()),"kmh",f(w:kmh())) end
print("handbrake flick .5s then throttle+countersteerless release")
for _,v in {50,70,90,110} do local w=go(v); local m=w:run(.5,{throttle=0,steer=1,handbrake=true}); local m2=w:run(1.5,{throttle=1,steer=1}); local s=w:slip(); local m3=w:run(2,{throttle=.3,steer=0}); print(v,f(m),"power",f(m2),f(s),"let go most",f(m3),"end",f(w:slip()),"kmh",f(w:kmh())) end
print("lift off in fast bend; brake in bend")
for _,v in {80,110,140} do local w=go(v); w:run(1,{throttle=.6,steer=.5}); local m=w:run(1.5,{throttle=0,steer=.5}); local w2=go(v); w2:run(1,{throttle=.6,steer=.5}); local m2=w2:run(1,{throttle=0,brake=1,steer=.5}); print(v,"lift",f(m),"brake",f(m2)) end
print("25 deg slide at 80, keys released")
for _,yaw in {0,40} do local w=go(80); w.body.cframe*=CFrame.Angles(0,math.rad(25),0); w.body.spin=Vector3.new(0,math.rad(yaw),0); local most=0; local over=0; local t=0; local settled for i=1,180 do w:step({throttle=.2,steer=0},60); local s=w:slip(); most=math.max(most,s); over=math.min(over,s); if math.abs(s)>3 then settled=i/60 end end; print("yaw",yaw,"most",f(most),"overshoot",f(over),"settled",settled) end
