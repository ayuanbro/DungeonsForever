local _, ns = ...

local CAP = 1

local function nowMs()
    if type(debugprofilestop) == "function" then
        local ok, v = pcall(debugprofilestop)
        if ok and type(v) == "number" then return v end
    end
    return 0
end

local function inCombat()
    return InCombatLockdown and InCombatLockdown() or false
end

local function profHook()
    if _G.DF_PROF == nil then return end
    local i = debug.getinfo(2, "Sl")
    if i and i.currentline and i.currentline > 0 then
        local k = tostring(i.short_src) .. ":" .. tostring(i.currentline)
        _G.DF_PROF[k] = (_G.DF_PROF[k] or 0) + 1
        _G.DF_PROF.__n = (_G.DF_PROF.__n or 0) + 1
    end
end

local function gateOf()
    local h = ns.ProfHost
    if type(h) ~= "table" then return nil end
    local dg = h.DG
    if type(dg) ~= "table" then return nil end
    return dg.Gate
end

function ns.ModulePaint(prefix)
    if type(prefix) ~= "string" then return nil end
    local qUrg, qNorm, qStep = {}, {}, {}
    local jobs, jobGen = {}, {}
    local paintBusy = false
    local pumpDeadline = 0

    local drv = CreateFrame("Frame", nil, UIParent)
    drv:SetSize(1, 1)
    drv:SetFrameStrata("BACKGROUND")
    drv:Show()
    local armed = false

    local function idleNow()
        return next(jobs) == nil and #qUrg == 0 and #qStep == 0 and #qNorm == 0
    end

    local function stepJob(key, gen)
        local j = jobs[key]
        if not j or j.gen ~= gen then return true end
        local cap = j.cap or CAP
        local t0 = nowMs()
        while true do
            if coroutine.status(j.co) == "dead" then break end
            local __r0 = nowMs()
            local ok, err = coroutine.resume(j.co)
            if _G.DF_PROBE and prefix == "Gear" then
                local __rd = nowMs() - __r0
                if __rd > (_G.DF_PROBE.maxResume or 0) then _G.DF_PROBE.maxResume = __rd; _G.DF_PROBE.maxResumeKey = tostring(key); _G.DF_PROBE.rsec = _G.DF_SECDISP or "?" end
                if __rd > 12 then
                    local okp, post = pcall(debug.getinfo, j.co, "Sl")
                    _G.DF_PROBE.slowTrace = string.format("%.0f", __rd) .. "ms @" .. (okp and post and (tostring(post.short_src) .. ":" .. tostring(post.currentline)) or ("fail:" .. tostring(post)))
                    local okt, tb = pcall(debug.traceback, j.co, "", 2)
                    if okt and type(tb) == "string" then
                        local lines = {}
                        for ln in tb:gmatch("[^\n]+") do lines[#lines+1] = ln; if #lines >= 6 then break end end
                        _G.DF_PROBE.slowStack = table.concat(lines, " || ")
                    end
                end
            end
            if not ok then
                _G.DF_LAST_PAINT_ERR = tostring(err)
                print("|cffff5040[" .. (ns.L and ns.L["无限副本手册"] or "DungeonsForever") .. ns.L["] 页面渲染出错（已停止该次渲染）：|r"] .. tostring(err))
                break
            end
            if coroutine.status(j.co) == "dead" then break end
            if nowMs() - t0 >= cap or nowMs() >= pumpDeadline then return false end
        end
        jobs[key] = nil
        if type(j.onDone) == "function" then pcall(j.onDone) end
        return true
    end

    local function pumpTick()
        local __pt0 = nowMs()
        local __dl = __pt0 + CAP
        pumpDeadline = __dl
        if next(jobs) ~= nil then
            local keys = {}
            for k in pairs(jobs) do keys[#keys + 1] = k end
            for i = 1, #keys do
                local k = keys[i]
                local j = jobs[k]
                if j then stepJob(k, j.gen) end
            end
        end
        if #qUrg > 0 then
            local keep = {}
            local qi, qn = 1, #qUrg
            while qi <= qn do
                local fn = qUrg[qi]
                qi = qi + 1
                local __q0 = nowMs()
                local ok, done = pcall(fn)
                if _G.DF_PROBE and prefix == "Gear" then local __qd = nowMs() - __q0; if __qd > (_G.DF_PROBE.maxTask or 0) then _G.DF_PROBE.maxTask = __qd; _G.DF_PROBE.sec = _G.DF_CURSEC or "?" end end
                if ok and done ~= true then keep[#keep + 1] = fn end
                if nowMs() >= __dl then break end
            end
            while qi <= qn do keep[#keep + 1] = qUrg[qi]; qi = qi + 1 end
            for i = qn, 1, -1 do qUrg[i] = nil end
            for i = 1, #keep do qUrg[i] = keep[i] end
        end
        if #qStep > 0 then
            local qi, qn = 1, #qStep
            while qi <= qn do
                local fn = qStep[qi]
                qi = qi + 1
                local __s0 = nowMs()
                pcall(fn)
                if _G.DF_PROBE and prefix == "Gear" then local __sd = nowMs() - __s0; if __sd > (_G.DF_PROBE.maxStep or 0) then _G.DF_PROBE.maxStep = __sd end end
                if nowMs() >= __dl then break end
            end
            if qi > 1 then
                local n = 0
                while qi <= qn do n = n + 1; qStep[n] = qStep[qi]; qi = qi + 1 end
                for i = #qStep, n + 1, -1 do qStep[i] = nil end
            end
        end
        if #qNorm > 0 and not inCombat() then
            local keep = {}
            local qi, qn = 1, #qNorm
            while qi <= qn do
                local fn = qNorm[qi]
                qi = qi + 1
                local __n0 = nowMs()
                local ok, done = pcall(fn)
                if _G.DF_PROBE and prefix == "Gear" then local __nd = nowMs() - __n0; if __nd > (_G.DF_PROBE.maxNorm or 0) then _G.DF_PROBE.maxNorm = __nd end end
                if ok and done ~= true then keep[#keep + 1] = fn end
                if nowMs() >= __dl then break end
            end
            while qi <= qn do keep[#keep + 1] = qNorm[qi]; qi = qi + 1 end
            for i = qn, 1, -1 do qNorm[i] = nil end
            for i = 1, #keep do qNorm[i] = keep[i] end
        end
        if _G.DF_PROBE and prefix == "Gear" then
            local __pd = nowMs() - __pt0
            _G.DF_PROBE.frames = (_G.DF_PROBE.frames or 0) + 1
            _G.DF_PROBE.ms = (_G.DF_PROBE.ms or 0) + __pd
            if __pd > (_G.DF_PROBE.max or 0) then _G.DF_PROBE.max = __pd end
            _G.DF_PROBE.qU = (_G.DF_PROBE.qU or 0) + #qUrg
            _G.DF_PROBE.qS = (_G.DF_PROBE.qS or 0) + #qStep
            _G.DF_PROBE.qN = (_G.DF_PROBE.qN or 0) + #qNorm
            if next(jobs) ~= nil then _G.DF_PROBE.jobs = (_G.DF_PROBE.jobs or 0) + 1 end
            _G.DF_PROBE.jobKeys = _G.DF_PROBE.jobKeys or {}
            for k in pairs(jobs) do _G.DF_PROBE.jobKeys[k] = (_G.DF_PROBE.jobKeys[k] or 0) + 1 end
        end
        if idleNow() then
            armed = false
            drv:SetScript("OnUpdate", nil)
        end
    end

    local function arm()
        if armed then return end
        armed = true
        drv:SetScript("OnUpdate", pumpTick)
    end

    local Idle = {}
    local Paint = {}
    local Step = {}
    local M = { Idle = Idle, Paint = Paint, Step = Step }

    function Idle.Add(fn)
        if type(fn) ~= "function" then return end
        qNorm[#qNorm + 1] = fn
        arm()
    end

    function Idle.Urgent(fn)
        if type(fn) ~= "function" then return end
        qUrg[#qUrg + 1] = fn
        arm()
    end

    function Idle.StepGC(frames, kb)
        local left = frames or 60
        Idle.Add(function()
            if left <= 0 then return true end
            left = left - 1
            collectgarbage("step", kb or 512)
            return false
        end)
    end

    function Paint.Run(key, body, onDone, cap)
        if type(body) ~= "function" and type(body) ~= "thread" then return end
        local gen = (jobGen[key] or 0) + 1
        jobGen[key] = gen
        jobs[key] = {
            co = type(body) == "thread" and body or coroutine.create(body),
            gen = gen,
            onDone = onDone,
            cap = cap or CAP,
        }
        if _G.DF_PROF and jobs[key].co then pcall(debug.sethook, jobs[key].co, profHook, "", 2000) end
        arm()
        return gen
    end

    function Paint.Active(key)
        return jobs[key] ~= nil
    end

    function Paint.Cancel(key)
        jobGen[key] = (jobGen[key] or 0) + 1
        jobs[key] = nil
    end

    function Step.Push(fn)
        if type(fn) ~= "function" then return end
        qStep[#qStep + 1] = fn
        arm()
    end

    function Step.Run()
    end

    function M.Phased(total, body, onFail)
        local Gate = gateOf()
        if type(collectgarbage) == "function" then
            pcall(collectgarbage, "setpause", 150)
            pcall(collectgarbage, "setstepmul", 300)
        end
        local co = type(body) == "thread" and body or coroutine.create(body)
        if _G.DF_PROF and co then pcall(debug.sethook, co, profHook, "", 2000) end
        if Gate and Gate.Begin then pcall(Gate.Begin, total) end
        local function restore()
            if type(collectgarbage) == "function" then
                pcall(collectgarbage, "restart")
                pcall(collectgarbage, "setpause", 200)
                pcall(collectgarbage, "setstepmul", 200)
            end
        end
        local function slice()
            local t0 = nowMs()
            while true do
                if coroutine.status(co) == "dead" then
                    restore()
                    if Gate and Gate.Finish then pcall(Gate.Finish) end
                    return true
                end
                local ok, err = coroutine.resume(co)
                if not ok then
                    restore()
                    _G.DF_LAST_BUILD_ERR = tostring(err)
                    if Gate and Gate.Finish then pcall(Gate.Finish) end
                    if type(onFail) == "function" then pcall(onFail) end
                    print("|cffff5040[" .. (ns.L and ns.L["无限副本手册"] or "DungeonsForever") .. ns.L["] 分帧构建出错（已跳过该块）：|r"] .. tostring(err))
                    return true
                end
                if Gate and Gate.Advance then pcall(Gate.Advance, 1) end
                if nowMs() - t0 >= CAP then return false end
            end
        end
        if not slice() then Idle.Urgent(slice) end
    end

    return M
end
