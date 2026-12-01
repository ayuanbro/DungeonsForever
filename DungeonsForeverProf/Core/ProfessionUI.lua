local _, ns = ...
if type(ns) ~= "table" then ns = _G.DF_NS or {} end
local gns = _G.DF_NS

local function getFrom(key)
  local v = ns[key]
  if v ~= nil then return v end
  if type(gns) == "table" then return gns[key] end
  return nil
end

local function getDS() return getFrom("ProfDataStore") end
local function getCond() return getFrom("ProfConditions") end
local function getAPI() return getFrom("ProfAPI") end
local function getProfCfg() return getFrom("ProfessionsConfig") end
local function getPricingCfg() return getFrom("PricingConfig") end
local function getSolverCfg() return getFrom("SolverConfig") end
local function getUICfg() return getFrom("UIConfig") end
local function getRA() return getFrom("ProfRouteAuto") end
local function getDBMod() return getFrom("ProfDB") end
local function getEco() return getFrom("ProfEconomy") end
local function getGates() return getFrom("ProfGates") end
local function getRanks() return getFrom("ProfRanks") end
local function getSupply() return getFrom("ProfSupply") end
local function getMerge() return getFrom("ProfSourceMerge") end
local function getExec() return getFrom("ProfExecution") end
local function getFollow() return getFrom("ProfFollow") end
local function getRec() return getFrom("ProfRecovery") end
local function getHostBridge() return getFrom("ProfHostBridge") end
local function getTT() return getFrom("ProfTooltips") end
local function getEX() return getFrom("ProfMainExports") end
local function getBridge()
  local s = getFrom("ProfAuctionScanner")
  if s then return s end
  local hb = getHostBridge()
  return hb and hb.ExternalAuctionBridge and hb.ExternalAuctionBridge() or nil
end
local function getCDWatch() return getFrom("ProfCDWatch") end
local function getGatherRoutes() return getFrom("ProfGatheringRoutes") end
local function getSolverRun() return getFrom("ProfSolverRun") end
local function getHui()
  local hb = getHostBridge()
  return hb and hb.Hui and hb.Hui() or nil
end
local function getFont()
  local hb = getHostBridge()
  return hb and hb.Font and hb.Font() or nil
end
local function hostConst(name, dflt)
  local hb = getHostBridge()
  local v = hb and hb.Const and hb.Const(name)
  if v ~= nil then return v end
  return dflt
end
local function hostMedia(key)
  local hb = getHostBridge()
  return hb and hb.Media and hb.Media(key) or ""
end
local function hostLocale()
  local hb = getHostBridge()
  return hb and hb.Locale and hb.Locale() or "zhCN"
end

local L = setmetatable({}, {
  __index = function(_, k)
    local hb = getHostBridge()
    if hb and type(hb.L) == "function" then return hb.L(k) end
    return tostring(k)
  end,
})

local function Unpack(...)
  local hb = getHostBridge()
  if hb and type(hb.Unpack) == "function" then return hb.Unpack(...) end
  local fn = _G.unpack
  if type(fn) == "function" then return fn(...) end
end
local function MakeFS(...)
  local hb = getHostBridge()
  if hb and type(hb.MakeFS) == "function" then return hb.MakeFS(...) end
  return {}
end
local function NewButton(...)
  local hb = getHostBridge()
  if hb and type(hb.NewButton) == "function" then return hb.NewButton(...) end
  return {}
end
local function SetOutline(...)
  local hb = getHostBridge()
  if hb and type(hb.SetOutline) == "function" then return hb.SetOutline(...) end
end
local function SetButtonSelected(...)
  local hb = getHostBridge()
  if hb and type(hb.SetButtonSelected) == "function" then return hb.SetButtonSelected(...) end
end
local function hostColor(name, dflt)
  local hb = getHostBridge()
  return (hb and hb.Color and hb.Color(name)) or dflt
end
local C_GOLD = hostColor("C_GOLD", { 1, 0.82, 0 })
local C_GREEN = hostColor("C_GREEN", { 0.25, 0.85, 0.35 })
local C_GREY = hostColor("C_GREY", { 0.55, 0.55, 0.55 })
local C_DIM = hostColor("C_DIM", { 0.63, 0.63, 0.63 })
local C_WHITE = hostColor("C_WHITE", { 1, 1, 1 })
local C_TEXT = hostColor("C_TEXT", { 0.88, 0.88, 0.88 })
local C_HELP = { 0.58, 0.64, 0.74 }
local format = string.format

local function FSW(fs, dflt)
  if not (fs and fs.GetStringWidth) then return dflt or 0 end
  local ok, w = pcall(fs.GetStringWidth, fs)
  if ok and type(w) == "number" then return w end
  local t = fs.GetText and fs:GetText()
  if type(t) == "string" and #t > 0 then return #t * 7 end
  return dflt or 0
end

local CONTENT_W = hostConst("CONTENT_W", 940)
local PAGE_INSET = hostConst("PAGE_INSET", 12)
local ROW_CLASS = hostConst("ROW_CLASS", "Button")
local FALLBACK_ICON = hostConst("FALLBACK_ICON", "Interface\\Icons\\INV_Misc_QuestionMark")

local function refreshHostRefs()
  local hb = getHostBridge()
  if type(hb) ~= "table" then return nil end
  C_GOLD = hostColor("C_GOLD", C_GOLD)
  C_GREEN = hostColor("C_GREEN", C_GREEN)
  C_GREY = hostColor("C_GREY", C_GREY)
  C_DIM = hostColor("C_DIM", C_DIM)
  C_WHITE = hostColor("C_WHITE", C_WHITE)
  C_TEXT = hostColor("C_TEXT", C_TEXT)
  CONTENT_W = hostConst("CONTENT_W", CONTENT_W)
  PAGE_INSET = hostConst("PAGE_INSET", PAGE_INSET)
  ROW_CLASS = hostConst("ROW_CLASS", ROW_CLASS)
  FALLBACK_ICON = hostConst("FALLBACK_ICON", FALLBACK_ICON)
  return hb.Host and hb.Host() or nil
end

local function perfMark(tag)
  local hb = getHostBridge()
  if hb and hb.PerfMark then hb.PerfMark(tag) end
end

local function perfBegin(tag)
  local hb = getHostBridge()
  if hb and hb.PerfBegin then hb.PerfBegin(tag) end
end

local function pageVisible(page)
  local hb = getHostBridge()
  if hb and hb.PageVisible then return hb.PageVisible(page) end
  return (type(page) == "table" and type(page.IsVisible) == "function" and page:IsVisible()) and true or false
end

local function playSoundSafe(id)
  local hb = getHostBridge()
  if hb and hb.PlaySound then hb.PlaySound(id) end
end

local function uiTable()
  local cfg = getUICfg()
  return type(cfg) == "table" and cfg or {}
end

local function uiGeo(k, dflt)
  local g = uiTable().GEOMETRY
  local v = type(g) == "table" and g[k] or nil
  return v ~= nil and v or dflt
end

local function uiCol(k, dflt)
  local c = uiTable().COLORS
  local v = type(c) == "table" and c[k] or nil
  return v ~= nil and v or dflt
end

local function copyArray(src)
  local out = {}
  if type(src) ~= "table" then return out end
  for i = 1, #src do out[i] = src[i] end
  return out
end

local function copyMap(src)
  local out = {}
  if type(src) ~= "table" then return out end
  for k, v in pairs(src) do out[k] = v end
  return out
end

local function normalizeFaction(raw)
  if raw == "A" or raw == "Alliance" or raw == "a" then return "A" end
  if raw == "H" or raw == "Horde" or raw == "h" then return "H" end
  if raw == "N" or raw == "Neutral" or raw == "n" or raw == "B" or raw == "Both" then return "N" end
  return nil
end

local function raMod()
  return getRA()
end

local PD = (type(ns.ProfModule) == "table" and ns.ProfModule)
  or (type(gns) == "table" and type(gns.ProfModule) == "table" and gns.ProfModule)
  or {}
ns.ProfModule = PD
if type(gns) == "table" and gns ~= ns then
  gns.ProfModule = PD
end

local AH_NATIVE = "DungeonsForever"

function PD.AHStates()
    return "native", "native"
end

function PD.AHSourceName()
    return AH_NATIVE
end

function PD.AHEnableHint(short)
    return short and L["请扫描拍卖行"] or L["请在拍卖行点击「扫描行情」"]
end

function PD.AuctionatorState()
    local bridge = getBridge()
    local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    if snapshot and snapshot.status == "available" then
        return "ok"
    end
    local scan = bridge and bridge.FullScanStatus and bridge.FullScanStatus()
    if scan and (scan.status == "scanning" or scan.status == "processing") then
        return "loading"
    end
    return "noprice"
end

function PD.AuctionatorStatusText()
    local st = PD.AuctionatorState()
    if st == "loading" then return L["拍卖行价格读取中…"] end
    if st == "ok" then return L["拍卖行价格可用"] end
    return L["尚无拍卖行行情，请打开拍卖行点击「扫描行情」。"]
end

function PD.SnapshotAge(s)
    local ra = raMod()
    if ra and ra.SnapshotAge then return ra.SnapshotAge() end
    return s and s.snapshotAge, s and s.snapshotDays
end

function PD.ScanSnapshotText(extraOnly)
    local bridge = getBridge()
    local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    if not snapshot then return end
    if snapshot.status == "available" then
        local minutes = math.max(0, math.floor(((time and time() or 0) - snapshot.observedAt) / 60))
        local scan = bridge.FullScanStatus and bridge.FullScanStatus()
        if scan and (scan.status == "scanning" or scan.status == "processing") then
            return L["正在更新扫描，当前使用上次完整扫描"]
        elseif scan and (scan.status == "failed" or scan.status == "incomplete" or scan.status == "unverified" or scan.status == "cancelled") then
            return format(L["本次扫描未完成，沿用 %d 分钟前的完整扫描"], minutes)
        end
        if extraOnly then return nil end
        return format(L["使用 %d 分钟前的自建行情扫描"], minutes)
    elseif snapshot.status == "expired" then
        return L["完整扫描数据已超过 2 天，请打开拍卖行点击「扫描行情」更新。"]
    elseif snapshot.status == "mismatch" then
        return L["已保存的完整扫描与当前规则集或阵营不匹配，请在当前市场打开拍卖行点击「扫描行情」。"]
    elseif snapshot.status == "invalid" then
        return L["已保存的完整扫描数据无效，请打开拍卖行重新点击「扫描行情」。"]
    end
end

function PD.ScanHeadline()
    local bridge = getBridge()
    local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    local status = snapshot and snapshot.status
    if status == "expired" then return L["完整扫描数据已超过 2 天"] end
    if status == "mismatch" then return L["已保存的完整扫描与当前规则集或阵营不匹配"] end
    if status == "invalid" then return L["已保存的完整扫描数据无效"] end
    local scan = bridge and bridge.FullScanStatus and bridge.FullScanStatus()
    if scan and (status == nil or status == "missing") and scan.status == "noresponse" then
        return L["这次完整扫描没有得到拍卖行的回应"]
    end
    return PD.ScanSnapshotText()
end

function PD.ScanModeAdvice()
    return nil
end

function PD.ScanFixLines()
    local bridge = getBridge()
    local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    local st = bridge and bridge.FullScanStatus and bridge.FullScanStatus()
    local capture = st and st.status
    local partial = snapshot and snapshot.status == "expired" and snapshot.staleIncomplete
    local extSt = bridge and bridge.ExternalAHStatus and bridge.ExternalAHStatus() or nil
    local cdInfo = bridge and bridge.CooldownInfo and bridge.CooldownInfo() or nil
    local out = {}
    if capture == "noresponse" then
        out[#out + 1] = L["拍卖行没有返回扫描数据：距上次完整扫描不足 15 分钟时，服务器会忽略请求。"]
        if extSt and extSt.auctionatorReplicate then
            out[#out + 1] = L["检测到 Auctionator 已开启复制模式，建议在 Auctionator → 设置 → 高级 中取消勾选「默认使用较慢的备用扫描模式」。"]
        elseif cdInfo and type(cdInfo.source) == "string" and cdInfo.source ~= "" and cdInfo.source ~= "self" then
            local srcName = cdInfo.source == "external" and L["其他拍卖行插件"] or cdInfo.source
            out[#out + 1] = format(L["检测到 %s 近期发起过全量扫描并占用了 15 分钟冷却，请等冷却结束后再试。"], srcName)
        end
        out[#out + 1] = L["请等 15 分钟冷却结束后，在拍卖行顶部重新点击「扫描行情」，扫描期间不要关闭拍卖行。"]
        return out
    end
    if partial then
        out[#out + 1] = L["过期数据不完整：库存数量已被清理，本次只能按过期价格计算，库存按未知处理。"]
    elseif snapshot and snapshot.status == "expired" then
        out[#out + 1] = L["数据已过有效期；请打开拍卖行点击「扫描行情」，或点上面那行用过期数据算一次。"]
    else
        out[#out + 1] = L["请打开拍卖行点击顶部「扫描行情」按钮，等待进度完成即可更新价格与挂单深度。"]
    end
    if extSt and extSt.auctionatorReplicate then
        out[#out + 1] = L["冲突提示：Auctionator 开启了复制模式，可能与本插件争抢 15 分钟冷却，建议在 AU → 设置 → 高级 中关闭。"]
    end
    return out
end

function PD.AHReplicateFix()
    return L["请打开拍卖行点击顶部「扫描行情」按钮完成一次全量扫描。"]
end

function PD.ReplicateScanMessage(reason)
    if reason == "expired" or reason == "mismatch" or reason == "invalid" then
        return PD.ScanSnapshotText(), PD.ScanFixLines()
    end
    if reason == "scanRequired" or reason == "replicateScanRequired" or reason == "replicateModeDisabled" or reason == "replicateModeUnknown" then
        local bridge = getBridge()
        local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
        if snapshot and snapshot.status ~= "available" and snapshot.status ~= "missing" then
            return PD.ScanSnapshotText(), PD.ScanFixLines()
        end
        return L["尚无可用的完整扫描数据，请打开拍卖行点击顶部「扫描行情」完成一次扫描。"], PD.ScanFixLines()
    end
end

function PD.ReplicateScanWarning()
    local bridge = getBridge()
    if bridge and bridge.ReplicateScanReady and bridge.ReplicateScanReady() == true then return nil end
    if not (bridge and bridge.ReplicateScanReady) then
        local text, fix = PD.ReplicateScanMessage("scanRequired")
        return text, true, fix
    end
    local ready, reason = bridge.ReplicateScanReady()
    if ready == true then return nil end
    local text, fix = PD.ReplicateScanMessage(reason or "scanRequired")
    return text, true, fix
end

do
    local ra = raMod()
    local pc = getPricingCfg()
    PD.SNAP_STALE_SEC = (ra and ra.MaxStaleSeconds and ra.MaxStaleSeconds())
        or (type(pc) == "table" and pc.SUPPLY_MAX_AGE_SEC)
        or 172800
end

local function SnapAgePhrase(sec)
    sec = tonumber(sec)
    if not sec then return nil end
    if sec < 60 then return L["刚刚"] end
    if sec < 90 * 60 then
        return format(L["%d 分钟"], math.max(1, math.floor(sec / 60 + 0.5)))
    end
    if sec < 24 * 3600 then
        return format(L["%d 小时"], math.max(1, math.floor(sec / 3600 + 0.5)))
    end
    return format(L["%d 天"], math.max(1, math.floor(sec / 86400)))
end

function PD.PriceStampText(sec)
    if not sec then return nil end
    if sec < 60 then return L["价格快照：刚刚"] end
    if sec < 90 * 60 then
        return format(L["价格快照 %d 分钟前"], math.max(1, math.floor(sec / 60 + 0.5)))
    end
    if sec < 48 * 3600 then
        return format(L["价格快照 %d 小时前"], math.max(1, math.floor(sec / 3600 + 0.5)))
    end
    return format(L["价格快照 %d 天前"], math.floor(sec / 86400 + 0.5))
end

function PD.PriceStampDaysText(days)
    if (tonumber(days) or 0) <= 0 then return L["价格快照：今天"] end
    return format(L["价格快照 %d 天前"], days)
end

function PD.ScanCaptureText()
    local bridge = getBridge()
    local st = bridge and bridge.FullScanStatus and bridge.FullScanStatus()
    local status = st and st.status
    if status == "ready" then return L["扫描状态：已就绪（点击拍卖行顶部「扫描行情」）"], "ok" end
    if status == "scanning" then
        local pct = math.max(0, math.min(99, math.floor((tonumber(st and st.pct) or 0) * 100)))
        return format(L["扫描状态：正在读取拍卖行 %d%%"], pct), "warn"
    end
    if status == "processing" then
        local done, total = tonumber(st and st.done), tonumber(st and st.total)
        local pct = (done and total and total > 0) and math.floor(done / total * 100) or 0
        return format(L["扫描状态：正在整理数据 %d%%"], math.max(0, math.min(100, pct))), "warn"
    end
    if status == "noresponse" then return L["扫描状态：拍卖行没有回应"], "bad" end
    if status == "cancelled" then return L["扫描状态：已取消"], "warn" end
    if status == "complete" then return L["扫描状态：已完成"], "ok" end
    if status == "failed" or status == "incomplete" or status == "unverified" then return L["扫描状态：本次失败"], "bad" end
    return L["扫描状态：待扫描"], "warn"
end

function PD.AuctionParseText()
    local bridge = getBridge()
    local st = bridge and bridge.FullScanStatus and bridge.FullScanStatus()
    if not st or st.status ~= "processing" then return nil end
    local done, total = tonumber(st.done), tonumber(st.total)
    if done and total and total > 0 then
        local frac = math.max(0, math.min(1, done / total))
        return format(L["正在解析拍卖行数据 %d%%"], math.max(0, math.min(100, math.floor(frac * 100)))), frac
    end
    return L["正在解析拍卖行数据"]
end

function PD.ScanModeText()
    local bridge = getBridge()
    local cdInfo = bridge and bridge.CooldownInfo and bridge.CooldownInfo() or nil
    local left = (cdInfo and tonumber(cdInfo.left)) or (bridge and bridge.CooldownLeft and bridge.CooldownLeft()) or 0
    if left > 0 then
        local m = math.floor(left / 60)
        local s = math.floor(left % 60)
        local src = cdInfo and cdInfo.source or nil
        if type(src) == "string" and src ~= "" and src ~= "self" then
            local srcName = src == "external" and L["其他拍卖行插件"] or src
            return format(L["扫描冷却：剩余 %02d:%02d（%s）"], m, s, srcName), "warn"
        end
        return format(L["扫描冷却：剩余 %02d:%02d"], m, s), "warn"
    end
    return L["扫描冷却：就绪"], "ok"
end

function PD.ScanSnapshotAgeText()
    local bridge = getBridge()
    local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    if not snapshot then return L["上次完整扫描：无法读取"], "bad" end
    local scan = bridge and bridge.FullScanStatus and bridge.FullScanStatus()
    local capture = scan and scan.status
    if snapshot.status == "missing" and capture == "scanning" then
        return L["上次完整扫描：正在扫描，等拍卖行返回"], "warn"
    end
    if snapshot.status == "missing" and capture == "processing" then
        local done, total = tonumber(scan.done), tonumber(scan.total)
        local pct = (done and total and total > 0) and math.floor(done / total * 100) or 0
        return format(L["上次完整扫描：正在整理数据 %d%%"], math.max(0, math.min(100, pct))), "warn"
    end
    if snapshot.status == "missing" and capture == "noresponse" then
        return L["上次完整扫描：这次扫描没有得到回应"], "bad"
    end
    if snapshot.status == "expired" then
        local stamp = tonumber(snapshot.observedAt)
        if not stamp or stamp <= 0 then return L["上次完整扫描：已超过 2 天有效期"], "bad" end
        local age = SnapAgePhrase(math.max(0, (time and time() or 0) - stamp))
        if age then return format(L["上次完整扫描：%s前，已超过 2 天有效期"], age), "bad" end
        return L["上次完整扫描：已超过 2 天有效期"], "bad"
    end
    if snapshot.status == "mismatch" then return L["上次完整扫描：规则集或阵营不匹配"], "bad" end
    if snapshot.status == "invalid" then return L["上次完整扫描：数据无效"], "bad" end
    if snapshot.status == "available" then
        local stamp = tonumber(snapshot.observedAt)
        local age = stamp and SnapAgePhrase(math.max(0, (time and time() or 0) - stamp))
        if age then return format(L["上次完整扫描：%s前"], age), "ok" end
        return L["上次完整扫描：已就绪"], "ok"
    end
    return L["上次完整扫描：无记录"], "bad"
end

local SCAN_OK_C = { 0.55, 0.85, 0.6 }
local SCAN_WARN_C = { 0.95, 0.8, 0.4 }
local SCAN_BAD_C = { 0.98, 0.5, 0.42 }
local SCAN_HEAD_C = { 0.74, 0.76, 0.82 }

local function ScanCheckLine(text, level)
    local c = SCAN_BAD_C
    if level == "ok" then c = SCAN_OK_C elseif level == "warn" then c = SCAN_WARN_C end
    return { text, c, level }
end

function PD.ScanSelfCheck()
    local bridge = getBridge()
    if not bridge then return nil end
    local t1, l1 = PD.ScanCaptureText()
    local t2, l2 = PD.ScanModeText()
    local t3, l3 = PD.ScanSnapshotAgeText()
    local lines = {
        { L["为什么无法重新计算："], SCAN_HEAD_C },
        ScanCheckLine(t1, l1),
        ScanCheckLine(t2, l2),
        ScanCheckLine(t3, l3),
    }
    local extSt = bridge.ExternalAHStatus and bridge.ExternalAHStatus() or nil
    if extSt and extSt.auctionatorReplicate then
        lines[#lines + 1] = ScanCheckLine(L["冲突警告：Auctionator 已开启复制模式，建议在 AU → 设置 → 高级 中关闭"], "warn")
    end
    return lines
end

function PD.ScanForceOffer()
    local bridge = getBridge()
    if not (bridge and bridge.ForceExpiredWindow) then return false end
    local snapshot=bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    return (snapshot and snapshot.status=="expired" and snapshot.canForce) and true or false
end

function PD.ScanForcedText()
    local bridge = getBridge()
    local snapshot=bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    if not (snapshot and snapshot.forced) then return nil end
    local stamp=tonumber(snapshot.observedAt)
    if not stamp or stamp<=0 then return L["本次使用过期数据计算"] end
    local age=SnapAgePhrase(math.max(0,(time and time() or 0)-stamp))
    if age then return format(L["本次使用 %s前的过期数据计算"],age) end
    return L["本次使用过期数据计算"]
end

function PD.UseExpiredScan()
    local bridge = getBridge()
    if not (bridge and bridge.ForceExpiredWindow) then return end
    bridge.ForceExpiredWindow(180)
    local ra = raMod()
    if ra and ra.ResetPrices then ra.ResetPrices() end
    if PD.DoRecalc then PD.DoRecalc(PD.cur) end
end

function PD.DoRecalc(slug)
    slug = slug or PD.cur
    if not slug or PD.cur ~= slug then return end
    local follow = getFollow()
    if follow and follow.SuspendAutoTrack then follow.SuspendAutoTrack(slug, "recalculate") end
    local ra = raMod()
    if ra and ra.EndExecution then
        ra.EndExecution(slug)
    else
        local T = getExec()
        if T and T.End then T.End(slug, "ended") end
    end
    PD.exclusionsOpen = false
    if PD.autoPage == "exclusions" then PD.autoPage = "route" end
    PD.ClearPlanCache(slug)
    PD.exactFailed = {}
    local E = getEco()
    if E and E.ApplyPolicies then E.ApplyPolicies(slug) end
    if ra and ra.ResetPrices then ra.ResetPrices() end
    if ra and ra.Invalidate then ra.Invalidate() end
    if PD.policyDirty then PD.policyDirty[slug] = nil end
    if PD.autoPage == "log" then PD.autoPage = "route" end
    local learned = PD.ProfLearned and PD.ProfLearned() or {}
    local opts = PD.BuildLvOpts(slug, learned[slug] and learned[slug].cur)
    opts.target = PD.LvTarget(slug)
    local result
    if PD.AutoRouteEnabled(slug) then
        if ra and ra.Recalculate then result = ra.Recalculate(slug, opts) end
    elseif ra and ra.FixedPlan then result = ra.FixedPlan(slug, opts) end
    if result then
        PD.autoSnapshot, PD.autoSnapshotSlug = result, slug
        PD.autoKey = PD.PlanKeyOf(slug, opts)
        PD.autoExact = result.planVersion == 2
    end
    PD.RequestRender()
    playSoundSafe(1)
end

function PD.BlockingLearningGaps(plan)
    if not plan or plan.learningBlocked==false then return {} end
    return plan.blockingLearningGaps or plan.learningGaps or {}
end

function PD.PlanLearningBlocked(plan)
    if not plan or plan.targetReached or plan.status=="searching" then return false end
    if plan.learningBlocked~=nil then return plan.learningBlocked end
    return plan.learningComplete==false and #PD.BlockingLearningGaps(plan)>0
end

function PD.SnapshotBadgeState(s)
    s = s or {}
    if not next(s) then return "no_plan" end
    if s.notCalculated then return "not_calculated" end
    if s.referenceOnly then return "recipe_reference" end
    if s.diagnosticPolicyChanged or s.status=="recalculate_required" then return "rules_changed" end
    if PD.PlanLearningBlocked(s) then return "learning_unknown" end
    if s.auctionSupplyShortages and #s.auctionSupplyShortages>0 then return "stock_short" end
    if s.status == "infeasible" then return "no_route" end
    if s.planVersion == 2 and s.completeCost == false then
        if s.status == "searching" then return s.restoring and "restoring" or "calculating" end
        return "incomplete"
    end
    if s.staleReason=="supply" then return "stock_changed" end
    if s.supplyComplete==false then return "stock_unknown" end
    local st = s.planVersion~=2 and PD.AuctionatorState() or "ready"
    if st == "missing" then return "missing" end
    if st == "disabled" then return "disabled" end
    if st == "loading" then return "loading" end
    if st == "noprice" then return "noprice" end
    local sec = tonumber((PD.SnapshotAge(s)))
    if not sec and (s.priced or s.planVersion == 2) and raMod() and raMod().SnapshotAge then
        sec = tonumber(raMod().SnapshotAge())
    end
    if sec and sec >= PD.SNAP_STALE_SEC then return "stale", sec end
    if s.planVersion == 2 then
        if (s.np or 0) > 0 then return "unpriced" end
        if s.recoveryBudgetFallback then return "budget_low" end
        return "verified", sec
    end
    if s.priced then
        if sec then return "frame", sec end
        return "ageunknown"
    end
    return "incomplete"
end

function PD.SnapshotBadgeText(s)
    local st, sec = PD.SnapshotBadgeState(s)
    local bridge = getBridge()
    local snapshot = bridge and bridge.FullScanSnapshotStatus and bridge.FullScanSnapshotStatus()
    if snapshot and snapshot.status=="available" then
        if st=="stock_changed" or st=="stale" then return L["路线待重算"],0.95,0.75,0.4 end
        if st=="stock_unknown" then return L["部分物品库存未知"],0.95,0.75,0.4 end
        if st=="incomplete" then return L["路线待核对"],0.95,0.75,0.4 end
        if st=="unpriced" or st=="noprice" then return L["价格待补全"],0.95,0.75,0.4 end
    end
    if st == "no_plan" then return nil end
    if st == "not_calculated" then return L["待计算"], 0.95, 0.78, 0.42 end
    if (not snapshot or snapshot.status~="available")
        and (st=="verified" or st=="frame" or st=="ageunknown") then
        return L["请扫描拍卖行"],0.95,0.75,0.4
    end
    if st=="recipe_reference" then return L["配方资料待补全"],0.95,0.75,0.4 end
    if st == "learning_reference" then return L["含未知学习来源"], 0.95, 0.75, 0.4 end
    if st == "rules_changed" then return L["路线待重算"], 0.95, 0.75, 0.4 end
    if st == "learning_unknown" then return L["资料待补"], 0.95, 0.75, 0.4 end
    if st == "restoring" then return L["恢复中"], 0.95, 0.75, 0.4 end
    if st == "calculating" then return L["计算中"], 0.95, 0.75, 0.4 end
    if st == "no_route" then return L["无可用路线"], 0.95, 0.75, 0.4 end
    if st == "incomplete" then return L["请扫描拍卖行"], 0.95, 0.75, 0.4 end
    if st == "stock_changed" then return L["请扫描拍卖行"], 0.95, 0.75, 0.4 end
    if st == "stock_short" then return L["库存不足"], 0.95, 0.75, 0.4 end
    if st == "stock_unknown" then return L["请扫描拍卖行"], 0.95, 0.75, 0.4 end
    if st == "missing" then return L["未安装拍卖行插件"], 0.95, 0.75, 0.4 end
    if st == "disabled" then return L["拍卖行插件未启用"], 0.95, 0.75, 0.4 end
    if st == "loading" then return L["拍卖行价格读取中…"], 0.95, 0.75, 0.4 end
    if st == "stale" then return L["请扫描拍卖行"], 0.9, 0.35, 0.35 end
    if st == "noprice" then return L["请扫描拍卖行"], 0.9, 0.35, 0.35 end
    if st == "unpriced" then return L["请扫描拍卖行"], 0.95, 0.75, 0.4 end
    if st == "budget_low" then return L["预算不足"], 0.98, 0.52, 0.38 end
    if st == "verified" then
        local age = SnapAgePhrase(sec)
        if age then return format(L["已核实 · 快照 %s"], age), 0.55, 0.85, 0.6 end
        return L["已核实"], 0.55, 0.85, 0.6
    end
    if st == "frame" then
        local age = SnapAgePhrase(sec)
        if age then return L["价格快照"] .. " " .. age, 0.55, 0.85, 0.6 end
    end
    return L["价格快照"], 0.55, 0.85, 0.6
end

PD.CARD_INSET = PAGE_INSET
PD.CARD_TOP = 8
PD.NAV_PAD = 8
PD.NAV_X, PD.NAV_TOP = PD.CARD_INSET + PD.NAV_PAD, PD.CARD_TOP + PD.NAV_PAD
PD.NAV_W = (hostLocale() == "enUS") and uiGeo("NAV_W_EN", 184) or uiGeo("NAV_W_ZH", 148)
PD.NAV_FS, PD.NAV_ICON = uiGeo("NAV_FS", 16), uiGeo("NAV_ICON", 20)
PD.NAV_ITEM_H, PD.NAV_GROUP_H, PD.NAV_GAP = uiGeo("NAV_ITEM_H", 24), uiGeo("NAV_GROUP_H", 26), uiGeo("NAV_GAP", 8)
PD.NAV_LV_FS = 14
PD.CARD_NAV_R = PD.CARD_INSET + PD.NAV_W + 2 * PD.NAV_PAD
PD.RIGHT_X = PD.CARD_NAV_R + (hostConst("GUTTER", 8)) + 8
PD.RIGHT_W = CONTENT_W - PD.RIGHT_X - PD.CARD_INSET
PD.SUB_Y, PD.SUB_H, PD.SUB_W, PD.SUB_STEP = PD.CARD_TOP + 8, uiGeo("SUB_H", 24), uiGeo("SUB_W", 76), uiGeo("SUB_STEP", 84)
PD.SUB2_Y = PD.SUB_Y + PD.SUB_H + 8
PD.BODY_TOP = PD.SUB_Y + PD.SUB_H + 8
PD.BODY_TOP2 = PD.SUB2_Y + PD.SUB_H + 8
PD.BODY_BOT = PD.CARD_INSET + 8
PD.SUB2_DEF = { { key = "doc", text = L["传承与营地"] },
                { key = "mgr", text = L["冷却管理"] } }
PD.subTab = "doc"

function PD.HasCooldownRecipes(slug)
    slug = slug or PD.cur
    if not slug or slug == "__index" then return false end
    local cw = getCDWatch()
    if cw and type(cw.HasCooldownRecipes) == "function" then
        return cw.HasCooldownRecipes(slug) == true
    end
    return false
end

function PD.HasOverviewSubtabs(slug)
    slug = slug or PD.cur
    if not slug or slug == "__index" or slug == "comprehension" or slug == "poisons" or slug == "crates" then
        return false
    end
    return true
end

function PD.BodyTop()
    if PD.tab == "overview" and not PD.setOpen and PD.HasOverviewSubtabs(PD.cur) then return PD.BODY_TOP2 end
    return PD.BODY_TOP
end
PD.FAC_ICON = {
    a = hostMedia("FactionAlliance"),
    h = hostMedia("FactionHorde"),
}
PD.TOOL_H, PD.TOOL_GAP, PD.TOOL_W = 24, 8, 72
PD.TOOL_BODY_GAP = 8
PD.ROW_H, PD.ROW_H1, PD.TEXT_H = uiGeo("ROW_H", 34), uiGeo("ROW_H1", 24), 24

do
    local dbMod = getDBMod()
    local def = type(dbMod) == "table" and dbMod.SETTING_DEF
    PD.SETTING_DEF = copyMap(def)
    if PD.SETTING_DEF.greyPassed == nil then PD.SETTING_DEF.greyPassed = true end
    if PD.SETTING_DEF.hlCurrent == nil then PD.SETTING_DEF.hlCurrent = true end
    if PD.SETTING_DEF.autoRoute == nil then PD.SETTING_DEF.autoRoute = true end
    if PD.SETTING_DEF.autoOnlyAH == nil then PD.SETTING_DEF.autoOnlyAH = true end
    if PD.SETTING_DEF.autoUseBagMaterials == nil then PD.SETTING_DEF.autoUseBagMaterials = false end
    if PD.SETTING_DEF.autoConsiderAuctionSupply == nil then PD.SETTING_DEF.autoConsiderAuctionSupply = false end
    if PD.SETTING_DEF.autoBuyLimitedFormulas == nil then PD.SETTING_DEF.autoBuyLimitedFormulas = false end
    if PD.SETTING_DEF.autoAllowDropFormulas == nil then PD.SETTING_DEF.autoAllowDropFormulas = false end
    if PD.SETTING_DEF.autoAllowCurrencyFormulas == nil then PD.SETTING_DEF.autoAllowCurrencyFormulas = false end
    if PD.SETTING_DEF.autoExcludeQuestRecipes == nil then PD.SETTING_DEF.autoExcludeQuestRecipes = true end
    if PD.SETTING_DEF.autoExcludeQuestTrainers == nil then PD.SETTING_DEF.autoExcludeQuestTrainers = true end
    if PD.SETTING_DEF.autoExcludeQuestVendors == nil then PD.SETTING_DEF.autoExcludeQuestVendors = true end
    if PD.SETTING_DEF.autoExcludeInstanceVendors == nil then PD.SETTING_DEF.autoExcludeInstanceVendors = true end
    if PD.SETTING_DEF.autoExcludeInstanceTrainers == nil then PD.SETTING_DEF.autoExcludeInstanceTrainers = true end
    if PD.SETTING_DEF.autoExcludeT2CampStations == nil then PD.SETTING_DEF.autoExcludeT2CampStations = true end
    if PD.SETTING_DEF.autoExcludeT3CampStations == nil then PD.SETTING_DEF.autoExcludeT3CampStations = true end
    if PD.SETTING_DEF.autoScheme == nil then PD.SETTING_DEF.autoScheme = "cost" end
    if PD.SETTING_DEF.autoSecondaryLeveling == nil then PD.SETTING_DEF.autoSecondaryLeveling = false end
    if PD.SETTING_DEF.autoRouteRiskMode == nil then PD.SETTING_DEF.autoRouteRiskMode = "expected" end
    if PD.SETTING_DEF.autoReserveMode == nil then PD.SETTING_DEF.autoReserveMode = "safe" end
    if PD.SETTING_DEF.auctionRecoveryEnabled == nil then PD.SETTING_DEF.auctionRecoveryEnabled = true end
    if PD.SETTING_DEF.recoveryFeePercent == nil then
        local pc = getPricingCfg()
        PD.SETTING_DEF.recoveryFeePercent = (type(pc) == "table" and pc.DEFAULT_RECOVERY_FEE_PCT) or 5
    end
    if PD.SETTING_DEF.recoveryBudgetCopper == nil then PD.SETTING_DEF.recoveryBudgetCopper = 0 end
    if PD.SETTING_DEF.autoCraftTools == nil then PD.SETTING_DEF.autoCraftTools = true end
    if PD.SETTING_DEF.autoFromCurrent == nil then PD.SETTING_DEF.autoFromCurrent = true end
    if PD.SETTING_DEF.autoStartSkill == nil then PD.SETTING_DEF.autoStartSkill = 1 end
end
PD.RECOVERY_FEES = { 0, 5, 10, 15, 20 }
PD.RECOVERY_BUDGETS_GOLD = { 50, 100, 200, 500, 1000 }

PD.GATHER_SLUGS = { mining = true, herbalism = true, skinning = true, fishing = true }
PD.SETTING_TOG_MAX = 28
PD.SETTING_HELP_MAX = 32
local function ProfDB()
    local dbMod = getDBMod()
    if type(dbMod) == "table" and type(dbMod.Get) == "function" then
        return dbMod.Get().prof
    elseif type(dbMod) == "function" then
        return dbMod().prof
    end
    return {}
end

local function RememberLast()
    if PD.cur and PD.cur ~= "__index" then
        local db = ProfDB()
        db.lastSlug = PD.cur
        db.lastTab = PD.tab
    end
end
do
    local dbMod = getDBMod()
    local keys = type(dbMod) == "table" and dbMod.PROF_SETTING_KEYS
    PD.PROF_SETTING_KEYS = copyMap(keys)
    if next(PD.PROF_SETTING_KEYS) == nil then
        PD.PROF_SETTING_KEYS = {
            autoRoute = true, autoScheme = true, autoOnlyAH = true, autoConsiderAuctionSupply = true,
            autoUseBagMaterials = true, autoBuyLimitedFormulas = true, autoAllowDropFormulas = true,
            autoAllowCurrencyFormulas = true, autoExcludeQuestRecipes = true, autoExcludeQuestTrainers = true,
            autoExcludeQuestVendors = true, autoExcludeInstanceVendors = true, autoExcludeInstanceTrainers = true,
            autoExcludeT2CampStations = true, autoExcludeT3CampStations = true,
            autoSecondaryLeveling = true, autoFromCurrent = true,
            autoStartSkill = true, autoCraftTools = true, auctionRecoveryEnabled = true,
            recoveryFeePercent = true, recoveryBudgetCopper = true, autoRouteRiskMode = true, autoReserveMode = true,
        }
    end
    PD.PROF_SETTING_KEYS.recoveryBudgetCopper = true
end

function PD.AutoStartSkillOf(slug, current)
    local dbMod = getDBMod()
    if type(dbMod) == "table" and type(dbMod.AutoStartSkillOf) == "function" then
        return dbMod.AutoStartSkillOf(slug or PD.cur, current)
    end
    if PD.Setting("autoFromCurrent", slug) then
        local lv = tonumber(current)
        return lv and math.max(1, math.floor(lv)) or 1
    end
    local n = tonumber(PD.SettingRaw("autoStartSkill", slug)) or 1
    if n < 1 then n = 1 elseif n > (PD.LV_CAP or 300) then n = (PD.LV_CAP or 300) end
    return math.floor(n)
end

function PD.SetStartSkill(v)
    local n = tonumber(v)
    if not n then return end
    n = math.floor(n)
    local cap = PD.LV_CAP or 300
    if n < 1 then n = 1 elseif n > cap then n = cap end
    if tonumber(PD.SettingRaw("autoStartSkill")) == n then return end
    PD.SetSettingRaw("autoStartSkill", n)
    PD.MarkRouteStale(PD.cur, "settings")
end

function PD.FixedOnly(slug)
    slug = slug or PD.cur
    if type(slug) ~= "string" then return false end
    local cfg = getProfCfg()
    local entry = type(cfg) == "table" and type(cfg.BY_SLUG) == "table" and cfg.BY_SLUG[slug]
    if type(entry) == "table" then return entry.fixedOnly == true end
    return slug == "first-aid" or slug == "poisons"
end

function PD.SettingRaw(k, slug)
    slug = slug or PD.cur
    local dbMod = getDBMod()
    if type(dbMod) == "table" and type(dbMod.SettingRaw) == "function" then
        local v = dbMod.SettingRaw(k, slug)
        if k == "autoRouteRiskMode" then
            return v == "quantile" and "quantile" or "expected"
        elseif k == "autoReserveMode" then
            return v == "expected" and "expected" or "safe"
        end
        return v
    end
    if k == "autoLearnedOnly" or k == "autoAllowUnknownLearning" or k == "autoSkipUnpricedFormulas"
       or k == "autoNoFormula" or k == "autoSkillBudget" or k == "autoResidualMass" or k == "computationSpeed" then
        return nil
    end
    if k == "recoveryEnabled" then
        if PD.FixedOnly(slug) then return false end
        return PD.SettingRaw("autoScheme", slug) == "net"
    end
    if PD.FixedOnly(slug) then
        if k == "autoRoute" then return false end
        if k == "autoScheme" then return "fixed" end
    end
    local db = ProfDB()
    local values = PD.PROF_SETTING_KEYS[k] and db.professionSettings and db.professionSettings[slug]
    local v = values and values[k]
    if v == nil then v = db[k] end
    if k == "autoScheme" then
        return v == "net" and "net" or "cost"
    end
    if k == "autoRouteRiskMode" then
        return v == "quantile" and "quantile" or "expected"
    elseif k == "autoReserveMode" then
        return v == "expected" and "expected" or "safe"
    end
    if v == nil then return PD.SETTING_DEF[k] end
    return v
end

function PD.SettingDefault(k, slug)
    slug = slug or PD.cur
    local dbMod = getDBMod()
    if type(dbMod) == "table" and type(dbMod.SettingDefault) == "function" then
        return dbMod.SettingDefault(k, slug)
    end
    if PD.FixedOnly(slug) then
        if k == "autoRoute" then return false end
        if k == "autoScheme" then return "fixed" end
    end
    local profDef = type(dbMod) == "table" and type(dbMod.PROF_SETTING_DEF) == "table" and dbMod.PROF_SETTING_DEF[slug]
    if type(profDef) == "table" and profDef[k] ~= nil then
        return profDef[k]
    end
    return PD.SETTING_DEF[k]
end

function PD.Setting(k, slug) return PD.SettingRaw(k, slug) and true or false end

function PD.BagMaterialsAvailable(slug)
    slug = slug or PD.cur
    return PD.AutoRouteEnabled and PD.AutoRouteEnabled(slug)
        and not PD.CookingFishingMode(slug) and not PD.FixedOnly(slug) or false
end

function PD.RecoveryModeActive(slug, plan)
    slug = slug or PD.cur
    if slug == "mining" then return false end
    if PD.FixedOnly(slug) or PD.CookingFishingMode(slug) then return false end
    if not (PD.AutoRouteEnabled and PD.AutoRouteEnabled(slug)) then return false end
    if PD.SettingRaw("autoScheme", slug) ~= "net" then return false end
    if type(plan) == "table" and plan.scheme and plan.scheme ~= "net" then return false end
    return true
end

function PD.ChangeRouteSetting(key, value, slug)
    local ra = raMod()
    local xp = getExec()
    if key == "autoReserveMode" then
        PD.SetSettingRaw(key, value, slug)
        local plans = {
            ra and ra.Peek and ra.Peek(slug) or false,
            xp and xp.GetPlan and xp.GetPlan(slug) or false,
            PD.autoSnapshotSlug == slug and PD.autoSnapshot or false,
        }
        for _, plan in ipairs(plans) do
            if type(plan) == "table" then
                plan.reserveMode = value
                if type(plan.reserve) == "table" then
                    plan.reserve.enabled = (value == "safe")
                    plan.reserve.mode = value
                end
            end
        end
        local follow = getFollow()
        if follow then
            if follow.InvalidateRoute then pcall(follow.InvalidateRoute) end
            if follow.Paint then pcall(follow.Paint) end
        end
        PD.RequestRender()
        return
    end
    if ra and ra.Cancel then ra.Cancel(slug, "settings") end
    PD.SetSettingRaw(key, value, slug)
    local plans = {
        ra and ra.Peek and ra.Peek(slug) or false,
        xp and xp.GetPlan and xp.GetPlan(slug) or false,
        PD.autoSnapshotSlug == slug and PD.autoSnapshot or false,
    }
    for _, plan in ipairs(plans) do
        if type(plan) == "table" then
            plan.settingsChanged = true
            plan.stale = true
            plan.staleReason = "settings"
        end
    end
    PD.RequestRender()
end

function PD.MarkRouteStale(slug, reason)
    slug = slug or PD.cur
    reason = reason or "settings"
    local rec = getRec()
    if rec and rec.Invalidate then pcall(rec.Invalidate) end
    local ra = raMod()
    if ra and ra.Cancel then ra.Cancel(slug, reason) end
    if ra and ra.Invalidate then pcall(ra.Invalidate, reason) end
    local xp = getExec()
    local plans = {
        ra and ra.Peek and ra.Peek(slug) or false,
        xp and xp.GetPlan and xp.GetPlan(slug) or false,
        PD.autoSnapshotSlug == slug and PD.autoSnapshot or false,
    }
    for _, plan in ipairs(plans) do
        if type(plan) == "table" then
            if reason == "settings" then plan.settingsChanged = true end
            plan.stale = true
            plan.staleReason = reason
        end
    end
    PD.RequestRender()
end

PD.MarkRecoveryDirty = PD.MarkRouteStale

function PD.SetUseBagMaterials(on, slug)
    slug = slug or PD.cur
    if not PD.BagMaterialsAvailable(slug) then return end
    on = on and true or false
    if PD.Setting("autoUseBagMaterials", slug) ~= on then
        PD.ChangeRouteSetting("autoUseBagMaterials", on, slug)
    end
end

function PD.RouteRiskLabel(mode)
    return mode == "quantile" and L["全程稳健（少选黄绿配方）"] or L["省钱优先（后期防脸黑）"]
end

function PD.RouteRiskShort(mode)
    return mode == "quantile" and L["全程稳健"] or L["省钱优先"]
end

function PD.ReserveModeLabel(mode)
    return mode == "expected" and L["基础用量"] or L["多备余量"]
end

function PD.ReserveModeShort(mode)
    return mode == "expected" and L["基础用量"] or L["多备余量"]
end

function PD.ShowReserveMenu(owner)
    local hui = getHui()
    if not (owner and hui and hui.ShowMenu) then
        local cur = PD.SettingRaw("autoReserveMode", PD.cur)
        PD.ChangeRouteSetting("autoReserveMode", cur == "expected" and "safe" or "expected", PD.cur)
        playSoundSafe(1)
        return
    end
    local cur = PD.SettingRaw("autoReserveMode", PD.cur)
    local isSafe = cur ~= "expected"
    local items = {
        {
            text = L["多备余量"],
            checked = isSafe,
            color = isSafe and { 1, 0.82, 0 } or nil,
            func = function()
                PD.ChangeRouteSetting("autoReserveMode", "safe", PD.cur)
                playSoundSafe(1)
            end,
        },
        {
            text = L["基础用量"],
            checked = not isSafe,
            color = (not isSafe) and { 1, 0.82, 0 } or nil,
            func = function()
                PD.ChangeRouteSetting("autoReserveMode", "expected", PD.cur)
                playSoundSafe(1)
            end,
        },
    }
    hui.ShowMenu(items, { owner = owner, anchor = owner })
end

function PD.SetSettingRaw(k, value, slug)
    slug = slug or PD.cur
    local dbMod = getDBMod()
    if type(dbMod) == "table" and type(dbMod.SetSettingRaw) == "function" then
        return dbMod.SetSettingRaw(k, value, slug)
    end
    if k == "autoLearnedOnly" or k == "autoAllowUnknownLearning" or k == "autoSkipUnpricedFormulas"
       or k == "autoNoFormula" then
        return
    end
    if PD.FixedOnly(slug) and (k == "autoRoute" or k == "autoScheme") then return end
    local db = ProfDB()
    if PD.PROF_SETTING_KEYS[k] and type(slug) == "string" and slug ~= "__index" then
        db.professionSettings = db.professionSettings or {}
        db.professionSettings[slug] = db.professionSettings[slug] or {}
        db.professionSettings[slug][k] = value
    else
        db[k] = value
    end
end

function PD.CookingRoute()
    local db = ProfDB()
    if db.cookingDefaultSeed == nil then
        db.cookingDefaultSeed = true
        db.cookingRoute = "fishing"
    end
    return db.cookingRoute or "fishing"
end

function PD.CookingFishingMode(slug)
    return (slug or PD.cur) == "cooking" and PD.CookingRoute() == "fishing"
end

function PD.SetCookingRoute(mode)
    mode = (mode == "fishing") and "fishing" or "standard"
    if PD.CookingRoute() == mode then return end
    ProfDB().cookingRoute = mode
    if mode == "fishing" then
        PD.StopSolverRoute()
        PD.solverKey = nil
        if PD.autoPage == "recovery" then PD.autoPage = "route" end
    end
    PD.exclusionsOpen, PD.partnerPicker = false, nil
    if PD.autoPage == "exclusions" then PD.autoPage = "route" end
    PD.MarkRouteStale(PD.cur, "settings")
    if PD.scroll then PD.scroll:SetVerticalScroll(0) end
    playSoundSafe(1)
end

function PD.SetRouteScheme(key)
    if PD.FixedOnly() or PD.cur == "mining" then return end
    if type(key) ~= "string" or key == "" then return end
    local wasFishing = PD.CookingFishingMode()
    if wasFishing then ProfDB().cookingRoute = "standard" end
    local wasFixed = not PD.Setting("autoRoute")
    if wasFixed then PD.SetSettingRaw("autoRoute", true) end
    if key ~= "net" and PD.autoPage == "recovery" then PD.autoPage = "route" end
    if PD.SettingRaw("autoScheme") == key and not wasFishing and not wasFixed then return end
    PD.SetSettingRaw("autoScheme", key)
    PD.MarkRouteStale(PD.cur, "settings")
    if PD.scroll then PD.scroll:SetVerticalScroll(0) end
    playSoundSafe(1)
end

function PD.ShowSchemeMenu(owner)
    if PD.FixedOnly() or PD.cur == "mining" then return end
    local ra = raMod()
    local order = (ra and ra.SchemeOrder and ra.SchemeOrder()) or {}
    if #order == 0 then
        PD.CycleRouteScheme()
        return
    end
    local hui = getHui()
    if not (hui and hui.ShowMenu) then
        PD.CycleRouteScheme()
        return
    end
    local fishing = PD.CookingFishingMode()
    local auto = PD.Setting("autoRoute")
    local cur = PD.SettingRaw("autoScheme")
    local items = {}
    if PD.cur == "cooking" then
        items[#items + 1] = {
            text = L["钓鱼路线"],
            checked = fishing,
            color = fishing and { 1, 0.82, 0 } or { 0.95, 0.8, 0.45 },
            func = function() PD.SetCookingRoute("fishing") end,
        }
    end
    for _, sk in ipairs(order) do
        local on = auto and (not fishing) and (sk == cur)
        items[#items + 1] = {
            text = (ra and ra.SchemeLabel and ra.SchemeLabel(sk)) or sk,
            checked = on,
            color = on and { 1, 0.82, 0 } or nil,
            func = function() PD.SetRouteScheme(sk) end,
        }
    end
    hui.ShowMenu(items, { owner = owner, anchor = owner })
end

function PD.CycleRouteScheme()
    if PD.FixedOnly() or PD.cur == "mining" then return end
    if PD.CookingFishingMode() then return end
    local ra = raMod()
    local order = (ra and ra.SchemeOrder and ra.SchemeOrder()) or {}
    if #order == 0 then return end
    if not PD.Setting("autoRoute") then
        PD.SetSettingRaw("autoRoute", true)
    end
    local current, nextIndex = PD.SettingRaw("autoScheme"), 1
    for i, key in ipairs(order) do
        if key == current then nextIndex = (i % #order) + 1; break end
    end
    PD.SetSettingRaw("autoScheme", order[nextIndex])
    if order[nextIndex] ~= "net" and PD.autoPage == "recovery" then PD.autoPage = "route" end
    PD.MarkRouteStale(PD.cur, "settings")
    playSoundSafe(1)
end

function PD.ProfRecalc()
    local ra = raMod()
    if PD.FixedOnly() or not PD.AutoRouteEnabled() then
        if ra and ra.ResetPrices then ra.ResetPrices() end
        if ra and ra.Invalidate then ra.Invalidate("prices") end
        PD.RequestRender()
        playSoundSafe(1)
        return
    end
    PD.MarkRouteStale(PD.cur, "settings")
    playSoundSafe(1)
end

function PD.SetRecoveryFee(pct)
    pct = tonumber(pct)
    if not pct or pct < 0 or pct > 100 then return end
    pct = math.floor(pct)
    if tonumber(PD.SettingRaw("recoveryFeePercent")) == pct then return end
    PD.SetSettingRaw("recoveryFeePercent",pct)
    PD.ProfRecalc()
end

function PD.SpecChoiceLabel(value, groupOrSlug)
    if not value or value == "none" then return L["不指定"] end
    local G = getGates()
    if G and type(G.SpecLabel) == "function" then
        local lbl = G.SpecLabel(value, groupOrSlug)
        if type(lbl) == "string" and lbl ~= "" then return lbl end
    end
    if value == "goblin" then return L["地精工程学"] end
    if value == "gnomish" then return L["侏儒工程学"] end
    return tostring(value)
end

function PD.EngChoiceLabel(value)
    return PD.SpecChoiceLabel(value, "engineering")
end

function PD.ProfSpecOptions(slug)
    local G = getGates()
    slug = slug or PD.cur
    if not (G and type(G.HasSpecializations) == "function" and G.HasSpecializations(slug)) then
        return {}
    end
    local groups = G.SpecGroups(slug)
    if slug == "blacksmithing" then
        local wsLbl = PD.SpecChoiceLabel("weaponsmith", "blacksmithing")
        local armLbl = PD.SpecChoiceLabel("armorsmith", "blacksmithing")
        local opts = {
            {
                label = L["不指定"],
                shortLabel = L["不指定"],
                choices = { blacksmithing = "none", blacksmithing_weaponsmith = "none" },
            },
            {
                label = armLbl,
                shortLabel = armLbl,
                choices = { blacksmithing = "armorsmith", blacksmithing_weaponsmith = "none" },
            },
            {
                label = wsLbl,
                shortLabel = wsLbl,
                choices = { blacksmithing = "weaponsmith", blacksmithing_weaponsmith = "none" },
            },
        }
        for _, sp in ipairs(G.SpecsForGroup("blacksmithing_weaponsmith")) do
            local subLbl = PD.SpecChoiceLabel(sp.specKey, "blacksmithing_weaponsmith")
            opts[#opts + 1] = {
                label = wsLbl .. " · " .. subLbl,
                shortLabel = subLbl,
                choices = { blacksmithing = "weaponsmith", blacksmithing_weaponsmith = sp.specKey },
            }
        end
        return opts
    end
    local grp = groups[1]
    if not grp then return {} end
    local opts = {
        {
            label = L["不指定"],
            shortLabel = L["不指定"],
            choices = { [grp] = "none" },
        },
    }
    for _, sp in ipairs(G.SpecsForGroup(grp)) do
        local lbl = PD.SpecChoiceLabel(sp.specKey, grp)
        opts[#opts + 1] = {
            label = lbl,
            shortLabel = lbl,
            choices = { [grp] = sp.specKey },
        }
    end
    return opts
end

function PD.GetProfSpecDisplay(slug)
    local G = getGates()
    slug = slug or PD.cur
    local res = {
        shortLabel = L["不指定"],
        fullLabel = L["不指定"],
        isSet = false,
        actualLabel = nil,
        actualConflict = false,
        anyUnknown = false,
        planMismatch = false,
        selectedByGroup = {},
        actualByGroup = {},
    }
    if not (G and type(G.SpecGroups) == "function") then return res end
    local groups = G.SpecGroups(slug)
    if #groups == 0 then return res end
    local learnedParts = {}
    for _, grp in ipairs(groups) do
        local sel = (G.GetChoiceSetting and G.GetChoiceSetting(grp)) or "none"
        local act = (G.LearnedChoice and G.LearnedChoice(grp)) or "unknown"
        res.selectedByGroup[grp] = sel
        res.actualByGroup[grp] = act
        if sel ~= "none" then res.isSet = true end
        if act == "conflict" then
            res.actualConflict = true
        elseif act == "unknown" then
            res.anyUnknown = true
        elseif act ~= "none" then
            learnedParts[#learnedParts + 1] = PD.SpecChoiceLabel(act, grp)
        end
    end
    if slug == "blacksmithing" then
        local actBs = res.actualByGroup.blacksmithing
        local actSub = res.actualByGroup.blacksmithing_weaponsmith
        if actBs == "armorsmith" and actSub and actSub ~= "none" and actSub ~= "unknown" then
            res.actualConflict = true
        end
    end
    if #learnedParts > 0 then
        res.actualLabel = table.concat(learnedParts, " · ")
    end
    if res.isSet then
        if slug == "blacksmithing" then
            local selBs = res.selectedByGroup.blacksmithing or "none"
            local selSub = res.selectedByGroup.blacksmithing_weaponsmith or "none"
            if selSub ~= "none" then
                local subLbl = PD.SpecChoiceLabel(selSub, "blacksmithing_weaponsmith")
                local wsLbl = PD.SpecChoiceLabel("weaponsmith", "blacksmithing")
                res.shortLabel = subLbl
                res.fullLabel = wsLbl .. " · " .. subLbl
            else
                local pLbl = PD.SpecChoiceLabel(selBs, "blacksmithing")
                res.shortLabel = pLbl
                res.fullLabel = pLbl
            end
        else
            local grp = groups[1]
            local lbl = PD.SpecChoiceLabel(res.selectedByGroup[grp], grp)
            res.shortLabel = lbl
            res.fullLabel = lbl
        end
        if not res.actualConflict then
            for _, grp in ipairs(groups) do
                local sel = res.selectedByGroup[grp]
                local act = res.actualByGroup[grp]
                if sel ~= "none" and act ~= "none" and act ~= "unknown" and act ~= sel then
                    res.planMismatch = true
                    break
                end
            end
            if not res.planMismatch and slug == "blacksmithing" then
                local selBs = res.selectedByGroup.blacksmithing
                local selSub = res.selectedByGroup.blacksmithing_weaponsmith
                local actBs = res.actualByGroup.blacksmithing
                local actSub = res.actualByGroup.blacksmithing_weaponsmith
                if selBs == "armorsmith" and actSub and actSub ~= "none" and actSub ~= "unknown" then
                    res.planMismatch = true
                elseif selSub and selSub ~= "none" and actBs == "armorsmith" then
                    res.planMismatch = true
                end
            end
        end
    end
    return res
end

function PD.SetProfSpecChoice(slug, choicesMap)
    local G = getGates()
    slug = slug or PD.cur
    if not (G and slug and type(choicesMap) == "table") then return end
    if type(G.SetProfessionChoices) == "function" then
        local ok, changed = G.SetProfessionChoices(slug, choicesMap)
        if not ok or not changed then return end
        PD.ProfRecalc()
        return
    end
    local changed = false
    for grp, val in pairs(choicesMap) do
        if G.GetChoiceSetting and G.GetChoiceSetting(grp) ~= val then
            if G.SetPlannedChoice and G.SetPlannedChoice(val, grp) then
                changed = true
            end
        end
    end
    if changed then PD.ProfRecalc() end
end

function PD.SetEngChoice(value)
    PD.SetProfSpecChoice("engineering", { engineering = value or "none" })
end

function PD.ShowSpecChoiceMenu(owner, slug)
    local G = getGates()
    local hui = getHui()
    slug = slug or PD.cur
    if not (G and G.GetChoiceSetting and hui and hui.ShowMenu) then return end
    local opts = PD.ProfSpecOptions(slug)
    if #opts == 0 then return end
    local groups = (G.SpecGroups and G.SpecGroups(slug)) or {}
    local selected = {}
    for _, grp in ipairs(groups) do
        selected[grp] = G.GetChoiceSetting(grp)
    end
    local items = {}
    for _, opt in ipairs(opts) do
        local checked = true
        for _, grp in ipairs(groups) do
            if (selected[grp] or "none") ~= (opt.choices[grp] or "none") then
                checked = false
                break
            end
        end
        items[#items + 1] = {
            text = opt.label,
            checked = checked,
            color = checked and { 1, 0.82, 0 } or nil,
            func = function() PD.SetProfSpecChoice(slug, opt.choices) end,
        }
    end
    hui.ShowMenu(items, { owner = owner, anchor = owner })
end

function PD.ShowEngChoiceMenu(owner)
    PD.ShowSpecChoiceMenu(owner, "engineering")
end

function PD.ShowRecoveryFeeMenu(owner)
    local hui = getHui()
    if not (hui and hui.ShowMenu) then return end
    local cur = tonumber(PD.SettingRaw("recoveryFeePercent")) or 5
    local items = {}
    for _, pct in ipairs(PD.RECOVERY_FEES) do
        items[#items + 1] = {
            text = format(L["手续费 %d%%"], pct),
            checked = (pct == cur),
            color = (pct == cur) and { 1, 0.82, 0 } or nil,
            func = function() PD.SetRecoveryFee(pct) end,
        }
    end
    items[#items + 1] = {
        text = L["自定义…"],
        func = function() PD.ShowRecoveryFeeInput() end,
    }
    hui.ShowMenu(items, { owner = owner, anchor = owner })
end

local feeForm

local function BuildFeeForm()
    if type(_G.CreateFrame) ~= "function" or not _G.UIParent then return nil end
    local f = CreateFrame("Frame", "DungeonsForeverFeeForm", UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetSize(300, 172)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    local hui = getHui()
    if hui and hui.BuildRoundedBG and hui.layer then
        hui.BuildRoundedBG(f, 8, hui.layer.L4, "both", true, 1)
    end
    local title = MakeFS(f, 14, { 1, 0.82, 0 })
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -14)
    title:SetText(L["回血手续费"])
    local hint = MakeFS(f, 14, { 0.7, 0.7, 0.7 }, "LEFT")
    hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    hint:SetWidth(268)
    hint:SetWordWrap(true)
    hint:SetText(L["0–25 之间的整数，拍卖行卖出时扣掉的佣金比例"])
    local hb = getHostBridge()
    local eb = hb and hb.CreateEditBox and hb.CreateEditBox(f, 72) or nil
    if not eb then
        eb = CreateFrame("EditBox", nil, f)
        eb:SetSize(72, 22)
        eb:SetAutoFocus(false)
        eb:SetFont(getFont() or "Fonts\\FRIZQT__.TTF", 12, "")
    end
    eb:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -10)
    eb:SetNumeric(true)
    eb:SetMaxLetters(2)
    eb:SetJustifyH("CENTER")
    eb:SetTextColor(1, 0.82, 0)
    f.eb = eb
    local okBtn = NewButton(f, L["确定"], 64, 24, 14)
    okBtn:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 14)
    SetButtonSelected(okBtn, false)
    local cancelBtn = NewButton(f, L["取消"], 64, 24, 14)
    cancelBtn:SetPoint("RIGHT", okBtn, "LEFT", -8, 0)
    f.okBtn = okBtn
    f.cancelBtn = cancelBtn
    local function closeForm() f:Hide() end
    local function submit()
        local v = tonumber(eb:GetText())
        closeForm()
        if not v then return end
        v = math.floor(v)
        if v < 0 then v = 0 elseif v > 25 then v = 25 end
        PD.SetRecoveryFee(v)
        PD.RequestRender()
    end
    okBtn:SetScript("OnClick", function() submit() end)
    cancelBtn:SetScript("OnClick", function() closeForm() end)
    eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() submit() end)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() closeForm() end)
    if type(UISpecialFrames) == "table" then
        local listed = false
        for i = 1, #UISpecialFrames do
            if UISpecialFrames[i] == "DungeonsForeverFeeForm" then listed = true break end
        end
        if not listed then table.insert(UISpecialFrames, "DungeonsForeverFeeForm") end
    end
    return f
end

function PD.ShowRecoveryFeeInput()
    if not feeForm then feeForm = BuildFeeForm() end
    if not feeForm then return end
    local eb = feeForm.eb
    feeForm:Show()
    eb:SetText(tostring(tonumber(PD.SettingRaw("recoveryFeePercent")) or 5))
    eb:SetFocus()
    eb:SetCursorPosition(#eb:GetText(), 0)
end

local budgetForm

function PD.BudgetShortText(copper)
    local n = tonumber(copper)
    if not n or n ~= n or n == math.huge or n == -math.huge or n <= 0 then
        return L["无上限"]
    end
    n = math.floor(n)
    local g = math.floor(n / 10000)
    local s = math.floor(n / 100) % 100
    local c = n % 100
    if g > 0 then
        if s > 0 then
            return format(L["%d金%d银"], g, s)
        end
        return format(L["%d金"], g)
    end
    if s > 0 then
        if c > 0 then
            return format(L["%d银%d铜"], s, c)
        end
        return format(L["%d银"], s)
    end
    return format(L["%d铜"], c)
end

function PD.SetRecoveryBudget(copper, slug)
    slug = slug or PD.cur
    local n = tonumber(copper)
    if not n or n ~= n or n == math.huge or n == -math.huge or n <= 0 then
        n = 0
    else
        n = math.floor(n)
    end
    local cur = tonumber(PD.SettingRaw("recoveryBudgetCopper", slug)) or 0
    if cur == n then return end
    PD.ChangeRouteSetting("recoveryBudgetCopper", n, slug)
end

local function BuildBudgetForm()
    if type(_G.CreateFrame) ~= "function" or not _G.UIParent then return nil end
    local f = CreateFrame("Frame", "DungeonsForeverBudgetForm", UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetSize(320, 178)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    local hui = getHui()
    if hui and hui.BuildRoundedBG and hui.layer then
        hui.BuildRoundedBG(f, 8, hui.layer.L4, "both", true, 1)
    end
    local title = MakeFS(f, 14, { 1, 0.82, 0 })
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -14)
    title:SetText(L["回血模式资金预算"])
    local hint = MakeFS(f, 14, { 0.7, 0.7, 0.7 }, "LEFT")
    hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    hint:SetWidth(288)
    hint:SetWordWrap(true)
    hint:SetText(L["输入前期采购预算（单位：金）；输入 0 或留空表示无上限。"])
    local hb = getHostBridge()
    local eb = hb and hb.CreateEditBox and hb.CreateEditBox(f, 110) or nil
    if not eb then
        eb = CreateFrame("EditBox", nil, f)
        eb:SetSize(110, 22)
        eb:SetAutoFocus(false)
        eb:SetFont(getFont() or "Fonts\\FRIZQT__.TTF", 12, "")
    end
    eb:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -10)
    eb:SetNumeric(true)
    eb:SetMaxLetters(7)
    eb:SetJustifyH("CENTER")
    eb:SetTextColor(1, 0.82, 0)
    local unitFS = MakeFS(f, 14, { 1, 0.82, 0 })
    unitFS:SetPoint("LEFT", eb, "RIGHT", 6, 0)
    unitFS:SetText(L["金"])
    f.eb = eb
    local okBtn = NewButton(f, L["确定"], 64, 24, 14)
    okBtn:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 14)
    SetButtonSelected(okBtn, false)
    local cancelBtn = NewButton(f, L["取消"], 64, 24, 14)
    cancelBtn:SetPoint("RIGHT", okBtn, "LEFT", -8, 0)
    f.okBtn = okBtn
    f.cancelBtn = cancelBtn
    local function closeForm() f:Hide() end
    local function submit()
        local raw = tostring(eb:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
        closeForm()
        local v = tonumber(raw)
        if not v or v <= 0 then
            PD.SetRecoveryBudget(0, PD.cur)
        else
            PD.SetRecoveryBudget(math.floor(v) * 10000, PD.cur)
        end
    end
    okBtn:SetScript("OnClick", function() submit() end)
    cancelBtn:SetScript("OnClick", function() closeForm() end)
    eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() submit() end)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() closeForm() end)
    if type(UISpecialFrames) == "table" then
        local listed = false
        for i = 1, #UISpecialFrames do
            if UISpecialFrames[i] == "DungeonsForeverBudgetForm" then listed = true break end
        end
        if not listed then table.insert(UISpecialFrames, "DungeonsForeverBudgetForm") end
    end
    return f
end

function PD.ShowRecoveryBudgetInput()
    if not budgetForm then
        budgetForm = BuildBudgetForm()
        PD.budgetForm = budgetForm
    end
    if not budgetForm then return end
    local eb = budgetForm.eb
    local cur = tonumber(PD.SettingRaw("recoveryBudgetCopper", PD.cur)) or 0
    budgetForm:Show()
    if cur > 0 then
        eb:SetText(tostring(math.max(1, math.floor(cur / 10000 + 0.5))))
    else
        eb:SetText("")
    end
    eb:SetFocus()
    eb:SetCursorPosition(#eb:GetText(), 0)
end

function PD.ShowRecoveryBudgetMenu(owner)
    local hui = getHui()
    if not (hui and hui.ShowMenu) then return end
    local slug = PD.cur
    local cur = tonumber(PD.SettingRaw("recoveryBudgetCopper", slug)) or 0
    local items = {
        {
            text = L["无上限（默认）"],
            checked = (cur == 0),
            color = (cur == 0) and { 1, 0.82, 0 } or nil,
            func = function() PD.SetRecoveryBudget(0, slug) end,
        },
    }
    if type(_G.GetMoney) == "function" then
        local okM, money = pcall(_G.GetMoney)
        if okM and type(money) == "number" and money > 0 and money < math.huge then
            local mCopper = math.floor(money)
            items[#items + 1] = {
                text = format(L["当前所持金币（%s）"], PD.RecoveryMoney(mCopper)),
                checked = (cur == mCopper),
                color = (cur == mCopper) and { 1, 0.82, 0 } or { 0.45, 0.85, 1.0 },
                func = function() PD.SetRecoveryBudget(mCopper, slug) end,
            }
        end
    end
    local s = PD.lvSummary
    if type(s) == "table" and s.recoveryBudgetFallback and type(s.recoveryBudgetMinCopper) == "number" and s.recoveryBudgetMinCopper > 0 then
        local minC = math.ceil(s.recoveryBudgetMinCopper)
        items[#items + 1] = {
            text = format(L["最低所需启动资金（%s）"], PD.RecoveryMoney(minC)),
            checked = (cur == minC),
            color = { 0.98, 0.58, 0.42 },
            func = function() PD.SetRecoveryBudget(minC, slug) end,
        }
    end
    for _, g in ipairs(PD.RECOVERY_BUDGETS_GOLD) do
        local cVal = g * 10000
        items[#items + 1] = {
            text = format(L["预算 %d 金"], g),
            checked = (cur == cVal),
            color = (cur == cVal) and { 1, 0.82, 0 } or nil,
            func = function() PD.SetRecoveryBudget(cVal, slug) end,
        }
    end
    items[#items + 1] = {
        text = L["自定义…"],
        func = function() PD.ShowRecoveryBudgetInput() end,
    }
    hui.ShowMenu(items, { owner = owner, anchor = owner })
end

function PD.SetAutoCraftTools(on)
    on = on and true or false
    if PD.Setting("autoCraftTools") == on then return end
    PD.SetSettingRaw("autoCraftTools",on)
    PD.ProfRecalc()
end

function PD.RecoveryMoney(v)
    local ra = raMod()
    local ms = ra and ra.MoneyStr
    if type(v) ~= "number" or v == 0 then return ms and ms(0, "copper") or PD.MoneyBrief(0) end
    return ms and ms(v, "copper") or PD.MoneyBrief(v)
end

local MONEY_GOLD = "|TInterface\\MoneyFrame\\UI-GoldIcon:0|t"
local MONEY_SILVER = "|TInterface\\MoneyFrame\\UI-SilverIcon:0|t"
local MONEY_COPPER = "|TInterface\\MoneyFrame\\UI-CopperIcon:0|t"

function PD.MoneyBrief(v)
    v = tonumber(v) or 0
    if v < 0 then return "-" .. PD.MoneyBrief(-v) end
    v = math.floor(v + 0.5)
    local g = math.floor(v / 10000)
    local s = math.floor((v % 10000) / 100)
    local c = v % 100
    local out = {}
    if g > 0 then out[#out + 1] = format("%d%s", g, MONEY_GOLD) end
    if s > 0 then out[#out + 1] = format("%d%s", s, MONEY_SILVER) end
    if c > 0 then out[#out + 1] = format("%d%s", c, MONEY_COPPER) end
    if #out == 0 then return format("0%s", MONEY_COPPER) end
    if #out > 2 then out[#out] = nil end
    return table.concat(out)
end

function PD.CoinSeg(copper)
    copper = tonumber(copper) or 0
    if copper < 0 then return "-" .. PD.CoinSeg(-copper) end
    copper = math.floor(copper + 0.5)
    local g = math.floor(copper / 10000)
    local s = math.floor(copper / 100) % 100
    local c = copper % 100
    local out = {}
    if g > 0 then out[#out + 1] = format("%d%s", g, MONEY_GOLD) end
    if s > 0 then out[#out + 1] = format("%d%s", s, MONEY_SILVER) end
    if c > 0 then out[#out + 1] = format("%d%s", c, MONEY_COPPER) end
    if #out == 0 then return format("0%s", MONEY_COPPER) end
    return table.concat(out)
end

function PD.NormTexIcon(icon)
    if type(icon) == "number" then return icon > 0 and tostring(icon) or nil end
    if type(icon) ~= "string" or icon == "" then return nil end
    if icon:match("^%d+$") or icon:find("[/\\]") then return icon end
    return "Interface\\Icons\\" .. icon
end

function PD.CurPriceText(curID, amount)
    curID, amount = tonumber(curID) or 0, tonumber(amount) or 0
    local name, icon
    local ds = getDS()
    if ds and ds.RawText then
        name = ds.RawText("currency", curID)
    end
    if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
        local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, curID)
        if ok and type(info) == "table" then
            name = name or info.name
            if type(info.iconFileID) == "number" and info.iconFileID > 0 then
                icon = info.iconFileID
            end
        end
    end
    if not icon and ds and ds.Currency then
        local curMeta = ds.Currency(curID)
        if curMeta and curMeta.icon then icon = curMeta.icon end
    end
    if not name and curID ~= PD.FAVOR_CURID then
        local raw = ds and ds.RawText and ds.RawText("item", curID)
        local hb = getHostBridge()
        if type(raw) == "string" and raw ~= "" then
            name = raw
            icon = PD.ItemIcon(curID)
        elseif hb and hb.ItemName then
            local inm, got = hb.ItemName(curID)
            if got and inm then
                name = inm
                icon = PD.ItemIcon(curID)
            end
        end
    end
    local ico = ""
    local texIcon = PD.NormTexIcon(icon)
    if texIcon then ico = format("|T%s:0|t", texIcon) end
    if ico ~= "" then
        return format("%d%s", amount, ico)
    end
    if not name then
        if curID == PD.FAVOR_CURID then name = L["商人青睐"] end
        if not name then name = format(L["通货 #%d"], curID) end
    end
    return format("%d%s%s", amount, name, ico)
end

function PD.VendorCostText(o)
    if type(o) ~= "table" then return nil end
    local hasCur = type(o.currencies) == "table" and #o.currencies > 0
    local hasCostItems = type(o.costItems) == "table" and #o.costItems > 0
    if o.options or o.hasExtendedCost or hasCur or hasCostItems then return PD.FormulaCostText(o) end
    local cid = tonumber(o.currencyID) or 0
    if cid > 0 then
        local am = tonumber(o.currencyAmount) or 0
        if am > 0 then return PD.CurPriceText(cid, am) end
        return nil
    end
    local pr = tonumber(o.price) or 0
    if pr > 0 then return PD.CoinSeg(pr) end
    return nil
end

function PD.VendorBestOffer(vs, offers)
    if type(vs) ~= "table" then return nil, nil end
    local bestV, bestO, bestKind, bestKey
    for i = 1, #vs do
        local v = vs[i]
        local o = offers and offers[v.id or v.npcID]
        if not o and ((tonumber(v.price) or 0) > 0 or (tonumber(v.cur) or 0) > 0
            or v.hasExtendedCost == true
            or (type(v.currencies) == "table" and #v.currencies > 0)
            or (type(v.costItems) == "table" and #v.costItems > 0)) then
            o = { price = v.price or 0, currencyID = v.cur or 0, currencyAmount = v.amt or 0,
                  hasExtendedCost = v.hasExtendedCost, currencies = v.currencies, costItems = v.costItems }
        end
        local cid = 0
        local pr = 0
        local am = 0
        if o then
            cid = tonumber(o.currencyID) or 0
            pr = tonumber(o.price) or 0
            am = tonumber(o.currencyAmount) or 0
        end
        local hasExt = o and (o.options or o.hasExtendedCost
            or (type(o.currencies) == "table" and #o.currencies > 0)
            or (type(o.costItems) == "table" and #o.costItems > 0))
        local kind, key
        if hasExt then
            kind, key = 1, i
        elseif cid == 0 and pr > 0 then
            kind, key = 0, pr
        elseif cid > 0 and am > 0 then
            kind, key = 1, am
        end
        if kind and (not bestKind or kind < bestKind or (kind == bestKind and key < bestKey)) then
            bestV, bestO, bestKind, bestKey = v, o, kind, key
        end
    end
    if not bestV then return vs[1], nil end
    return bestV, bestO
end

PD.SRC_FS = 12
PD.SRC_GAP = 4
PD.RIGHT2_FS = 14

local function utf8Step(s, i)
    local hui = getHui()
    if type(hui) == "table" and type(hui.CharStep) == "function" then
        return hui.CharStep(s, i)
    end
    local b = string.byte(s, i)
    if not b then return "", 1, 0 end
    local step = 1
    if b >= 240 then step = 4
    elseif b >= 224 then step = 3
    elseif b >= 192 then step = 2 end
    return string.sub(s, i, i + step - 1), step, (step > 1 and 1 or 0.55)
end

function PD.GlyphLen(s)
    if type(s) ~= "string" or s == "" then return 0 end
    local i, n, c = 1, #s, 0
    while i <= n do
        local _, step = utf8Step(s, i)
        if type(step) ~= "number" or step < 1 then step = 1 end
        i = i + step
        c = c + 1
    end
    return c
end

function PD.GlyphPrefix(s, k)
    if type(s) ~= "string" or s == "" then return "" end
    local i, n, c, out = 1, #s, 0, {}
    while i <= n and c < k do
        local ch, step = utf8Step(s, i)
        if type(step) ~= "number" or step < 1 then step = 1 end
        out[#out + 1] = ch
        i = i + step
        c = c + 1
    end
    return table.concat(out)
end

function PD.MatLinesRight(matLines)
    if type(matLines) ~= "table" then return 0 end
    local last
    for ln = 1, #matLines do
        local blocks = matLines[ln]
        if type(blocks) == "table" and #blocks > 0 then last = blocks end
    end
    if not last then return 0 end
    local w = 0
    for k = 1, #last do local b = last[k]
        if b then
            if b.more then
                w = w + (b.tw or 0) + PD.REC_MAT_ITEM_GAP
            else
                w = w + PD.REC_MAT_ICON + PD.REC_MAT_GAP + (b.tw or 0) + PD.REC_MAT_ITEM_GAP
            end
        end
    end
    return PD.MAT_X + w
end

function PD.SrcLineRoom(matLines)
    return (PD.MAT_ROW_W - 6) - (PD.MatLinesRight(matLines) + PD.SRC_GAP)
end

function PD.SrcLineFit(s)
    if type(s) ~= "table" then return end
    local pre, nm = s.dpre, s.dname
    if type(pre) ~= "string" or pre == "" then return end
    if type(nm) ~= "string" or nm == "" then return end
    local cost = s.dcost
    local fs = PD.SRC_FS
    local room = PD.SrcLineRoom(s.matLines)
    local preW = PD.TextW(pre, fs)
    local function build(name)
        if cost then return name .. "·" .. cost end
        return name
    end
    s.dval = build(nm)
    s.srcPriceCut = nil
    if preW + PD.TextW(s.dval, fs) <= room then return end
    local tail = 0
    if cost then tail = PD.TextW("·" .. cost, fs) end
    local short = PD.Fit(nm, fs, room - preW - tail)
    local keep = PD.GlyphLen(short)
    if short ~= nm and keep > 0 then keep = keep - 1 end
    if keep >= 2 then
        s.dval = build(short)
        return
    end
    local two = build(PD.GlyphPrefix(nm, 2) .. "…")
    if preW + PD.TextW(two, fs) <= room then
        s.dval = two
        return
    end
    s.dval = PD.Fit(two, fs, room - preW)
    s.srcPriceCut = true
end

function PD.VendorSrcLine(src, fid)
    local vs = PD.VendorListOf(src)
    if type(vs) ~= "table" then return nil end
    if #vs == 0 then return nil end
    local offers = PD.FormulaOffersByNpc(fid)
    local v, o = PD.VendorBestOffer(vs, offers)
    if not v then return nil end
    local isExchange = o and (
        (tonumber(o.currencyID) or 0) > 0
        or o.hasExtendedCost == true
        or (type(o.currencies) == "table" and #o.currencies > 0)
        or (type(o.costItems) == "table" and #o.costItems > 0)
    ) or (
        (tonumber(v.cur or v.currencyID) or 0) > 0
        or v.hasExtendedCost == true
        or (type(v.currencies) == "table" and #v.currencies > 0)
        or (type(v.costItems) == "table" and #v.costItems > 0)
    )
    local pre = L["图纸"] .. "·" .. (isExchange and L["兑换"] or L["商人"])
    if #vs > 1 then pre = pre .. format(L["(%d人)"], #vs) end
    pre = pre .. ":"
    local nm = PD.VendorName(v)
    local vz = v.zone
    if (not vz or vz == "") and PD.NpcZoneLabel then
        vz = PD.NpcZoneLabel(v.id or v.npcID)
    end
    if vz and vz ~= "" then
        nm = nm .. "(" .. tostring(vz) .. ")"
    end
    local cost = PD.VendorCostText(o)
    local val = nm
    if cost then val = nm .. "·" .. cost end
    return pre, val, nm, cost
end

function PD.GatherMode(slug)
    if slug ~= "mining" then return "gather" end
    local cfg = getProfCfg()
    local mc = type(cfg) == "table" and type(cfg.BY_SLUG) == "table" and cfg.BY_SLUG.mining
    if not (mc and mc.hasGatheringTab) then return "gather" end
    return (ProfDB().gatherMode == "smelt") and "smelt" or "gather"
end

function PD.IsMiningSmelt(slug)
    slug = slug or PD.cur
    return slug == "mining" and PD.GatherMode("mining") == "smelt"
end

function PD.IsGatherRoute(slug)
    slug = slug or PD.cur
    return PD.GATHER_SLUGS[slug] and not (slug == "mining" and PD.GatherMode(slug) == "smelt")
end

function PD.SupportsHUD(slug)
    slug = slug or PD.cur
    if not slug or slug == "__index" then return false end
    if PD.IsGatherRoute(slug) then return false end
    local eng = getFrom("ProfFollowEngine")
    if eng and type(eng.SupportsHUD) == "function" then
        return eng.SupportsHUD(slug) == true
    end
    return true
end

function PD.SetMiningMode(mode)
    mode = (mode == "smelt") and "smelt" or "gather"
    if PD.GatherMode("mining") == mode then return end
    ProfDB().gatherMode = mode
    if mode == "gather" then
        if PD.autoPage == "exclusions" then PD.FlushPolicies() end
        PD.autoPage = "route"
        PD.exclusionsOpen = false
        PD.partnerPicker = nil
        local pf = getFollow()
        if pf and pf.HideIfUnsupported then pcall(pf.HideIfUnsupported, "mining") end
    else
        PD.SetSettingRaw("autoRoute", true, "mining")
        PD.SetSettingRaw("autoScheme", "cost", "mining")
        PD.autoPage = "route"
    end
    local pf = getFollow()
    if pf and pf.InvalidateRoute then pcall(pf.InvalidateRoute) end
    if PD.scroll then PD.scroll:SetVerticalScroll(0) end
    playSoundSafe(1)
    PD.RequestRender()
end

function PD.ShowMiningModeMenu(owner)
    local hui = getHui()
    local smelt = PD.GatherMode("mining") == "smelt"
    if not (owner and hui and hui.ShowMenu) then
        PD.SetMiningMode(smelt and "gather" or "smelt")
        return
    end
    local items = {
        {
            text = L["采集"],
            checked = not smelt,
            color = (not smelt) and { 1, 0.82, 0 } or nil,
            func = function() PD.SetMiningMode("gather") end,
        },
        {
            text = L["熔炼"],
            checked = smelt,
            color = smelt and { 1, 0.82, 0 } or nil,
            func = function() PD.SetMiningMode("smelt") end,
        },
    }
    hui.ShowMenu(items, { owner = owner, anchor = owner })
end

do
    local sc = getSolverCfg()
    PD.LV_CAP = (type(sc) == "table" and type(sc.CAP) == "number" and sc.CAP) or 300
    PD.LV_DEF = (type(sc) == "table" and type(sc.DEFAULT_TARGET) == "number" and sc.DEFAULT_TARGET) or 300
end

function PD.GatherHUDSteps(slug, target)
    local routes = getGatherRoutes()
    if not (routes and routes.HasRoute(slug)) then return nil end
    return routes.Steps(slug, target or PD.LV_DEF, { mode = PD.GatherMode(slug) })
end

function PD.LvTarget(slug)
    slug = slug or PD.cur
    if not slug then return PD.LV_DEF end
    local dbMod = getDBMod()
    if type(dbMod) == "table" and type(dbMod.TargetSkill) == "function" then
        return dbMod.TargetSkill(slug)
    end
    local db = ProfDB()
    local v = tonumber(db.lvTarget and db.lvTarget[slug])
    if not v then return PD.LV_DEF end
    return math.max(1, math.min(PD.LV_CAP, math.floor(v)))
end

PD.LIST_PAD = 8
PD.GRID_X = 0
PD.GRID_W = PD.RIGHT_W - PD.LIST_PAD
PD.COL_GAP = 12
local LV_SPLIT = (hostLocale() == "enUS") and 0.75 or 0.80
PD.COL_LW = math.floor((PD.GRID_W - PD.COL_GAP) * LV_SPLIT)
PD.COL_RW = PD.GRID_W - PD.COL_GAP - PD.COL_LW

PD.SHOP_SPLIT = 0.62
PD.SEC_CARD_MAX = 8
PD.SEC_PAD = 4
PD.SEC_PAD_X = 8
PD.SEC_IN = 8
PD.SEC_GAP = 8
PD.OV_GUT = PD.SEC_GAP + 2 * PD.SEC_PAD

PD.GRID_LW = math.floor((PD.GRID_W - PD.COL_GAP) / 2)
PD.GRID_RW = PD.GRID_W - PD.COL_GAP - PD.GRID_LW

PD.IX_COLS = 3
PD.IX_GAP = 8
PD.IX_COLW = math.floor((PD.GRID_W - (PD.IX_COLS - 1) * PD.IX_GAP) / PD.IX_COLS)
PD.IX_CARD_H = 46
PD.IX_ICON = 24
PD.IX_HEAD_H = 18
PD.IX_ROWW_GAP = 8
PD.IX_GROUP_GAP = 10

PD.GC_COLS = 3
PD.GC_GAP = 8
PD.GC_AVAIL_W = PD.RIGHT_W - PD.LIST_PAD
PD.GC_COLW = math.floor((PD.GC_AVAIL_W - (PD.GC_COLS - 1) * PD.GC_GAP) / PD.GC_COLS)
PD.GC_ROWW = PD.GC_COLS * PD.GC_COLW + (PD.GC_COLS - 1) * PD.GC_GAP
PD.GC_PAD = 8
PD.GC_ICON = 32
PD.GC_RICON = 38
PD.GC_RGAP = 4
PD.GC_SUB = 12
PD.GC_PLACE = 18
PD.GC_MORE = 18
PD.GC_TOP = 52
PD.GC_ROUTE_TOP = 74
PD.GC_HEAD = 48
PD.GC_RHEAD = 68
PD.GC_NAME_DY = -8
PD.GC_LV_DY = -9
PD.GC_SUB_DY = -28
PD.GC_RICON_DY = -28
PD.GC_FS_NAME = 14
PD.GC_FS_LV = 14
PD.GC_FS_ZONE = 14
PD.GC_FS_MORE = 14
PD.GC_ZONE = { 0.42, 0.84, 0.95 }
PD.GC_SHOW = 3
PD.MAXPLACE = 6

PD.MAT_FS = 13
PD.MAT_ICON_PX = 16
PD.MAT_ROW_W = PD.GRID_W
PD.MAT_RIGHT_RESERVE = 132
PD.MAT_TAIL_MIN = 14
PD.REC_MAT_RIGHT = 6 + 91 + 88 + 88
PD.MAT_X = 172
PD.MAT_W = PD.MAT_ROW_W - PD.REC_MAT_RIGHT - PD.MAT_X - 8

PD.REC_NAME_X = 46
PD.REC_NAME_W = 110
PD.REC_FS = 14
PD.REC_SUB_FS = 12
PD.REC_EFFECT_MAXW = 90
PD.REC_SUB_MAXW = 118
PD.REC_LIST_TOP = 3
PD.REC_MAT_ICON = 16
PD.REC_MAT_GAP = 4
PD.REC_MAT_ITEM_GAP = 8
PD.REC_MAT_FS = 14
PD.REC_MAT_SLOTS = 12
PD.REC_MAT_CNT_FS = 12
PD.REC_MAT_ROW_GAP = 2
PD.REC_ROW_H = 38

PD.ROW2_FS = 14
PD.ROW2_SUB_FS = 12
PD.ROW2_ICON = 32
PD.ROW_H2 = 38

PD.PC_INSET = 3
PD.PC_GAP = 8
PD.PC_COLS = 3
PD.PC_COLW = math.floor((PD.GRID_W - (PD.PC_COLS - 1) * PD.PC_GAP) / PD.PC_COLS)
PD.PC_PAD = 8
PD.PC_ICON = 32
PD.PC_RAD = 6
PD.PC_FS_NAME = 14
PD.PC_FS_TX = 12
PD.PC_FS_SM = 12
PD.PC_CHIP_FS = 12
PD.PC_LH = 17
PD.PC_NAME_LH = 20
PD.PC_CHIP_GAP = 4
PD.PC_MAXLV = 5
PD.PC_ROW_MAX = 4
PD.PC_ROWH = 26
PD.PC_ROWS_TOP = 14
PD.PC_ICON_GAP = 8
PD.PC_NAME_DY = 8
PD.PC_LV_DY = 44
PD.PC_TX_DY_NOLV = 46
PD.PC_TAG_GAP = 6
PD.PC_TAG_H = 16
PD.PC_ACCENT = { 0.25, 0.44, 0.85, 1 }
PD.PC_WARN = { 0.93, 0.76, 0.35, 1 }

PD.RECIPE_NAME_PAD = 16
PD.RECIPE_BADGE_W = 26
PD.RECIPE_PADL = 32
PD.SEARCH_EB_W, PD.SEARCH_W = 150, 180
PD.SEARCH_RESERVED = 190
PD.LVR_EB_W, PD.LVR_RST_W, PD.LVR_W = 54, 44, 214

PD.LV_FS = 14
PD.TBL_ICON = 32
PD.TBL_H = 38
PD.TBL_RNG_GAP = 12
PD.TBL_NAME_GAP = 8
PD.TBL_MAT_CNT_FS = 14
PD.TBL_BLK_GAP = 8
PD.TBL_MAT_RPAD = 6
PD.TBL_CNT_GAP = 8
PD.TBL_MARK_W = 16
PD.TBL_NAME_MIN, PD.TBL_NAME_MAX = 88, 150
PD.TBL_BLK_MAX = 5
PD.TBL_NAME_DY, PD.TBL_SRC_DY = 7, -8
PD.TBL_MAT_CNT_DY = -8
PD.ZEBRA_A = 0.045
PD.LV_STEP_X, PD.LV_STEP_W, PD.LV_RNG_X = 6, 34, 52
PD.LV_ICON_X = PD.LV_RNG_X + 90 + PD.TBL_RNG_GAP
PD.LV_NAME_X = PD.LV_ICON_X + PD.TBL_ICON + PD.TBL_NAME_GAP
PD.LV_CNT_W = 78
PD.LV_CNT_SUB_FS, PD.LV_CNT_DY = 12, 8
PD.LV_COST_W, PD.LV_COST_R = 88, 6
PD.LV_COUNT_R = 110
PD.LV_MAT_X = 0
PD.LV_NAME_FIXW = 160
PD.LV_MAT_W = 220
PD.LV_MAT_RIGHT = 0
PD.LV_COL_GAP = 16
PD.LV_NAME_W = PD.TBL_NAME_MIN
PD.REC_COST_W = 88
PD.REC_AH_W = 88
PD.REC_GAP_W = 88

PD.GR_LV_X = 6
PD.GR_LOC_X = 88
PD.GR_ICON_W = 20

PD.ROW_CAP = uiGeo("ROW_CAP", 300)
PD.RECIPE_CAP = uiGeo("RECIPE_CAP", 900)
PD.ROW_POOL_CAP = uiGeo("ROW_POOL_CAP", 32)
PD.TOOL_MAX = uiGeo("TOOL_MAX", 20)

PD.TEXT_W = PD.RIGHT_W - 46

local function buildSubTabs()
    local tabs = uiTable().TABS
    local out = {}
    if type(tabs) == "table" and #tabs > 0 then
        for i = 1, #tabs do
            local t = tabs[i]
            out[#out + 1] = { key = t.key, text = L[t.labelKey] }
        end
        return out
    end
    return {
        { key = "overview", text = L["总览"] },
        { key = "trainer",  text = L["训练师"] },
        { key = "moonwell", text = L["月亮井"] },
        { key = "recipe",   text = L["配方"] },
        { key = "gather",   text = L["采集"] },
        { key = "leveling",  text = L["升级"] },
        { key = "watchlist", text = L["易卖清单"] },
        { key = "crate",     text = L["板条箱"] },
        { key = "writ",     text = L["工匠文书"] },
    }
end

local PROF_SUBTABS = buildSubTabs()

local function SetIcon(tex, name)
    if type(name) == "number" then
        tex:SetTexture(name)
    elseif type(name) == "string" and name ~= "" then
        if name:match("^%d+$") then
            tex:SetTexture(tonumber(name))
        elseif name:find("\\", 1, true) or name:find("/", 1, true) then
            tex:SetTexture(name)
        else
            tex:SetTexture("Interface\\Icons\\" .. name)
        end
    else
        tex:SetTexture(FALLBACK_ICON)
    end
end

local function SpellName(id)
    if not id then return nil end
    local DS = getDS()
    if DS and type(DS.RawText) == "function" then
        local nm = DS.RawText("spell", id)
        if type(nm) == "string" and nm ~= "" then return nm end
    end
    local nm
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(id)
        nm = info and info.name
    end
    if (type(nm) ~= "string" or nm == "") and type(GetSpellInfo) == "function" then
        nm = GetSpellInfo(id)
    end
    if type(nm) == "string" and nm ~= "" then return nm end
    return format(L["法术 #%d"], id)
end

local function SpellIcon(id)
    if not id then return nil end
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(id)
        if info and info.iconID then return info.iconID end
    end
    if type(GetSpellInfo) == "function" then
        return select(3, GetSpellInfo(id))
    end
    return nil
end

local function zoneNameFn(id)
    if type(id) ~= "number" then return L["无数据"] end
    local DS = getDS()
    if DS and type(DS.RawText) == "function" then
        local nm = DS.RawText("zone", id)
        if type(nm) == "string" and nm ~= "" then return nm end
    end
    local m = C_Map
    local fn = m and m.GetAreaInfo
    if type(fn) == "function" then
        local ok, nm = pcall(fn, id)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return format(L["区域 #%d"], id)
end

local function ensureDGContracts()
    local hb = getHostBridge()
    if hb and type(hb.PublishDGContract) == "function" then
        hb.PublishDGContract("PROF_SUBTABS", PROF_SUBTABS)
        hb.PublishDGContract("ZoneName", zoneNameFn)
    end
end
ensureDGContracts()

local CharStep = utf8Step

local _twMemo, _twN = {}, 0
PD.TextW = function(text, fs)
    local hui = getHui()
    if type(hui) == "table" and type(hui.TextW) == "function" then
        if type(text) ~= "string" or fs == nil then return hui.TextW(text, fs) end
        local m = _twMemo[fs]
        if not m then m = {}; _twMemo[fs] = m end
        local w = m[text]
        if w ~= nil then return w end
        w = hui.TextW(text, fs)
        if _twN >= 8192 then
            _twMemo, _twN = {}, 0
            m = {}
            _twMemo[fs] = m
        end
        m[text] = w
        _twN = _twN + 1
        return w
    end
    if type(text) ~= "string" or text == "" then return 0 end
    local px = tonumber(fs) or 14
    return math.max(1, PD.GlyphLen(text)) * px * 0.55
end

PD.Fit = function(text, fs, width)
    if type(text) ~= "string" then return "" end
    if type(width) ~= "number" or PD.TextW(text, fs) <= width then return text end
    local hui = getHui()
    if type(hui) == "table" and type(hui.Fit) == "function" then
        return hui.Fit(text, fs, width)
    end
    local n = PD.GlyphLen(text)
    while n > 0 do
        local cand = PD.GlyphPrefix(text, n) .. "…"
        if PD.TextW(cand, fs) <= width then return cand end
        n = n - 1
    end
    return "…"
end

local PD_MEMO_POS_CAP = 32768
function PD.ResetItemNameMemo(hard)
    local ex = getEX()
    if ex and type(ex.ResetItemNameMemo) == "function" then
        return ex.ResetItemNameMemo(hard)
    end
    if hard then PD.spellNameMemo, PD.spellNameN = {}, 0 end
end

function PD.ItemName(id)
    local ex = getEX()
    if ex and type(ex.ItemName) == "function" then
        return ex.ItemName(id)
    end
    return id == nil and L["暂时没有客户端数据"] or ("#" .. tostring(id)), false
end

function PD.ItemIcon(id)
    local ex = getEX()
    if ex and type(ex.ItemIcon) == "function" then
        return ex.ItemIcon(id)
    end
    return FALLBACK_ICON
end

function PD.EnsureTipNameRefresh()
    if PD.__nmEvt or type(_G.CreateFrame) ~= "function" then return end
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    pcall(ev.RegisterEvent, ev, "ITEM_DATA_LOAD_RESULT")
    ev:SetScript("OnEvent", function(_, _, itemID, success)
        if itemID == nil or success == false then return end
        local ex = getEX()
        if ex and type(ex.ClearItemNegative) == "function" then ex.ClearItemNegative(itemID) end
        if PD.__qualWant and PD.__qualWant[itemID] then
            PD.__qualWant[itemID] = nil
            if PD.__itemQual then PD.__itemQual[itemID] = nil end
            if PD.built and PD.tab == "recipe" and pageVisible(PD.page)
               and C_Timer and C_Timer.NewTimer and not PD.__qualRT then
                PD.__qualRT = C_Timer.NewTimer(0.25, function()
                    PD.__qualRT = nil
                    if PD.built and PD.tab == "recipe" and pageVisible(PD.page) then
                        PD.RequestRender()
                    end
                end)
            end
        end
        local r = PD.hoverRow
        if not (r and r.__spell and r.__tipExtra and r:IsMouseOver()) then return end
        if PD.__nmT then return end
        if C_Timer and C_Timer.NewTimer then
            PD.__nmT = C_Timer.NewTimer(0.15, function()
                PD.__nmT = nil
                local rr = PD.hoverRow
                if not (rr and rr.__spell and rr.__tipExtra and rr:IsMouseOver()) then return end
                local extra = rr.__tipExtra
                if type(extra) == "function" then extra = extra() end
                PD.ShowSpellTip(rr, extra)
            end)
        end
    end)
    PD.__nmEvt = ev
end

function PD.PrimeNames(mats)
    local ex = getEX()
    if ex and type(ex.PrimeNames) == "function" then
        return ex.PrimeNames(mats)
    end
end

PD.EscStep = function(s, i)
    if string.sub(s, i, i) ~= "|" then return nil end
    local nxt = string.sub(s, i + 1, i + 1)
    if nxt == "c" then
        local hex = string.sub(s, i + 2, i + 9)
        if #hex == 8 and not string.find(hex, "[^%x]") then return 10 end
        return nil
    end
    if nxt == "r" or nxt == "n" or nxt == "h" then return 2 end
    if nxt == "H" then
        local he = string.find(s, "|h", i + 1, true)
        if he then return he + 2 - i end
    end
    return nil
end

PD.Wrap = function(text, fs, width)
    local out = {}
    if type(text) ~= "string" or text == "" or not width then return out end
    local toks, pos = {}, 1
    while true do
        local s, e = string.find(text, "|T.-|t", pos)
        if not s then
            toks[#toks + 1] = { t = string.sub(text, pos) }
            break
        end
        if s > pos then toks[#toks + 1] = { t = string.sub(text, pos, s - 1) } end
        toks[#toks + 1] = { t = string.sub(text, s, e), icon = true }
        pos = e + 1
    end
    local line, w = "", 0
    for _, tk in ipairs(toks) do
        if tk.icon then
            local cw = fs + 2
            if w + cw > width and line ~= "" then
                out[#out + 1] = line
                line, w = "", 0
            end
            line, w = line .. tk.t, w + cw
        else
            local i, n = 1, #tk.t
            while i <= n do
                local skip = PD.EscStep(tk.t, i)
                if skip then
                    line = line .. string.sub(tk.t, i, i + skip - 1)
                    i = i + skip
                else
                    local ch, step, k = CharStep(tk.t, i)
                    local cw = (k or 0.55) * fs
                    if w + cw > width and line ~= "" then
                        out[#out + 1] = line
                        line, w = "", 0
                    end
                    line = line .. ch
                    w = w + cw
                    i = i + step
                end
            end
        end
    end
    if line ~= "" then out[#out + 1] = line end
    return out
end

PD.TIER_HEX = { "|cffffd100", "|cff40d940", "|cff8c8c8c" }
PD.TierText = function(a, b, c)
    return format("%s%s|r/%s%s|r/%s%s|r",
                  PD.TIER_HEX[1], tostring(a or "—"),
                  PD.TIER_HEX[2], tostring(b or "—"),
                  PD.TIER_HEX[3], tostring(c or "—"))
end

local function ColTextW(col)
    if col == 2 then
        if PD.gridSplit then return PD.GRID_RW end
        if PD.lvSplit then return PD.splitRW or PD.COL_RW end
        return PD.COL_RW
    end
    if col == 1 then
        if PD.gridSplit then return PD.GRID_LW end
        if PD.lvSplit then return PD.splitLW or PD.COL_LW end
        return PD.COL_LW
    end
    return PD.TEXT_W
end

local function PushText(rows, text, fs, color, col, h)
    for _, ln in ipairs(PD.Wrap(text, fs or 12, ColTextW(col))) do
        rows[#rows + 1] = { kind = "text", text = ln, fs = fs or 12, color = color, col = col, h = h }
    end
end

local function PushHead(rows, text, col, fs, sub, subGap)
    rows[#rows + 1] = { kind = "head", text = text, col = col, fs = fs,
                        sub = sub, subGap = subGap, noHover = true }
end

local function PushGap(rows, h, col)
    rows[#rows + 1] = { kind = "gap", h = h or 8, col = col }
end

local function MarkSec(rows, a, b, n)
    for i = a, b do
        if rows[i].kind ~= "gap" then rows[i].sec = n end
    end
end

if not PD.built then
    PD.cur = nil
    PD.tab = "overview"
    PD.autoPage = "route"
    PD.shopGroup = false
    PD.toolKey = nil
    PD.moneyKey = nil
    PD.specKey = nil
    PD.qualityKey = nil
    PD.favOnly = nil
    PD.perkOpen = {}
    PD.rows, PD.toolBtns = {}, {}
    PD.specs = nil
    PD.fold = {}
    PD.fishAreaOpen = {}
else
    PD.perkOpen = PD.perkOpen or {}
    PD.rows = PD.rows or {}
    PD.toolBtns = PD.toolBtns or {}
    PD.fold = PD.fold or {}
    PD.fishAreaOpen = PD.fishAreaOpen or {}
end

function PD.FoldOn(key)
    return (key and PD.fold[key]) and true or false
end

function PD.ToggleFold(key)
    if not key then return end
    PD.fold[key] = (not PD.fold[key]) or false
    if PD.Render then PD.Render() end
end

PD.__pendRows = {}
PD.ROW_SYNC_MAX = 20
PD.SYNC_ROWS_BUF = 6
function PD.SyncRows()
    local h = 0
    local sf = PD.scroll
    if sf and type(sf.GetHeight) == "function" then
        local ok, v = pcall(sf.GetHeight, sf)
        if ok and type(v) == "number" then h = v end
    end
    if h <= 0 then h = 420 end
    local per = PD.ROW_H1 or PD.ROW_H or 20
    if type(per) ~= "number" or per <= 0 then per = 20 end
    return math.ceil(h / per) + PD.SYNC_ROWS_BUF
end

function PD.SetRowHover(r, on)
    on = on and true or false
    r.__hlOn = on
    if on then
        if getHui() and getHui().layer then
            local c4 = getHui().layer.L4
            r:SetBackdropColor(c4[1], c4[2], c4[3], c4[4] or 1)
        else
            r:SetBackdropColor(1, 1, 1, hostConst("LOOT_CARD_BG_HOVER", 0.08))
        end
        r:SetBackdropBorderColor(1, 1, 1, hostConst("LOOT_CARD_EDGE_HOVER", 0.25))
    elseif r.__z then
        r:SetBackdropColor(1, 1, 1, PD.ZEBRA_A)
        r:SetBackdropBorderColor(1, 1, 1, 0)
    else
        r:SetBackdropColor(1, 1, 1, 0)
        r:SetBackdropBorderColor(1, 1, 1, 0)
    end
end

function PD.SyncHover()
    if not PD.rows then return end
    local function one(r)
        if r.__noHover then
            if r.__hlOn then PD.SetRowHover(r, false) end
        else
            local over = (r.IsMouseOver and r:IsMouseOver()) and true or false
            if over ~= r.__hlOn then PD.SetRowHover(r, over) end
        end
    end
    for _, r in pairs(PD.rows) do one(r) end
    if PD.sideRows then
        for _, r in pairs(PD.sideRows) do one(r) end
    end
    if PD.ixRoot and PD.ixRoot:IsVisible() then
        for i = 1, #(PD.ixCards or {}) do
            local c = PD.ixCards[i]
            local over = (c.IsMouseOver and c:IsMouseOver()) and true or false
            if over ~= c.__hlOn then PD.SetCardHover(c, over) end
        end
    end
end

PD.PILL_CAP_TEX = hostMedia("HUIPillCap")
PD.PILL_CAP_W = 5

function PD.MakePill(parent, col, cr)
    local f = CreateFrame("Frame", nil, parent)
    col = col or ((getHui() and getHui().layer and getHui().layer.L2) or { 0.11, 0.11, 0.12, 1 })
    local a = col[4] or 1
    local cw = cr or PD.PILL_CAP_W
    f.capL = f:CreateTexture(nil, "BACKGROUND")
    f.capL:SetTexture(PD.PILL_CAP_TEX)
    f.capL:SetTexCoord(0, 0.5, 0, 1)
    f.capL:SetVertexColor(col[1], col[2], col[3], a)
    f.capL:SetWidth(cw)
    f.capL:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.capL:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
    f.capR = f:CreateTexture(nil, "BACKGROUND")
    f.capR:SetTexture(PD.PILL_CAP_TEX)
    f.capR:SetTexCoord(0.5, 1, 0, 1)
    f.capR:SetVertexColor(col[1], col[2], col[3], a)
    f.capR:SetWidth(cw)
    f.capR:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    f.capR:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    f.mid = f:CreateTexture(nil, "BACKGROUND")
    f.mid:SetColorTexture(col[1], col[2], col[3], a)
    f.mid:SetPoint("TOPLEFT", f.capL, "TOPRIGHT", 0, 0)
    f.mid:SetPoint("BOTTOMRIGHT", f.capR, "BOTTOMLEFT", 0, 0)
    return f
end

function PD.SegButtons(r)
    local list = r.segBtns
    if list then return list end
    list = {}
    for k = 1, 4 do
        local sb = NewButton(r, "", 60, 20, 12)
        SetButtonSelected(sb, false)
        sb:SetScript("OnClick", function(self)
            if self.__segKey and PD.onTool then PD.onTool(self.__segKey) end
            playSoundSafe(1)
        end)
        sb:Hide()
        list[k] = sb
    end
    r.segBtns = list
    return list
end

function PD.SpellTipLines()
    local tt = getTT()
    return tt and tt.SpellTipLines and tt.SpellTipLines() or nil
end

function PD.TipShow(owner, lines, point)
    local tt = getTT()
    if tt and tt.TipShow then return tt.TipShow(owner, lines, point) end
end

function PD.ShowSpellTip(owner, extra)
    local tt = getTT()
    if tt and tt.ShowSpellTip then return tt.ShowSpellTip(owner, extra) end
    return false
end

function PD.Row(i)
    local r = PD.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, PD.child, "BackdropTemplate")
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetWidth(PD.RIGHT_W)
    r:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
    })
    r.__hlOn = false
    PD.SetRowHover(r, false)
    r:EnableMouse(true)
    if type(r.SetHyperlinksEnabled) == "function" then pcall(r.SetHyperlinksEnabled, r, true) end
    r:SetScript("OnHyperlinkClick", function(_, link, text, button)
        if type(_G.SetItemRef) == "function" then pcall(_G.SetItemRef, link, text, button) end
    end)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(20, 20)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if getHui() and getHui().RoundIcon then getHui().RoundIcon(r.icon) end
    r.hsOwn = CreateFrame("Button", nil, r)
    r.hsOwn:EnableMouse(true)
    r.hsOwn:SetScript("OnClick", function(self)
        if self.__act then self.__act() end
        playSoundSafe(1)
    end)
    r.hsOwn:Hide()
    r.hsTot = CreateFrame("Button", nil, r)
    r.hsTot:EnableMouse(true)
    r.hsTot:SetScript("OnClick", function(self)
        if self.__act then self.__act() end
        playSoundSafe(1)
    end)
    r.hsTot:Hide()
    r.hsCraft = CreateFrame("Button", nil, r)
    r.hsCraft:EnableMouse(true)
    r.hsCraft:SetScript("OnClick", function(self)
        if self.__act then self.__act() end
        playSoundSafe(1)
    end)
    r.hsCraft:Hide()
    r.icon4 = r:CreateTexture(nil, "ARTWORK")
    r.icon4:SetSize(14, 14)
    r.icon4:Hide()
    r.hsGap = CreateFrame("Button", nil, r)
    r.hsGap:EnableMouse(true)
    r.hsGap:SetScript("OnClick", function(self)
        if self.__act then self.__act() end
        playSoundSafe(1)
    end)
    r.hsGap:Hide()
    r.wlz = CreateFrame("Button", nil, r)
    r.wlz:EnableMouse(true)
    r.wlz:SetScript("OnClick", function(self)
        if self.__act then self.__act() end
        playSoundSafe(1)
    end)
    r.wlz:Hide()
    for _wi = 6, 7 do
        local z = CreateFrame("Button", nil, r)
        z:EnableMouse(true)
        z:SetScript("OnClick", function(self)
            if self.__act then self.__act() end
            playSoundSafe(1)
        end)
        z:Hide()
        r["wlz" .. _wi] = z
    end
    r.segBtns = false
    r.gic = {}
    for k = 1, 6 do
        local g = r:CreateTexture(nil, "ARTWORK")
        g:SetSize(20, 20)
        g:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if getHui() and getHui().RoundIcon then getHui().RoundIcon(g) end
        g:Hide()
        r.gic[k] = g
    end
    r.blk = {}
    r.a = MakeFS(r, 13, C_TEXT, "LEFT")
    r.b = MakeFS(r, 11, C_GREY, "LEFT")
    r.b2 = MakeFS(r, 11, C_GREY, "LEFT")
    r.c = MakeFS(r, 12, C_GOLD, "RIGHT")
    r.c2 = MakeFS(r, 12, C_GOLD, "RIGHT")
    r.d = MakeFS(r, 11, C_GREY, "RIGHT")
    r.e = MakeFS(r, 13, C_GOLD, "LEFT")
    r.f = MakeFS(r, PD.MAT_FS, C_TEXT, "LEFT")
    r.h1 = MakeFS(r, 16, C_GREY, "LEFT")
    r.h2 = MakeFS(r, 16, C_GREY, "LEFT")
    r.h3 = MakeFS(r, 16, C_GREY, "RIGHT")
    r.h4 = MakeFS(r, 16, C_GREY, "RIGHT")
    r.h5 = MakeFS(r, 16, C_GREY, "RIGHT")
    r.h6 = MakeFS(r, 16, C_GREY, "LEFT")
    r.mn = {}
    r.mz = {}
    r.mcnt = {}
    r.dv = MakeFS(r, PD.SRC_FS, C_GREY, "RIGHT")
    r.dv:SetText("")
    r.dv:SetWordWrap(false)
    r.dv:Hide()
    r.__sbBg, r.__sbTx = {}, {}
    for k = 1, 4 do
        local bg = r:CreateTexture(nil, "ARTWORK")
        bg:SetColorTexture(1, 1, 1, 1)
        bg:Hide()
        r.__sbBg[k] = bg
        local tx = MakeFS(r, PD.SB_FS, C_WHITE, "CENTER")
        tx:SetText("")
        tx:SetWordWrap(false)
        tx:Hide()
        r.__sbTx[k] = tx
    end
    r.__sbPin = {}
    for k = 1, 2 do
        local p = r:CreateTexture(nil, "OVERLAY")
        p:SetWidth(2)
        p:SetColorTexture(1, 1, 1, 0.9)
        p:Hide()
        r.__sbPin[k] = p
    end
    r.__cardZone = CreateFrame("Button", nil, r)
    r.__cardZone:Hide()
    PD.WireTipZone(r.__cardZone, r)
    r.__costZone = CreateFrame("Button", nil, r)
    r.__costZone:Hide()
    PD.WireTipZone(r.__costZone, r)
    r.__cardBg = CreateFrame("Frame", nil, r)
    r.__cardBg:Hide()
    local hui = getHui()
    if hui and hui.BuildSolidFill and hui.layer then
        r.__cardBg.__pieces = hui.BuildSolidFill(r.__cardBg, 6, hui.layer.L2)
        if hui.BuildRoundBorder then
            r.__cardBg.__border = hui.BuildRoundBorder(r.__cardBg, 6, { 1, 1, 1, 1 }, nil, "BORDER", "both", 1)
        end
    elseif hui and hui.BuildRoundedBG then
        r.__cardBg.__pieces = hui.BuildRoundedBG(r.__cardBg, 6, { 1, 1, 1 }, "both", false, nil, true)
    end
    r.__cardTx = MakeFS(r.__cardBg, 11, C_TEXT, "LEFT")
    r.__cardTx:SetText("")
    r.__cardTx:SetWordWrap(false)
    r.__cardTx:Hide()
    for _, f in ipairs({ r.a, r.b, r.b2, r.c, r.c2, r.d, r.e, r.f }) do f:SetWordWrap(false) end
    if hui and hui.MakeSolidChip then
        r.tagChip = hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 1, (hui.ChipH and hui.ChipH(13)) or 15)
        r.tagFs = r.tagChip.t
    else
        r.tagChip = PD.MakePill(r, (hui and hui.layer and hui.layer.L2) or nil, 4)
        r.tagChip:SetFrameLevel((r:GetFrameLevel() or 0) + 1)
        r.tagChip:Hide()
        r.tagFs = MakeFS(r.tagChip, 11, { 0.42, 0.94, 0.62 }, "CENTER")
        r.tagFs:SetText("")
        r.tagFs:SetPoint("CENTER", r.tagChip, "CENTER", 0, (hui and hui.ChipLabelDY and hui.ChipLabelDY(11)) or 0.5)
        r.tagFs:Hide()
    end
    r.tagBg = r.tagChip
    local arrowTex = hostMedia("Arrow")
    r.foldArrD = r:CreateTexture(nil, "ARTWORK")
    r.foldArrD:SetSize(14, 14)
    r.foldArrD:SetTexture(arrowTex)
    r.foldArrD:SetRotation(math.pi)
    r.foldArrU = r:CreateTexture(nil, "ARTWORK")
    r.foldArrU:SetSize(14, 14)
    r.foldArrU:SetTexture(arrowTex)
    r.foldArrD:Hide()
    r.foldArrU:Hide()
    r.foldZone = CreateFrame("Button", nil, r)
    r.foldZone:RegisterForClicks("LeftButtonUp")
    r.foldZone:SetScript("OnClick", function(self)
        if self.__key and PD.ToggleFold then PD.ToggleFold(self.__key) end
    end)
    r.foldZone:SetScript("OnEnter", function(self)
        PD.SetRowHover(r, true)
        if self.__key then
            PD.TipShow(self, { { L["点击折叠 / 展开该组"] } })
        end
    end)
    r.foldZone:SetScript("OnLeave", function()
        PD.SetRowHover(r, false)
        GameTooltip:Hide()
    end)
    r.foldZone:Hide()
    r.sep = r:CreateTexture(nil, "BACKGROUND")
    r.sep:SetHeight(1)
    r.sep:SetColorTexture(1, 1, 1, 0.055)
    r.bT = r:CreateTexture(nil, "BORDER")
    r.bT:SetHeight(1)
    r.bT:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.bT:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, 0)
    r.bB = r:CreateTexture(nil, "BORDER")
    r.bB:SetHeight(1)
    r.bB:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.bB:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    r.bL = r:CreateTexture(nil, "BORDER")
    r.bL:SetWidth(1)
    r.bL:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.bL:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.bR = r:CreateTexture(nil, "BORDER")
    r.bR:SetWidth(1)
    r.bR:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, 0)
    r.bR:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    r:SetScript("OnEnter", function(self)
        if not self.__noHover then PD.SetRowHover(self, true) end
        if self.__noTip then return end
        PD.hoverRow = self
        if self.__spell then
            local extra
            if self.__tipExtra then
                extra = self.__tipExtra
                if type(extra) == "function" then extra = extra() end
            end
            if PD.ShowSpellTip(self, extra) then return end
        end
        if self.__lines == nil and self.__mkLines then
            self.__lines = self.__mkLines()
            self.__mkLines = nil
        end
        if self.__lines and (self.__linesFirst or not self.__it) then
            PD.TipShow(self, self.__lines)
        elseif self.__it then
            local extra = self.__tipExtra
            if type(extra) == "function" then extra = extra() end
            local tt = getTT()
            if tt and tt.ShowItemTip then tt.ShowItemTip(self, self.__it, extra, self.__tipTitle) end
        end
    end)
    r:SetScript("OnLeave", function(self)
        PD.SetRowHover(self, false)
        if PD.hoverRow == self then PD.hoverRow = nil end
        GameTooltip:Hide()
    end)
    r:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            if self.__rightAct then
                self.__rightAct(self)
                playSoundSafe(1)
                return
            end
            if not self.__routePolicy then return end
        end
        if button == "LeftButton" and PD.tab == "recipe"
           and type(IsAltKeyDown) == "function" and IsAltKeyDown()
           and self.__spec and PD.RecipeFavFlip then
            local _, handled = PD.RecipeFavFlip(self.__spec)
            if handled then return end
        end
        if button == "LeftButton" and type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
            if self.__spell and PD.InsertSpellLink(self.__spell) then return end
            if self.__it then
                local hb = getHostBridge()
                if hb and hb.ItemShiftClick then hb.ItemShiftClick(self, button) end
                return
            end
        end
        if self.__act then self.__act(self, button) end
        playSoundSafe(1)
    end)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(self, delta)
        local hb = getHostBridge()
        if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
    end)
    PD.rows[i] = r
    return r
end

function PD.PCSolid(f, rad, color, alpha, border)
    if alpha == nil then alpha = 1 end
    local hui = getHui()
    if not (hui and hui.BuildRoundedBG and color) then return nil end
    local pieces = hui.BuildRoundedBG(f, rad, color, "both", border and true or false, 1)
    for _, tex in ipairs(pieces or {}) do tex:SetAlpha(alpha) end
    return pieces
end

function PD.PCEnsure(r)
    if r.__pcOk then return r end
    r.__pcOk = true
    local hui = getHui()
    local bg = CreateFrame("Frame", nil, r)
    bg:SetPoint("TOPLEFT", r, "TOPLEFT", PD.PC_INSET, -PD.PC_INSET)
    bg:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -PD.PC_INSET, PD.PC_INSET)
    bg:SetFrameLevel(r:GetFrameLevel() or 0)
    if not (hui and hui.HuiCardFX and hui.HuiCardFX(bg, 1, 2)) then
        PD.PCSolid(bg, PD.PC_RAD, hui and hui.layer and hui.layer.L2, 1, true)
    end
    r.__pcBg = bg
    r.__pcNumBg = CreateFrame("Frame", nil, r)
    r.__pcNumBg:SetSize(PD.PC_ICON, PD.PC_ICON)
    r.__pcNumBg:SetPoint("TOPLEFT", r, "TOPLEFT", PD.PC_INSET + PD.PC_PAD, -(PD.PC_INSET + PD.PC_PAD))
    r.__pcNumBg:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
    PD.PCSolid(r.__pcNumBg, PD.PC_RAD, PD.PC_ACCENT, 1)
    r.__pcNum = MakeFS(r.__pcNumBg, 15, C_WHITE, "CENTER")
    r.__pcNum:SetPoint("CENTER", r.__pcNumBg, "CENTER", 0, 0)
    r.__pcNum:SetText("")
    r.__pcRight = MakeFS(r, PD.PC_FS_SM, C_GREY, "RIGHT")
    r.__pcRight:SetText("")
    r.__pcRight:SetWordWrap(false)
    r.__pcTx = MakeFS(r, PD.PC_FS_TX, C_TEXT, "LEFT")
    r.__pcTx:SetText("")
    r.__pcTx:SetWordWrap(true)
    r.__pcTx:SetJustifyV("TOP")
    r.__pcTags = MakeFS(r, PD.PC_FS_SM, C_GREY, "LEFT")
    r.__pcTags:SetText("")
    r.__pcTags:SetWordWrap(true)
    r.__pcTags:SetJustifyV("TOP")
    r.pcChips = {}
    for k = 1, PD.PC_MAXLV do
        local f
        if hui and hui.MakeSolidChip then
            f = hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 3, PD.PC_ChipH())
        else
            f = CreateFrame("Button", nil, r)
            f:SetSize(28, PD.PC_ChipH())
            f:SetFrameLevel((r:GetFrameLevel() or 0) + 3)
            f.t = MakeFS(f, PD.PC_CHIP_FS, C_TEXT, "CENTER")
            f.t:SetPoint("CENTER", f, "CENTER", 0, 0)
        end
        f:EnableMouse(true)
        f:SetScript("OnMouseUp", function(self, button)
            if button ~= "LeftButton" then return end
            local fn = self.__onLv
            if fn then fn(self.__lv) end
            playSoundSafe(1)
        end)
        f:SetScript("OnEnter", function(self)
            self.__hov = true
            PD.PCLvPaint(r, self.__lv)
        end)
        f:SetScript("OnLeave", function(self)
            self.__hov = false
            PD.PCLvPaint(r)
        end)
        f:Hide()
        r.pcChips[k] = f
    end
    r.__pcDiv = r:CreateTexture(nil, "ARTWORK")
    r.__pcDiv:SetHeight(1)
    r.__pcDiv:SetColorTexture(0, 0, 0, 1)
    r.__pcDiv:SetAlpha(0.35)
    r.__pcDiv:Hide()
    r.pcRowName, r.pcRowChip = {}, {}
    for k = 1, PD.PC_ROW_MAX do
        local nm = MakeFS(r, PD.PC_FS_SM, C_TEXT, "LEFT")
        nm:SetWordWrap(false)
        nm:SetHeight(PD.PC_FS_SM + 4)
        nm:SetText("")
        nm:Hide()
        r.pcRowName[k] = nm
        local chip
        if getHui() and getHui().MakeSolidChip then
            chip = getHui().MakeSolidChip(r, (r:GetFrameLevel() or 0) + 3, PD.PC_ChipH())
            chip:EnableMouse(false)
            chip:Hide()
        end
        r.pcRowChip[k] = chip
    end
    r.pcBtn = {}
    local hb = getHostBridge()
    for k = 1, 2 do
        local btn = hb and hb.CreateButton and hb.CreateButton(r) or nil
        if btn then
            btn:SetSize(62, 24)
            btn:SetFrameLevel((r:GetFrameLevel() or 0) + 6)
            if SetButtonSelected then SetButtonSelected(btn, false, "main") end
            btn:Hide()
        end
        r.pcBtn[k] = btn
    end
    return r
end

function PD.PCWipe(r)
    r.__pcSpec = nil
    if r.__pcBg then r.__pcBg:Hide() end
    if r.__pcNumBg then r.__pcNumBg:Hide() end
    if r.__pcTx then r.__pcTx:SetText(""); r.__pcTx:Hide() end
    if r.__pcTags then r.__pcTags:SetText(""); r.__pcTags:Hide() end
    if r.__pcRight then r.__pcRight:SetText(""); r.__pcRight:Hide() end
    if r.pcChips then
        for k = 1, PD.PC_MAXLV do r.pcChips[k]:Hide() end
    end
    if r.__pcDiv then r.__pcDiv:Hide() end
    if r.pcRowName then
        for k = 1, PD.PC_ROW_MAX do
            r.pcRowName[k]:SetText("")
            r.pcRowName[k]:Hide()
            if r.pcRowChip[k] then r.pcRowChip[k]:Hide() end
        end
    end
    if r.pcBtn then
        for k = 1, 2 do
            if r.pcBtn[k] then
                r.pcBtn[k]:SetScript("OnClick", nil)
                r.pcBtn[k]:SetScript("OnEnter", nil)
                r.pcBtn[k]:SetScript("OnLeave", nil)
                r.pcBtn[k]:Hide()
            end
        end
    end
end

function PD.PCLines(tx, w, fs)
    if type(tx) ~= "string" or tx == "" then return 0 end
    local pad = PD.PC_INSET + PD.PC_PAD
    local avail = math.max((w or 364) - 2 * pad, 80)
    local effAvail = avail * 0.90
    local fontSz = fs or PD.PC_FS_TX
    local n = 0
    for seg in (tx .. "\n"):gmatch("([^\n]*)\n") do
        if seg == "" then
            n = n + 1
        else
            local k = math.ceil(PD.TextW(seg, fontSz) / effAvail)
            if k < 1 then k = 1 end
            n = n + k
        end
    end
    if n < 1 then n = 1 end
    return n
end

function PD.PC_ChipH()
    if getHui() and getHui().ChipH then return getHui().ChipH(PD.PC_FS_NAME) end
    return 14
end

function PD.PCAccent()
    local a = getHui() and getHui().ACCENT
    if a and a[1] then return a end
    return { 0x46 / 255, 0xbf / 255, 0x72 / 255, 1 }
end

function PD.PC_TxDy(d)
    if d.flat then return PD.PC_PAD end
    if (d.maxLv or 0) > 0 then return PD.PC_LV_DY + PD.PC_ChipH() + PD.PC_TAG_GAP + 2 end
    return PD.PC_TX_DY_NOLV
end

function PD.PCTextHeight(text, w, fs)
    if type(text) ~= "string" or text == "" then return 0 end
    local fontSz = fs or PD.PC_FS_TX
    local pad = PD.PC_INSET + PD.PC_PAD
    local innerW = math.max((w or 364) - 2 * pad, 80)
    if type(CreateFrame) == "function" and type(MakeFS) == "function" and UIParent then
        if not PD.__pcMeasureHost then
            PD.__pcMeasureHost = CreateFrame("Frame", nil, UIParent)
            PD.__pcMeasureHost:Hide()
            PD.__pcMeasureFS = {}
        end
        local mfs = PD.__pcMeasureFS[fontSz]
        if not mfs then
            mfs = MakeFS(PD.__pcMeasureHost, fontSz, C_TEXT, "LEFT")
            mfs:SetWordWrap(true)
            mfs:SetJustifyV("TOP")
            PD.__pcMeasureFS[fontSz] = mfs
        end
        mfs:SetWidth(innerW)
        mfs:SetText(text)
        local ok, sh = pcall(mfs.GetStringHeight, mfs)
        if ok and type(sh) == "number" and sh > 0 then
            return math.ceil(sh) + 2
        end
    end
    local lines = PD.PCLines(text, w, fontSz)
    return lines * ((fontSz == PD.PC_FS_SM and lines == 1) and PD.PC_TAG_H or PD.PC_LH)
end

function PD.PCHeight(d, w)
    if d.compact then return 68 end
    if type(d.rows) == "table" and #d.rows > 0 then
        local h = PD.PC_PAD + PD.PC_ICON + PD.PC_ROWS_TOP + #d.rows * PD.PC_ROWH + PD.PC_PAD
        if h < 96 then h = 96 end
        return h
    end
    local txH = PD.PCTextHeight(d.tx, w, PD.PC_FS_TX)
    local tagH = PD.PCTextHeight(d.tags, w, PD.PC_FS_SM)
    local h = PD.PC_TxDy(d) + txH
    if tagH > 0 then
        h = h + (txH > 0 and PD.PC_TAG_GAP or 0) + tagH
    end
    h = h + PD.PC_PAD + 2 * PD.PC_INSET
    if h < 60 then h = 60 end
    return h
end

function PD.PCLvInk(k, lv, hov)
    local base
    if k == lv then
        base = PD.PCAccent()
    else
        local hui = getHui()
        base = (hui and hui.CTRL_BORDER) or (hui and hui.layer and hui.layer.L5) or { 0.35, 0.38, 0.44 }
    end
    if not hov then return base end
    local t = 0.46
    return { base[1] + (1 - base[1]) * t,
             base[2] + (1 - base[2]) * t,
             base[3] + (1 - base[3]) * t }
end

function PD.PCLvPaint(r, hovK)
    local spec = r.__pcSpec
    local d = spec and spec.pc
    if not d then return end
    local n = d.maxLv or 0
    local lv = d.lv or n
    local cx = PD.PC_INSET + PD.PC_PAD
    local hui = getHui()
    for k = 1, PD.PC_MAXLV do
        local f = r.pcChips[k]
        if k <= n then
            local on = (k == lv)
            local hov = (hovK == k) or (f.__hov and f:IsMouseOver() and true or false)
            f.__lv = k
            f.__onLv = function(v) PD.PCSetLv(r, v) end
            local lbl = on and format(L["等级%d"], k) or tostring(k)
            if hui and hui.PaintSolidChip then
                hui.PaintSolidChip(f, lbl, PD.PCLvInk(k, lv, hov), nil, PD.PC_CHIP_FS)
            elseif f.t then
                f.t:SetText(lbl)
            end
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", r, "TOPLEFT", cx, -PD.PC_LV_DY)
            cx = cx + (f:GetWidth() or 0) + PD.PC_CHIP_GAP
            f:Show()
        else
            f:Hide()
        end
    end
end

function PD.PCSetLv(r, lv)
    local spec = r.__pcSpec
    local d = spec and spec.pc
    if not d then return end
    local n = d.maxLv or 0
    if lv < 1 or lv > n then return end
    d.lv = lv
    PD.PCLvPaint(r)
    if d.key and PD.perkLv then PD.perkLv[d.key] = lv end
    local tx = d.lvText and d.lvText(lv) or d.tx or ""
    r.__pcTx:SetText(tx or "")
end

PD.CLASS_TOKEN = {
    ["战士"] = "WARRIOR", ["圣骑士"] = "PALADIN", ["猎人"] = "HUNTER", ["盗贼"] = "ROGUE",
    ["牧师"] = "PRIEST", ["萨满祭司"] = "SHAMAN", ["萨满"] = "SHAMAN", ["法师"] = "MAGE",
    ["术士"] = "WARLOCK", ["德鲁伊"] = "DRUID", ["死亡骑士"] = "DEATHKNIGHT",
    ["戰士"] = "WARRIOR", ["聖騎士"] = "PALADIN", ["獵人"] = "HUNTER", ["盜賊"] = "ROGUE",
    ["牧師"] = "PRIEST", ["薩滿祭司"] = "SHAMAN", ["薩滿"] = "SHAMAN", ["法師"] = "MAGE",
    ["術士"] = "WARLOCK", ["德魯伊"] = "DRUID", ["死亡騎士"] = "DEATHKNIGHT",
}

PD.CLASS_ID = {
    [1] = "WARRIOR", [2] = "PALADIN", [3] = "HUNTER", [4] = "ROGUE",
    [5] = "PRIEST", [6] = "DEATHKNIGHT", [7] = "SHAMAN", [8] = "MAGE",
    [9] = "WARLOCK", [10] = "MONK", [11] = "DRUID",
}

function PD.RowClassColor(cls)
    if type(cls) == "number" then cls = PD.CLASS_ID[cls] end
    if type(cls) ~= "string" or cls == "" then return nil end
    local tok = PD.CLASS_TOKEN[cls] or cls
    local t = RAID_CLASS_COLORS and RAID_CLASS_COLORS[tok]
    if t and t.r then return { t.r, t.g, t.b } end
    if type(C_ClassColor) == "table" and type(C_ClassColor.GetClassColor) == "function" then
        local ok, c = pcall(C_ClassColor.GetClassColor, tok)
        if ok and c then
            local r, g, b = c.r, c.g, c.b
            if not r and type(c.GetRGB) == "function" then
                local ok2, r2, g2, b2 = pcall(c.GetRGB, c)
                if ok2 then r, g, b = r2, g2, b2 end
            end
            if type(r) == "number" then return { r, g, b } end
        end
    end
    local hb = getHostBridge()
    if hb and type(hb.QClassColor) == "function" then
        local c = hb.QClassColor(cls)
        if type(c) == "table" and not (c[1] == C_GOLD[1] and c[2] == C_GOLD[2]
                                       and c[3] == C_GOLD[3]) then
            return { c[1], c[2], c[3] }
        end
    end
    return nil
end

function PD.FitName(str, maxw, fs)
    if type(str) ~= "string" or str == "" then return "" end
    local cjk = fs * 1.06
    local lat = fs * 0.56
    local sum, i, lastEnd = 0, 1, 0
    local n = #str
    while i <= n do
        local b = str:byte(i)
        local step = 1
        if b and b >= 240 then step = 4
        elseif b and b >= 224 then step = 3
        elseif b and b >= 192 then step = 2 end
        local adv = (step > 1) and cjk or lat
        if sum + adv > maxw then
            if lastEnd <= 0 then return "" end
            return str:sub(1, lastEnd) .. "\226\128\166"
        end
        sum = sum + adv
        lastEnd = math.min(n, i + step - 1)
        i = i + step
    end
    return str
end

function PD.PCApply(r, spec, w, h)
    PD.PCEnsure(r)
    r.__pcSpec = spec
    r.__noHover = true
    r.__z = false
    PD.SetRowHover(r, false)
    PD.RowBorder(r, false)
    local d = spec.pc or {}
    local pad = PD.PC_INSET + PD.PC_PAD
    r.__pcBg:Show()
    if d.compact then
        r.__pcNumBg:Hide()
        r.__pcTx:Hide()
        r.__pcTags:Hide()
        if r.__pcDiv then r.__pcDiv:Hide() end
        for k = 1, PD.PC_MAXLV do if r.pcChips[k] then r.pcChips[k]:Hide() end end
        if r.pcRowName then
            for k = 1, PD.PC_ROW_MAX do
                r.pcRowName[k]:Hide()
                if r.pcRowChip[k] then r.pcRowChip[k]:Hide() end
            end
        end
        if d.icon then
            r.icon:Show()
            r.icon:SetSize(24, 24)
            r.icon:ClearAllPoints()
            r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", pad, -pad)
            r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            r.icon:SetDesaturated(false)
            r.icon:SetAlpha(d.on and 1 or 0.45)
            local tex = d.icon
            if type(tex) == "number" and not d.iconIsFileID then
                local hb = getHostBridge()
                local itTex = (PD.ItemIcon and PD.ItemIcon(tex)) or (hb and hb.ItemIcon and hb.ItemIcon(tex))
                if itTex and itTex ~= FALLBACK_ICON then tex = itTex end
            end
            SetIcon(r.icon, tex)
        else
            r.icon:Hide()
        end
        local nx2 = d.icon and (pad + 26) or pad
        local nw = w - nx2 - pad
        local fl2 = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
        r.a:Show()
        r.a:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 14, fl2)
        r.a:ClearAllPoints()
        r.a:SetPoint("TOPLEFT", r, "TOPLEFT", nx2, -(pad + 2))
        r.a:SetWidth(nw)
        r.a:SetJustifyH("LEFT")
        r.a:SetText(PD.FitName(d.name, nw, 14))
        if d.on then
            r.a:SetTextColor(C_TEXT[1], C_TEXT[2], C_TEXT[3])
        else
            r.a:SetTextColor(C_DIM[1], C_DIM[2], C_DIM[3])
        end
        r.__pcRight:Hide()
        local bx, by2 = pad, pad + 26
        for i = 1, 2 do
            local btn = r.pcBtn and r.pcBtn[i]
            local b2 = d.btns and d.btns[i]
            if btn then
                if b2 then
                    btn:SetText(b2.text)
                    local fs = btn:GetFontString()
                    local bw = 56
                    if fs then
                        local okw, tw = pcall(fs.GetStringWidth, fs)
                        if okw and type(tw) == "number" then bw = math.max(tw + 20, 56) end
                    end
                    btn:SetWidth(bw)
                    if SetButtonSelected then SetButtonSelected(btn, b2.on == true, "main") end
                    btn:ClearAllPoints()
                    btn:SetPoint("TOPLEFT", r, "TOPLEFT", bx, -by2)
                    local act = b2.act
                    btn:SetScript("OnClick", function(_, m)
                        if m ~= "LeftButton" then return end
                        if type(act) == "function" then act() end
                    end)
                    btn:Show()
                    bx = bx + bw + 8
                else
                    btn:Hide()
                end
            end
        end
        r.__pcLeft = d
        if not r.__pcHov then
            r.__pcHov = true
            r:SetScript("OnEnter", function(self)
                local bg = self.__pcBg
                if bg and getHui() and getHui().HuiCardState then
                    getHui().HuiCardState(bg, "hover")
                end
            end)
            r:SetScript("OnLeave", function(self)
                local bg = self.__pcBg
                if bg and getHui() and getHui().HuiCardState then
                    getHui().HuiCardState(bg, nil)
                end
            end)
        end
        r:EnableMouse(true)
        if not r.__pcClick then
            r.__pcClick = true
            r:SetScript("OnMouseUp", function(self, btn)
                if btn ~= "LeftButton" then return end
                local sp = self.__pcSpec
                local pc = sp and sp.pc
                if type(pc) == "table" and type(pc.onClick) == "function" then pc.onClick(pc) end
            end)
        end
        return
    end
    r.__pcLeft = nil
    local hBtnSpec = d.headerBtn
    local hBtnW = 0
    if r.pcBtn then
        local btn1 = r.pcBtn[1]
        if btn1 and type(hBtnSpec) == "table" then
            btn1:SetText(hBtnSpec.text or "")
            local fs = btn1:GetFontString()
            local bw = 58
            if fs then
                local okw, tw = pcall(fs.GetStringWidth, fs)
                if okw and type(tw) == "number" and tw > 0 then bw = math.max(math.ceil(tw) + 18, 58) end
            end
            btn1:SetWidth(bw)
            if SetButtonSelected then SetButtonSelected(btn1, hBtnSpec.on == true, "main") end
            btn1:ClearAllPoints()
            btn1:SetPoint("TOPRIGHT", r, "TOPRIGHT", -pad, -(pad + 4))
            local act = hBtnSpec.act
            btn1:SetScript("OnClick", function(_, m)
                if m ~= "LeftButton" then return end
                if type(act) == "function" then act() end
                playSoundSafe(1)
            end)
            local tipText = hBtnSpec.tip
            if type(tipText) == "string" and tipText ~= "" then
                btn1:SetScript("OnEnter", function(self)
                    if GameTooltip and GameTooltip.SetOwner then
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        GameTooltip:SetText(tipText, 1, 1, 1, 1, true)
                        GameTooltip:Show()
                    end
                end)
                btn1:SetScript("OnLeave", function()
                    if GameTooltip and GameTooltip.Hide then GameTooltip:Hide() end
                end)
            else
                btn1:SetScript("OnEnter", nil)
                btn1:SetScript("OnLeave", nil)
            end
            btn1:Show()
            hBtnW = bw
        elseif btn1 then
            btn1:SetScript("OnClick", nil)
            btn1:SetScript("OnEnter", nil)
            btn1:SetScript("OnLeave", nil)
            btn1:Hide()
        end
        if r.pcBtn[2] then
            r.pcBtn[2]:SetScript("OnClick", nil)
            r.pcBtn[2]:SetScript("OnEnter", nil)
            r.pcBtn[2]:SetScript("OnLeave", nil)
            r.pcBtn[2]:Hide()
        end
    end
    if r.__pcClick and r:IsMouseEnabled() then r:EnableMouse(false) end
    r.icon:ClearAllPoints()
    r.icon:SetSize(PD.PC_ICON, PD.PC_ICON)
    r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", pad, -pad)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.icon:SetDesaturated(false)
    r.icon:SetAlpha(1)
    local nx = pad + PD.PC_ICON + PD.PC_ICON_GAP
    if d.idx then
        r.icon:Hide()
        r.__pcNumBg:Show()
        r.__pcNum:SetText(tostring(d.idx))
        r.__pcNum:Show()
    elseif d.icon then
        r.icon:Show()
        r.__pcNumBg:Hide()
        local tex = d.icon
        if type(tex) == "number" and not d.iconIsFileID then
            local hb = getHostBridge()
            local itTex = (PD.ItemIcon and PD.ItemIcon(tex)) or (hb and hb.ItemIcon and hb.ItemIcon(tex))
            if itTex and itTex ~= FALLBACK_ICON then tex = itTex end
        end
        SetIcon(r.icon, tex)
    else
        r.icon:Hide()
        r.__pcNumBg:Hide()
        nx = pad
    end
    r.__pcRight:ClearAllPoints()
    r.__pcRight:SetPoint("TOPRIGHT", r, "TOPRIGHT", -pad, -PD.PC_NAME_DY)
    local rfs = d.rightFs or PD.PC_FS_SM
    if r.__rfs ~= rfs then
        r.__rfs = rfs
        r.__pcRight:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), rfs,
            getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
    end
    local rc = d.rightColor
    if rc then
        r.__pcRight:SetTextColor(rc[1], rc[2], rc[3])
    else
        r.__pcRight:SetTextColor(C_GREY[1], C_GREY[2], C_GREY[3])
    end
    r.__pcRight:SetText((hBtnW > 0) and "" or (d.right or ""))
    local rw = hBtnW
    if hBtnW == 0 and (d.right or "") ~= "" then
        r.__pcRight:Show()
        local okw, ww = pcall(r.__pcRight.GetStringWidth, r.__pcRight)
        if okw and type(ww) == "number" and ww > 0 then rw = ww end
    else
        r.__pcRight:Hide()
    end
    local nmMax = math.max(w - nx - pad - math.max(rw + 8, 24), 52)
    local nameDy = (hBtnW > 0 and (d.maxLv or 0) == 0) and (pad + 8) or PD.PC_NAME_DY
    r.a:ClearAllPoints()
    r.a:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.PC_FS_NAME, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
    r.a:SetPoint("TOPLEFT", r, "TOPLEFT", nx, -nameDy)
    r.a:SetWidth(nmMax)
    r.a:SetJustifyH("LEFT")
    r.a:SetText(PD.FitName(d.name, nmMax, PD.PC_FS_NAME))
    r.a:SetTextColor(d.nameColor and d.nameColor[1] or C_WHITE[1],
                     d.nameColor and d.nameColor[2] or C_WHITE[2],
                     d.nameColor and d.nameColor[3] or C_WHITE[3])
    local n = d.maxLv or 0
    for k = 1, PD.PC_MAXLV do
        if k > n then r.pcChips[k]:Hide() end
    end
    local txDy = PD.PC_TxDy(d)
    local innerW = math.max(w - 2 * pad, 80)
    local hasTx = (d.tx or "") ~= ""
    r.__pcTx:ClearAllPoints()
    r.__pcTx:SetPoint("TOPLEFT", r, "TOPLEFT", pad, -txDy)
    r.__pcTx:SetWidth(innerW)
    r.__pcTx:SetText(d.tx or "")
    if hasTx then r.__pcTx:Show() else r.__pcTx:Hide() end
    r.__pcTags:ClearAllPoints()
    if hasTx then
        r.__pcTags:SetPoint("TOPLEFT", r.__pcTx, "BOTTOMLEFT", 0, -PD.PC_TAG_GAP)
    else
        r.__pcTags:SetPoint("TOPLEFT", r, "TOPLEFT", pad, -txDy)
    end
    r.__pcTags:SetWidth(innerW)
    r.__pcTags:SetText(d.tags or "")
    if (d.tags or "") ~= "" then r.__pcTags:Show() else r.__pcTags:Hide() end
    if type(d.rows) == "table" and #d.rows > 0 then
        r.__pcTx:SetText("")
        r.__pcTx:Hide()
        r.__pcTags:SetText("")
        r.__pcTags:Hide()
        r.__pcDiv:ClearAllPoints()
        r.__pcDiv:SetPoint("TOPLEFT", r, "TOPLEFT", pad, -(pad + PD.PC_ICON + 6))
        r.__pcDiv:SetWidth(math.max(w - 2 * pad, 40))
        r.__pcDiv:Show()
        local ry = pad + PD.PC_ICON + PD.PC_ROWS_TOP
        local accent = PD.PCAccent()
        local mute = { 0.62, 0.62, 0.68, 1 }
        for k = 1, PD.PC_ROW_MAX do
            local nm, chip = r.pcRowName[k], r.pcRowChip[k]
            local row = d.rows[k]
            if row then
                local txt = row.text or ""
                local used = 0
                local hui = getHui()
                if chip and txt ~= "" and hui and hui.PaintSolidChip then
                    hui.PaintSolidChip(chip, txt, row.free and accent or mute, nil, 11)
                    chip:ClearAllPoints()
                    chip:SetPoint("TOPRIGHT", r, "TOPRIGHT", -pad, -(ry + (k - 1) * PD.PC_ROWH))
                    chip:Show()
                    local okw, cw = pcall(chip.GetWidth, chip)
                    if okw and type(cw) == "number" and cw > 0 then used = cw + 8 end
                elseif chip then
                    chip:Hide()
                end
                nm:ClearAllPoints()
                nm:SetPoint("TOPLEFT", r, "TOPLEFT", pad, -(ry + (k - 1) * PD.PC_ROWH))
                nm:SetWidth(math.max(w - 2 * pad - used, 40))
                if not nm.__dfOl then
                    nm.__dfOl = true
                    nm:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.PC_FS_NAME, "OUTLINE")
                end
                nm:SetText(row.name or "")
                local cc = PD.RowClassColor(row.cls)
                if row.empty or row.more then
                    nm:SetTextColor(C_GREY[1], C_GREY[2], C_GREY[3])
                elseif cc then
                    nm:SetTextColor(cc[1], cc[2], cc[3])
                elseif row.cur then
                    nm:SetTextColor(accent[1], accent[2], accent[3])
                else
                    nm:SetTextColor(C_TEXT[1], C_TEXT[2], C_TEXT[3])
                end
                nm:Show()
            else
                nm:Hide()
                if chip then chip:Hide() end
            end
        end
    end
    if n > 0 then
        PD.PCSetLv(r, d.lv or n)
    end
    r.__spell = d.spell
    r.__it = d.it
    r.__lines = d.tipLines
    r.__noTip = (d.tipLines == nil) and true or false
    r.__tipTitle = nil
    r.__tipExtra = nil
    r.__act = d.act and function() d.act() end or nil
end

function PD.RowHeight(spec)
    if spec.h then return spec.h end
    if spec.kind == "gap" then return 6 end
    if spec.kind == "text" or spec.kind == "head" then return PD.TEXT_H end
    return PD.ROW_H
end

PD.StealRowFrame = function(idx)
    if not PD.visMode then return nil end
    local sc = PD.scroll
    if not (sc and sc.GetVerticalScroll and sc.GetHeight) then return nil end
    local v = sc:GetVerticalScroll()
    local vh = sc:GetHeight()
    if type(v) ~= "number" or type(vh) ~= "number" or vh <= 0 then return nil end
    local vT, vB = v - 40, v + vh + 160
    local cnt, staleJ = 0, nil
    local nCur = PD.curN or 0
    local cap = PD.capNow or PD.ROW_CAP
    for j = 1, cap do
        if PD.rows[j] then
            cnt = cnt + 1
            if not staleJ and j > nCur then staleJ = j end
        end
    end
    if staleJ then
        local rr = PD.rows[staleJ]
        PD.rows[staleJ] = nil
        PD.rows[idx] = rr
        if PD.WipeRow then PD.WipeRow(rr) end
        return rr
    end
    if cnt < (PD.ROW_POOL_CAP or 140) then return nil end
    local bestJ, bestD, nilJ
    for j = 1, cap do
        local rr = PD.rows[j]
        if rr then
            local gt = rr.__top
            if type(gt) ~= "number" then
                if not nilJ then nilJ = j end
            else
                local d
                if gt < vT then d = vT - gt
                elseif gt > vB then d = gt - vB
                else d = -1 end
                if d > vh and d > (bestD or 0) then bestJ, bestD = j, d end
            end
        end
    end
    local j = bestJ or nilJ
    if not j then return nil end
    local rr = PD.rows[j]
    PD.rows[j] = nil
    PD.rows[idx] = rr
    if PD.WipeRow then PD.WipeRow(rr) end
    return rr
end

function PD.RealizePendingRow(e)
    if not e then return end
    if e.gen and e.gen ~= PD.__rowGen then return end
    local r = PD.rows[e.idx]
    if not r then
        r = PD.StealRowFrame(e.idx)
        if not r then
            local ok, made = pcall(PD.Row, e.idx)
            if not ok or not made then return end
            r = made
        end
    end
    if e.gap then
        r:Hide()
        return
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", PD.child, "TOPLEFT", e.x, -e.top)
    r.__top = e.top
    r:SetSize(e.w, e.h)
    r:Show()
    PD.BindRow(r, e.spec, e.h)
end

function PD.BuildPendRows()
    local hb = getHostBridge()
    local list = PD.__pendRows
    if not list then
        PD.__pendRows = {}
        if hb and hb.GateFinish then hb.GateFinish() end
        return
    end
    local t0 = hb and hb.NowMs and hb.NowMs()
    local left = hostConst("LOOT_ROW_FRAME_CAP", 12)
    local loader = hb and hb.Loader and hb.Loader()
    local budgetMs = (type(loader) == "table" and loader.budgetMs) or 6
    while #list > 0 and left > 0 do
        PD.RealizePendingRow(table.remove(list, 1))
        if hb and hb.GateAdvance then hb.GateAdvance(1) end
        left = left - 1
        local t1 = t0 and hb and hb.NowMs and hb.NowMs()
        if t1 and (t1 - t0) >= budgetMs then break end
    end
    if #list > 0 then
        local st = getFrom("ProfStep")
        if st and st.Push then
            st.Push(PD.BuildPendRows)
        else
            for k = 1, #list do PD.RealizePendingRow(list[k]) end
            PD.__pendRows = {}
            if hb and hb.GateFinish then hb.GateFinish() end
            if PD.DEMO_SAVE then PD.EndGateDemo() end
        end
    else
        if hb and hb.GateFinish then hb.GateFinish() end
        if PD.DEMO_SAVE then PD.EndGateDemo() end
    end
end

function PD.FlushPendingRows()
    local hb = getHostBridge()
    local n = #PD.__pendRows
    if n == 0 then
        if hb and hb.GateFinish then hb.GateFinish() end
        return
    end
    local st = getFrom("ProfStep")
    if n < PD.ROW_SYNC_MAX or not (st and st.Push and st.Run) then
        for k = 1, n do PD.RealizePendingRow(PD.__pendRows[k]) end
        PD.__pendRows = {}
        if hb and hb.GateFinish then hb.GateFinish() end
        if PD.DEMO_SAVE then PD.EndGateDemo() end
        return
    end
    if hb and hb.GateBegin then hb.GateBegin(n) end
    st.Push(PD.BuildPendRows)
    st.Run()
end

function PD.CullRows()
    local sc = PD.scroll
    if not (sc and PD.visMode and PD.curRows) then return end
    local v = sc.GetVerticalScroll and sc:GetVerticalScroll()
    if type(v) ~= "number" then return end
    local viewH = sc.GetHeight and sc:GetHeight()
    if type(viewH) ~= "number" then return end
    local gt = sc.GetTop and sc:GetTop()
    if type(gt) ~= "number" then return end
    local vT, vB = v - 40, v + viewH + 160
    local rows, n = PD.curRows, PD.curN
    for i = 1, n do
        local spec = rows[i]
        if spec and spec.kind ~= "gap" and not spec.__fixed and type(spec.__gtop) == "number" then
            local r = PD.rows[i]
            if (spec.__gtop + spec.__gh) > vT and spec.__gtop < vB then
                if r and r.__spec == spec and r.IsShown and not r:IsShown() then
                    r:Show()
                    if spec.kind == "rechead" then
                        PD.SetRowHover(r, false)
                        PD.HideRowChips(r)
                        PD.RestoreHeaderArrows(r)
                    end
                end
            elseif r and r.IsShown and r:IsShown() then
                r:Hide()
            end
        end
    end
    if PD.__cullTimer or not (C_Timer and C_Timer.NewTimer) then return end
    PD.__cullSeq = (PD.__cullSeq or 0) + 1
    local seq = PD.__cullSeq
    PD.__cullTimer = C_Timer.NewTimer(0.08, function()
        PD.__cullTimer = nil
        if not (PD.visMode and PD.curRows) then return end
        if seq ~= PD.__cullSeq then
            PD.CullRows()
            return
        end
        local need = true
        local sc = PD.scroll
        if sc and sc.GetVerticalScroll and sc.GetHeight then
            local v, vh = sc:GetVerticalScroll(), sc:GetHeight()
            if type(v) == "number" and type(vh) == "number" and vh > 0 then
                local lv = PD.__settleV
                if type(lv) == "number" and math.abs(v - lv) < vh * 0.3
                   and GetTime and (GetTime() - (PD.__lastSettle or 0)) < 1.5 then
                    need = false
                end
                if need then PD.__settleV = v end
            end
        end
        if need then
            if GetTime then PD.__lastSettle = GetTime() end
            PD.CullRowsSettle()
        else
            PD.CullRows()
        end
    end)
end

function PD.CullRowsSettle()
    local sc = PD.scroll
    if not (sc and PD.visMode and PD.curRows) then return end
    local v = sc.GetVerticalScroll and sc:GetVerticalScroll()
    if type(v) ~= "number" then return end
    local viewH = sc.GetHeight and sc:GetHeight()
    if type(viewH) ~= "number" then return end
    local vT, vB = v - 40, v + viewH + 160
    local rows, n = PD.curRows, PD.curN
    local pend = PD.__pendRows
    for i = 1, n do
        local spec = rows[i]
        if spec and spec.kind ~= "gap" and not spec.__fixed and type(spec.__gtop) == "number" then
            local r = PD.rows[i]
            if (spec.__gtop + spec.__gh) > vT and spec.__gtop < vB then
                if not (r and r.__spec == spec) then
                    pend[#pend + 1] = { idx = i, spec = spec, x = spec.__gx,
                                        w = spec.__gw, top = spec.__gtop, h = spec.__gh,
                                        gen = PD.__rowGen }
                end
            end
        end
    end
    PD.FlushPendingRows()
end

function PD.SideRow(idx)
    PD.sideRows = PD.sideRows or {}
    local r = PD.sideRows[idx]
    if r then return r end
    if not PD.side then return nil end
    local keepChild, keepRows = PD.child, PD.rows
    PD.child, PD.rows = PD.side, {}
    local ok, made = pcall(PD.Row, idx)
    PD.child, PD.rows = keepChild, keepRows
    if not ok or not made then return nil end
    r = made
    r:SetFrameLevel((PD.side:GetFrameLevel() or 0) + 3)
    r:SetSize(PD.RIGHT_W, PD.ROW_H)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, delta)
        if PD.sideScroll and PD.side then
            local hb = getHostBridge()
            if hb and hb.WheelScroll then hb.WheelScroll(PD.sideScroll, PD.side, delta) end
            if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
        end
    end)
    PD.sideRows[idx] = r
    return r
end

function PD.PaintSide(list)
    PD.sideRows = PD.sideRows or {}
    local sx = PD.__sideOffX or 0
    local used = {}
    for k = 1, #list do
        local spec = list[k]
        local r = PD.SideRow(k)
        if r then
            used[k] = true
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", PD.side, "TOPLEFT", spec.__gx - sx, -spec.__gtop)
            r:SetSize(spec.__gw, spec.__gh)
            r:Show()
            PD.BindRow(r, spec, spec.__gh)
        end
    end
    for idx, rr in pairs(PD.sideRows) do
        if not used[idx] then PD.WipeRow(rr) end
    end
end

function PD.PaintRows(rows)
    local y0 = PD.hasSecs and PD.SEC_PAD or 0
    local y = { y0, y0, y0, y0, y0, y0 }
    local bb = {}
    local bgold = {}
    local zc = { 0, 0 }
    local n = #rows
    local truncated = 0
    local cap = PD.capNow or PD.ROW_CAP
    if n > cap then truncated = n - cap; n = cap end
    PD.curHeadW = nil
    local grid = PD.gridSplit and true or false
    local gTop, gBot
    local sideFix = (PD.sideFixed and PD.side) and true or false
    if PD.sideScroll then PD.sideScroll:SetShown(sideFix) end
    if PD.side then PD.side:SetShown(sideFix) end
    local sideSpecs = {}
    local ROW_W = PD.GRID_W
    local syncN = PD.SyncRows()
    local vis, vTop, vBot = false, 0, 0
    do
        local sc = PD.scroll
        if sc and sc.GetVerticalScroll and sc.GetHeight and sc.GetTop then
            local v = sc:GetVerticalScroll()
            local vh = sc:GetHeight()
            local gt = sc:GetTop()
            if type(v) == "number" and type(vh) == "number" and vh > 0
               and type(gt) == "number" then
                vis = true
                vTop, vBot = v - 40, v + vh + 160
            end
        end
    end
    PD.visMode = vis
    PD.curRows, PD.curN = rows, n
    PD.__rowGen = (PD.__rowGen or 0) + 1
    local gen = PD.__rowGen
    for i = 1, n do
        local spec = rows[i]
        local h = PD.RowHeight(spec)
        local r = PD.rows[i]
        if spec.sec then
            local nxt
            for j = i + 1, n do
                local s2 = rows[j]
                if s2.kind ~= "gap" then nxt = s2 break end
            end
            spec._lastInSec = not (nxt and nxt.sec == spec.sec)
        end
        local isPC = (spec.kind == "pcard")
        local span = (spec.span == true) or ((not isPC)
            and ((PD.pcSpanAll or grid) and spec.kind ~= "row" and not spec.noSpan))
        if spec.kind == "gap" then
            if vis then
                if r and r.IsShown and r:IsShown() then r:Hide() end
            elseif r then
                r:Hide()
            else
                PD.__pendRows[#PD.__pendRows + 1] = { idx = i, gap = true, gen = gen }
            end
            if span then
                local ny = math.max(y[1], y[2], y[3], y[4], y[5], y[6]) + h
                y[1], y[2], y[3], y[4], y[5], y[6] = ny, ny, ny, ny, ny, ny
            else
                local col = (spec.col == 2) and 2 or 1
                y[col] = y[col] + h
            end
        else
            local col, x, w, top
            if span then
                top = math.max(y[1], y[2], y[3], y[4], y[5], y[6])
                x, w = PD.GRID_X, ROW_W
            else
                if isPC then
                    col = math.min(math.max(spec.col or 1, 1), spec.cols or PD.PC_COLS)
                elseif spec.fcol then
                    col = spec.fcol
                elseif spec.col == 2 then
                    col = 2
                elseif grid then
                    col = (y[2] < y[1]) and 2 or 1
                else
                    col = 1
                end
                top = y[col]
                if isPC then
                    local cw = spec.colw or PD.PC_COLW
                    x = PD.GRID_X + (col - 1) * (cw + PD.PC_GAP)
                    w = cw
                elseif PD.lvSplit then
                    local lw = PD.splitLW or PD.COL_LW
                    local rw = PD.splitRW or PD.COL_RW
                    x = (col == 2) and (PD.GRID_X + lw + PD.OV_GUT) or PD.GRID_X
                    w = (col == 2) and rw or lw
                elseif grid then
                    x = (col == 2) and (PD.GRID_X + PD.GRID_LW + PD.COL_GAP) or PD.GRID_X
                    w = (col == 2) and PD.GRID_RW or PD.GRID_LW
                else
                    x, w = PD.GRID_X, ROW_W
                end
            end
            if spec.sec and spec.sec > 0 and not PD.noSecCard then
                w = w - PD.SEC_IN
            end
            if spec.kind == "exgrid" then
                w = w - 14
            elseif spec.wpad then
                w = w - spec.wpad
            end
            if spec.kind == "row" and col and not spec.sec and not PD.noZebra then
                zc[col] = zc[col] + 1
                spec.z = (zc[col] % 2 == 0)
            else
                spec.z = nil
            end
            spec.__fixed = (sideFix and col == 2) and true or nil
            spec.__gx, spec.__gw, spec.__gtop, spec.__gh = x, w, top, h
            if grid and not span then
                if not gTop or top < gTop then gTop = top end
                if not gBot or (top + h) > gBot then gBot = top + h end
            end
            if spec.__fixed then
                sideSpecs[#sideSpecs + 1] = spec
                if r and r.IsShown and r:IsShown() then r:Hide() end
            elseif (not vis) or ((top + h) > vTop and top < vBot) then
                if r and ((not vis) or i <= syncN) then
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", PD.child, "TOPLEFT", x, -top)
                    r:SetSize(w, h)
                    r:Show()
                    PD.BindRow(r, spec, h)
                else
                    PD.__pendRows[#PD.__pendRows + 1] =
                        { idx = i, spec = spec, x = x, w = w, top = top, h = h, gen = gen }
                end
            elseif r and r.IsShown and r:IsShown() then
                r:Hide()
            end
            if spec.sec then
                local b = bb[spec.sec]
                if spec.goldSec then bgold[spec.sec] = true end
                if not b then
                    bb[spec.sec] = { x0 = x, y0 = top, x1 = x + w, y1 = top + h }
                else
                    b.x0 = math.min(b.x0, x)
                    b.y0 = math.min(b.y0, top)
                    b.x1 = math.max(b.x1, x + w)
                    b.y1 = math.max(b.y1, top + h)
                end
            end
            if span then
                y[1], y[2], y[3], y[4], y[5], y[6] = top + h + 2, top + h + 2, top + h + 2, top + h + 2, top + h + 2, top + h + 2
            else
                y[col] = top + h + 2
            end
        end
    end
    if PD.gridSep then
        if grid and PD.gridSepOn and gTop and gBot and (gBot - gTop) > 24 then
            local sx = PD.GRID_X + PD.GRID_LW + PD.COL_GAP / 2
            PD.gridSep:ClearAllPoints()
            PD.gridSep:SetPoint("TOPLEFT", PD.child, "TOPLEFT", sx, -(gTop + 6))
            PD.gridSep:SetHeight(gBot - gTop - 12)
            PD.gridSep:Show()
        else
            PD.gridSep:Hide()
        end
    end
    for i, rr in pairs(PD.rows) do
        if i > n then
            if rr.IsShown and rr:IsShown() then PD.WipeRow(rr) else rr:Hide() end
        end
    end
    if sideFix then
        PD.PaintSide(sideSpecs)
    elseif PD.sideRows then
        for _, rr in pairs(PD.sideRows) do PD.WipeRow(rr) end
    end
    if PD.secCards then
        for i = 1, #PD.secCards do PD.secCards[i]:Hide() end
        for i = 1, #PD.secGoldCards do PD.secGoldCards[i]:Hide() end
        if PD.sideCards then
            for i = 1, #PD.sideCards do PD.sideCards[i]:Hide() end
        end
        if PD.sidePlainCards then
            for i = 1, #PD.sidePlainCards do PD.sidePlainCards[i]:Hide() end
        end
    end
    if PD.hasSecs and not PD.noSecCard then
        local sideColX = PD.lvSplit
            and (PD.GRID_X + (PD.splitLW or PD.COL_LW) + PD.OV_GUT - 2)
            or (PD.GRID_X + PD.GRID_LW + PD.COL_GAP - 2)
        local ciP, ciG = 0, 0
        local ciS = 0
        for s = 1, (PD.secCount or 0) do
            local b = bb[s]
            if b then
                local gold = bgold[s] and true or false
                local idx, pool, holder
                if gold and sideFix then
                    ciS = ciS + 1
                    idx = ciS
                    pool = PD.sideCards
                    holder = PD.side
                elseif gold then
                    ciG = ciG + 1
                    idx = ciG
                    pool = PD.secGoldCards
                    holder = PD.child
                else
                    ciP = ciP + 1
                    idx = ciP
                    if sideFix and PD.sidePlainCards and b.x0 >= sideColX then
                        pool, holder = PD.sidePlainCards, PD.side
                    else
                        pool, holder = PD.secCards, PD.child
                    end
                end
                local c = pool and pool[idx]
                if c then
                    local padL = PD.secPadL or PD.SEC_PAD_X
                    local ox = (holder == PD.side) and (PD.__sideOffX or 0) or 0
                    c:ClearAllPoints()
                    c:SetPoint("TOPLEFT", holder, "TOPLEFT",
                               b.x0 - padL - ox, -(b.y0 - PD.SEC_PAD))
                    c:SetSize((b.x1 - b.x0) + padL + PD.SEC_PAD_X,
                              (b.y1 - b.y0) + 2 * PD.SEC_PAD)
                    c:Show()
                end
            end
        end
    end
    local h1 = math.max(y[1], y[2], y[3], y[4], y[5], y[6])
    if PD.wantIndexGrid and PD.ixRoot then
        PD.placeIndexGrid(h1)
        h1 = h1 + (PD.ixGridH or 0) + 8
    elseif PD.ixRoot then
        PD.ixRoot:Hide()
    end
    if PD.wantGCards and PD.gcRoot then
        local gpad = PD.gcTopPad or 0
        h1 = h1 + gpad + PD.placeGCards(h1 + gpad) + 8
    elseif PD.gcRoot and PD.gcRoot:IsShown() then
        PD.gcRoot:Hide()
    end
    if PD.wantTrainerBoard and PD.trainerBoard then
        PD.placeTrainerBoard(h1)
        h1 = h1 + (PD.trainerBoardH or 0) + 2 * PD.SEC_PAD + 8
    elseif PD.trainerBoard then
        PD.trainerCard:Hide()
    end
    if PD.wantMoonBoard and PD.moonBoard then
        PD.placeMoonBoard(h1)
        h1 = h1 + (PD.moonBoardH or 0) + 2 * PD.SEC_PAD + 8
    elseif PD.moonBoard then
        PD.moonCard:Hide()
    end
    local extraH = h1 - math.max(y[1], y[2], y[3], y[4], y[5], y[6])
    if sideFix then
        PD.child:SetHeight(y[1] + extraH + 10)
        if PD.side then
            local sideH = (y[2] or 0) + PD.SEC_PAD + 10
            PD.side:SetHeight(math.max(sideH, 10))
        end
        if PD.sideScroll then
            local sKey = tostring(PD.__pageKey) .. "|" .. tostring(PD.writSel) .. "|" .. tostring(PD.crateSel)
            if sKey ~= PD.__sideScrollKey then
                PD.__sideScrollKey = sKey
                PD.sideScroll:SetVerticalScroll(0)
            end
        end
    else
        PD.child:SetHeight(math.max(h1, y[1], y[2], y[3], y[4], y[5], y[6]) + 10)
        PD.__sideScrollKey = nil
    end
    if PD.UpdateVScroll then PD.UpdateVScroll() end
    if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
    PD.FlushPendingRows()
    return truncated
end

function PD.RowBorder(r, on)
    local show = on and true or false
    r.bT:SetShown(show)
    r.bB:SetShown(show)
    r.bL:SetShown(show)
    r.bR:SetShown(show)
    if not show then return end
    local cr, cg, cb = PD.NavAccent()
    r.bT:SetColorTexture(cr, cg, cb, 0.95)
    r.bB:SetColorTexture(cr, cg, cb, 0.95)
    r.bL:SetColorTexture(cr, cg, cb, 0.95)
    r.bR:SetColorTexture(cr, cg, cb, 0.95)
end

PD.SCAN_BTN_H = 26
function PD.BindScanAct(r, spec)
    local act = spec.scanAct or {}
    local hui = getHui()
    local chip = r.__scanChip
    if not chip and hui and hui.MakeSolidChip then
        chip = hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 3, PD.SCAN_BTN_H)
        chip:EnableMouse(true)
        chip:SetScript("OnMouseUp", function(self, button)
            if button ~= "LeftButton" then return end
            local fn = self.__act
            if fn then fn() end
            playSoundSafe(1)
        end)
        chip:SetScript("OnEnter", function() PD.SetRowHover(r, true) end)
        chip:SetScript("OnLeave", function() PD.SetRowHover(r, false) end)
        r.__scanChip = chip
    end
    r.a:SetText("")
    if chip and hui and hui.PaintSolidChip then
        hui.PaintSolidChip(chip, act.text or "", act.color or { 0.58, 0.86, 1 }, nil, 14)
        chip.__act = act.act
        chip:ClearAllPoints()
        chip:SetPoint("LEFT", r, "LEFT", 6, 0)
        chip:Show()
    end
    r.c:SetText(act.right or "")
    r.c:SetTextColor(Unpack(C_DIM))
    r.c:ClearAllPoints()
    r.c:SetPoint("RIGHT", r, "RIGHT", -6, 0)
end

function PD.BindRow(r, spec, h)
    if type(spec) == "table" and spec._lazyKind and PD.MaterializeRecipeSpec then
        PD.MaterializeRecipeSpec(spec)
    end
    r.__wiped = nil
    if spec.kind == "pcard" then
            PD.WipeRow(r, true)
        PD.PCApply(r, spec, r:GetWidth(), h)
        r.__spec = spec
        return
    end
    if r.__pcOk then PD.PCWipe(r) end
    for _, fs in ipairs({r.a,r.b,r.c,r.c2,r.d,r.e,r.f}) do
        fs:SetWidth(0)
    end
    r.a:SetHeight(0)
    r.a:SetWordWrap(false)
    r.a:SetNonSpaceWrap(false)
    r.a:SetJustifyV("MIDDLE")
    r.e:SetJustifyH("LEFT")
    if r.__costZone then r.__costZone:Hide() end
    r.__spec = spec
    r.__z = spec.z and true or false
    r.__noHover = spec.noHover and true or false
    PD.SetRowHover(r, (not r.__noHover) and r.IsMouseOver and r:IsMouseOver())
    r.__it = spec.it
    r.__spell = spec.spell
    r.__noTip = spec.noTip
    r.__lines = spec.lines
    r.__mkLines = spec.mkLines
    r.__linesFirst = spec.linesFirst
    r.__act = spec.act
    r.__rightAct = spec.rightAct
    r.__routePolicy = spec.lvstep and spec.act and true or nil
    r.__tipTitle = spec.tipTitle
    r.__tipExtra = spec.tipExtra
    r.__named = false
    if r.b2 then r.b2:SetText(""); r.b2:Hide() end
    r.h1:Hide(); r.h2:Hide(); r.h3:Hide(); r.h4:Hide(); r.h5:Hide(); r.h6:Hide()
    if r.__toolBadge then r.__toolBadge:Hide() end
    if r.__roleBadge then r.__roleBadge:Hide() end
    if r.__stationBadge then r.__stationBadge:Hide() end
    if type(r.segBtns) == "table" then
        for _, sb in pairs(r.segBtns) do sb:Hide() end
    end
    PD.PaintDiffBar(r, nil)
    do
        local wantFs = spec.fs or (spec.kind == "head" and 16 or 13)
        local _, curFs = r.a:GetFont()
        if curFs ~= wantFs then
            r.a:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), wantFs,
                        getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        end
    end
    do
        local auxFs = 14
        if spec.subFs then auxFs = spec.subFs end
        local fl = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
        local _, bfs = r.b:GetFont()
        local wb = spec.bFs or auxFs
        if bfs ~= wb then r.b:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), wb, fl) end
        local _, cfs = r.c:GetFont()
        local wc = auxFs
        if cfs ~= wc then r.c:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), wc, fl) end
    end
    PD.ClearMats(r)
    PD.ClearMatSegs(r)
    PD.ClearRecipeMats(r)
    if spec._matsPending then PD.FinishSpecMats(spec) end
    PD.RowBorder(r, spec.cur)
    r.tagFs:Hide()
    r.tagChip:Hide()
    if r.__doneChip then r.__doneChip:Hide() end
    if r.__wbtn then r.__wbtn:Hide() end
    if r.__favMark then r.__favMark:Hide() end
    if r.foldArrD then r.foldArrD:Hide() end
    if r.foldArrU then r.foldArrU:Hide() end
    if r.foldZone then r.foldZone:Hide() end
    if r.__skchip then r.__skchip:Hide() end
    if r.__scanChip then r.__scanChip:Hide() end
    if r.__watchTag then r.__watchTag:Hide() end
    if r.__subLinks then
        for k = 1, #r.__subLinks do r.__subLinks[k]:Hide() end
    end
    r.icon4:Hide()
    for i = 1, 7 do
        local s = r["__ha" .. i]
        if s then s[1]:Hide(); s[2]:Hide() end
    end
    r.hsOwn:Hide()
    r.hsTot:Hide()
    r.hsCraft:Hide()
    r.hsGap:Hide()
    if r.wlz then r.wlz:Hide() end
    if r.wlz6 then r.wlz6:Hide() end
    if r.wlz7 then r.wlz7:Hide() end
    do
        local _, dfs = r.d:GetFont()
        if dfs ~= 11 then
            r.d:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 11, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        end
        local _, efs = r.e:GetFont()
        if efs ~= 13 then
            r.e:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 13, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        end
    end

    local iconName = spec.icon
    local itemID = spec.it and spec.it[1]
    local factionIcon = not itemID and (iconName == PD.FAC_ICON.a or iconName == PD.FAC_ICON.h)
    local showIcon = (spec.kind == "row" or spec.kind == "head") and (itemID or iconName) and true or false
    local iconSize = spec.iconPx or (factionIcon and 16 or (spec.recipe and 32 or 20))
    r.icon:SetShown(showIcon)
    if not showIcon and getHui() and getHui().SetIconRing then getHui().SetIconRing(r.icon, nil) end
    if r.__iconZone then r.__iconZone:Hide() end
    if r.__vs then
        for _, c in ipairs(r.__vs.cards) do c:Hide() end
        for _, z in ipairs(r.__vs.zones) do z:Hide() end
    end
    if r.__ex then
        for _, c in pairs(r.__ex) do c:Hide() end
    end
    if r.__pct then r.__pct:Hide() end
    if r.__costWhy then r.__costWhy:Hide() end
    if r.__cntSub then r.__cntSub:SetText(""); r.__cntSub:Hide() end
    if r.blk then
        for _, b in ipairs(r.blk) do if b.tag then b.tag:Hide() end end
    end
    if showIcon then
        r.icon:SetSize(iconSize, iconSize)
        r.icon:ClearAllPoints()
        if spec.recipe then
            r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -3)
        else
            r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -math.floor((h - iconSize) / 2))
        end
        SetIcon(r.icon, iconName or PD.ItemIcon(itemID))
        if r.icon.SetDesaturated then r.icon:SetDesaturated(false) end
        if getHui() and getHui().SetIconRing then
            local qq = nil
            if itemID and not iconName then qq = PD.QualCached(itemID) end
            getHui().SetIconRing(r.icon, qq and getHui().QColor and { getHui().QColor(qq) } or nil)
        end
    end

    if spec.scanAct then
        PD.BindScanAct(r, spec)
        return
    end

    if spec.kind == "head" then
        r.a:SetTextColor(Unpack(C_WHITE))
        r.a:SetText(spec.text or "")
        if PD.curHeadW == nil then
            local okw, ww = pcall(r.a.GetStringWidth, r.a)
            if okw and type(ww) == "number" then PD.curHeadW = ww end
        end
        r.a:ClearAllPoints()
        if itemID or iconName then
            r.icon:SetSize(20, 20)
            r.icon:ClearAllPoints()
            r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
            SetIcon(r.icon, iconName or PD.ItemIcon(itemID))
            if getHui() and getHui().SetIconRing then
                local qq2 = nil
                if itemID and not iconName then qq2 = PD.QualCached(itemID) end
                getHui().SetIconRing(r.icon, qq2 and getHui().QColor and { getHui().QColor(qq2) } or nil)
            end
            r.a:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
        else
            r.a:SetPoint("LEFT", r, "LEFT", 6, 0)
        end
        r.b:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
        if spec.sub and spec.sub ~= "" then
            local sf = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
            r.b:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 14, sf)
            r.b:SetText(spec.sub)
            r.b:SetTextColor(C_GREY[1], C_GREY[2], C_GREY[3])
            r.b:ClearAllPoints()
            r.b:SetPoint("LEFT", r.a, "RIGHT", spec.subGap or 12, 0)
            r.b:Show()
        end
        if spec.foldKey and r.foldZone and r.foldArrD then
            local key = spec.foldKey
            local open = not PD.FoldOn(key)
            local ax, ay = 6, 0
            if itemID or iconName then ax = 32 end
            for _, at in ipairs({ r.foldArrD, r.foldArrU }) do
                at:SetVertexColor(C_WHITE[1], C_WHITE[2], C_WHITE[3], 0.8)
                at:ClearAllPoints()
                at:SetPoint("LEFT", r, "LEFT", ax, ay)
                at:Show()
            end
            r.foldArrD:SetShown(open)
            r.foldArrU:SetShown(not open)
            r.a:ClearAllPoints()
            r.a:SetPoint("LEFT", r, "LEFT", ax + 18, 0)
            r.foldZone.__key = key
            r.foldZone:ClearAllPoints()
            r.foldZone:SetPoint("TOPLEFT", r, "TOPLEFT", ax - 4, 2)
            r.foldZone:SetPoint("BOTTOMRIGHT", r.a, "BOTTOMRIGHT", 4, -2)
            r.foldZone:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
            r.foldZone:Show()
        end
        if spec.right and spec.right ~= "" then
            r.c:SetTextColor(Unpack(spec.rightColor or C_GREY))
            r.c:SetText(spec.right)
            r.c:ClearAllPoints()
            r.c:SetWordWrap(false)
            r.c:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        else
            r.c:SetText("")
        end
        r.c2:SetText("")
        if spec.suffix and spec.suffix ~= "" then
            r.c2:SetTextColor(Unpack(C_GREY))
            r.c2:SetText(spec.suffix)
            r.c2:ClearAllPoints()
            r.c2:SetWordWrap(false)
            r.c2:SetPoint("LEFT", r.a, "RIGHT", 10, 0)
        end
        if spec.segs then
            local segs = PD.SegButtons(r)
            local prev
            for k = 1, 4 do
                local bt = segs[k]
                local seg = spec.segs[k]
                if seg then
                    local w = select(1, PD.ToolSize(seg.text))
                    bt:SetSize(w, 20)
                    bt:ClearAllPoints()
                    bt:SetPoint("LEFT", prev or r.a, "RIGHT", prev and 6 or 12, 0)
                    bt:SetText(seg.text)
                    SetButtonSelected(bt, seg.on and true or false)
                    bt:GetFontString():SetTextColor(Unpack(seg.on and C_WHITE or C_GREY))
                    bt.__segKey = seg.key
                    bt:Show()
                    prev = bt
                else
                    bt:Hide()
                end
            end
        elseif type(r.segBtns) == "table" then
            for _, sb in pairs(r.segBtns) do sb:Hide() end
        end
        if spec.tag then
            PD.PaintTag(r, spec.tag)
        end
        if r.__warn then
            r.__warn:Hide()
            r.__warn.__tipLines = nil
        end
        if spec.warn and spec.warn[1] then
            local wz = PD.WarnChip(r)
            wz:ClearAllPoints()
            wz:SetPoint("LEFT", r.a, "LEFT", FSW(r.a) + 8, 0)
            wz.__tipLines = spec.warn
            wz:Show()
        end
        r.sep:Hide()
        return
    end
    if spec.kind == "rechead" then
        PD.SetRowHover(r, false)
        PD.HideRowChips(r)
        local _hfp = getFont() or "Fonts\\FRIZQT__.TTF"
        local _hfl = (getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE")) or "OUTLINE"
        for _hk = 1, 6 do
            local _hf = r["h" .. _hk]
            if _hf then _hf:SetFont(_hfp, 16, _hfl); _hf:SetWidth(0); _hf:SetWordWrap(false) end
        end
        PD.RestoreHeaderArrows(r)
        PD.RegHeadRepaint(r)
        r.h1:SetText(L["配方"])
        r.h1:ClearAllPoints()
        r.h1:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.h1:Show()
        r.h2:SetText(L["材料"])
        r.h2:ClearAllPoints()
        r.h2:SetPoint("LEFT", r, "LEFT", PD.MAT_X, 0)
        r.h2:Show()
        r.h3:SetText(L["拍卖"])
        r.h3:ClearAllPoints()
        r.h3:SetPoint("RIGHT", r, "RIGHT", -(6 + PD.DiffBarW() + PD.REC_COST_W), 0)
        r.h3:Show()
        r.h4:SetText(L["制作成本"])
        r.h4:ClearAllPoints()
        r.h4:SetPoint("RIGHT", r, "RIGHT", -(6 + PD.DiffBarW()), 0)
        r.h4:Show()
        r.h5:SetText(L["难度"])
        r.h5:ClearAllPoints()
        r.h5:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.h5:Show()
        r.h6:SetText(L["差价"])
        r.h6:SetJustifyH("RIGHT")
        r.h6:ClearAllPoints()
        r.h6:SetPoint("RIGHT", r, "RIGHT", -(6 + PD.DiffBarW() + PD.REC_COST_W + PD.REC_AH_W), 0)
        r.h6:Show()
        local X_ahR = -(6 + PD.DiffBarW() + PD.REC_COST_W)
        local X_gapR = X_ahR - PD.REC_AH_W
        local function _act(col)
            return function()
                if PD.recipeSort ~= col then
                    PD.recipeSort, PD.recipeSortDesc = col, false
                elseif not PD.recipeSortDesc then
                    PD.recipeSortDesc = true
                else
                    PD.recipeSort, PD.recipeSortDesc = nil, false
                end
                PD.RequestRender(true)
            end
        end
        local function _hc(fs, on)
            if on then fs:SetTextColor(PD.NavAccent())
            else fs:SetTextColor(Unpack(C_GREY)) end
        end
        local onAh = PD.recipeSort == "ah"
        local u1, d1 = PD.HeadArrow(r, 1)
        local u2, d2 = PD.HeadArrow(r, 2)
        local u3, d3 = PD.HeadArrow(r, 3)
        local u4, d4 = PD.HeadArrow(r, 4)
        PD.PaintHeadArrow(u1, d1, onAh, PD.recipeSortDesc)
        PD.LayoutHeaderArrow(u1, d1, r.h3)
        _hc(r.h3, onAh)
        r.hsTot:ClearAllPoints()
        r.hsTot:SetPoint("TOPRIGHT", r, "TOPRIGHT", X_ahR, 0)
        r.hsTot:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", X_ahR, 0)
        r.hsTot:SetWidth(48)
        r.hsTot.__act = _act("ah")
        r.hsTot:Show()
        local onCost = PD.recipeSort == "cost"
        PD.PaintHeadArrow(u2, d2, onCost, PD.recipeSortDesc)
        PD.LayoutHeaderArrow(u2, d2, r.h4)
        _hc(r.h4, onCost)
        r.hsOwn:ClearAllPoints()
        r.hsOwn:SetPoint("TOPRIGHT", r, "TOPRIGHT", -(6 + PD.DiffBarW()), 0)
        r.hsOwn:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -(6 + PD.DiffBarW()), 0)
        r.hsOwn:SetWidth(60)
        r.hsOwn.__act = _act("cost")
        r.hsOwn:Show()
        local onDiff = PD.recipeSort == "diff"
        PD.PaintHeadArrow(u3, d3, onDiff, PD.recipeSortDesc)
        PD.LayoutHeaderArrow(u3, d3, r.h5)
        _hc(r.h5, onDiff)
        r.hsCraft:ClearAllPoints()
        r.hsCraft:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, 0)
        r.hsCraft:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 0)
        r.hsCraft:SetWidth(40)
        r.hsCraft.__act = _act("diff")
        r.hsCraft:Show()
        local onGap = PD.recipeSort == "gap"
        PD.PaintHeadArrow(u4, d4, onGap, PD.recipeSortDesc)
        PD.LayoutHeaderArrow(u4, d4, r.h6)
        _hc(r.h6, onGap)
        r.hsGap:ClearAllPoints()
        r.hsGap:SetPoint("TOPRIGHT", r, "TOPRIGHT", X_gapR, 0)
        r.hsGap:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", X_gapR, 0)
        r.hsGap:SetWidth(48)
        r.hsGap.__act = _act("gap")
        r.hsGap:Show()
        r.b:SetText(""); r.c:SetText(""); r.c2:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText(""); r.dv:SetText(""); r.dv:Hide()
        r.sep:Hide()
        return
    end
    if spec.kind == "text" then
        r.a:SetTextColor(Unpack(spec.color or C_TEXT))
        r.a:SetText(spec.text or "")
        r.a:ClearAllPoints()
        if spec.center then
            r.a:SetPoint("CENTER", r, "CENTER", 0, 0)
        else
            r.a:SetPoint("LEFT", r, "LEFT", 6, 0)
        end
        r.b:SetText(""); r.c:SetText(""); r.c2:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
        r.sep:Hide()
        return
    end
    r.sep:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.sep:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    r.sep:Hide()

    if spec.kind == "lvhead" then
        local hout = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
        local columns = {
            {r.a, L["步骤"], "LEFT", PD.LV_STEP_X},
            {r.d, L["等级范围"], "LEFT", PD.LV_RNG_X},
            {r.e, L["配方"], "LEFT", PD.LV_NAME_X},
            {r.b, L["材料"], "LEFT", PD.LV_MAT_X},
            {r.c, L["制作次数"], "RIGHT", -PD.LV_COUNT_R},
            {r.c2, L["成本"], "RIGHT", -PD.LV_COST_R},
        }
        for _, column in ipairs(columns) do
            local text = column[1]
            text:SetTextColor(Unpack(C_GREY))
            text:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 14, hout)
            text:SetText(column[2])
            text:ClearAllPoints()
            text:SetPoint(column[3], r, column[3], column[4], 0)
        end
        r.f:SetText("")
        PD.HideSkillBar(r)
        PD.PaintCard(r, nil)
        return
    end

    if spec.kind == "colhead" then
        if spec.watchCols then
            PD.RegHeadRepaint(r)
            PD.PaintWatchColumns(r, spec, h, 6)
            r.dv:Hide()
            PD.HideSkillBar(r)
            PD.PaintCard(r, nil)
            return
        end
        PD.RegHeadRepaint(r)
        if spec.priceCols then
            PD.PaintCrateColumns(r, spec, h)
            r.dv:Hide()
            PD.HideSkillBar(r)
            PD.PaintCard(r, nil)
            return
        end
        r.a:SetTextColor(Unpack(C_GREY))
        r.a:SetText(spec.text or "")
        r.a:ClearAllPoints()
        r.a:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.c:SetTextColor(Unpack(C_GREY))
        r.c:SetText(spec.right or "")
        r.c:ClearAllPoints()
        r.c:SetWordWrap(false)
        if spec.craftAct then
            r.c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -4)
        else
            r.c:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        end
        r.c2:SetText("")
        local u1, d1 = PD.HeadArrow(r, 1)
        local u2, d2 = PD.HeadArrow(r, 2)
        local u3, d3 = PD.HeadArrow(r, 3)
        if spec.ownAct then
            r.c2:SetTextColor(Unpack(C_GREY))
            r.c2:SetText(spec.ownRight or "")
            r.c2:ClearAllPoints()
            r.c2:SetWordWrap(false)
            if spec.craftAct then
                r.c2:SetPoint("TOPRIGHT", r, "TOPRIGHT", -PD.OwnR(), -4)
            else
                r.c2:SetPoint("RIGHT", r, "RIGHT", -PD.OwnR(), 0)
            end
            PD.PaintHeadArrow(u2, d2, spec.ownOn, false)
            PD.LayoutHeaderArrow(u2, d2, r.c2, -4)
            r.hsOwn:ClearAllPoints()
            r.hsOwn:SetPoint("TOPRIGHT", r, "TOPRIGHT", -PD.OwnR(), 0)
            r.hsOwn:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -PD.OwnR(), 0)
            r.hsOwn:SetWidth(92)
            r.hsOwn.__act = spec.ownAct
            r.hsOwn:Show()
        else
            r.hsOwn:Hide()
        end
        if spec.act then
            PD.PaintHeadArrow(u1, d1, spec.sortOn, false)
            PD.LayoutHeaderArrow(u1, d1, r.c, -4)
            r.hsTot:ClearAllPoints()
            r.hsTot:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, 0)
            if spec.craftAct then
                r.hsTot:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 17)
            else
                r.hsTot:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 0)
            end
            r.hsTot:SetWidth(92)
            r.hsTot.__act = spec.act
            r.hsTot:Show()
        else
            r.hsTot:Hide()
        end
        r.b:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
        if spec.craftAct then
            r.d:SetTextColor(Unpack(C_GREY))
            do
                local _, dfs = r.d:GetFont()
                if dfs ~= 12 then
                    r.d:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 12, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
                end
            end
            r.d:SetText(spec.craftRight or "")
            r.d:ClearAllPoints()
            r.d:SetWordWrap(false)
            r.d:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 4)
            PD.PaintHeadArrow(u3, d3, spec.craftOn, false)
            PD.LayoutHeaderArrow(u3, d3, r.d, -4)
            r.hsCraft:ClearAllPoints()
            r.hsCraft:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -17)
            r.hsCraft:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 0)
            r.hsCraft:SetWidth(92)
            r.hsCraft.__act = spec.craftAct
            r.hsCraft:Show()
        else
            r.hsCraft:Hide()
        end
        r.dv:Hide()
        PD.HideSkillBar(r)
        PD.PaintCard(r, nil)
        return
    end

    if spec.kind == "writbtn" then
        local b = r.__wbtn
        if not b then
            local hui = getHui()
            b = CreateFrame("Button", nil, r, "BackdropTemplate")
            local wbBord
            if hui and hui.BuildRoundedBG and hui.layer then
                _, wbBord = hui.BuildRoundedBG(b, 6, hui.layer.L2, "both", true, 1)
            end
            b.__border = wbBord or {}
            if PD.PaintTileBorder then PD.PaintTileBorder(b, { 1, 1, 1, 0.10 }) end
            b:RegisterForClicks("LeftButtonUp")
            b.lab = MakeFS(b, 13, C_TEXT, "CENTER")
            b.lab:SetPoint("CENTER", b, "CENTER", 0, 0)
            PD.WireTipZone(b, r)
            b.__noHover = true
            b:HookScript("OnEnter", function(self)
                if self.lab then self.lab:SetTextColor(1, 0.82, 0) end
            end)
            b:HookScript("OnLeave", function(self)
                if self.lab then self.lab:SetTextColor(Unpack(C_TEXT)) end
            end)
            r.__wbtn = b
        end
        r.a:SetText(""); r.b:SetText(""); r.c:SetText(""); r.c2:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
        r.dv:SetText(""); r.dv:Hide()
        PD.HideSkillBar(r)
        PD.PaintCard(r, nil)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
        b:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
        b.lab:SetText(spec.text or "")
        b.lab:SetTextColor(Unpack(C_TEXT))
        b.__tipLines = spec.tipLines
        b.__act = spec.act
        b.__it = nil
        b.__spell = nil
        b:Show()
        return
    end

    if spec.kind == "vs" then
        local vs = PD.VsBlock(r)
        local W = tonumber(spec.vw) or tonumber(PD.splitRW) or 160
        local cw = math.floor((W - PD.VS_GAP) / 2)
        local hui = getHui()
        local fontPath = getFont() or "Fonts\\FRIZQT__.TTF"
        local fontFlags = hui and hui.FontFlags and hui.FontFlags("OUTLINE") or "OUTLINE"
        for k = 1, 2 do
            local d = spec.cards and spec.cards[k] or nil
            local c, z = vs.cards[k], vs.zones[k]
            if d then
                c:ClearAllPoints()
                if k == 1 then
                    c:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
                else
                    c:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, 0)
                end
                c:SetSize(cw, PD.VS_CARD_H)
                if PD.PaintTileBorder and c.__border then
                    if d.win then
                        PD.PaintTileBorder(c, { 0.28, 0.78, 0.48, 0.72 })
                    else
                        local cb = (hui and hui.CARD_BORDER) or { 1, 1, 1, 0.12 }
                        PD.PaintTileBorder(c, cb)
                    end
                end
                local badgeW = 0
                if d.win then
                    if c.badgeChip and hui and hui.PaintSolidChip then
                        hui.PaintSolidChip(c.badgeChip, L["最省"], { 0.24, 0.72, 0.44 }, nil, 10)
                        c.badgeChip:Show()
                        badgeW = (c.badgeChip:GetWidth() or 32) + 6
                        if c.badge then c.badge:Hide() end
                    elseif c.badge then
                        c.badgeFs:SetText(L["最省"])
                        local bw = math.max(32, math.ceil(FSW(c.badgeFs)) + 10)
                        c.badge:SetWidth(bw)
                        c.badge:Show()
                        badgeW = bw + 6
                    end
                else
                    if c.badgeChip then c.badgeChip:Hide() end
                    if c.badge then c.badge:Hide() end
                end
                local labMax = math.max(1, cw - 16 - badgeW)
                c.lab:SetWidth(labMax)
                c.lab:SetText(PD.Fit(d.lab or "", 12, labMax))
                c.lab:SetTextColor(Unpack(d.win and C_WHITE or C_GREY))
                local priceStr = d.price or "—"
                local priceFs = (d.priceOk == false and priceStr ~= "—") and 11 or 15
                if c.__priceFs ~= priceFs then
                    c.__priceFs = priceFs
                    c.price:SetFont(fontPath, priceFs, fontFlags)
                end
                local pc = d.win and { 0.42, 0.94, 0.62 } or (d.priceOk and C_WHITE or C_GREY)
                c.price:SetTextColor(Unpack(pc))
                c.price:SetWidth(math.max(1, cw - 16))
                c.price:SetText(priceStr)
                c.nm:SetTextColor(Unpack(d.dim and C_GREY or C_TEXT))
                local nx = d.it and 30 or 8
                local nmMax = math.max(1, cw - nx - 6)
                c.nm:ClearAllPoints()
                if d.it then
                    c.ic:SetSize(18, 18)
                    SetIcon(c.ic, PD.ItemIcon(d.it))
                    if hui and hui.SetIconRing then
                        local vq = PD.QualCached(d.it)
                        hui.SetIconRing(c.ic, vq and hui.QColor and { hui.QColor(vq) } or nil)
                    end
                    c.ic:Show()
                    c.nm:SetPoint("LEFT", c.ic, "RIGHT", 4, 0)
                else
                    c.ic:Hide()
                    if hui and hui.SetIconRing then hui.SetIconRing(c.ic, nil) end
                    c.nm:SetPoint("BOTTOMLEFT", c.host, "BOTTOMLEFT", 8, 10)
                end
                c.nm:SetWidth(nmMax)
                c.nm:SetText(PD.Fit(d.name or "", 11, nmMax))
                c:Show()
                z:ClearAllPoints()
                z:SetPoint("TOPLEFT", c, "TOPLEFT", 0, 0)
                z:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 0, 0)
                z.__tipLines = nil
                z.__tipExtra = d.tipExtra
                z.__act = nil
                z.__it = d.it and { d.it } or nil
                z:Show()
            else
                c:Hide()
                z:Hide()
            end
        end
        r.a:SetText(""); r.b:SetText(""); r.c:SetText(""); r.c2:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
        r.dv:SetText(""); r.dv:Hide()
        PD.HideSkillBar(r)
        PD.PaintCard(r, nil)
        return
    end

    if spec.kind == "exgrid" then
        local list = spec.cards or {}
        local gap, ch, cols = 6, 44, 3
        local W = tonumber(spec.__gw) or 400
        local cw = math.max(120, math.floor((W - gap * (cols - 1)) / cols))
        for k = 1, #list do
            local d = list[k]
            local c = PD.ExCard(r, k)
            c:Show()
            local rowi = math.floor((k - 1) / cols)
            local coli = (k - 1) % cols
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", r, "TOPLEFT", coli * (cw + gap), -rowi * (ch + gap))
            c:SetSize(cw, ch)
            if d.it then
                c.ic:Show()
                c.ic:SetSize(24, 24)
                SetIcon(c.ic, PD.ItemIcon(d.it))
                if getHui() and getHui().SetIconRing then
                    local vq2 = PD.QualCached(d.it)
                    getHui().SetIconRing(c.ic, vq2 and getHui().QColor and { getHui().QColor(vq2) } or nil)
                end
            else
                c.ic:Hide()
                if getHui() and getHui().SetIconRing then getHui().SetIconRing(c.ic, nil) end
            end
            c.nm:SetText(d.name or "")
            c.st:SetText(d.modeText or "")
            c.st:SetTextColor(Unpack(d.color or C_GREY))
            c.src:SetText(d.src or "")
            c.z.__tipLines = d.tips
            c.z.__it = nil
            c.z.__act = d.act
        end
        local extra = #list + 1
        while r.__ex and r.__ex[extra] do
            r.__ex[extra]:Hide()
            extra = extra + 1
        end
        r.a:SetText(""); r.b:SetText(""); r.c:SetText(""); r.c2:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
        r.dv:SetText(""); r.dv:Hide()
        if r.icon then r.icon:Hide() end
        if getHui() and getHui().SetIconRing then getHui().SetIconRing(r.icon, nil) end
        PD.HideSkillBar(r)
        PD.PaintCard(r, nil)
        return
    end

    if spec.gr3 then
        r.a:SetTextColor(Unpack(C_GOLD))
        r.a:SetText(spec.lv or "")
        r.a:ClearAllPoints()
        r.a:SetPoint("LEFT", r, "LEFT", PD.GR_LV_X, 0)
        r.b:SetTextColor(Unpack(C_TEXT))
        r.b:SetText(spec.loc or "")
        r.b:ClearAllPoints()
        r.b:SetPoint("LEFT", r, "LEFT", PD.GR_LOC_X, 0)
        r.c:SetText(""); r.c2:SetText(""); r.d:SetText(""); r.f:SetText("")
        r.dv:Hide()
        local gcol = spec.nameColor
        if not gcol and spec.qItem then
            local gq = PD.QualCached(spec.qItem)
            local hb = getHostBridge()
            if gq and hb and hb.QColor then gcol = { hb.QColor(gq) } end
        end
        if spec.icons then
            r.e:SetText("")
            r.icon:Hide()
            if getHui() and getHui().SetIconRing then getHui().SetIconRing(r.icon, nil) end
            for k = 1, #r.gic do
                local g, id = r.gic[k], spec.icons[k]
                if id then
                    g:Show()
                    g:ClearAllPoints()
                    if k == 1 then
                        g:SetPoint("RIGHT", r, "RIGHT", -6, 0)
                    else
                        g:SetPoint("RIGHT", r.gic[k - 1], "LEFT", -4, 0)
                    end
                    SetIcon(g, PD.ItemIcon(id))
                    if getHui() and getHui().SetIconRing then
                        local gq2 = PD.QualCached(id)
                        getHui().SetIconRing(g, gq2 and getHui().QColor and { getHui().QColor(gq2) } or nil)
                    end
                else
                    g:Hide()
                    if getHui() and getHui().SetIconRing then getHui().SetIconRing(g, nil) end
                end
            end
        else
            r.e:SetText(spec.text or "")
            r.e:SetTextColor(Unpack(gcol or C_TEXT))
            r.e:ClearAllPoints()
            r.e:SetPoint("RIGHT", r, "RIGHT", -6, 0)
            r.icon:SetSize(PD.GR_ICON_W, PD.GR_ICON_W)
            r.icon:ClearAllPoints()
            r.icon:SetPoint("RIGHT", r.e, "LEFT", -6, 0)
            SetIcon(r.icon, iconName or PD.ItemIcon(itemID))
            if getHui() and getHui().SetIconRing then
                local rq = nil
                if itemID and not iconName then rq = PD.QualCached(itemID) end
                getHui().SetIconRing(r.icon, rq and getHui().QColor and { getHui().QColor(rq) } or nil)
            end
        end
        PD.HideSkillBar(r)
        PD.PaintCard(r, nil)
        return
    end

    if spec.lvstep then
        local colors = spec.passed and C_DIM or C_TEXT
        r.a:SetTextColor(Unpack(colors))
        r.d:SetTextColor(Unpack(colors))
        r.e:SetTextColor(Unpack(spec.passed and C_DIM or C_GOLD))
        r.c:SetTextColor(Unpack(spec.passed and C_DIM or C_GOLD))
        r.c2:SetTextColor(Unpack(spec.passed and C_DIM or C_GOLD))
        r.a:SetText(tostring(spec.stepIndex or ""))
        r.d:SetText(spec.rng or "")
        r.d:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.LV_FS, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        r.e:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.LV_FS, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        r.e:SetText(spec.text or "")
        r.b:SetText("")
        r.c:SetText(spec.cnt or "")
        r.c2:SetText(spec.cost or "")
        r.f:SetText("")
        r.a:ClearAllPoints()
        r.a:SetPoint("LEFT", r, "LEFT", PD.LV_STEP_X, 0)
        r.d:ClearAllPoints()
        r.d:SetPoint("LEFT", r, "LEFT", PD.LV_RNG_X, PD.TBL_NAME_DY)
        r.e:ClearAllPoints()
        r.e:SetPoint("LEFT", r, "LEFT", PD.LV_NAME_X, PD.TBL_NAME_DY)
        local nameCapW = spec.nameW or PD.LV_NAME_W
        r.e:SetWidth(nameCapW)
        r.c2:ClearAllPoints()
        r.c2:SetPoint("RIGHT", r, "RIGHT", -PD.LV_COST_R, 0)
        local whyFs = r.__costWhy
        if spec.costWhyShort then
            if not whyFs then
                whyFs = r:CreateFontString(nil, "OVERLAY")
                whyFs:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 12, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
                whyFs:SetJustifyH("RIGHT")
                whyFs:SetWordWrap(false)
                r.__costWhy = whyFs
            end
            whyFs:SetText(spec.costWhyShort)
            whyFs:SetTextColor(0.72, 0.72, 0.72)
            whyFs:ClearAllPoints()
            whyFs:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -PD.LV_COST_R, 3)
            whyFs:Show()
            r.c2:SetPoint("TOPRIGHT", r, "TOPRIGHT", -PD.LV_COST_R, -5)
        elseif whyFs then
            whyFs:Hide()
        end
        r.c:ClearAllPoints()
        r.c:SetPoint("RIGHT", r, "RIGHT", -PD.LV_COUNT_R, spec.cntSub and PD.LV_CNT_DY or 0)
        local subFs = r.__cntSub
        if spec.cntSub then
            if not subFs then
                subFs = r:CreateFontString(nil, "OVERLAY")
                subFs:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.LV_CNT_SUB_FS,
                              getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
                subFs:SetJustifyH("RIGHT")
                subFs:SetWordWrap(false)
                r.__cntSub = subFs
            end
            subFs:SetText(spec.cntSub)
            subFs:SetTextColor(Unpack(spec.passed and C_DIM or C_GREY))
            subFs:ClearAllPoints()
            subFs:SetPoint("RIGHT", r, "RIGHT", -PD.LV_COUNT_R, -PD.LV_CNT_DY)
            subFs:Show()
        elseif subFs then
            subFs:Hide()
        end
        local nw = math.min(FSW(r.e), spec.nameW or PD.LV_NAME_W)
        local chipX = PD.LV_NAME_X + nw
        local function placeChip(key, item, startX)
            local bd = r[key]
            local base = startX or chipX
            if not item then
                if bd then bd:Hide() end
                return base
            end
            local cardStyle = true
            local hb = getHostBridge()
            if not bd then
                bd = hb and hb.MakeBadge and hb.MakeBadge(r, item.bg)
                if not bd then return base end
                bd:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
                r[key] = bd
            end
            if bd.__wantCol ~= item.bg then
                bd.__wantCol = item.bg
                if hb and hb.BadgeTint then hb.BadgeTint(bd, item.bg) end
            end
            bd.lab:SetText(item.text)
            local hui = getHui()
            local solidChip = bd.__chipFill and hui and hui.ChipH
            local fs = solidChip and 11 or (cardStyle and 10 or hostConst("Q_BADGE_FS", 10))
            if bd.__fs ~= fs then
                local flags = (not solidChip and cardStyle)
                    and (hui and hui.FontFlags and hui.FontFlags("OUTLINE") or "OUTLINE") or ""
                bd.lab:SetFont(getFont() or "Fonts\\FRIZQT__.TTF", fs, flags)
                bd.__fs = fs
            end
            local pad = (solidChip and hui.CHIP_S_PAD) or (cardStyle and PD.CARD_PAD or hostConst("Q_BADGE_PAD", 4))
            local w = (FSW(bd.lab, 16)) + pad * 2
            if solidChip and hui.CHIP_S_MIN_W and w < hui.CHIP_S_MIN_W then w = hui.CHIP_S_MIN_W end
            local bh
            if solidChip then
                bh = hui.ChipH(13)
            elseif cardStyle then
                local th = bd.lab:GetStringHeight() or 0
                if th <= 0 then th = 12 end
                bh = 2 * (math.floor(th / 2) + 1)
            else
                bh = hostConst("Q_BADGE_H", 16)
            end
            local badgeGap = hostConst("Q_BADGE_GAP", 4)
            local x = base + badgeGap
            if x + w > PD.LV_MAT_X - badgeGap then
                bd:Hide()
                return base
            end
            bd:SetSize(w, bh)
            bd:ClearAllPoints()
            bd:SetPoint("TOPLEFT", r, "TOPLEFT", x,
                -(PD.TBL_H - bh) / 2 + PD.TBL_NAME_DY)
            bd.__tipLines = item.tipLines
            bd.__act = spec.act
            if bd.EnableMouse and bd.SetScript then
                if item.tipLines then
                    bd:EnableMouse(true)
                    if not bd.__stationTipHooked then
                        bd.__stationTipHooked = true
                        bd:SetScript("OnEnter", function(self)
                            if self.__tipLines then PD.TipShow(self, self.__tipLines) end
                        end)
                        bd:SetScript("OnLeave", function()
                            if GameTooltip and GameTooltip.Hide then GameTooltip:Hide() end
                        end)
                        bd:SetScript("OnMouseUp", function(self, button)
                            if self.__act then self.__act(self, button) end
                        end)
                    end
                else
                    bd:EnableMouse(false)
                end
            end
            bd:Show()
            return x + w
        end
        local chipEnd
        if spec.toolChip then
            chipEnd = placeChip("__toolBadge", spec.toolChip, chipX)
        else
            chipEnd = placeChip("__toolBadge", nil, chipX)
        end
        chipEnd = placeChip("__roleBadge", spec.roleChip, chipEnd)
        placeChip("__stationBadge", spec.stationChip, chipEnd)
        r.icon:SetSize(PD.TBL_ICON, PD.TBL_ICON)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("LEFT", r, "LEFT", PD.LV_ICON_X, 0)
        r.icon:SetDesaturated(spec.passed and true or false)
        local wtag = r.__watchTag
        if spec.watchSell and showIcon then
            if not wtag then
                wtag = MakeFS(r, 12, C_TEXT, "CENTER")
                wtag:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 12, "THICKOUTLINE")
                wtag:SetShadowColor(0, 0, 0, 1)
                wtag:SetShadowOffset(1, -1)
                wtag:SetWordWrap(false)
                r.__watchTag = wtag
            end
            wtag:SetText(L["易卖"])
            wtag:ClearAllPoints()
            wtag:SetPoint("TOP", r.icon, "TOP", 0, -1)
            wtag:Show()
        elseif wtag then
            wtag:Hide()
        end
        if spec.sbVals then PD.PaintSkillBar(r, spec.sbVals, spec.sbLo, spec.sbHi, spec.passed)
        else PD.HideSkillBar(r) end
        PD.PaintCard(r, spec.card)
        local iz = PD.IconZone(r)
        iz.__it = itemID and { itemID } or nil
        iz.__tipLines = nil
        iz.__act = spec.act and function(zone, button)
            if button == "LeftButton" and IsShiftKeyDown and IsShiftKeyDown() then
                if zone.__spell then
                    PD.InsertSpellLink(zone.__spell)
                    return
                end
                local hb = getHostBridge()
                if hb and hb.ItemShiftClick then hb.ItemShiftClick(zone, button) end
            else spec.act(zone, button) end
        end or nil
        iz.__tipExtra = spec.tipExtra
        iz.__spell = spec.spell
        iz:ClearAllPoints()
        iz:SetPoint("LEFT", r, "LEFT", PD.LV_ICON_X, 0)
        iz:SetSize(PD.LV_NAME_X - PD.LV_ICON_X + PD.LV_NAME_W, h)
        iz:SetShown(itemID and true or false)
        r.__cardZone:SetFrameLevel(iz:GetFrameLevel() + 1)
        if r.__stationBadge and r.__stationBadge.SetFrameLevel then
            r.__stationBadge:SetFrameLevel(iz:GetFrameLevel() + 2)
        end
        PD.PaintMats(r, spec.blocks, spec.matCut, spec.passed, PD.LV_MAT_RIGHT)
        local costZone = r.__costZone
        if costZone then
            local tip
            if spec.costWhy then
                tip = {}
                if spec.costBasis then tip[#tip + 1] = { spec.costBasis, 0.85, 0.88, 0.92 } end
                if spec.costWhyShort then
                    tip[#tip + 1] = { spec.costWhy, 0.95, 0.75, 0.4 }
                else
                    tip[#tip + 1] = { spec.costWhy, 0.85, 0.88, 0.92 }
                end
            elseif spec.costBasis then
                tip = { { spec.costBasis, 0.85, 0.88, 0.92 } }
            end
            costZone.__tipLines = tip
            costZone.__it, costZone.__act = nil, nil
            costZone:ClearAllPoints()
            costZone:SetPoint("RIGHT", r, "RIGHT", -PD.LV_COST_R, 0)
            costZone:SetSize(PD.LV_COST_W + 8, h)
            costZone:SetShown((tip ~= nil and spec.cost and spec.cost ~= "") and true or false)
        end
        return
    end

    local padL = (spec.iconPx and (6 + iconSize + 6))
        or (showIcon and (factionIcon and 28 or ((iconName and not itemID) and 28 or 32))) or 6
    PD.HideSkillBar(r)
    PD.PaintCard(r, nil)
    local ncol = spec.nameColor
    if not ncol and spec.qItem then
        local q = PD.QualCached(spec.qItem)
        local hb = getHostBridge()
        if q and hb and hb.QColor then ncol = { hb.QColor(q) } end
    end
    r.a:SetTextColor(Unpack(ncol or C_TEXT))
    r.a:SetText(spec.disp or spec.text or "")
    r.b:SetText((spec.is_new and L[" |cff40d940新|r"] .. " " or "") .. (spec.sub or ""))
    r.c:SetText(spec.right or "")
    r.c:SetTextColor(Unpack(spec.rightColor or C_GOLD))
    r.d:SetText(spec.right2 or "")
    if spec.right2 and spec.right2 ~= "" then
        local dfsW = spec.right2Fs or PD.RIGHT2_FS
        local _, dfs = r.d:GetFont()
        if dfs ~= dfsW then
            r.d:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), dfsW, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        end
    end
    if spec.right2Color then
        r.d:SetTextColor(Unpack(spec.right2Color))
    end
    r.e:SetText("")
    if spec.rightOwn and h > PD.ROW_H1 then
        r.c2:SetText(spec.rightOwn)
        r.c2:SetTextColor(Unpack(spec.rightOwnColor or C_TEXT))
        r.c2:ClearAllPoints()
        r.c2:SetWordWrap(false)
        r.c2:SetPoint("TOPRIGHT", r, "TOPRIGHT", -PD.OwnR(), -4)
    else
        r.c2:SetText("")
    end
    r.f:SetTextColor(Unpack(spec.matColor or C_TEXT))
    if not spec.matSegs then r.f:SetText(spec.mats or "") end
    r.a:ClearAllPoints()
    r.c:ClearAllPoints()
    r.f:ClearAllPoints()
    if h <= PD.ROW_H1 then
        r.a:SetPoint("LEFT", r, "LEFT", padL, 0)
        r.a:SetWidth(0)
        r.a:SetWordWrap(false)
        r.b:SetText("")
        r.b:SetWidth(0)
        r.b:SetWordWrap(false)
        r.c:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.d:SetText("")
        r.f:SetText("")
    else
        local nx = spec.recipe and PD.REC_NAME_X or padL
        local iTop = spec.iconPx and math.floor((h - iconSize) / 2) or nil
        local flat = (spec.vcenter and not spec.recipe) and true or false
        r.b:ClearAllPoints()
        r.d:ClearAllPoints()
        if flat then
            r.a:SetPoint("LEFT", r, "LEFT", nx, 0)
            r.a:SetWidth(0)
            r.a:SetWordWrap(false)
            r.b:SetText("")
            r.b:SetWidth(0)
            r.c:SetPoint("RIGHT", r, "RIGHT", -6, 0)
            r.d:SetText("")
        else
            r.a:SetPoint("TOPLEFT", r, "TOPLEFT", nx, spec.recipe and -3 or (-(iTop or 4)))
            if not spec.recipe then
                if iTop and h >= PD.ROW_H2 then
                    r.b:SetPoint("TOPLEFT", r, "TOPLEFT", nx, -(iTop + 20))
                else
                    r.b:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", nx, iTop or 4)
                end
            end
            r.c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -4)
            r.d:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 4)
        end
        if spec.recipe then
            r.a:SetWidth(0)
            r.a:SetWordWrap(false)
            r.b:SetWidth(0)
            r.b:SetWordWrap(false)
            r.b:SetPoint("TOPLEFT", r, "TOPLEFT", nx, -23)
            r.f:SetText("")
            PD.PaintRecipeMats(r, spec)
        else
            r.a:SetWidth(0)
            r.a:SetWordWrap(false)
            r.b:SetWidth(0)
            r.b:SetWordWrap(false)
            r.f:SetPoint("LEFT", r, "LEFT", PD.MAT_X, 0)
            if spec.matSegs then
                local budget = spec.recipeCols
                    and math.max(0, (r:GetWidth() or PD.MAT_ROW_W)
                        - (6 + PD.DiffBarW() + PD.REC_GAP_W + PD.REC_COST_W + PD.REC_AH_W) - PD.MAT_X - 8)
                    or PD.MAT_W
                PD.PaintMatSegs(r, spec.matSegs, spec.matColor, budget)
            end
        end
    end
    if h > PD.ROW_H1 and (spec.sbdiff or spec.costStr or spec.ahStr) then
        PD.PaintDiffBar(r, spec.sbdiff)
        if spec.costStr then
            r.e:SetText(spec.costStr)
            r.e:SetTextColor(Unpack(C_GOLD))
            r.e:ClearAllPoints()
            r.e:SetPoint("TOPRIGHT", r, "TOPRIGHT", -(6 + PD.DiffBarW()), -4)
            r.e:SetWordWrap(false)
        end
        if spec.ahStr then
            r.c2:SetText(spec.ahStr)
            r.c2:SetTextColor(Unpack(C_TEXT))
            r.c2:ClearAllPoints()
            r.c2:SetPoint("TOPRIGHT", r, "TOPRIGHT", -(6 + PD.DiffBarW() + PD.REC_COST_W), -4)
            r.c2:SetWordWrap(false)
        end
        if spec.recipe and spec.gapStr then
            r.f:SetText(spec.gapStr)
            r.f:SetTextColor(Unpack(spec.gapColor or C_GREY))
            r.f:ClearAllPoints()
            r.f:SetPoint("TOPRIGHT", r, "TOPRIGHT", -(6 + PD.DiffBarW() + PD.REC_COST_W + PD.REC_AH_W), -4)
            r.f:SetWordWrap(false)
        end
        if spec.pct then
            local chip = PD.PctChip(r)
            chip.fs:SetText(spec.pct.text)
            chip.fs:SetTextColor(Unpack(spec.pct.color))
            chip:ClearAllPoints()
            local pctBase = (spec.recipe and spec.gapStr) and r.f or r.c2
            chip:SetPoint("TOPRIGHT", pctBase, "BOTTOMRIGHT", 0, -1)
            chip:SetHeight(15)
            chip:SetWidth(FSW(chip.fs) + 8)
            chip:SetFrameLevel(r:GetFrameLevel() + 2)
            chip:Show()
        elseif r.__pct then
            r.__pct:Hide()
        end
    end
    if spec.dval and h > PD.ROW_H1 then
        r.d:SetText(spec.dpre or "")
        r.dv:SetText(spec.dval)
        r.dv:SetTextColor(Unpack(C_GREY))
        do
            local flags = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
            local _, dfs = r.d:GetFont()
            if dfs ~= PD.SRC_FS then
                r.d:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.SRC_FS, flags)
            end
            local _, vfs = r.dv:GetFont()
            if vfs ~= PD.SRC_FS then
                r.dv:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.SRC_FS, flags)
            end
        end
        r.dv:ClearAllPoints()
        r.dv:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 4)
        r.dv:Show()
        r.d:ClearAllPoints()
        r.d:SetPoint("RIGHT", r.dv, "LEFT", 0, 0)
        local vz = PD.IconZone(r)
        vz.__it = nil
        vz.__tipLines = spec.vlines or function() return PD.VendorLines(spec.src, spec.qItem) end
        vz.__act = spec.dact or PD.VendorAct(spec.src)
        vz:ClearAllPoints()
        vz:SetPoint("TOPLEFT", r.dv, "TOPLEFT", 0, 1)
        vz:SetPoint("BOTTOMRIGHT", r.dv, "BOTTOMRIGHT", 0, -1)
        vz:Show()
    end
    if spec.tag then
        PD.PaintTag(r, spec.tag)
    end
    if spec.chip and spec.chip.text and spec.chip.text ~= "" then
        local chip = PD.SkillChip(r)
        local ink = spec.chip.color or { 0.64, 0.61, 0.55 }
        local cfill = chip.__chipFill or chip.__fillPieces
        chip.fs:SetText(spec.chip.text)
        if getHui() and getHui().PaintSolidFill and getHui().ChipSolidBase and cfill then
            chip.fs:SetTextColor(1, 1, 1)
            getHui().PaintSolidFill(cfill, getHui().ChipSolidBase(ink))
            if chip.__chipBorder then
                for _, t in ipairs(chip.__chipBorder) do
                    t:SetVertexColor(ink[1], ink[2], ink[3])
                    t:SetAlpha(1)
                end
            end
        else
            chip.fs:SetTextColor(Unpack(ink))
            chip:SetHeight(16)
        end
        chip:SetWidth(FSW(chip.fs) + ((getHui() and getHui().CHIP_S_PAD) or 5) * 2)
        chip:ClearAllPoints()
        local anchor = (spec.tag and r.tagChip:IsShown()) and r.tagChip or r.a
        chip:SetPoint("LEFT", anchor, "RIGHT", 6, (anchor == r.a) and -0.8 or 0)
        chip:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
        chip:Show()
    end
    local links = spec.links
    if (not links) and spec.subLink then links = { spec.subLink } end
    if links and #links > 0 then
        local x = padL
        for k = 1, #links do
            local lk = links[k]
            if lk and lk.text and lk.text ~= "" then
                local z = PD.SubLinkAt(r, k)
                z:ClearAllPoints()
                z:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", x, 3)
                local lw
                if lk.chip then
                    z.fs:Hide()
                    z.__tipLines = nil
                    z.__act = nil
                    z:EnableMouse(false)
                    local chip = PD.SubChip(z)
                    local sink = lk.color or { 0.68, 0.72, 0.78 }
                    local sfill = chip.__chipFill or chip.__fillPieces
                    chip.fs:SetText(lk.text)
                    if getHui() and getHui().PaintSolidFill and getHui().ChipSolidBase and sfill then
                        chip.fs:SetTextColor(1, 1, 1)
                        getHui().PaintSolidFill(sfill, getHui().ChipSolidBase(sink))
                        if chip.__chipBorder then
                            for _, t in ipairs(chip.__chipBorder) do
                                t:SetVertexColor(sink[1], sink[2], sink[3])
                                t:SetAlpha(1)
                            end
                        end
                    else
                        chip.fs:SetTextColor(Unpack(sink))
                        chip:SetHeight(16)
                    end
                    chip:SetWidth(FSW(chip.fs) + ((getHui() and getHui().CHIP_S_PAD) or 5) * 2)
                    chip:ClearAllPoints()
                    chip:SetPoint("LEFT", z, "LEFT", 0, 0)
                    chip:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
                    chip:Show()
                    lw = chip:GetWidth()
                else
                    z:EnableMouse(true)
                    if z.__chip then z.__chip:Hide() end
                    z.fs:Show()
                    z.fs:SetWidth(0)
                    z.fs:SetText(lk.text)
                    z.fs:SetTextColor(Unpack(lk.color or { 0.98, 0.82, 0.35 }))
                    z.__tipLines = lk.lines
                    z.__act = lk.act or function() end
                    lw = FSW(z.fs)
                end
                if spec.recipeCols then
                    local avail=PD.MAT_X-8-x
                    if avail<12 then z:Hide();if z.__chip then z.__chip:Hide() end;break end
                    lw=math.min(lw,avail-4)
                    z.fs:SetWidth(math.max(1,lw))
                    if lk.chip and z.__chip then
                        z.__chip:SetWidth(lw);z.__chip.fs:SetWidth(math.max(1,lw-10))
                    end
                end
                z:SetSize(lw + 4, 16)
                z:Show()
                x = x + lw + (lk.chip and 12 or 14)
            end
        end
        if h > PD.ROW_H1 and not spec.priceCols then
            local rightW = 0
            if spec.right2 and spec.right2 ~= "" then
                rightW = FSW(r.d) + 10
            end
            local avail = (r:GetWidth() or 0) - x - rightW - 6
            local subTxt = r.b:GetText() or ""
            if avail > 40 then
                r.b:SetText(PD.Fit(subTxt, 11, avail))
            else
                r.b:SetText("")
            end
            r.b:ClearAllPoints()
            r.b:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", x, 4)
        end
    end
    if spec.recipeCols then PD.BoundRecipeColumns(r,spec,padL) end
    if spec.priceCols then PD.PaintCrateColumns(r,spec,h,padL) end
    if spec.watchCols then PD.PaintWatchColumns(r,spec,h,padL) end
    if PD.tab == "recipe" and PD.RecipeFavOn and PD.FavKeyOfSpec then
        local favOn = PD.RecipeFavOn(spec)
        if favOn then
            local fm = PD.FavMark(r)
            local flags = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
            fm.lab:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 15, flags)
            fm.lab:SetText("★")
            fm.lab:SetTextColor(1, 0.82, 0)
            fm.__fav = true
            fm.__tipLines = { { L["收藏"] } }
            fm.__it = nil
            fm.__spell = nil
            fm.__act = function() PD.RecipeFavFlip(spec) end
            fm:ClearAllPoints()
            fm:SetPoint("TOPLEFT", r, "TOPLEFT", 1, -1)
            fm:SetSize(16, 16)
            fm:SetFrameLevel((r:GetFrameLevel() or 0) + 3)
            fm:Show()
        end
    end
end

local CAMP_STATION_EXCLUDED = {
    anvil = true,
    forge = true,
    cooking_fire = true,
}
local STATION_KEY_PREFIX = "__station:"

function PD.StationCampOf(stationKey, slug)
    if type(stationKey) ~= "string" or stationKey == "" or CAMP_STATION_EXCLUDED[stationKey] then
        return nil
    end
    local ds = getDS()
    if not (ds and ds.CampByStation) then return nil end
    return ds.CampByStation(stationKey, slug or PD.cur)
end

function PD.StationLabel(stationKey, slug, withTier)
    if type(stationKey) ~= "string" or stationKey == "" then return nil end
    local ds = getDS()
    local raw = ds and ds.RawText and ds.RawText("station", stationKey)
    local base
    if type(raw) == "string" and raw ~= "" then
        base = raw
    else
        local fb = {
            anvil = L["铁砧"],
            forge = L["熔炉"],
            black_forge = L["黑熔炉"],
            black_anvil = L["黑铁砧"],
            cooking_fire = L["烹饪用火"],
            molten_foundry = L["熔火铸造厂"],
            alchemy_lab = L["炼金实验室"],
            fermenter = L["发酵桶"],
            master_forge = L["大师级熔炉"],
            arcane_forge = L["奥术熔炉"],
            anarchists_workbench = L["无政府主义者的工作台"],
            tanning_rack = L["制革架"],
            sewing_machine = L["缝纫机"],
            spinning_wheel = L["纺车"],
            loom = L["织布机"],
            iron_oven = L["铁炉"],
            icebellow_anvil = L["冰怒铁砧"],
            moonwell = L["月亮井"],
        }
        base = fb[stationKey] or stationKey
    end
    if withTier then
        local camp = PD.StationCampOf(stationKey, slug)
        if camp and type(camp.tier) == "number" and camp.tier > 0 then
            return format(L["%s · T%d营地"], base, camp.tier)
        end
    end
    return base
end

function PD.StepStationKey(st, rec, ri)
    if type(st) == "table" then
        if type(st.stationKey) == "string" and st.stationKey ~= "" then return st.stationKey end
        if type(st.recipe) == "table" and type(st.recipe.stationKey) == "string" and st.recipe.stationKey ~= "" then
            return st.recipe.stationKey
        end
    end
    if type(ri) == "table" and type(ri.stationKey) == "string" and ri.stationKey ~= "" then
        return ri.stationKey
    end
    if type(rec) == "table" and type(rec.stationKey) == "string" and rec.stationKey ~= "" then
        return rec.stationKey
    end
    local spell = (type(st) == "table" and (st.spell or st[3]))
        or (type(ri) == "table" and (ri.spell or ri.spellID))
        or (type(rec) == "table" and (rec.spell or rec.spellID or rec[1]))
    if type(spell) == "number" and spell > 0 then
        local ds = getDS()
        local dsRec = ds and ds.Recipe and ds.Recipe(spell)
        if type(dsRec) == "table" and type(dsRec.stationKey) == "string" and dsRec.stationKey ~= "" then
            return dsRec.stationKey
        end
    end
    return nil
end

function PD.StepStationChip(stationKey, slug)
    if type(stationKey) ~= "string" or stationKey == "" then return nil end
    local E = getEco()
    local cat = E and type(E.StationCategory) == "function" and E.StationCategory(stationKey, slug) or nil
    if not cat then
        if CAMP_STATION_EXCLUDED[stationKey] or stationKey == "moonwell" then
            cat = "basic"
        else
            local camp = PD.StationCampOf(stationKey, slug)
            if camp and type(camp.tier) == "number" and camp.tier == 2 then
                cat = "t2_camp"
            elseif camp and type(camp.tier) == "number" and camp.tier >= 3 then
                cat = "t3_camp"
            else
                cat = "instance"
            end
        end
    end
    local shortText
    if stationKey == "anarchists_workbench" then
        shortText = L["工作台"]
    else
        shortText = PD.StationLabel(stationKey, slug, false) or stationKey
    end
    local fullLabel = PD.StationLabel(stationKey, slug, true) or shortText
    if cat == "instance" then
        fullLabel = format(L["%s（副本内）"], fullLabel)
    end
    local bg, tipColor
    if cat == "t3_camp" then
        bg = hostConst("Q_BADGE_PRE_BG", { 0.78, 0.60, 0.10, 1 })
        tipColor = { 0.98, 0.78, 0.36 }
    elseif cat == "t2_camp" then
        bg = hostConst("Q_BADGE_IN_BG", { 0.20, 0.45, 0.55, 1 })
        tipColor = { 0.52, 0.84, 0.96 }
    elseif cat == "instance" then
        bg = hostConst("Q_BADGE_ELITE_BG", { 0.85, 0.45, 0.10, 1 })
        tipColor = { 0.98, 0.56, 0.36 }
    else
        bg = hostConst("Q_BADGE_CLS_BG", { 0.64, 0.61, 0.55, 1 })
        tipColor = { 0.78, 0.80, 0.84 }
    end
    local tipLine = format(L["需要制造台：%s"], fullLabel)
    return {
        text = shortText,
        bg = bg,
        stationKey = stationKey,
        category = cat,
        fullLabel = fullLabel,
        tipLine = tipLine,
        tipColor = tipColor,
        tipLines = {
            { tipLine, tipColor[1], tipColor[2], tipColor[3] },
        },
    }
end

function PD.CountRecipesByStation(slug, stationKey)
    if type(slug) ~= "string" or type(stationKey) ~= "string" or stationKey == "" then return 0 end
    local ds = getDS()
    local d = ds and ds.Recipes and ds.Recipes(slug)
    if type(d) ~= "table" or type(d.recipes) ~= "table" then return 0 end
    local n = 0
    for sid, r in pairs(d.recipes) do
        if type(sid) == "number" and type(r) == "table"
           and r.availability == "live" and r.stationKey == stationKey then
            n = n + 1
        end
    end
    return n
end

function PD.FilterByCampStation(slug, stationKey)
    if type(slug) ~= "string" or type(stationKey) ~= "string" or stationKey == "" then return end
    if PD.cur ~= slug then
        PD.Show(slug)
    end
    PD.setOpen = false
    PD.subTabSlug = nil
    PD.moneyKey = nil
    PD.specKey = nil
    PD.qualityKey = nil
    PD.favOnly = nil
    PD.searchQ = ""
    if PD.searchBox then
        PD.searchBox.eb:SetText("")
        PD.searchBox.eb:ClearFocus()
    end
    PD.toolKey = STATION_KEY_PREFIX .. stationKey
    if PD.scroll then PD.scroll:SetVerticalScroll(0) end
    PD.tab = "recipe"
    playSoundSafe(1)
    PD.RequestRender()
end

local function campNameOf(c)
    local ds = getDS()
    local nm = ds and c.campKey and ds.RawText and ds.RawText("camp", c.campKey, "name")
    if nm and nm ~= "" then return nm end
    if c.itemID then return PD.ItemName(c.itemID) end
    if c.spellID then return SpellName(c.spellID) end
    return c.campKey or "?"
end

local function campNameByKey(campKey)
    if type(campKey) ~= "string" or campKey == "" then return nil end
    local ds = getDS()
    local raw = ds and ds.RawText and ds.RawText("camp", campKey, "name")
    if type(raw) == "string" and raw ~= "" then return raw end
    local camps = ds and ds.CampObjects and ds.CampObjects()
    local target = camps and camps[campKey]
    if target then return campNameOf(target) end
    return campKey
end

local function campReagentText(reagents)
    if type(reagents) ~= "table" or #reagents == 0 then return "" end
    local out = {}
    for _, m in ipairs(reagents) do
        local iid = m.itemID or m[1]
        local cnt = m.count or m[2] or 1
        if iid then
            out[#out + 1] = format("%s×%d", PD.ItemName(iid), cnt)
        end
    end
    return table.concat(out, ", ")
end

local TR_RANK_COLOR = { { 0.36, 0.79, 0.65 }, { 0.94, 0.62, 0.15 },
                        { 0.85, 0.35, 0.19 }, { 0.64, 0.18, 0.18 } }

PD.TR_CARD_H = 38
PD.TR_CARD_GAP = 4

function PD.BuildTrainerBoard(parent)
    local card = CreateFrame("Frame", nil, parent)
    PD.trainerCard = card
    card:Hide()
    local root = CreateFrame("Frame", nil, card)
    PD.trainerBoard = root
    root:SetSize(PD.GRID_W, 10)
    root.__chips = {}
    root.__fs = {}
end

local TR_RANK_DEFAULT = {
    apprentice = L["初级"],
    journeyman = L["中级"],
    expert = L["高级"],
    artisan = L["大师"],
}

local TR_ZONE_CACHE = {}
local function TrZoneOf(mapID, zoneID)
    local ds = getDS()
    if zoneID and ds and ds.RawText then
        local zn = ds.RawText("zone", zoneID)
        if zn and zn ~= "" then return zn end
    end
    if not mapID then return nil end
    local cached = TR_ZONE_CACHE[mapID]
    if cached ~= nil then return cached or nil end
    local nm
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, mapID)
        if ok and info then nm = info.name end
    end
    TR_ZONE_CACHE[mapID] = nm or false
    return nm
end

local function TrEntryFaction(tr, rank)
    local cond = getCond()
    if cond and cond.Faction then
        local side = cond.Faction(tr.conditions) or cond.Faction(rank.conditions)
        if side == "A" or side == "H" then return side end
    end
    return "B"
end

function PD.FillTrainerBoard()
    local root = PD.trainerBoard
    if not root then return 0 end
    local ds = getDS()
    local ranks = (ds and ds.Ranks and ds.Ranks(PD.cur)) or {}
    local cols = {}
    for _, rk in ipairs(ranks) do
        if type(rk) == "table" and type(rk.trainers) == "table" and #rk.trainers > 0 then
            cols[#cols + 1] = rk
        end
    end
    if #cols == 0 then
        for _, c in ipairs(root.__chips) do c:Hide() end
        for _, f in pairs(root.__fs) do f:Hide() end
        return 0
    end
    table.sort(cols, function(a, b)
        return (a.rankIndex or a.skillCap or 0) < (b.rankIndex or b.skillCap or 0)
    end)
    local fac = PD.trFac or "all"
    local COLS = #cols
    local W = PD.GRID_W
    local GAP = 8
    local COL_W = math.floor((W - (COLS - 1) * GAP) / COLS)
    if root.__bands then
        for i = COLS + 1, #root.__bands do root.__bands[i]:Hide() end
    end
    for _, f in pairs(root.__fs) do f:Hide() end
    for _, c in ipairs(root.__chips) do c:Hide() end
    local chipN, fsN = 0, 0
    local maxH = 0
    for ci, rk in ipairs(cols) do
        local x0 = (ci - 1) * (COL_W + GAP)
        local rc = TR_RANK_COLOR[ci] or TR_RANK_COLOR[#TR_RANK_COLOR]
        fsN = fsN + 1
        local h1 = root.__fs[fsN]
        if not h1 then h1 = MakeFS(root, 14, C_GOLD, "LEFT"); root.__fs[fsN] = h1 end
        h1:ClearAllPoints()
        h1:SetPoint("TOPLEFT", root, "TOPLEFT", x0, 0)
        local rkName = (ds and ds.RawText and ds.RawText("rank", rk.rankKey))
            or TR_RANK_DEFAULT[rk.rankKey] or rk.rankKey or ""
        local rng = format("%d–%d", rk.reqSkill or 0, rk.skillCap or 0)
        h1:SetText((rkName ~= "" and (rkName .. " ") or "") .. rng)
        h1:Show()
        fsN = fsN + 1
        local h2 = root.__fs[fsN]
        if not h2 then h2 = MakeFS(root, 12, C_GREY, "LEFT"); root.__fs[fsN] = h2 end
        h2:ClearAllPoints()
        h2:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -20)
        if rk.reqSkill or rk.reqLevel then
            h2:SetText(format("%s %s · %s %s", L["进阶"],
                rk.reqSkill and tostring(rk.reqSkill) or "-", L["角色等级"],
                rk.reqLevel and tostring(rk.reqLevel) or "-"))
        elseif rk.skillCap then
            h2:SetText(format(L["上限 %d"], rk.skillCap))
        else
            h2:SetText("")
        end
        h2:Show()
        root.__bands = root.__bands or {}
        local band = root.__bands[ci]
        if not band then
            band = root:CreateTexture(nil, "ARTWORK")
            root.__bands[ci] = band
        end
        band:SetHeight(2)
        band:SetColorTexture(rc[1], rc[2], rc[3], 0.9)
        band:ClearAllPoints()
        band:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -40)
        band:SetPoint("RIGHT", root, "TOPLEFT", x0 + COL_W, -40)
        band:Show()
        local yCur = -46
        for _, g in ipairs({ "A", "H", "B" }) do
            if fac == "all" or fac == g or g == "B" then
                local rows = {}
                for _, tr in ipairs(rk.trainers or {}) do
                    local tfac = TrEntryFaction(tr, rk)
                    if tfac == g and (fac == "all" or fac == tfac or tfac == "B") then
                        rows[#rows + 1] = tr
                    end
                end
                if #rows > 0 then
                    for _, tr in ipairs(rows) do
                        local npcID = tr.npcID
                        local npc = ds and ds.Npc and ds.Npc(npcID)
                        local sp = npc and npc.spawns and npc.spawns[1]
                        local locTxt = sp and TrZoneOf(sp.uiMapID, sp.areaID or sp.zoneID) or ""
                        local npcName = (ds and ds.NpcName and ds.NpcName(npcID)) or ("NPC #" .. tostring(npcID))
                        chipN = chipN + 1
                        local c = root.__chips[chipN]
                        if not c then
                            c = CreateFrame("Button", nil, root)
                            c:EnableMouse(true)
                            root.__chips[chipN] = c
                            if getHui() and getHui().HuiCardFX then getHui().HuiCardFX(c, 6, 3) end
                            c.n = MakeFS(c, 14, { 1, 1, 1 }, "LEFT")
                            c.l = MakeFS(c, 12, C_GREY, "LEFT")
                            c.xy = MakeFS(c, 12, { 0.71, 0.83, 0.96 }, "RIGHT")
                        end
                        if c.__huiCard and getHui() and getHui().HuiCardState then getHui().HuiCardState(c, "norm") end
                        c:SetSize(COL_W, PD.TR_CARD_H)
                        c:ClearAllPoints()
                        c:SetPoint("TOPLEFT", root, "TOPLEFT", x0, yCur)
                        c.n:ClearAllPoints()
                        c.n:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -3)
                        c.n:SetText(npcName)
                        c.n:Show()
                        c.l:ClearAllPoints()
                        c.l:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -22)
                        c.l:SetText(locTxt or "")
                        c.l:Show()
                        c.xy:ClearAllPoints()
                        c.xy:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -22)
                        if sp and sp.x and sp.y then
                            c.xy:SetText(format("%g, %g", sp.x, sp.y))
                        else
                            c.xy:SetText("")
                        end
                        c.xy:Show()
                        c.__tr = tr
                        c:SetScript("OnClick", function()
                            if sp and sp.uiMapID and sp.x and sp.y then
                                PD.MarkVendorLoc({ nil, sp.uiMapID, sp.x, sp.y })
                            end
                        end)
                        c:SetScript("OnEnter", function(self)
                            if self.__huiCard and getHui() and getHui().HuiCardState then getHui().HuiCardState(self, "hover") end
                            local enName = (ds and ds.RawText and ds.RawText("npc", npcID)) or npcName
                            local lines = { { enName, 1, 0.82, 0 } }
                            if locTxt and locTxt ~= "" then lines[#lines + 1] = { locTxt } end
                            if sp and sp.uiMapID and sp.x and sp.y then
                                lines[#lines + 1] = { L["点击：在地图上标记该 NPC"], 1, 0.82, 0 }
                            end
                            PD.TipShow(self, lines)
                        end)
                        c:SetScript("OnLeave", function(self)
                            if self.__huiCard and getHui() and getHui().HuiCardState then getHui().HuiCardState(self, "norm") end
                            if GameTooltip then GameTooltip:Hide() end
                        end)
                        c:Show()
                        yCur = yCur - (PD.TR_CARD_H + PD.TR_CARD_GAP)
                    end
                    yCur = yCur - 6
                end
            end
        end
        local colH = -yCur
        if colH > maxH then maxH = colH end
    end
    PD.trainerBoardH = maxH
    return maxH
end

function PD.placeTrainerBoard(y)
    local h = PD.FillTrainerBoard()
    if h <= 0 then
        if PD.trainerCard then PD.trainerCard:Hide() end
        PD.trainerBoardH = 0
        return
    end
    PD.trainerCard:ClearAllPoints()
    PD.trainerCard:SetPoint("TOPLEFT", PD.child, "TOPLEFT", PD.GRID_X, -y)
    PD.trainerCard:SetSize(PD.GRID_W, h)
    PD.trainerCard:Show()
    PD.trainerBoard:ClearAllPoints()
    PD.trainerBoard:SetPoint("TOPLEFT", PD.trainerCard, "TOPLEFT", 0, 0)
    PD.trainerBoard:SetSize(PD.GRID_W, h)
    PD.trainerBoard:Show()
end

do
local function MwZoneName(z)
    if not (type(z) == "table" and z.map) then return nil end
    local cached = TR_ZONE_CACHE[z.map]
    if cached ~= nil then return cached or nil end
    local nm
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, z.map)
        if ok and info then nm = info.name end
    end
    TR_ZONE_CACHE[z.map] = nm or false
    return nm
end

local function MwPick(t, field)
    if type(t) ~= "table" then return nil end
    local ds = getDS()
    local loc = (ds and type(ds.GetLocale) == "function" and ds.GetLocale()) or hostLocale()
    return (loc == "zhTW" and t[field .. "_tw"])
        or (loc == "enUS" and t[field .. "_en"])
        or t[field .. "_zh"]
end

local MW_FAC_COLOR = {
    A = { 0.40, 0.62, 1.00 },
    H = { 1.00, 0.36, 0.26 },
    B = { 0.36, 0.79, 0.65 },
}

function PD.BuildMoonBoard(parent)
    local card = CreateFrame("Frame", nil, parent)
    PD.moonCard = card
    card:Hide()
    local root = CreateFrame("Frame", nil, card)
    PD.moonBoard = root
    root:SetSize(PD.GRID_W, 10)
    root.__chips = {}
    root.__fs = {}
    root.__bands = {}
end

function PD.FillMoonBoard()
    local root = PD.moonBoard
    if not root then return 0 end
    local mwCfg = getFrom("MoonwellsConfig")
    local d = mwCfg and type(mwCfg.BY_PROFESSION) == "table" and mwCfg.BY_PROFESSION[PD.cur] or nil
    if not (d and d.zones and #d.zones > 0) then
        for _, c in ipairs(root.__chips) do c:Hide() end
        for _, f in pairs(root.__fs) do f:Hide() end
        for _, b in ipairs(root.__bands) do b:Hide() end
        return 0
    end
    local fac = PD.trFac or "A"
    local zones = {}
    for _, z in ipairs(d.zones) do
        if fac == "all" or z.fac == "B" or z.fac == fac then zones[#zones + 1] = z end
    end
    for _, c in ipairs(root.__chips) do c:Hide() end
    for _, f in pairs(root.__fs) do f:Hide() end
    for _, b in ipairs(root.__bands) do b:Hide() end
    if #zones == 0 then return 0 end
    local COLS = 3
    local colH, colZ = {}, {}
    for ci = 1, COLS do colH[ci] = 0 end
    for _, z in ipairs(zones) do
        local pick = 1
        for ci = 2, COLS do
            if colH[ci] < colH[pick] then pick = ci end
        end
        colZ[pick] = colZ[pick] or {}
        colZ[pick][#colZ[pick] + 1] = z
        colH[pick] = colH[pick] + 46 + #(z.list or {}) * (PD.TR_CARD_H + PD.TR_CARD_GAP) + 8
    end
    local W = PD.GRID_W
    local GAP = 8
    local COL_W = math.floor((W - (COLS - 1) * GAP) / COLS)
    local chipN, fsN, bandN = 0, 0, 0
    local maxH = 0
    local hui = getHui()
    for ci = 1, COLS do
        local groups = colZ[ci]
        if groups then
            local x0 = (ci - 1) * (COL_W + GAP)
            local yCur = 0
            for _, z in ipairs(groups) do
                local zn = MwZoneName(z) or MwPick(z, "name") or ""
                fsN = fsN + 1
                local h1 = root.__fs[fsN]
                if not h1 then h1 = MakeFS(root, 14, C_GOLD, "LEFT"); root.__fs[fsN] = h1 end
                h1:ClearAllPoints()
                h1:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -yCur)
                h1:SetWidth(COL_W)
                h1:SetWordWrap(false)
                h1:SetText(PD.Fit(zn, 14, COL_W))
                h1:Show()
                fsN = fsN + 1
                local h2 = root.__fs[fsN]
                if not h2 then h2 = MakeFS(root, 12, C_GREY, "LEFT"); root.__fs[fsN] = h2 end
                h2:ClearAllPoints()
                h2:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -(yCur + 20))
                h2:SetWidth(COL_W)
                h2:SetWordWrap(false)
                local zn2 = MwPick(z, "note")
                if not zn2 or zn2 == "" then zn2 = format(L["月亮井 %d 处"], #(z.list or {})) end
                h2:SetText(PD.Fit(zn2, 12, COL_W))
                h2:Show()
                bandN = bandN + 1
                local band = root.__bands[bandN]
                if not band then
                    band = root:CreateTexture(nil, "ARTWORK")
                    root.__bands[bandN] = band
                end
                local bc = MW_FAC_COLOR[z.fac] or MW_FAC_COLOR.B
                band:SetHeight(2)
                band:SetColorTexture(bc[1], bc[2], bc[3], 0.9)
                band:ClearAllPoints()
                band:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -(yCur + 40))
                band:SetPoint("RIGHT", root, "TOPLEFT", x0 + COL_W, -(yCur + 40))
                band:Show()
                yCur = yCur + 46
                for _, w in ipairs(z.list or {}) do
                    chipN = chipN + 1
                    local c = root.__chips[chipN]
                    if not c then
                        c = CreateFrame("Button", nil, root)
                        c:EnableMouse(true)
                        root.__chips[chipN] = c
                        if hui and hui.HuiCardFX then hui.HuiCardFX(c, 6, 3) end
                        c.n = MakeFS(c, 14, { 1, 1, 1 }, "LEFT")
                        c.l = MakeFS(c, 12, C_GREY, "LEFT")
                        c.xy = MakeFS(c, 12, { 0.71, 0.83, 0.96 }, "RIGHT")
                    end
                    if c.__huiCard and hui and hui.HuiCardState then hui.HuiCardState(c, "norm") end
                    c:SetSize(COL_W, PD.TR_CARD_H)
                    c:ClearAllPoints()
                    c:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -yCur)
                    c.n:ClearAllPoints()
                    c.n:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -3)
                    c.n:SetWidth(math.max(40, COL_W - 16))
                    c.n:SetWordWrap(false)
                    local wname = MwPick(w, "loc")
                    if not wname or wname == "" then wname = L["月亮井"] end
                    if string.find(wname, "|", 1, true) then
                        c.n:SetText(wname)
                    else
                        c.n:SetText(PD.Fit(wname, 14, math.max(40, COL_W - 16)))
                    end
                    c.n:Show()
                    c.l:ClearAllPoints()
                    c.l:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -22)
                    c.l:SetWidth(math.max(40, COL_W - 76))
                    c.l:SetWordWrap(false)
                    local wnote = MwPick(w, "note") or ""
                    c.l:SetText(wnote ~= "" and PD.Fit(wnote, 12, math.max(40, COL_W - 76)) or "")
                    c.l:Show()
                    c.xy:ClearAllPoints()
                    c.xy:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -22)
                    c.xy:SetText(format("%g, %g", w.x, w.y))
                    c.xy:Show()
                    c.__mw = { map = z.map, x = w.x, y = w.y }
                    c:SetScript("OnClick", function()
                        PD.MarkVendorLoc({ nil, z.map, w.x, w.y })
                    end)
                    c:SetScript("OnEnter", function(self)
                        local h = getHui()
                        if self.__huiCard and h and h.HuiCardState then h.HuiCardState(self, "hover") end
                        local lines = { { L["月亮井"], 1, 0.82, 0 } }
                        local plc = MwPick(w, "loc")
                        if plc and plc ~= "" then
                            lines[#lines + 1] = { zn .. " · " .. plc }
                        else
                            lines[#lines + 1] = { zn }
                        end
                        local wn = MwPick(w, "note")
                        if wn and wn ~= "" then lines[#lines + 1] = { wn, 0.7, 0.7, 0.7 } end
                        lines[#lines + 1] = { L["点击：在地图上标记该月亮井"], 1, 0.82, 0 }
                        PD.TipShow(self, lines)
                    end)
                    c:SetScript("OnLeave", function(self)
                        local h = getHui()
                        if self.__huiCard and h and h.HuiCardState then h.HuiCardState(self, "norm") end
                        if GameTooltip then GameTooltip:Hide() end
                    end)
                    c:Show()
                    yCur = yCur + PD.TR_CARD_H + PD.TR_CARD_GAP
                end
                yCur = yCur + 8
            end
            if yCur > maxH then maxH = yCur end
        end
    end
    PD.moonBoardH = maxH
    return maxH
end

function PD.placeMoonBoard(y)
    local h = PD.FillMoonBoard()
    if h <= 0 then
        if PD.moonCard then PD.moonCard:Hide() end
        PD.moonBoardH = 0
        return
    end
    PD.moonCard:ClearAllPoints()
    PD.moonCard:SetPoint("TOPLEFT", PD.child, "TOPLEFT", PD.GRID_X, -y)
    PD.moonCard:SetSize(PD.GRID_W, h)
    PD.moonCard:Show()
    PD.moonBoard:ClearAllPoints()
    PD.moonBoard:SetPoint("TOPLEFT", PD.moonCard, "TOPLEFT", 0, 0)
    PD.moonBoard:SetSize(PD.GRID_W, h)
    PD.moonBoard:Show()
end
end

local function profEntryOf(slug)
    local ds = getDS()
    local pcfg = getProfCfg()
    local cfg = (pcfg.BY_SLUG and pcfg.BY_SLUG[slug]) or (pcfg.VIRTUAL_ENTRIES and pcfg.VIRTUAL_ENTRIES[slug])
    local meta = ds and ds.Profession and ds.Profession(slug)
    if not (cfg or meta) then return nil end
    local name = (ds and ds.RawText and ds.RawText("profession", slug))
        or (slug == "crates" and L["板条箱/工匠文书"])
        or (cfg and cfg.name)
        or (ds and ds.ProfessionName and ds.ProfessionName(slug))
        or slug
    local icon = (meta and meta.icon and meta.icon ~= "" and meta.icon) or (cfg and cfg.icon) or ""
    return {
        slug = slug,
        name = name,
        icon = icon,
        section = (cfg and cfg.section) or (meta and meta.section),
        kind = (meta and meta.kind) or (cfg and cfg.kind) or (cfg and cfg.navGroup),
        navFs = cfg and cfg.navFs,
        recipeCount = meta and meta.recipeCount,
        campObjectKeys = meta and meta.campObjectKeys,
    }
end

local function ixCardSub(slug, p)
    local ds = getDS()
    if p.section == "gathering" then
        local g = ds and ds.GatheringGuide and ds.GatheringGuide(slug)
        local bands = g and g.bands
        if slug == "skinning" then
            return format(L["档次 %d"], bands and #bands or 0)
        end
        return format(L["节点 %d"], bands and #bands or 0)
    end
    if slug == "fishing" then
        local g = ds and ds.FishingGuide and ds.FishingGuide()
        local steps = g and g.fishingSteps
        return format(L["区域 %d"], steps and #steps or 0)
    end
    if type(p.recipeCount) == "number" then
        return format(L["配方 %d 条"], p.recipeCount)
    end
    return L["配方总览"]
end

local function ixGroupOf(p)
    if p.kind == "system" then return 4 end
    if p.section == "crafting" then return 1 end
    if p.section == "gathering" then return 2 end
    return 3
end

local IX_GROUP_LABELS

function PD.SetCardHover(c, on)
    on = on and true or false
    c.__hlOn = on
    if c.__hov then
        for _, t in ipairs(c.__hov) do t:SetShown(on) end
    elseif on then
        local edgeH = hostConst("LOOT_CARD_EDGE_HOVER", 0.25)
        c:SetBackdropColor(1, 1, 1, hostConst("LOOT_CARD_BG_HOVER", 0.08))
        if c.__ixLearned then
            local r, g, b = PD.NavAccent()
            c:SetBackdropBorderColor(r, g, b, edgeH)
        else
            c:SetBackdropBorderColor(1, 1, 1, edgeH)
        end
    else
        local edgeN = hostConst("LOOT_CARD_EDGE", 0.14)
        c:SetBackdropColor(1, 1, 1, hostConst("LOOT_CARD_BG", 0.04))
        if c.__ixLearned then
            local r, g, b = PD.NavAccent()
            c:SetBackdropBorderColor(r, g, b, edgeN)
        else
            c:SetBackdropBorderColor(1, 1, 1, edgeN)
        end
    end
end

function PD.BuildIndexGrid(parent)
    IX_GROUP_LABELS = {
        L["制造专业 —— 每个角色选两个主要专业"],
        L["采集专业 —— 为制造专业提供材料"],
        L["次要专业 —— 每个角色三个都能学"],
        L["特殊技能"],
    }
    local w = PD.GRID_W
    local root = CreateFrame("Frame", nil, parent)
    root:SetSize(w, 10)
    PD.ixRoot = root

    PD.ixHeads = {}
    for gi = 1, 4 do
        local fs = MakeFS(root, 12, C_GOLD, "LEFT")
        fs:SetText(IX_GROUP_LABELS[gi])
        PD.ixHeads[gi] = fs
    end

    PD.ixCards = {}
    local ds = getDS()
    local profOrder = getProfCfg().ORDER or {}
    local byGroup = { {}, {}, {}, {} }
    for _, slug in ipairs(profOrder) do
        local p = profEntryOf(slug)
        if p then
            local gi = ixGroupOf(p)
            local c = CreateFrame("Button", nil, root, "BackdropTemplate")
            if getHui() and getHui().layer and getHui().BuildRoundedBG and getHui().BuildCapsule then
                local _, bord = getHui().BuildRoundedBG(c, 6, getHui().layer.L2, "both", true, 1)
                c.__ixBorder = bord
                c.__hov = getHui().BuildCapsule(c, 6, getHui().layer.L4, 1, 2)
                for _, ht in ipairs(c.__hov) do ht:Hide() end
            else
                c:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8x8",
                    edgeFile = "Interface\\Buttons\\WHITE8x8",
                    edgeSize = 1,
                })
            end
            PD.SetCardHover(c, false)
            c:EnableMouse(true)
            c.icon = c:CreateTexture(nil, "ARTWORK")
            c.icon:SetSize(PD.IX_ICON, PD.IX_ICON)
            c.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if getHui() and getHui().RoundIcon then getHui().RoundIcon(c.icon) end
            c.icon:SetPoint("LEFT", c, "LEFT", 7, 0)
            SetIcon(c.icon, p.icon)
            c.name = MakeFS(c, 16, C_TEXT, "LEFT")
            c.name:SetWordWrap(false)
            c.name:SetPoint("TOPLEFT", c, "TOPLEFT", PD.IX_ICON + 13, -6)
            c.name:SetText(p.name or slug)
            c.sub = MakeFS(c, 12, C_GREY, "LEFT")
            c.sub:SetWordWrap(false)
            c.sub:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", PD.IX_ICON + 13, 6)
            c.sub:SetText(ixCardSub(slug, p))
            c.__slug = slug
            c.lv = MakeFS(c, 12, C_TEXT, "RIGHT")
            c.lv:SetPoint("TOPRIGHT", c, "TOPRIGHT", -7, -5)
            c.lv:Hide()
            c:SetScript("OnEnter", function(self) PD.SetCardHover(self, true) end)
            c:SetScript("OnLeave", function(self) PD.SetCardHover(self, false) end)
            c:SetScript("OnClick", function(self)
                playSoundSafe(1)
                PD.Show(slug)
            end)
            c:SetScript("OnMouseWheel", function(_, delta)
                local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
            end)
            byGroup[gi][#byGroup[gi] + 1] = c
            PD.ixCards[#PD.ixCards + 1] = c
        end
    end

    local y = 0
    for gi = 1, 4 do
        local head = PD.ixHeads[gi]
        local cards = byGroup[gi]
        if #cards > 0 then
            head:ClearAllPoints()
            head:SetPoint("TOPLEFT", root, "TOPLEFT", 0, -y)
            head:Show()
            y = y + PD.IX_HEAD_H
            local rows = math.ceil(#cards / PD.IX_COLS)
            for k, c in ipairs(cards) do
                local row = math.floor((k - 1) / PD.IX_COLS)
                local col = (k - 1) % PD.IX_COLS
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", root, "TOPLEFT",
                           col * (PD.IX_COLW + PD.IX_GAP), -(y + row * (PD.IX_CARD_H + PD.IX_ROWW_GAP)))
                c:SetSize(PD.IX_COLW, PD.IX_CARD_H)
            end
            y = y + rows * PD.IX_CARD_H + (rows - 1) * PD.IX_ROWW_GAP + PD.IX_GROUP_GAP
        else
            head:Hide()
        end
    end
    PD.ixGridH = y
    root:SetHeight(y)
    root:Hide()
end

function PD.placeIndexGrid(y)
    PD.ixRoot:ClearAllPoints()
    PD.ixRoot:SetPoint("TOPLEFT", PD.child, "TOPLEFT", PD.GRID_X, -y)
    PD.ixRoot:SetHeight(PD.ixGridH or 10)
    PD.ixRoot:Show()
    PD.PaintIndexCards()
end

function PD.OpenZoneMap(zoneID)
    local ds = getDS()
    local z = zoneID and ds and ds.Zone and ds.Zone(zoneID)
    local mapID = z and z.uiMapID or nil
    if not mapID then return end
    PD.OpenMapID(mapID)
end

function PD.GCEnsure(i)
    PD.gcCards = PD.gcCards or {}
    local c = PD.gcCards[i]
    if c then return c end
    if i > 64 or not PD.gcRoot then return nil end
    c = CreateFrame("Frame", nil, PD.gcRoot)
    if getHui() and getHui().layer and getHui().BuildRoundedBG then
        getHui().BuildRoundedBG(c, 6, getHui().layer.L2, "both", true, 1)
    else
        c:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        c:SetBackdropColor(0, 0, 0, 0.25)
        c:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetSize(PD.GC_ICON, PD.GC_ICON)
    c.icon:SetPoint("TOPLEFT", c, "TOPLEFT", PD.GC_PAD, -PD.GC_PAD)
    c.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if getHui() and getHui().RoundIcon then getHui().RoundIcon(c.icon) end
    c.nm = MakeFS(c, PD.GC_FS_NAME, C_TEXT, "LEFT")
    c.nm:SetWordWrap(false)
    c.lv = MakeFS(c, PD.GC_FS_LV, C_GOLD, "RIGHT")
    c.lv:SetWordWrap(false)
    c.subs = {}
    for k = 1, 3 do
        local t = c:CreateTexture(nil, "ARTWORK")
        t:SetSize(PD.GC_SUB, PD.GC_SUB)
        t:SetPoint("TOPLEFT", c, "TOPLEFT",
                   PD.GC_PAD + PD.GC_ICON + 9 + (k - 1) * (PD.GC_SUB + 4),
                   PD.GC_SUB_DY)
        t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if getHui() and getHui().IconRing then getHui().IconRing(t) end
        t:Hide()
        c.subs[k] = t
    end
    c.ricos = {}
    for k = 1, 4 do
        local t = c:CreateTexture(nil, "ARTWORK")
        t:SetSize(PD.GC_RICON, PD.GC_RICON)
        t:SetPoint("TOPLEFT", c, "TOPLEFT",
                   PD.GC_PAD + (k - 1) * (PD.GC_RICON + PD.GC_RGAP), PD.GC_RICON_DY)
        t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if getHui() and getHui().RoundIcon then getHui().RoundIcon(t) end
        t:Hide()
        c.ricos[k] = t
    end
    c.sep = c:CreateTexture(nil, "ARTWORK")
    c.sep:SetColorTexture(1, 1, 1, 0.10)
    c.sep:SetHeight(1)
    c.sep:SetPoint("LEFT", c, "LEFT", PD.GC_PAD, 0)
    c.sep:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
    c.itBtn = {}
    for k = 1, 4 do
        local b = CreateFrame("Button", nil, c)
        b:SetScript("OnEnter", function(self)
            local tt = getTT()
            if self.__it and tt and tt.ShowItemTip then
                tt.ShowItemTip(self, { self.__it })
            end
        end)
        b:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        b:Hide()
        c.itBtn[k] = b
    end
    c.places = {}
    for k = 1, PD.MAXPLACE do
        local b = CreateFrame("Button", nil, c)
        b:SetHeight(PD.GC_PLACE)
        b:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
        b.zn = MakeFS(b, PD.GC_FS_ZONE, PD.GC_ZONE, "LEFT")
        b.zn:SetWordWrap(false)
        b.zn:SetJustifyH("LEFT")
        b.zn:SetPoint("LEFT", b, "LEFT", 0, 0)
        b.zl = MakeFS(b, PD.GC_FS_ZONE - 1, C_GREY, "RIGHT")
        b.zl:SetWordWrap(false)
        b.zl:SetPoint("RIGHT", b, "RIGHT", 0, 0)
        b.zn:SetPoint("RIGHT", b.zl, "LEFT", -6, 0)
        b:SetScript("OnEnter", function(self)
            self.zn:SetTextColor(1, 1, 1)
            if GameTooltip and self.__name then
                PD.TipShow(self, { { self.__name } })
            end
        end)
        b:SetScript("OnLeave", function(self)
            self.zn:SetTextColor(PD.GC_ZONE[1], PD.GC_ZONE[2], PD.GC_ZONE[3])
            if GameTooltip then GameTooltip:Hide() end
        end)
        b:SetScript("OnClick", function(self)
            if self.__zid then
                playSoundSafe(1)
                PD.OpenZoneMap(self.__zid)
            end
        end)
        b:Hide()
        c.places[k] = b
    end
    c.more = CreateFrame("Button", nil, c)
    c.more:SetHeight(PD.GC_MORE)
    c.more:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
    c.more.txt = MakeFS(c.more, PD.GC_FS_MORE, C_GREY, "LEFT")
    c.more.txt:SetJustifyH("LEFT")
    c.more.txt:SetPoint("LEFT", c.more, "LEFT", 0, 0)
    c.more:SetScript("OnEnter", function(self)
        self.txt:SetTextColor(0.85, 0.85, 0.85)
    end)
    c.more:SetScript("OnLeave", function(self)
        self.txt:SetTextColor(C_GREY[1], C_GREY[2], C_GREY[3])
    end)
    c.more:SetScript("OnClick", function(self)
        local key = self.__key
        if not key then return end
        PD.gcOpen = PD.gcOpen or {}
        if PD.gcOpen[key] then PD.gcOpen[key] = nil else PD.gcOpen[key] = true end
        PD.RequestRender()
    end)
    c.more:Hide()
    if getHui() and getHui().BuildRoundBorder then
        c.__ring = getHui().BuildRoundBorder(c, 6, { 0.46, 0.82, 0.36, 1 }, nil, "OVERLAY", "both", 1)
        if c.__ring then
            for _, t in ipairs(c.__ring) do t:Hide() end
        end
    end
    c:Hide()
    PD.gcCards[i] = c
    return c
end

function PD.GCOpen(d)
    return (PD.gcOpen and PD.gcOpen[d.key]) and true or false
end

function PD.GCTop(d)
    return (d.kind == "route") and PD.GC_ROUTE_TOP or PD.GC_TOP
end

function PD.GCHeadY(d)
    return (d.kind == "route") and PD.GC_RHEAD or PD.GC_HEAD
end

function PD.GCShown(d)
    local n = #(d.places or {})
    local cap = math.min(n, PD.MAXPLACE)
    if not d.fold then return cap end
    if PD.GCOpen(d) then return cap end
    return math.min(cap, PD.GC_SHOW)
end

function PD.GCHeight(d)
    local n = #(d.places or {})
    local h = PD.GCTop(d) + PD.GCShown(d) * PD.GC_PLACE + PD.GC_PAD
    if d.fold and n > PD.GC_SHOW then h = h + PD.GC_MORE end
    return h
end

function PD.GCFill(c, d)
    c.__key = d.key
    local route = d.kind == "route"
    local top = PD.GCTop(d)
    c.sep:ClearAllPoints()
    c.sep:SetPoint("LEFT", c, "LEFT", PD.GC_PAD, 0)
    c.sep:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
    c.sep:SetPoint("TOP", c, "TOP", 0, -(PD.GCHeadY(d) - 1))
    if route then
        c.icon:Hide()
        if getHui() and getHui().SetIconRing then getHui().SetIconRing(c.icon, nil) end
        c.nm:ClearAllPoints()
        c.nm:SetPoint("TOPLEFT", c, "TOPLEFT", PD.GC_PAD, -6)
        c.nm:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
        c.nm:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
        for k = 1, 3 do c.subs[k]:Hide() end
        local ic = d.icons or {}
        for k = 1, 4 do
            local t = c.ricos[k]
            local id = ic[k]
            if id then
                SetIcon(t, PD.ItemIcon(id))
                local dim = d.dims and d.dims[k]
                if dim then t:SetAlpha(0.3) else t:SetAlpha(1) end
                if getHui() and getHui().SetIconRing then
                    local tq = PD.QualCached(id)
                    getHui().SetIconRing(t, tq and getHui().QColor and { getHui().QColor(tq) } or nil)
                end
                t:Show()
            else
                t:Hide()
                if getHui() and getHui().SetIconRing then getHui().SetIconRing(t, nil) end
            end
            local b = c.itBtn[k]
            if id then
                b.__it = id
                b:ClearAllPoints()
                b:SetSize(PD.GC_RICON, PD.GC_RICON)
                b:SetPoint("TOPLEFT", c, "TOPLEFT",
                           PD.GC_PAD + (k - 1) * (PD.GC_RICON + PD.GC_RGAP), PD.GC_RICON_DY)
                b:Show()
            else
                b.__it = nil
                b:Hide()
            end
        end
    else
        c.icon:Show()
        c.nm:ClearAllPoints()
        c.nm:SetPoint("TOPLEFT", c, "TOPLEFT", PD.GC_PAD + PD.GC_ICON + 9, PD.GC_NAME_DY)
        c.nm:SetPoint("RIGHT", c.lv, "LEFT", -6, 0)
        c.nm:SetTextColor(C_TEXT[1], C_TEXT[2], C_TEXT[3])
        for k = 1, 4 do
            c.ricos[k]:Hide()
            if getHui() and getHui().SetIconRing then getHui().SetIconRing(c.ricos[k], nil) end
        end
        local subN = 0
        for k = 1, 3 do
            local t = c.subs[k]
            local id = d.subs and d.subs[k]
            if id then
                SetIcon(t, PD.ItemIcon(id))
                if getHui() and getHui().SetIconRing then
                    local sq = PD.QualCached(id)
                    getHui().SetIconRing(t, sq and getHui().QColor and { getHui().QColor(sq) } or nil)
                end
                t:Show()
                subN = subN + 1
                local b = c.itBtn[subN + 1]
                b.__it = id
                b:ClearAllPoints()
                b:SetSize(PD.GC_SUB, PD.GC_SUB)
                b:SetPoint("TOPLEFT", c, "TOPLEFT",
                           PD.GC_PAD + PD.GC_ICON + 9 + (subN - 1) * (PD.GC_SUB + 4),
                           PD.GC_SUB_DY)
                b:Show()
            else
                t:Hide()
                if getHui() and getHui().SetIconRing then getHui().SetIconRing(t, nil) end
            end
        end
        for k = subN + 2, 4 do
            c.itBtn[k].__it = nil
            c.itBtn[k]:Hide()
        end
        SetIcon(c.icon, PD.ItemIcon(d.main))
        if getHui() and getHui().SetIconRing then
            local mq = d.main and PD.QualCached(d.main) or nil
            getHui().SetIconRing(c.icon, mq and getHui().QColor and { getHui().QColor(mq) } or nil)
        end
        local b0 = c.itBtn[1]
        b0.__it = d.main
        b0:ClearAllPoints()
        b0:SetSize(PD.GC_ICON, PD.GC_ICON)
        b0:SetPoint("TOPLEFT", c, "TOPLEFT", PD.GC_PAD, -PD.GC_PAD)
        if d.main then b0:Show() else b0:Hide() end
    end
    c.nm:SetText(d.name or "")
    c.lv:SetText(route and "" or (d.lvText or ""))
    c.lv:ClearAllPoints()
    if route then
        c.lv:Hide()
    else
        c.lv:Show()
        c.lv:SetPoint("TOPRIGHT", c, "TOPRIGHT", -PD.GC_PAD, PD.GC_LV_DY)
    end
    if c.__ring then
        local on = d.active and true or false
        for _, t in ipairs(c.__ring) do t:SetShown(on) end
    end
    local n = #(d.places or {})
    local shown = PD.GCShown(d)
    for k = 1, PD.MAXPLACE do
        local b = c.places[k]
        local pl = (k <= shown) and d.places[k] or nil
        if pl then
            b.__zid = pl.zone
            b.__name = pl.name
            b.zn:SetText(pl.name or "")
            b.zn:SetTextColor(PD.GC_ZONE[1], PD.GC_ZONE[2], PD.GC_ZONE[3])
            b.zl:SetText(pl.lv or "")
            b.zl:SetWidth(math.min(PD.GC_COLW / 3, math.max(1, PD.TextW(pl.lv or "", PD.GC_FS_ZONE - 1))))
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", c, "TOPLEFT", PD.GC_PAD, -(top + (k - 1) * PD.GC_PLACE))
            b:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
            b:Show()
        else
            b.__zid = nil
            b.__name = nil
            b:Hide()
        end
    end
    if d.fold and n > PD.GC_SHOW then
        c.more.__key = d.key
        c.more.txt:SetText(PD.GCOpen(d) and L["收起"] or format(L["另有 %d 处"], n - PD.GC_SHOW))
        c.more:ClearAllPoints()
        c.more:SetPoint("TOPLEFT", c, "TOPLEFT", PD.GC_PAD, -(top + shown * PD.GC_PLACE))
        c.more:SetPoint("RIGHT", c, "RIGHT", -PD.GC_PAD, 0)
        c.more:Show()
    else
        c.more.__key = nil
        c.more:Hide()
    end
end

function PD.placeGCards(y)
    local cards = PD.gcSpec or {}
    local root = PD.gcRoot
    if not root then return 0 end
    if #cards == 0 then
        root:Hide()
        PD.gcH = 0
        return 0
    end
    root:ClearAllPoints()
    root:SetPoint("TOPLEFT", PD.child, "TOPLEFT", 0, -y)
    local rowsN = math.ceil(#cards / PD.GC_COLS)
    local cy = 0
    for r = 1, rowsN do
        local rowH = 0
        for k = 1, PD.GC_COLS do
            local d = cards[(r - 1) * PD.GC_COLS + k]
            if d then
                local h = PD.GCHeight(d)
                if h > rowH then rowH = h end
            end
        end
        if rowH < 60 then rowH = 60 end
        for k = 1, PD.GC_COLS do
            local idx = (r - 1) * PD.GC_COLS + k
            local d = cards[idx]
            local c = PD.GCEnsure(idx)
            if c then
                if d then
                    c:ClearAllPoints()
                    c:SetPoint("TOPLEFT", root, "TOPLEFT",
                               (k - 1) * (PD.GC_COLW + PD.GC_GAP), -cy)
                    c:SetSize(PD.GC_COLW, rowH)
                    PD.GCFill(c, d)
                    c:Show()
                else
                    c:Hide()
                end
            end
        end
        cy = cy + rowH + PD.GC_GAP
    end
    for i = #cards + 1, #(PD.gcCards or {}) do
        PD.gcCards[i]:Hide()
    end
    PD.gcH = cy - PD.GC_GAP
    root:SetHeight(PD.gcH)
    root:Show()
    return PD.gcH
end

function PD.BuildGCards(parent)
    local root = CreateFrame("Frame", nil, parent)
    root:SetSize(PD.GC_ROWW, 10)
    root:Hide()
    PD.gcRoot = root
    PD.gcCards = {}
end

local IX_EDGE_NORM_A = 0.10
function PD.PaintIndexCards()
    local learned = PD.ProfLearned()
    for _, c in ipairs(PD.ixCards or {}) do
        local lv = c.__slug and learned[c.__slug] or nil
        local key = lv and (lv.cur .. "/" .. lv.max) or ""
        if c.__ixKey ~= key then
            c.__ixKey = key
            c.__ixLearned = lv and true or false
            local r, g, b = PD.NavAccent()
            if lv then
                c.name:SetTextColor(r, g, b, 1)
                c.lv:SetText(format("%d/%d", lv.cur, lv.max))
                c.lv:SetTextColor(r, g, b, 1)
                c.lv:Show()
            else
                c.name:SetTextColor(Unpack(C_TEXT))
                c.lv:Hide()
            end
            if c.__ixBorder then
                for _, t in ipairs(c.__ixBorder) do
                    if lv then
                        t:SetVertexColor(r, g, b)
                        t:SetAlpha(1)
                    else
                        t:SetVertexColor(1, 1, 1)
                        t:SetAlpha(IX_EDGE_NORM_A)
                    end
                end
            elseif c.SetBackdropBorderColor then
                if lv then
                    c:SetBackdropBorderColor(r, g, b, 1)
                else
                    c:SetBackdropBorderColor(1, 1, 1, hostConst("LOOT_CARD_EDGE", 0.14))
                end
            end
        end
    end
end

function PD.MakeCard(f)
    local c = CreateFrame("Frame", nil, f, "BackdropTemplate")
    if getHui() and getHui().layer and getHui().BuildRoundedBG then
        getHui().BuildRoundedBG(c, 6, getHui().layer.L1, "both", true, 1)
    else
        c:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        c:SetBackdropColor(1, 1, 1, hostConst("LOOT_CARD_BG", 0.04))
        c:SetBackdropBorderColor(1, 1, 1, hostConst("LOOT_CARD_EDGE", 0.14))
    end
    return c
end

function PD.Build(page)
    if PD.built or PD.building or not page or type(CreateFrame) ~= "function" then return end
    refreshHostRefs()
    ensureDGContracts()
    PD.building = true
    PD.rows, PD.toolBtns, PD.setToggles, PD.setEdits = {}, {}, {}, {}
    PD.setResetBtn = nil
    PD.perkOpen, PD.__pendRows = {}, {}
    local phaseRunner = getFrom("ProfPhased") or function(_, co)
        while coroutine.status(co) ~= "dead" do
            local ok, err = coroutine.resume(co)
            if not ok then error(err) end
        end
    end
    phaseRunner(36, coroutine.create(function()
    PD.page = page
    if not PD.trFac then
        if UnitFactionGroup and UnitFactionGroup("player") == "Horde" then
            PD.trFac = "H"
        else
            PD.trFac = "A"
        end
    end
    page:HookScript("OnHide", function() PD.HideVendorPick() end)
    PD.navKey = {}
    coroutine.yield()

    PD.navCard = PD.MakeCard(page)
    PD.navCard:SetPoint("TOPLEFT", page, "TOPLEFT", PD.CARD_INSET, -PD.CARD_TOP)
    PD.navCard:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT",
                        PD.CARD_NAV_R, PD.CARD_INSET)
    PD.listCard = PD.MakeCard(page)
    PD.navLabelHost = CreateFrame("Frame", nil, page)
    do
        local ok, lv = pcall(PD.navCard.GetFrameLevel, PD.navCard)
        PD.navLabelHost:SetFrameLevel((ok and type(lv) == "number" and lv or 0) + 2)
    end
    coroutine.yield()

    PD.nav = {}
    local navY = 0
    local function navEntry(key, text, icon, fsSize)
        local bt = NewButton(page, text, PD.NAV_W, PD.NAV_ITEM_H, fsSize or PD.NAV_FS)
        bt:SetPoint("TOPLEFT", page, "TOPLEFT", PD.NAV_X, -(PD.NAV_TOP + navY))
        local fs = bt:GetFontString()
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", bt, "LEFT", 5 + PD.NAV_ICON + 5, 0)
        fs:SetJustifyH("LEFT")
        bt.__huiKeepTextColor = true
        SetButtonSelected(bt, false)
        bt.__name = text
        bt.__icon = bt:CreateTexture(nil, "ARTWORK")
        bt.__icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if getHui() and getHui().RoundIcon then getHui().RoundIcon(bt.__icon) end
        bt.__icon:SetSize(PD.NAV_ICON, PD.NAV_ICON)
        bt.__icon:SetPoint("LEFT", bt, "LEFT", 5, 0)
        SetIcon(bt.__icon, icon)
        bt.__lv = MakeFS(bt, PD.NAV_LV_FS, C_GREY, "RIGHT")
        bt.__lv:SetPoint("RIGHT", bt, "RIGHT", -6, 0)
        bt.__lv:Hide()
        bt:SetScript("OnClick", function() PD.Show(key) end)
        PD.nav[#PD.nav + 1] = bt
        PD.navKey[key] = bt
        navY = navY + PD.NAV_ITEM_H + PD.NAV_GAP
        return bt
    end

    PD.navOrder = {}
    local pcfg = getProfCfg()
    local profOrder = {}
    local seenNav = {}
    for _, slug in ipairs(pcfg.ORDER or {}) do
        if not seenNav[slug] then
            seenNav[slug] = true
            profOrder[#profOrder + 1] = slug
        end
    end
    if type(pcfg.VIRTUAL_ENTRIES) == "table" and pcfg.VIRTUAL_ENTRIES.crates and not seenNav.crates then
        seenNav.crates = true
        profOrder[#profOrder + 1] = "crates"
    end
    local navGroups = {}
    if type(pcfg.NAV_GROUPS) == "table" and #pcfg.NAV_GROUPS > 0 then
        for _, ng in ipairs(pcfg.NAV_GROUPS) do
            navGroups[#navGroups + 1] = { kind = ng.key, label = L[ng.labelKey] or ng.labelKey }
        end
    else
        navGroups = {
            { kind = "primary", label = L["主专业"] },
            { kind = "secondary", label = L["次专业"] },
            { kind = "system", label = L["特殊技能"] },
            { kind = "crates", label = L["声望"] },
        }
    end
    for _, g in ipairs(navGroups) do
        local list = {}
        for _, slug in ipairs(profOrder) do
            local p = profEntryOf(slug)
            if p and p.kind == g.kind then list[#list + 1] = slug end
        end
        if #list > 0 then
            local lab = MakeFS(PD.navLabelHost, 14, C_GREY, "LEFT")
            lab:SetPoint("TOPLEFT", page, "TOPLEFT", PD.NAV_X + 5,
                         -(PD.NAV_TOP + navY + 6))
            lab:SetText(g.label)
            navY = navY + PD.NAV_GROUP_H
            for _, slug in ipairs(list) do
                local p = profEntryOf(slug)
                navEntry(slug, p.name or slug, p.icon, p.navFs)
                PD.navOrder[#PD.navOrder + 1] = slug
            end
        end
    end

    coroutine.yield()
    if getHui() and getHui().OnThemeChange then
        getHui().OnThemeChange(function() if PD.built then pcall(PD.PickNav) end end)
    end

    PD.subBtns = {}
    for _, def in ipairs(hostConst("PROF_SUBTABS") or getUICfg().TABS or {}) do
        local bt = NewButton(page, def.text, PD.SUB_W, PD.SUB_H, 14)
        SetButtonSelected(bt, false)
        bt:Hide()
        bt:SetScript("OnClick", function() PD.SetTab(def.key) end)
        PD.subBtns[def.key] = bt
    end
    coroutine.yield()

    PD.sub2Btns = {}
    for _, def in ipairs(PD.SUB2_DEF) do
        local tw = PD.ToolSize(def.text)
        local bw = math.max(PD.SUB_W, tonumber(tw) or PD.SUB_W)
        local bt = NewButton(page, def.text, bw, PD.SUB_H, 14)
        SetButtonSelected(bt, false)
        bt:Hide()
        bt:SetScript("OnClick", function() PD.SetSubTab(def.key) end)
        PD.sub2Btns[def.key] = bt
    end
    coroutine.yield()

    PD.trFacBtns = {}
    for i = 1, 2 do
        local k = (i == 1) and "A" or "H"
        local bt = NewButton(page, k == "A" and L["联盟"] or L["部落"], 64, PD.SUB_H, 14)
        bt.__huiKeepTextColor = true
        SetButtonSelected(bt, false)
        local bfs = bt:GetFontString()
        if bfs then
            bfs:ClearAllPoints()
            bfs:SetPoint("LEFT", bt, "LEFT", 26, 0)
            bfs:SetJustifyH("LEFT")
            if k == "A" then
                bfs:SetTextColor(0.40, 0.62, 1.00, 1)
            else
                bfs:SetTextColor(1.00, 0.36, 0.26, 1)
            end
        end
        local bic = bt:CreateTexture(nil, "OVERLAY")
        bic:SetTexture(k == "A" and PD.FAC_ICON.a or PD.FAC_ICON.h)
        bic:SetSize(16, 16)
        bic:SetPoint("LEFT", bt, "LEFT", 7, 0)
        if getHui() and getHui().RoundIcon then getHui().RoundIcon(bic) end
        bt:Hide()
        bt:SetScript("OnClick", function()
            if PD.trFac ~= k then
                PD.trFac = k
                PD.RequestRender(true)
                playSoundSafe(1)
            end
        end)
        PD.trFacBtns[k] = bt
    end
    coroutine.yield()

    local gear = NewButton(page, "", PD.SUB_H, PD.SUB_H, 14)
    gear.__huiKeepTextColor = true
    SetButtonSelected(gear, false)
    gear.__icon = gear:CreateTexture(nil, "ARTWORK")
    gear.__icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if getHui() and getHui().RoundIcon then getHui().RoundIcon(gear.__icon) end
    gear.__icon:SetSize(14, 14)
    gear.__icon:SetPoint("CENTER", gear, "CENTER", 0, 0)
    SetIcon(gear.__icon, hostConst("SET_ICON"))
    gear:SetPoint("TOPRIGHT", page, "TOPLEFT",
                  PD.RIGHT_X + PD.RIGHT_W - PD.LIST_PAD, -PD.SUB_Y)
    gear:SetScript("OnClick", function()
        PD.setOpen = not PD.setOpen
        PD.RequestRender(true)
        playSoundSafe(1)
    end)
    PD.setGear = gear
    local rev = NewButton(page, L["返回上次路线"], 96, PD.SUB_H, 12)
    rev:GetFontString():SetTextColor(0.95, 0.36, 0.36)
    rev:SetPoint("TOPRIGHT", gear, "TOPLEFT", -6, 0)
    rev:Hide()
    rev:SetScript("OnClick", function()
        if PD.RevertPlan() then
            playSoundSafe(1)
            PD.RequestRender(true)
        end
    end)
    PD.revertBt = rev
    if getHui() and getHui().SetButtonFrameless then getHui().SetButtonFrameless(gear, true) end
    coroutine.yield()

    PD.setToggles = {}
    PD.setEdits = {}
    PD.toolBtns = {}

    for i = 1, PD.TOOL_MAX do
        local bt = NewButton(page, "", PD.TOOL_W, PD.TOOL_H, 14)
        bt.__huiKeepTextColor = true
        SetButtonSelected(bt, false)
        bt:Hide()
        bt:SetScript("OnClick", function(self)
            if self.__disabled then return end
            local k = self.__key
            if not k then return end
            if k == "route_history" then
                PD.ToggleRouteHistory()
            elseif PD.onTool then
                PD.onTool(k)
            end
            playSoundSafe(1)
        end)
        PD.toolBtns[i] = bt
    end
    coroutine.yield()

    PD.LV_TILE_H, PD.LV_TILE_GAP = 64, 8
    PD.SET_CARD_W, PD.SET_CHIP_H, PD.SET_CHIP_GAP = 500, 24, 6
    PD.RES_MIN_W = 262
    PD.HUD_W = 74

    local hudBtn = NewButton(page, "", PD.HUD_W, PD.TOOL_H, 14)
    SetButtonSelected(hudBtn, false)
    hudBtn:Hide()
    PD.hudBtn = hudBtn
    coroutine.yield()

    PD.JUMP_W = 104
    local jumpBtn = NewButton(page, L["跳到当前段落"], PD.JUMP_W, PD.TOOL_H, 13)
    SetButtonSelected(jumpBtn, false)
    jumpBtn:Hide()
    jumpBtn:SetPoint("TOPRIGHT", hudBtn, "TOPLEFT", -PD.TOOL_GAP, 0)
    jumpBtn:SetScript("OnClick", function()
        PD.JumpToSeg()
        playSoundSafe(1)
    end)
    PD.jumpBtn = jumpBtn
    coroutine.yield()
    local actDiv = CreateFrame("Frame", nil, page)
    actDiv:SetFrameLevel(page:GetFrameLevel() + 60)
    actDiv:SetSize(1, 16)
    local actDivTex = actDiv:CreateTexture(nil, "ARTWORK")
    actDivTex:SetAllPoints()
    actDivTex:SetColorTexture(1, 1, 1, 0.14)
    actDiv:Hide()
    PD.actDiv = actDiv
    coroutine.yield()
    local setCard = CreateFrame("Frame", nil, page, "BackdropTemplate")
    setCard:SetSize(PD.SET_CARD_W, PD.LV_TILE_H)
    local hui = getHui()
    if hui and hui.BuildRoundedBG and hui.layer then
        hui.BuildRoundedBG(setCard, 8, hui.layer.L1, "both", true, 1)
    end
    setCard:Hide()
    PD.setCard = setCard
    coroutine.yield()
    PD.lvTiles = {}
    PD.chipOrder = { "mode", "scheme", "recBudget", "budget", "target", "spec" }
    for _, td in ipairs({
        { key = "mode",      text = L["模式"] },
        { key = "scheme",    text = L["路线方案"] },
        { key = "recBudget", text = L["资金预算"] },
        { key = "budget",    text = L["备料方式"] },
        { key = "target",    text = L["目标等级"] },
        { key = "spec",      text = L["专精"] },
    }) do
        local tf = CreateFrame("Button", nil, setCard, "BackdropTemplate")
        tf:SetSize(90, PD.SET_CHIP_H)
        local bord
        if hui and hui.BuildRoundedBG and hui.layer then
            _, bord = hui.BuildRoundedBG(tf, 6, hui.layer.L2, "both", true, 1)
        end
        tf.__border = bord or {}
        if hui and hui.BuildCapsule and hui.layer then
            tf.__hov = hui.BuildCapsule(tf, 6, hui.layer.L4, 1, 2) or {}
            for _, t in ipairs(tf.__hov) do t:Hide() end
        end
        tf:Hide()
        tf.label = MakeFS(tf, 14, C_GREY, "LEFT")
        tf.label:SetWordWrap(false)
        tf.label:SetText(td.text)
        tf.label:SetPoint("BOTTOMLEFT", tf, "TOPLEFT", 2, 3)
        tf.val = MakeFS(tf, 16, C_WHITE, "CENTER")
        tf.val:SetWordWrap(false)
        tf.val:SetPoint("CENTER", tf, "CENTER", 0, 0)
        tf:EnableMouseWheel(true)
        tf:SetScript("OnMouseWheel", function(self, delta)
            local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
        end)
        PD.lvTiles[td.key] = tf
    end
    local resCard = CreateFrame("Frame", nil, page, "BackdropTemplate")
    resCard:SetSize(240, PD.LV_TILE_H)
    resCard:EnableMouse(true)
    resCard:EnableMouseWheel(true)
    resCard:SetScript("OnMouseWheel", function(self, delta)
        local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
    end)
    if hui and hui.BuildRoundedBG and hui.layer then
        hui.BuildRoundedBG(resCard, 8, hui.layer.L1, "both", true, 1)
    end
    resCard.label = MakeFS(resCard, 14, C_GREY, "LEFT")
    resCard.label:SetWordWrap(false)
    resCard.label:SetPoint("TOPLEFT", resCard, "TOPLEFT", 14, -6)
    resCard.val = MakeFS(resCard, 18, C_GOLD, "LEFT")
    resCard.val:SetWordWrap(false)
    resCard.val:SetPoint("TOPLEFT", resCard, "TOPLEFT", 14, -24)
    resCard.sub = MakeFS(resCard, 12, C_GREY, "LEFT")
    resCard.sub:SetWordWrap(false)
    resCard.sub:SetPoint("BOTTOMLEFT", resCard, "BOTTOMLEFT", 14, 5)
    resCard.sub:Hide()
    resCard.badge = CreateFrame("Frame", nil, resCard, "BackdropTemplate")
    local bb
    if hui and hui.BuildRoundedBG and hui.layer then
        _, bb = hui.BuildRoundedBG(resCard.badge, 4, hui.layer.L3, "both", true, 1)
    end
    resCard.badge.__border = bb or {}
    resCard.badge:SetHeight(14)
    resCard.badge:SetPoint("TOPRIGHT", resCard, "TOPRIGHT", -14, -8)
    resCard.badge.fs = MakeFS(resCard.badge, 12, C_GREY, "CENTER")
    resCard.badge.fs:SetWordWrap(false)
    resCard.badge.fs:SetPoint("CENTER", resCard.badge, "CENTER", 0, 0)
    resCard.badge:Hide()
    resCard:Hide()
    PD.lvTiles.cost = resCard
    coroutine.yield()
    function PD.PaintTileBorder(f, c)
        for _, tex in ipairs(f.__border or {}) do
            if tex.__huiBorderStrip then
                tex:SetColorTexture(c[1], c[2], c[3], 1)
                tex:SetAlpha(c[4] or 1)
            else
                tex:SetVertexColor(c[1], c[2], c[3])
                tex:SetAlpha(c[4] or 1)
            end
        end
    end
    PD.lvTiles.mode:SetScript("OnClick", function()
        if PD.FixedOnly() then return end
        local on = not PD.Setting("autoRoute")
        PD.SetSettingRaw("autoRoute",on)
        if not on and (PD.autoPage == "recovery" or PD.autoPage == "exclusions") then
            if PD.autoPage == "exclusions" then PD.FlushPolicies() end
            PD.autoPage = "route"
        end
        local ra = raMod()
        if not on and ra and ra.Invalidate then ra.Invalidate() end
        PD.RequestRender()
        playSoundSafe(1)
    end)
    PD.lvTiles.scheme:SetScript("OnClick", function(self) PD.ShowSchemeMenu(self) end)
    PD.lvTiles.recBudget:SetScript("OnClick", function(self)
        if PD.FixedOnly() or not PD.RecoveryModeActive(PD.cur) then return end
        PD.ShowRecoveryBudgetMenu(self)
        playSoundSafe(1)
    end)
    function PD.SetBadge(text, r, g, b)
        local card = PD.lvTiles and PD.lvTiles.cost
        local f = card and card.badge
        if not f then return end
        if not text or text == "" then f:Hide() return end
        local labelW = (card.label and FSW(card.label)) or 0
        local maxW = (card:GetWidth() or 240) - 28 - labelW - 12
        if maxW < 24 then maxW = 24 end
        f.fs:SetText(text)
        f.fs:SetTextColor(r or 0.95, g or 0.75, b or 0.4, 1)
        local w = FSW(f.fs)
        if w > maxW then
            f.fs:SetText(PD.Fit(text, 12, maxW))
            w = FSW(f.fs, w)
        end
        f:SetWidth(math.max(30, math.ceil(w) + 8))
        f:Show()
    end
    function PD.SetSub(text)
        local card = PD.lvTiles and PD.lvTiles.cost
        local f = card and card.sub
        if not f then return end
        if not text or text == "" then f:Hide() return end
        f:SetText(text)
        local w = math.max(60, (card:GetWidth() or 240) - 28)
        if FSW(f) > w then f:SetText(PD.Fit(text, 12, w)) end
        f:Show()
    end
    function PD.PlaceCards(n)
        local set = PD.setCard
        local res = PD.lvTiles and PD.lvTiles.cost
        if not (set and res and n and n > 0) then return end
        local totalW = PD.RIGHT_W - PD.LIST_PAD
        local setW
        if n >= 4 then
            setW = math.min(PD.SET_CARD_W, totalW - PD.RES_MIN_W - PD.LV_TILE_GAP)
        else
            setW = 24 + n * 130 + (n - 1) * PD.SET_CHIP_GAP
        end
        local resW = totalW - setW - PD.LV_TILE_GAP
        set:SetSize(setW, PD.LV_TILE_H)
        set:ClearAllPoints()
        set:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X, -PD.BODY_TOP)
        set:Show()
        res:SetSize(resW, PD.LV_TILE_H)
        res:ClearAllPoints()
        res:SetPoint("TOPLEFT", set, "TOPLEFT", setW + PD.LV_TILE_GAP, 0)
        res:Show()
        local avail = setW - 24 - (n - 1) * PD.SET_CHIP_GAP
        local evenW = math.floor(avail / n)
        local wantW, sumW, needAdapt = {}, 0, false
        for _, key in ipairs(PD.chipOrder) do
            local tf = PD.lvTiles[key]
            if tf.__use then
                local lw = PD.TextW((tf.label and tf.label:GetText()) or "", 14)
                local vw = PD.TextW((tf.val and tf.val:GetText()) or "", 16)
                if vw > 0 then vw = vw * 0.875 end
                local w = math.ceil(math.max(lw, vw)) + 12
                if w < 46 then w = 46 end
                if key == "target" then w = math.max(w, 70) end
                wantW[key] = w
                sumW = sumW + w
                if w > evenW then needAdapt = true end
            end
        end
        local widthOf = {}
        if needAdapt and sumW <= avail then
            local add = math.floor((avail - sumW) / n)
            local rest = (avail - sumW) - add * n
            for _, key in ipairs(PD.chipOrder) do
                local tf = PD.lvTiles[key]
                if tf.__use then
                    local w = wantW[key] + add
                    if rest > 0 then w, rest = w + 1, rest - 1 end
                    widthOf[key] = w
                end
            end
        else
            for _, key in ipairs(PD.chipOrder) do
                if PD.lvTiles[key].__use then widthOf[key] = evenW end
            end
        end
        local x = 12
        for _, key in ipairs(PD.chipOrder) do
            local tf = PD.lvTiles[key]
            if tf.__use then
                local cw = widthOf[key] or evenW
                tf:SetSize(cw, PD.SET_CHIP_H)
                tf:ClearAllPoints()
                tf:SetPoint("TOPLEFT", set, "TOPLEFT", x, -28)
                local vtxt = (tf.val and tf.val:GetText()) or ""
                local vfs = 16
                if vtxt ~= "" and PD.TextW(vtxt, 16) > cw - 10 then vfs = 14 end
                if tf.__vfs ~= vfs then
                    tf.__vfs = vfs
                    tf.val:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), vfs,
                        getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
                end
                tf:Show()
                x = x + cw + PD.SET_CHIP_GAP
            else
                tf:Hide()
            end
        end
    end
    do
        local tf = PD.lvTiles.target
        local eb = CreateFrame("EditBox", nil, tf, "BackdropTemplate")
        local ebBord
        if hui and hui.BuildRoundedBG and hui.layer then
            _, ebBord = hui.BuildRoundedBG(eb, 6, hui.layer.L3, "both", true, 1)
        end
        eb.__border = ebBord or {}
        PD.PaintTileBorder(eb, { 1, 1, 1, 0.10 })
        eb:SetSize(60, 20)
        eb:SetPoint("CENTER", tf, "CENTER", 0, 0)
        eb:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 14, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        eb:SetTextColor(1, 0.82, 0)
        eb:SetJustifyH("CENTER")
        eb:SetAutoFocus(false)
        eb:SetTextInsets(4, 4, 0, 0)
        eb:SetNumeric(true)
        eb:Hide()
        tf.eb = eb
        local function CloseTarget()
            PD.tgtEditing = nil
            eb:Hide()
            tf.val:Show()
        end
        local function ApplyTarget()
            if not PD.cur or not PD.tgtEditing then CloseTarget() return end
            local v = tonumber(eb:GetText()) or PD.LvTarget()
            v = math.max(1, math.min(PD.LV_CAP, math.floor(v)))
            local db = ProfDB()
            db.lvTarget = db.lvTarget or {}
            local old = tonumber(db.lvTarget[PD.cur]) or PD.LV_DEF
            CloseTarget()
            if old == v then return end
            if v == PD.LV_DEF then db.lvTarget[PD.cur] = nil else db.lvTarget[PD.cur] = v end
            if PD.AutoRouteEnabled() then
                PD.MarkRouteStale(PD.cur, "settings")
            else
                local ra = raMod()
                if ra and ra.Invalidate then ra.Invalidate("settings") end
                local _pf = getFollow()
                if _pf and _pf.RefreshRoute then pcall(_pf.RefreshRoute, PD.cur) end
                PD.RequestRender()
            end
        end
        local cancelled = nil
        eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnEscapePressed", function(self)
            cancelled = true
            CloseTarget()
            self:ClearFocus()
        end)
        eb:SetScript("OnEditFocusLost", function()
            if cancelled then cancelled = nil return end
            ApplyTarget()
        end)
        tf:SetScript("OnClick", function()
            if PD.tgtEditing then return end
            local v = PD.LvTarget()
            eb:SetText(tostring(v))
            PD.tgtEditing = true
            tf.val:Hide()
            eb:Show()
            eb:SetFocus()
            playSoundSafe(1)
        end)
    end
    coroutine.yield()

    local sb = CreateFrame("Frame", nil, page)
    sb:SetSize(PD.SEARCH_W, PD.TOOL_H)
    sb:Hide()
    sb.label = MakeFS(sb, 14, C_GREY, "LEFT")
    sb.label:SetText(L["搜索"])
    sb.label:SetPoint("LEFT", sb, "LEFT", 0, 0)
    local seb = CreateFrame("EditBox", nil, sb, "BackdropTemplate")
    local sebBord
    if hui and hui.BuildRoundedBG and hui.layer then
        _, sebBord = hui.BuildRoundedBG(seb, 6, hui.layer.L2, "both", true, 1)
    end
    seb.__border = sebBord or {}
    PD.PaintTileBorder(seb, { 1, 1, 1, 0.10 })
    seb:SetSize(PD.SEARCH_EB_W, PD.TOOL_H)
    seb:SetPoint("RIGHT", sb, "RIGHT", 0, 0)
    sb.label:ClearAllPoints()
    sb.label:SetPoint("RIGHT", seb, "LEFT", -8, 0)
    seb:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 14, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
    seb:SetTextColor(1, 1, 1, 1)
    seb:SetJustifyH("LEFT")
    seb:SetAutoFocus(false)
    seb:SetTextInsets(5, 5, 0, 0)
    seb:SetMaxLetters(40)
    seb.ph = MakeFS(seb, 14, C_GREY, "LEFT")
    seb.ph:SetText(L["配方名 / 材料名"])
    seb.ph:SetPoint("LEFT", seb, "LEFT", 6, 0)
    seb.ph:Hide()
    seb:SetTextInsets(5, 22, 0, 0)
    local SyncPh
    local clr = CreateFrame("Button", nil, seb)
    clr:SetSize(16, 16)
    clr:SetPoint("RIGHT", seb, "RIGHT", -5, 0)
    clr:SetFrameLevel(seb:GetFrameLevel() + 3)
    clr.txt = MakeFS(clr, 14, C_GREY, "CENTER")
    clr.txt:SetPoint("CENTER", clr, "CENTER", 0, 0)
    clr.txt:SetText("×")
    clr:SetScript("OnEnter", function(self) self.txt:SetTextColor(Unpack(C_TEXT)) end)
    clr:SetScript("OnLeave", function(self) self.txt:SetTextColor(Unpack(C_GREY)) end)
    clr:SetScript("OnClick", function()
        local had = seb:HasFocus()
        seb:SetText("")
        if (PD.searchQ or "") ~= "" then
            PD.searchQ = ""
            PD.RequestRender()
        end
        if SyncPh then SyncPh() end
        if had then
            seb:SetFocus()
            seb:SetCursorPosition(0)
        end
        playSoundSafe(1)
    end)
    clr:Hide()
    seb.clear = clr
    SyncPh = function()
        local t = seb:GetText()
        local empty = (t == nil or t == "")
        if empty and not seb:HasFocus() then
            seb.ph:Show()
        else
            seb.ph:Hide()
        end
        seb.clear:SetShown(not empty)
    end
    seb:SetScript("OnTextChanged", function(self)
        SyncPh()
        local t = string.lower(tostring(self:GetText() or ""))
        if t == (PD.searchQ or "") then return end
        PD.searchQ = t
        PD.RequestRender()
    end)
    seb:SetScript("OnEscapePressed", function(self)
        if self:GetText() ~= "" then self:SetText("") end
        self:ClearFocus()
        SyncPh()
    end)
    seb:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        SyncPh()
        playSoundSafe(1)
    end)
    seb:SetScript("OnEditFocusGained", function() seb.ph:Hide() end)
    seb:SetScript("OnEditFocusLost", function() SyncPh() end)
    sb.eb = seb
    seb:SetText(PD.searchQ or "")
    SyncPh()
    PD.searchBox = sb
    coroutine.yield()

    local fb = CreateFrame("Button", nil, page, "BackdropTemplate")
    local fbBord
    if hui and hui.BuildRoundedBG and hui.layer then
        _, fbBord = hui.BuildRoundedBG(fb, 6, hui.layer.L2, "both", true, 1)
    end
    fb.__border = fbBord or {}
    PD.PaintTileBorder(fb, { 1, 1, 1, 0.10 })
    fb:SetHeight(PD.TOOL_H)
    fb:RegisterForClicks("LeftButtonUp")
    fb.lab = MakeFS(fb, 13, C_TEXT, "CENTER")
    fb.lab:SetPoint("CENTER", fb, "CENTER", 0, 0)
    fb.lab:SetText(L["收藏一键导入拍卖行"])
    fb:SetWidth(math.ceil(FSW(fb.lab, PD.TextW(L["收藏一键导入拍卖行"], 13))) + 24)
    fb:SetScript("OnEnter", function(self) self.lab:SetTextColor(1, 0.82, 0) end)
    fb:SetScript("OnLeave", function(self) self.lab:SetTextColor(Unpack(C_TEXT)) end)
    fb:SetScript("OnClick", function()
        playSoundSafe(1)
        if PD.ImportAll then PD.ImportAll() end
    end)
    fb:Hide()
    PD.favBtn = fb
    coroutine.yield()

    local lvBox = CreateFrame("Frame", nil, page)
    lvBox:SetSize(PD.LVR_W, PD.TOOL_H)
    lvBox:Hide()
    lvBox.label = MakeFS(lvBox, 14, C_GREY, "LEFT")
    lvBox.label:SetWordWrap(false)
    lvBox.label:SetText(L["等级"])
    lvBox.label:SetPoint("LEFT", lvBox, "LEFT", 0, 0)
    local function LvEdit(prev, ph)
        local eb = CreateFrame("EditBox", nil, lvBox, "BackdropTemplate")
        local bd
        if hui and hui.BuildRoundedBG and hui.layer then
            _, bd = hui.BuildRoundedBG(eb, 6, hui.layer.L2, "both", true, 1)
        end
        eb.__border = bd or {}
        PD.PaintTileBorder(eb, { 1, 1, 1, 0.10 })
        eb:SetSize(PD.LVR_EB_W, PD.TOOL_H)
        if prev then
            eb:SetPoint("LEFT", prev, "RIGHT", 6, 0)
        else
            eb:SetPoint("LEFT", lvBox.label, "RIGHT", 6, 0)
        end
        eb:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 14, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        eb:SetTextColor(1, 1, 1, 1)
        eb:SetJustifyH("CENTER")
        eb:SetAutoFocus(false)
        eb:SetTextInsets(4, 4, 0, 0)
        eb:SetMaxLetters(3)
        eb:EnableMouseWheel(true)
        eb:SetScript("OnMouseWheel", function(self, delta)
            local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
        end)
        eb.ph = MakeFS(eb, 14, C_GREY, "CENTER")
        eb.ph:SetText(ph)
        eb.ph:SetPoint("CENTER", eb, "CENTER", 0, 0)
        return eb
    end
    local lvLo = LvEdit(nil, L["最低"])
    local lvDash = MakeFS(lvBox, 14, C_GREY, "CENTER")
    lvDash:SetWordWrap(false)
    lvDash:SetText("–")
    lvDash:SetPoint("LEFT", lvLo, "RIGHT", 4, 0)
    local lvHi = LvEdit(lvDash, L["最高"])
    lvBox.ebLo, lvBox.ebHi = lvLo, lvHi
    local function SyncLvPh()
        lvLo.ph:SetShown((lvLo:GetText() or "") == "" and not lvLo:HasFocus())
        lvHi.ph:SetShown((lvHi:GetText() or "") == "" and not lvHi:HasFocus())
    end
    local function ApplyLv()
        local lo = tonumber(lvLo:GetText() or "")
        local hi = tonumber(lvHi:GetText() or "")
        lo = lo and math.max(0, math.floor(lo)) or nil
        hi = hi and math.max(0, math.floor(hi)) or nil
        if lo == PD.lvLo and hi == PD.lvHi then return end
        PD.lvLo, PD.lvHi = lo, hi
        if PD.scroll then PD.scroll:SetVerticalScroll(0) end
        PD.RequestRender()
    end
    local lvReset = CreateFrame("Button", nil, lvBox, "BackdropTemplate")
    local rb
    if hui and hui.BuildRoundedBG then
        _, rb = hui.BuildRoundedBG(lvReset, 6, { 0.58, 0.16, 0.16, 0.86 }, "both", true, 1)
    end
    lvReset.__border = rb or {}
    PD.PaintTileBorder(lvReset, { 1, 1, 1, 0.10 })
    lvReset:SetSize(PD.LVR_RST_W, PD.TOOL_H)
    lvReset:SetPoint("LEFT", lvHi, "RIGHT", 6, 0)
    lvReset.txt = MakeFS(lvReset, 14, C_WHITE, "CENTER")
    lvReset.txt:SetWordWrap(false)
    lvReset.txt:SetPoint("CENTER", lvReset, "CENTER", 0, 0)
    lvReset.txt:SetText(L["重置"])
    lvReset:SetScript("OnEnter", function(self) self.txt:SetTextColor(1, 0.82, 0) end)
    lvReset:SetScript("OnLeave", function(self) self.txt:SetTextColor(Unpack(C_WHITE)) end)
    lvReset:SetScript("OnClick", function()
        lvLo:SetText("")
        lvHi:SetText("")
        SyncLvPh()
        local dirty = false
        if PD.lvLo ~= nil or PD.lvHi ~= nil then
            PD.lvLo, PD.lvHi = nil, nil
            dirty = true
        end
        if (PD.searchQ or "") ~= "" then
            PD.searchQ = ""
            dirty = true
        end
        if PD.searchBox and PD.searchBox.eb then
            PD.searchBox.eb:ClearFocus()
            PD.searchBox.eb:SetText("")
        end
        if PD.toolKey ~= "all" then
            PD.toolKey = "all"
            dirty = true
        end
        if PD.moneyKey ~= nil then
            PD.moneyKey = nil
            dirty = true
        end
        if PD.specKey ~= nil then
            PD.specKey = nil
            dirty = true
        end
        if PD.qualityKey ~= nil then
            PD.qualityKey = nil
            dirty = true
        end
        if PD.favOnly then
            PD.favOnly = nil
            dirty = true
        end
        if dirty then
            if PD.scroll then PD.scroll:SetVerticalScroll(0) end
            PD.RequestRender(true)
        end
        playSoundSafe(1)
    end)
    lvBox.btnReset = lvReset
    for _, eb in ipairs({ lvLo, lvHi }) do
        eb:SetScript("OnTextChanged", function(self)
            local t = self:GetText() or ""
            if t ~= "" and not tonumber(t) then self:SetText("") end
            SyncLvPh()
        end)
        eb:SetScript("OnEditFocusGained", function() SyncLvPh() end)
        eb:SetScript("OnEditFocusLost", function() SyncLvPh() ApplyLv() end)
        eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() playSoundSafe(1) end)
        eb:SetScript("OnEscapePressed", function(self)
            if (self:GetText() or "") ~= "" then self:SetText("") end
            self:ClearFocus()
            SyncLvPh()
        end)
    end
    SyncLvPh()
    PD.lvRangeBox = lvBox
    if PD.lvLo then lvLo:SetText(tostring(PD.lvLo)) end
    if PD.lvHi then lvHi:SetText(tostring(PD.lvHi)) end
    SyncLvPh()
    coroutine.yield()

    local divider = page:CreateTexture(nil, "BORDER")
    divider:SetColorTexture(1, 1, 1, 0.12)
    divider:SetWidth(1)
    divider:Hide()
    PD.divider = divider
    coroutine.yield()

    local tabRule = page:CreateTexture(nil, "BORDER")
    tabRule:SetColorTexture(Unpack((hui and hui.CARD_BORDER) or { 1, 1, 1, 0.12 }))
    tabRule:SetHeight(1)
    tabRule:SetPoint("TOPLEFT", page, "TOPLEFT", PD.RIGHT_X + PD.GRID_X,
                     -(PD.SUB_Y + PD.SUB_H + 4))
    tabRule:SetWidth(PD.GRID_W)
    PD.tabRule = tabRule
    coroutine.yield()

    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
        if PD.UpdateVScroll then PD.UpdateVScroll() end
        if PD.CullRows then PD.CullRows() end
    end)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(PD.RIGHT_W, 10)
    scroll:SetScrollChild(child)
    PD.scroll, PD.child = scroll, child
    local gsep = child:CreateTexture(nil, "ARTWORK")
    gsep:SetColorTexture(1, 1, 1, 0.12)
    gsep:SetWidth(1)
    gsep:Hide()
    PD.gridSep = gsep
    if type(hooksecurefunc) == "function" then
        hooksecurefunc(scroll, "SetVerticalScroll", function(_, v) PD.__scrollV = v end)
    end
    coroutine.yield()

    local sideScroll = CreateFrame("ScrollFrame", nil, page)
    if sideScroll.SetClipsChildren then sideScroll:SetClipsChildren(true) end
    sideScroll:EnableMouseWheel(true)
    sideScroll:SetFrameLevel((scroll:GetFrameLevel() or 0) + 20)
    sideScroll:Hide()
    local side = CreateFrame("Frame", nil, sideScroll)
    side:SetSize(PD.COL_RW, 10)
    sideScroll:SetScrollChild(side)
    sideScroll:SetScript("OnMouseWheel", function(_, delta)
        local hb = getHostBridge()
        if hb and hb.WheelScroll then hb.WheelScroll(sideScroll, side, delta) end
        if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
    end)
    PD.sideScroll = sideScroll
    PD.side = side
    coroutine.yield()

    local sideTrack = CreateFrame("Frame", nil, page, "BackdropTemplate")
    if hui and hui.BuildCapsule and hui.layer then
        hui.BuildCapsule(sideTrack, 3, hui.layer.L2)
    else
        sideTrack:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        sideTrack:SetBackdropColor(0, 0, 0, 0.25)
        sideTrack:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    sideTrack:SetWidth(9)
    sideTrack:SetPoint("TOPRIGHT", sideScroll, "TOPRIGHT", -1, -2)
    sideTrack:SetPoint("BOTTOMRIGHT", sideScroll, "BOTTOMRIGHT", -1, 2)
    sideTrack:SetFrameLevel((sideScroll:GetFrameLevel() or 0) + 10)
    sideTrack:Hide()
    local sideThumb = CreateFrame("Button", nil, sideTrack)
    sideThumb:SetWidth(6)
    sideThumb:EnableMouse(true)
    local stp, stx = nil, nil
    if hui and hui.BuildCapsule and hui.layer then
        stp = hui.BuildCapsule(sideThumb, 2, hui.layer.L4)
    else
        stx = sideThumb:CreateTexture(nil, "OVERLAY")
        stx:SetAllPoints()
        stx:SetColorTexture(1, 1, 1, 0.30)
    end
    sideThumb:SetScript("OnEnter", function()
        if stp and hui and hui.layer then
            local L5 = hui.layer.L5
            for _, t in ipairs(stp) do t:SetVertexColor(L5[1], L5[2], L5[3]) end
        elseif stx then
            stx:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    sideThumb:SetScript("OnLeave", function()
        if stp and hui and hui.layer then
            local L4 = hui.layer.L4
            for _, t in ipairs(stp) do t:SetVertexColor(L4[1], L4[2], L4[3]) end
        elseif stx then
            stx:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    sideThumb:SetPoint("TOP", sideTrack, "TOP", 0, -1)
    PD.sideTrack = sideTrack
    function PD.UpdateSideVScroll()
        local sc, ch = PD.sideScroll, PD.side
        if not (sc and ch) then return end
        if PD.setOpen or not PD.sideFixed or not sc:IsShown() then
            sideTrack:Hide()
            return
        end
        local viewH = sc:GetHeight()
        local contentH = ch:GetHeight()
        if type(viewH) ~= "number" or type(contentH) ~= "number" or contentH <= viewH + 2 or viewH <= 0 then
            if sc.GetVerticalScroll and sc:GetVerticalScroll() ~= 0 then sc:SetVerticalScroll(0) end
            sideTrack:Hide()
            return
        end
        sideTrack:Show()
        local trackH = (sideTrack:GetHeight() or 0) - 2
        if trackH <= 0 then return end
        local maxScroll = contentH - viewH
        local vpos = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
        if type(vpos) ~= "number" then vpos = 0 end
        if vpos > maxScroll then
            vpos = maxScroll
            sc:SetVerticalScroll(vpos)
        elseif vpos < 0 then
            vpos = 0
            sc:SetVerticalScroll(0)
        end
        local frac = math.min(1, math.max(0, vpos / maxScroll))
        local th = math.max(24, trackH * viewH / contentH)
        sideThumb:SetHeight(th)
        sideThumb:ClearAllPoints()
        sideThumb:SetPoint("TOP", sideTrack, "TOP", 0, -1 - frac * (trackH - th))
    end
    sideScroll:SetScript("OnVerticalScroll", function()
        if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
    end)
    sideThumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = sideScroll:GetVerticalScroll() or 0
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = (sideTrack:GetHeight() or 0) - 2
            local span = trackH - sideThumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = (side:GetHeight() or 0) - (sideScroll:GetHeight() or 0)
            if maxScroll <= 0 then return end
            sideScroll:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
            if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
        end)
    end)
    sideThumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    sideThumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    coroutine.yield()

    local track = CreateFrame("Frame", nil, page, "BackdropTemplate")
    if hui and hui.BuildCapsule and hui.layer then
        hui.BuildCapsule(track, 3, hui.layer.L2)
    else
        track:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        track:SetBackdropColor(0, 0, 0, 0.25)
        track:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    track:SetWidth(9)
    track:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", -1, -2)
    track:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", -1, 2)
    track:SetFrameLevel((scroll:GetFrameLevel() or 0) + 10)
    track:Hide()
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(6)
    thumb:EnableMouse(true)
    local tp = nil
    local tx = nil
    if hui and hui.BuildCapsule and hui.layer then
        tp = hui.BuildCapsule(thumb, 2, hui.layer.L4)
    else
        tx = thumb:CreateTexture(nil, "OVERLAY")
        tx:SetAllPoints()
        tx:SetColorTexture(1, 1, 1, 0.30)
    end
    thumb:SetScript("OnEnter", function()
        if tp and hui and hui.layer then
            local L5 = hui.layer.L5
            for _, t in ipairs(tp) do t:SetVertexColor(L5[1], L5[2], L5[3]) end
        elseif tx then
            tx:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    thumb:SetScript("OnLeave", function()
        if tp and hui and hui.layer then
            local L4 = hui.layer.L4
            for _, t in ipairs(tp) do t:SetVertexColor(L4[1], L4[2], L4[3]) end
        elseif tx then
            tx:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    coroutine.yield()
    function PD.UpdateVScroll()
        local sc, ch = PD.scroll, PD.child
        if not (sc and ch) then return end
        if PD.setOpen then track:Hide() return end
        if PD.lvSplit then
            if not PD.divider then track:Hide() return end
            track:ClearAllPoints()
            track:SetPoint("TOPLEFT", PD.divider, "TOPLEFT", -9, -2)
            track:SetPoint("BOTTOMLEFT", PD.divider, "BOTTOMLEFT", -9, 2)
        elseif PD.tab == "recipe" or PD.tab == "leveling" or PD.tab == "trainer" or PD.tab == "moonwell" or PD.tab == "watchlist" then
            track:ClearAllPoints()
            track:SetPoint("TOPRIGHT", sc, "TOPRIGHT", -1, -2)
            track:SetPoint("BOTTOMRIGHT", sc, "BOTTOMRIGHT", -1, 2)
        else
            track:Hide()
            return
        end
        local viewH = sc:GetHeight()
        local contentH = ch:GetHeight()
        if contentH <= viewH + 2 or viewH <= 0 then track:Hide() return end
        track:Show()
        local trackH = track:GetHeight() - 2
        local maxScroll = contentH - viewH
        local vpos = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
        if type(vpos) ~= "number" then vpos = 0 end
        local frac = math.min(1, math.max(0, vpos / maxScroll))
        local th = math.max(24, trackH * viewH / contentH)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (trackH - th))
    end
    scroll:SetScript("OnVerticalScroll", function()
        PD.UpdateVScroll()
        if PD.CullRows then PD.CullRows() end
        if PD.curRows and PD.UpdateJumpButton() then PD.RequestRender() end
    end)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = PD.scroll:GetVerticalScroll()
        self:SetScript("OnUpdate", function(self)
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = track:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = PD.child:GetHeight() - PD.scroll:GetHeight()
            PD.scroll:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
            if PD.UpdateVScroll then PD.UpdateVScroll() end
            if PD.CullRows then PD.CullRows() end
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    thumb:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    coroutine.yield()

    local hlAcc = 0
    child:SetScript("OnUpdate", function(_, el)
        hlAcc = hlAcc + el
        if hlAcc < 0.1 then return end
        hlAcc = 0
        PD.SyncHover()
    end)
    coroutine.yield()

    PD.BuildTrainerBoard(child)
    coroutine.yield()

    PD.BuildMoonBoard(child)
    coroutine.yield()

    for i = 1, PD.SETTING_TOG_MAX do
        local tg = CreateFrame("CheckButton", nil, child)
        tg:SetSize(36, 20)
        tg:EnableMouse(true)
        if hui and hui.ReskinToggle then hui.ReskinToggle(tg) end
        tg:SetScript("OnClick", function(self)
            if type(self.__onToggle) == "function" then
                local nextVal = self.__onToggle()
                if nextVal ~= nil then self:SetChecked(nextVal and true or false) end
            elseif self.__key then
                if self.__key=="autoUseBagMaterials" then
                    PD.SetUseBagMaterials(not PD.Setting(self.__key))
                elseif self.__key=="auctionRecoveryEnabled" then
                    PD.ChangeRouteSetting("auctionRecoveryEnabled", not PD.Setting(self.__key), PD.cur)
                else
                    PD.SetSettingRaw(self.__key,not PD.Setting(self.__key))
                end
                self:SetChecked(PD.Setting(self.__key))
                if self.__key=="autoUseBagMaterials" or self.__key=="auctionRecoveryEnabled" then
                elseif string.sub(self.__key, 1, 4) == "auto" then
                    PD.MarkRouteStale(PD.cur, "settings")
                end
            end
            PD.RequestRender()
            playSoundSafe(1)
        end)
        PD.setToggles[i] = tg
    end
    coroutine.yield()

    PD.setEdits = {}
    local hbEdit = getHostBridge()
    for i = 1, PD.SETTING_TOG_MAX do
        local eb = hbEdit and hbEdit.CreateEditBox and hbEdit.CreateEditBox(child, 52) or nil
        if not eb then
            eb = CreateFrame("EditBox", nil, child)
            eb:SetSize(52, 22)
            eb:SetAutoFocus(false)
            eb:SetFont(getFont() or "Fonts\\FRIZQT__.TTF", 12, "")
        end
        eb:SetNumeric(true)
        eb:SetMaxLetters(3)
        eb:SetJustifyH("CENTER")
        eb:SetScript("OnEnterPressed", function(self)
            self:ClearFocus()
            PD.SetStartSkill(self:GetText())
        end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnEditFocusLost", function(self)
            PD.SetStartSkill(self:GetText())
        end)
        PD.setEdits[i] = eb
        coroutine.yield()
    end

    PD.setHelps = {}
    for i = 1, PD.SETTING_HELP_MAX do
        local hp = CreateFrame("Button", nil, child)
        hp:SetSize(16, 16)
        hp.icon = hp:CreateTexture(nil, "ARTWORK")
        hp.icon:SetTexture(hostMedia("HelpIcon"))
        hp.icon:SetSize(14, 14)
        hp.icon:SetPoint("CENTER")
        hp.icon:SetVertexColor(C_HELP[1], C_HELP[2], C_HELP[3])
        hp:SetScript("OnEnter", function(self)
            self.icon:SetVertexColor(1, 0.82, 0)
            PD.TipShow(self, self.__tip)
        end)
        hp:SetScript("OnLeave", function(self)
            self.icon:SetVertexColor(C_HELP[1], C_HELP[2], C_HELP[3])
            GameTooltip:Hide()
        end)
        hp:EnableMouseWheel(true)
        hp:SetScript("OnMouseWheel", function(_, delta)
            local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
        end)
        hp:Hide()
        PD.setHelps[i] = hp
    end
    coroutine.yield()

    PD.BuildIndexGrid(child)
    coroutine.yield()

    PD.BuildGCards(child)
    coroutine.yield()

    PD.secCards = {}
    for i = 1, PD.SEC_CARD_MAX do
        local c = CreateFrame("Frame", nil, child)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(c, 6, hui.layer.L2, "both", true, 1)
        end
        c:Hide()
        PD.secCards[i] = c
    end
    coroutine.yield()
    PD.secGoldCards = {}
    for i = 1, PD.SEC_CARD_MAX do
        local c = CreateFrame("Frame", nil, child)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(c, 6, hui.layer.L3, "both", true, 1)
        end
        c:Hide()
        PD.secGoldCards[i] = c
    end
    coroutine.yield()
    PD.sideCards = {}
    for i = 1, PD.SEC_CARD_MAX do
        local c = CreateFrame("Frame", nil, PD.side)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(c, 6, hui.layer.L3, "both", true, 1)
        end
        c:Hide()
        PD.sideCards[i] = c
    end
    coroutine.yield()
    PD.sidePlainCards = {}
    for i = 1, PD.SEC_CARD_MAX do
        local c = CreateFrame("Frame", nil, PD.side)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(c, 6, hui.layer.L2, "both", true, 1)
        end
        c:Hide()
        PD.sidePlainCards[i] = c
    end
    coroutine.yield()

    PD.built = true
    PD.building = false
    if PD.wantOpen then
        PD.wantOpen = nil
        PD.EnsureCur()
        PD.RequestRender()
    end
    end))
end

function PD.ProfLearned(cached)
    local ex = getEX()
    if ex and type(ex.ProfLearned) == "function" then
        return ex.ProfLearned(cached)
    end
    return {}
end

local function NavAccent()
    local a = getHui() and getHui().ACCENT
    if a then return a[1], a[2], a[3] end
    return 0x46 / 255, 0xbf / 255, 0x72 / 255
end
PD.NavAccent = NavAccent

function PD.PickNav()
    local learned = PD.ProfLearned()
    local function paint(bt, sel, lv)
        local key = (sel and "1" or "0") .. "|" .. (lv and (lv.cur .. "/" .. lv.max) or "")
        if bt.__pnKey == key then return end
        bt.__pnKey = key
        SetButtonSelected(bt, sel)
        if lv then
            if sel then
                bt:GetFontString():SetTextColor(Unpack(C_GOLD))
            else
                bt:GetFontString():SetTextColor(NavAccent())
            end
            bt.__lv:SetText(format("%d/%d", lv.cur, lv.max))
            bt.__lv:SetTextColor(NavAccent())
            bt.__lv:Show()
        else
            bt.__lv:Hide()
            bt:GetFontString():SetTextColor(Unpack(sel and C_GOLD or C_DIM))
        end
        bt.__icon:SetDesaturated(not sel and not lv)
    end
    for _, slug in ipairs(PD.navOrder or {}) do
        local bt = PD.navKey[slug]
        if bt then paint(bt, slug == PD.cur, learned[slug]) end
    end
    local nbt = PD.navKey and PD.navKey.crates
    local ds = getDS()
    local crates = ds and ds.Crates and ds.Crates()
    if nbt and not nbt.__itemIconDone and crates then
        local firstCrate = crates[1]
        if not firstCrate then
            local _, v = next(crates)
            firstCrate = v
        end
        if firstCrate and firstCrate.itemID then
            local tex = PD.ItemIcon(firstCrate.itemID)
            if tex and tex ~= FALLBACK_ICON then
                SetIcon(nbt.__icon, tex)
                nbt.__icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                nbt.__itemIconDone = true
            end
        end
    end
end

function PD.IsRecoveryItemBound(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return true end
    local ds = getDS()
    if ds and ds.Item then
        local it = ds.Item(itemID)
        if type(it) == "table" then
            if it.nonAuctionable == true or it.bindType == 1 or it.bindType == 4 then return true end
            if it.bindType ~= nil or it.nonAuctionable == false then return false end
        end
    end
    local ci = C_Item
    local fn = (type(ci) == "table" and ci.GetItemInfo) or GetItemInfo
    if type(fn) == "function" then
        local ok, _, _, _, _, _, _, _, _, _, _, _, _, _, bindType = pcall(fn, itemID)
        if ok and (bindType == 1 or bindType == 4) then return true end
    end
    return false
end

function PD.ToggleCustomWatchlistQuick(slug, spellID, label)
    slug = slug or PD.cur
    if not PD.WatchlistSupported(slug) then return false end
    local sid = tonumber(spellID)
    if not sid or sid <= 0 then return false end
    local rec = getRec()
    if not (rec and rec.ToggleCustomRecipe) then return false end
    local added = rec.ToggleCustomRecipe(slug, sid)
    PD.MarkRecoveryDirty(slug)
    local nm = (type(label) == "string" and label ~= "") and label or SpellName(sid) or ("#" .. tostring(sid))
    local msg = added and format(L["已加入自定义易卖清单：%s"], nm) or format(L["已从自定义易卖清单移出：%s"], nm)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, msg, added and 0.45 or 0.95, added and 0.85 or 0.72, added and 1.0 or 0.42)
    elseif DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME, msg, added and 0.45 or 0.95, added and 0.85 or 0.72, added and 1.0 or 0.42)
    end
    PD.RequestRender()
    return added
end

function PD.WatchlistSupported(slug)
    slug = slug or PD.cur
    if not slug or slug == "__index" or PD.FixedOnly(slug) then return false end
    local p = profEntryOf(slug)
    if not p then return false end
    return p.section == "crafting" or slug == "cooking"
end

function PD.TabsFor(slug)
    if slug == "__index" then return { "overview" } end
    if slug == "crates" then return { "crate", "writ" } end
    local p = profEntryOf(slug)
    if not p then return { "overview" } end
    local ds = getDS()
    local ra = getRA()
    local out = (slug == "poisons") and {} or { "overview" }
    local ranks = ds and ds.Ranks and ds.Ranks(slug)
    if type(ranks) == "table" then
        for _, rk in ipairs(ranks) do
            if type(rk) == "table" and type(rk.trainers) == "table" and #rk.trainers > 0 then
                out[#out + 1] = "trainer"
                break
            end
        end
    end
    local mwCfg = getFrom("MoonwellsConfig")
    local mwd = mwCfg and type(mwCfg.BY_PROFESSION) == "table" and mwCfg.BY_PROFESSION[slug] or nil
    if mwd and type(mwd.zones) == "table" and #mwd.zones > 0 then
        out[#out + 1] = "moonwell"
    end
    local hasRec = false
    if slug == "first-aid" and ra and ra.FixedPlan and ra.FixedPlan("first-aid") then
        hasRec = true
    elseif ds and ds.EnsureRecipes then
        local rb = ds.EnsureRecipes(slug)
        if rb and ((rb.recipes and next(rb.recipes) ~= nil)
            or (rb.catalogEntries and next(rb.catalogEntries) ~= nil)) then
            hasRec = true
        end
    end
    if hasRec then out[#out + 1] = "recipe" end
    if slug == "fishing" then
        local fg = ds and ds.FishingGuide and ds.FishingGuide()
        if fg and type(fg.fishingSteps) == "table" and #fg.fishingSteps > 0 then
            out[#out + 1] = "gather"
        end
    else
        local gg = ds and ds.GatheringGuide and ds.GatheringGuide(slug)
        if gg and type(gg.bands) == "table" and #gg.bands > 0 then
            out[#out + 1] = "gather"
        end
    end
    if (PD.GATHER_SLUGS and PD.GATHER_SLUGS[slug])
        or p.section == "crafting"
        or slug == "cooking"
        or slug == "first-aid"
        or slug == "poisons"
        or slug == "fishing" then
        out[#out + 1] = "leveling"
    end
    if PD.WatchlistSupported(slug) then
        out[#out + 1] = "watchlist"
    end
    return out
end

function PD.PickTabs()
    local tabs = PD.TabsFor(PD.cur)
    PD.avail = {}
    for _, t in ipairs(tabs) do PD.avail[t] = true end
    if not PD.avail[PD.tab] then PD.tab = tabs[1] or "overview" end
    local shown = 0
    for _, def in ipairs(hostConst("PROF_SUBTABS") or PROF_SUBTABS) do
        local bt = PD.subBtns[def.key]
        local on = (bt ~= nil) and PD.avail[def.key] and true or false
        if bt then
        local txt = def.text
        local sel = (not PD.setOpen) and (def.key == PD.tab)
        local key = (on and "1" or "0") .. "|" .. shown .. "|"
                    .. (sel and "1" or "0") .. "|" .. txt
        if bt.__ptKey ~= key then
            bt.__ptKey = key
            bt:SetShown(on)
            if on then
                bt:ClearAllPoints()
                bt:SetPoint("TOPLEFT", PD.page, "TOPLEFT",
                            PD.RIGHT_X + shown * PD.SUB_STEP, -PD.SUB_Y)
                bt:SetText(def.text)
                SetButtonSelected(bt, sel)
                local sfs = bt:GetFontString()
                if sfs then
                    if sel then
                        sfs:SetTextColor(1, 1, 1, 1)
                    else
                        sfs:SetTextColor(Unpack(C_GREY))
                    end
                end
            end
        end
        end
        if on then shown = shown + 1 end
    end
    PD.subTabEndX = shown * PD.SUB_STEP
    if PD.sub2Btns then
        local wide = (PD.tab == "overview" and PD.avail.overview and not PD.setOpen and PD.HasOverviewSubtabs(PD.cur)) and true or false
        local hasCD = wide and PD.HasCooldownRecipes(PD.cur)
        local xOff = 0
        for _, def in ipairs(PD.SUB2_DEF) do
            local bt = PD.sub2Btns[def.key]
            local show = wide and (def.key == "doc" or (def.key == "mgr" and hasCD))
            local sel = (PD.subTab == def.key)
            local tw = show and PD.ToolSize(def.text) or 0
            local bw = show and math.max(PD.SUB_W, tonumber(tw) or PD.SUB_W) or 0
            local key = (show and "1" or "0") .. "|" .. xOff .. "|" .. bw .. "|" .. (sel and "1" or "0") .. "|" .. def.text
            if bt and bt.__sub2Key ~= key then
                bt.__sub2Key = key
                bt:SetShown(show)
                if show then
                    bt:SetSize(bw, PD.SUB_H)
                    bt:ClearAllPoints()
                    bt:SetPoint("TOPLEFT", PD.page, "TOPLEFT",
                                PD.RIGHT_X + xOff, -PD.SUB2_Y)
                    bt:SetText(def.text)
                    SetButtonSelected(bt, sel)
                    local sfs = bt:GetFontString()
                    if sfs then
                        if sel then
                            sfs:SetTextColor(1, 1, 1, 1)
                        else
                            sfs:SetTextColor(Unpack(C_GREY))
                        end
                    end
                end
            end
            if show then xOff = xOff + bw + 8 end
        end
    end
    if PD.revertBt then
        local ron = (PD.tab == "leveling") and PD.HasPlanPrev(PD.cur)
        if PD.revertBt.__shown ~= ron then
            PD.revertBt.__shown = ron
            PD.revertBt:SetShown(ron)
        end
    end
    if PD.setGear then
        local gon = (PD.tab == "leveling")
        if PD.setGear.__shown ~= gon then
            PD.setGear.__shown = gon
            PD.setGear:SetShown(gon)
        end
        if gon then
            SetButtonSelected(PD.setGear, PD.setOpen and true or false)
            local gc = PD.setOpen and hostConst("SET_ICON_ON", { 1, 1, 1 }) or hostConst("SET_ICON_IDLE", { 0.55, 0.62, 0.70 })
            PD.setGear.__icon:SetVertexColor(gc[1], gc[2], gc[3])
        end
    end
    if PD.trFacBtns then
        local ton = ((PD.tab == "trainer") or (PD.tab == "moonwell")) and (not PD.setOpen)
        for _, k in ipairs({ "H", "A" }) do
            local bt = PD.trFacBtns[k]
            local sel = (PD.trFac == k)
            local key = (ton and "1" or "0") .. "|" .. (sel and "1" or "0")
            if bt.__trKey ~= key then
                bt.__trKey = key
                bt:SetShown(ton)
                if ton then
                    bt:ClearAllPoints()
                    local kx = (k == "H") and 0 or 1
                    bt:SetPoint("TOPLEFT", PD.page, "TOPLEFT",
                                PD.RIGHT_X + PD.RIGHT_W - PD.LIST_PAD - 64 - kx * 72,
                                -PD.SUB_Y)
                    SetButtonSelected(bt, sel)
                    local bf = bt:GetFontString()
                    if bf then
                        if sel then
                            if k == "A" then
                                bf:SetTextColor(0.40, 0.62, 1.00, 1)
                            else
                                bf:SetTextColor(1.00, 0.36, 0.26, 1)
                            end
                        else
                            bf:SetTextColor(0.55, 0.55, 0.55, 1)
                        end
                    end
                end
            end
        end
    end
    local pf = getFollow()
    if pf and pf.PaintButton and PD.hudBtn then
        if PD.tab == "leveling" and not PD.setOpen and PD.SupportsHUD(PD.cur) then
            pcall(pf.PaintButton, PD.hudBtn, PD.cur)
        else
            PD.hudBtn:Hide()
        end
    end
end

PD.TOOL_MIN_W, PD.TOOL_MAX_W = 56, 210
PD.TOOL_PADX = 18
PD.DD_ARR_W = 10
PD.DD_ARR_H = PD.DD_ARR_W / 1.3
PD.DD_ARR_GAP = 5
PD.DD_ARR_RESERVE = PD.DD_ARR_W + PD.DD_ARR_GAP

function PD.ToolSize(text, dd)
    local extra = dd and PD.DD_ARR_RESERVE or 0
    local need = PD.TextW(text, 14) + PD.TOOL_PADX + extra
    local w = math.ceil(math.max(PD.TOOL_MIN_W, math.min(PD.TOOL_MAX_W, need)))
    local shown = text
    if need > PD.TOOL_MAX_W then
        shown = PD.Fit(text, 14, PD.TOOL_MAX_W - PD.TOOL_PADX - extra)
    end
    return w, shown
end

function PD.PaintTool(list, handler, yoff)
    PD.onTool = handler
    list = list or {}
    yoff = yoff or 0
    local _T0, _MK = PD.__pfT0, PD.__pfMark
    local _AD = PD.__pfAdd
    local n = math.min(#list, PD.TOOL_MAX)
    local wid, txt, rxs = {}, {}, {}
    local subCount = 0
    for i = 1, n do
        if list[i].subRow then subCount = subCount + 1 end
    end
    for i = 1, n do
        local def = list[i]
        if def.icon then
            wid[i] = PD.TOOL_H
            txt[i] = ""
        elseif type(def.w) == "number" then
            wid[i] = math.max(1, math.floor(def.w))
            txt[i] = def.text or ""
        elseif def.plain then
            wid[i] = math.ceil(PD.TextW(def.text, 14)) + 6
            txt[i] = def.text
        else
            wid[i], txt[i] = PD.ToolSize(def.text, def.dd)
        end
    end
    local rightTotal = 0
    for i = 1, n do
        if list[i].align == "right" then
            rightTotal = rightTotal + wid[i] + (list[i].gap or PD.TOOL_GAP)
        end
    end
    local leftLim = PD.RIGHT_W - (PD.SearchReserve() or 0) - rightTotal
    if rightTotal > 0 and (leftLim < 160 or rightTotal > PD.RIGHT_W * 0.62) then
        rightTotal = 0
        leftLim = PD.RIGHT_W - (PD.SearchReserve() or 0)
    end
    local rcur = PD.RIGHT_W - rightTotal
    for i = 1, n do
        if rightTotal > 0 and list[i].align == "right" then
            rxs[i] = rcur
            rcur = rcur + wid[i] + (list[i].gap or PD.TOOL_GAP)
        end
    end
    local x, row = 0, 0
    local leftEnds = {}
    for i = 1, PD.TOOL_MAX do
        local bt = PD.toolBtns[i]
        local def = (i <= n) and list[i] or nil
        if def then
            local w, text = wid[i], txt[i]
            local bx, brow
            if rxs[i] then
                bx, brow = rxs[i], 0
            elseif def.subRow then
                bx, brow = def.subRow, -1
            else
                if x > 0 and x + w > leftLim then row = row + 1; x = 0 end
                bx, brow = x, row
            end
            local key = "1|" .. w .. "|" .. bx .. "|" .. brow .. "|" .. yoff .. "|"
                        .. tostring(def.on) .. "|" .. tostring(def.primary) .. "|"
                        .. tostring(def.tone) .. "|" .. text .. "|" .. tostring(def.right)
                        .. "|" .. tostring(def.icon) .. "|" .. tostring(def.glow)
                        .. "|" .. tostring(def.subRow) .. "|" .. tostring(def.disabled)
            bt.__tipLines = def.tip
            bt.__disabled = def.disabled and true or nil
            if def.tip and not bt.__tipHooked then
                bt.__tipHooked = true
                bt:HookScript("OnEnter", function(self)
                    PD.TipShow(self, self.__tipLines)
                end)
                bt:HookScript("OnLeave", function() GameTooltip:Hide() end)
            end
            if bt.__ptk ~= key then
                bt.__ptk = key
                local _m0 = _T0 and _T0()
                local _g0 = _m0
                if _AD then _AD("闸-已显", bt:IsShown() and 1 or 0) end
                bt:SetSize(w, PD.TOOL_H)
                if _MK then _MK("闸-尺寸", _m0) end
                _m0 = _T0 and _T0()
                bt:ClearAllPoints()
                local by = def.subRow and PD.SUB_Y
                    or (PD.BODY_TOP + yoff + brow * (PD.TOOL_H + PD.TOOL_GAP))
                bt:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X + bx, -by)
                if _MK then _MK("闸-锚点", _m0) end
                _m0 = _T0 and _T0()
                bt:SetText(text)
                if def.icon then
                    bt:EnableMouse(true)
                    bt:SetAlpha(1)
                    SetOutline(bt, false, 1, 0.82, 0)
                elseif def.plain then
                    bt:EnableMouse(false)
                    bt:SetAlpha(1)
                    SetOutline(bt, false, 1, 0.82, 0)
                    bt:GetFontString():SetTextColor(Unpack(def.color or C_WHITE))
                else
                    bt:EnableMouse(true)
                    SetOutline(bt, false, 1, 0.82, 0)
                    local isDis = def.disabled and true or false
                    local hot = (not isDis) and ((def.on or def.primary) and true or false) or false
                    SetButtonSelected(bt, hot, "main")
                    if bt.SetAlpha then bt:SetAlpha(isDis and 0.55 or 1) end
                    local bfs = bt:GetFontString()
                    local cr, cg, cb = Unpack(C_GREY)
                    if isDis then
                        cr, cg, cb = 0.48, 0.48, 0.48
                        bfs:SetTextColor(0.48, 0.48, 0.48, 0.85)
                    elseif hot then
                        cr, cg, cb = 1, 1, 1
                        bfs:SetTextColor(1, 1, 1, 1)
                    elseif def.tone == "blue" then
                        cr, cg, cb = 0.37, 0.66, 0.83
                        bfs:SetTextColor(0.37, 0.66, 0.83, 1)
                    else
                        bfs:SetTextColor(Unpack(C_GREY))
                    end
                    local ar = bt.__ddArr
                    if def.dd then
                        if not ar then
                            ar = bt:CreateTexture(nil, "OVERLAY")
                            ar:SetTexture(PD.SORT_DN)
                            ar:SetSize(PD.DD_ARR_W, PD.DD_ARR_H)
                            bt.__ddArr = ar
                        end
                        bfs:ClearAllPoints()
                        bfs:SetPoint("TOPLEFT", bt, "TOPLEFT", 4, 0)
                        bfs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -(PD.DD_ARR_RESERVE + 3), 0)
                        bfs:SetJustifyH("CENTER")
                        ar:ClearAllPoints()
                        ar:SetPoint("RIGHT", bt, "RIGHT", -6, 0)
                        ar:SetVertexColor(cr, cg, cb, 1)
                        ar:Show()
                    elseif ar then
                        ar:Hide()
                        bfs:ClearAllPoints()
                        bfs:SetAllPoints()
                    end
                end
                if def.glow then
                    PD.GlowBorder(bt)
                elseif bt.__glowOn then
                    PD.GlowBorder(bt, false)
                end
                if _MK then _MK("闸-文本", _m0) end
                _m0 = _T0 and _T0()
                bt:Show()
                if _MK then _MK("闸-显示", _m0) end
                if _MK then _MK("闸-合计", _g0) end
            end
            bt.__key = def.key
            bt.__row = brow
            if def.icon then
                if bt.__ddArr then bt.__ddArr:Hide() end
                if bt.__warn then bt.__warn:Hide(); bt.__warn.__tipLines = nil end
                if bt.__rightFs then bt.__rightFs:Hide() end
                local ic = bt.__icon
                if not ic then
                    ic = bt:CreateTexture(nil, "ARTWORK")
                    ic:SetSize(18, 18)
                    ic:SetPoint("CENTER", bt, "CENTER", 0, 0)
                    bt.__icon = ic
                    bt:SetScript("OnEnter", function(self)
                        PD.TipShow(self, self.__tipLines)
                    end)
                    bt:SetScript("OnLeave", function() GameTooltip:Hide() end)
                end
                ic:SetTexture(def.icon)
                ic:SetVertexColor(Unpack(def.iconColor or C_WHITE))
                ic:Show()
                bt.__tipLines = def.tip
                if getHui() and getHui().SetButtonFrameless then getHui().SetButtonFrameless(bt, true) end
            else
                if bt.__icon then bt.__icon:Hide() end
                if getHui() and getHui().SetButtonFrameless then getHui().SetButtonFrameless(bt, false) end
            end
            if def.plain then
                local wz = PD.WarnChip(bt, true)
                local anchor, gap = bt, 8
                if def.warn and def.warn[1] then
                    wz:ClearAllPoints()
                    wz:SetPoint("LEFT", bt, "RIGHT", 2, 0)
                    wz.__tipLines = def.warn
                    wz:Show()
                    anchor, gap = wz, 6
                else
                    wz:Hide(); wz.__tipLines = nil
                end
                if def.right then
                    local rf = bt.__rightFs
                    if not rf then
                        rf = MakeFS(bt, 11, C_GREY, "LEFT")
                        rf:SetWordWrap(false)
                        bt.__rightFs = rf
                    end
                    rf:ClearAllPoints()
                    rf:SetPoint("LEFT", anchor, "RIGHT", gap, 0)
                    rf:SetText(def.right)
                    rf:Show()
                elseif bt.__rightFs then
                    bt.__rightFs:Hide()
                end
            elseif bt.__warn then
                bt.__warn:Hide(); bt.__warn.__tipLines = nil
            end
            if not rxs[i] and not def.subRow then
                x = x + w + (def.gap or PD.TOOL_GAP)
                leftEnds[row] = x
            end
        else
            if bt.__ptk ~= "0" then bt.__ptk = "0"; bt:Hide() end
            if bt.__rightFs then bt.__rightFs:Hide() end
            if bt.__warn then bt.__warn:Hide(); bt.__warn.__tipLines = nil end
            if bt.__icon then bt.__icon:Hide() end
            bt.__tipLines = nil
            bt.__key = nil
        end
    end
    for i = 1, n do
        local def = list[i]
        local bt = PD.toolBtns[i]
        if def and def.plain and def.right and bt.__rightFs then
            local rf = bt.__rightFs
            local nb
            if PD.hudBtn and PD.hudBtn:IsShown() then
                nb = PD.hudBtn
            else
                for j = i + 1, n do
                    local b2 = PD.toolBtns[j]
                    if b2.__row == bt.__row then nb = b2; break end
                end
            end
            rf:ClearAllPoints()
            if nb then
                rf:SetPoint("RIGHT", nb, "LEFT", -10, 0)
            else
                rf:SetPoint("LEFT", bt, "RIGHT", 8, 0)
            end
        end
    end
    local rightEdge = PD.RIGHT_W - (PD.LIST_PAD or 8)
    local actBase = (rightTotal > 0) and (PD.RIGHT_W - rightTotal) or rightEdge
    PD.actX = actBase
    local actRow, ax, placedCount = 0, actBase, 0
    local function placeAction(btn, want, before)
        if not (btn and btn:IsShown()) then return end
        before = before or 0
        local bw = (btn:GetWidth() or want) + before
        local try = ax - bw
        if placedCount > 0 or rightTotal > 0 then try = try - PD.TOOL_GAP end
        while try < (leftEnds[actRow] or 0)
            and ((leftEnds[actRow] or 0) > 0 or placedCount > 0 or (actRow == 0 and rightTotal > 0)) do
            actRow = actRow + 1
            ax = rightEdge
            placedCount = 0
            try = ax - bw
        end
        ax = try
        placedCount = placedCount + 1
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X + ax + before,
                     -(PD.BODY_TOP + yoff + actRow * (PD.TOOL_H + PD.TOOL_GAP)))
    end
    local jumpSpace = PD.jumpBtn and PD.jumpBtn:IsShown() and (PD.JUMP_W + PD.TOOL_GAP) or 0
    placeAction(PD.hudBtn, PD.HUD_W, jumpSpace)
    if PD.actDiv then
        local divRow, divX
        if rightTotal > 0 then
            if actRow == 0 then
                divRow, divX = 0, ax
            elseif (leftEnds[actRow] or 0) > 0 then
                divRow, divX = actRow, ax
            elseif (leftEnds[0] or 0) > 0 then
                divRow, divX = 0, actBase
            end
        end
        local leftEnd = divRow and leftEnds[divRow] or 0
        local leftRight = (leftEnd > 0) and (leftEnd - PD.TOOL_GAP) or 0
        local gap = divX and (divX - leftRight) or 0
        if divRow and leftEnd > 0 and divX > 24 and gap >= 12 then
            local dx = (gap >= 16) and (divX - 10) or (leftRight + math.floor(gap / 2))
            PD.actDiv:ClearAllPoints()
            PD.actDiv:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X + dx,
                               -(PD.BODY_TOP + yoff + divRow * (PD.TOOL_H + PD.TOOL_GAP)
                                 + (PD.TOOL_H - 16) / 2))
            PD.actDiv:Show()
        else
            PD.actDiv:Hide()
        end
    end
    local rows = (n > subCount) and (row + 1) or 0
    if placedCount > 0 then rows = math.max(rows, actRow + 1) end
    PD.toolRows = rows
    PD.toolEnds = leftEnds
    return (rows > 0) and (rows * (PD.TOOL_H + PD.TOOL_GAP) + PD.TOOL_BODY_GAP) or 0
end

function PD.PlaceLvRange()
    local box = PD.lvRangeBox
    if not box then return 0 end
    if PD.tab ~= "recipe" or PD.setOpen or PD.cur == "__index" then
        box:Hide()
        return 0
    end
    local ends = PD.toolEnds or {}
    local row, x = nil, 0
    for r, e in pairs(ends) do
        if (e or 0) > 0 and (row == nil or r > row) then row, x = r, e end
    end
    if row == nil then box:Hide() return 0 end
    local extraH = 0
    local lim = PD.RIGHT_W - (PD.SearchReserve() or 0)
    if x > 0 and (x + PD.LVR_W) > lim then
        row = row + 1
        x = 0
        extraH = PD.TOOL_H + PD.TOOL_GAP
    end
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X + x,
                 -(PD.BODY_TOP + row * (PD.TOOL_H + PD.TOOL_GAP)))
    box:Show()
    return extraH
end

function PD.UpdateCalculationNotice()
    local notice = PD.__calculationNotice
    local SR = getSolverRun()
    local active = PD.built and PD.page and pageVisible(PD.page)
        and PD.tab == "leveling" and not PD.setOpen and PD.cur and PD.cur ~= "__index"
        and SR and SR.Active and SR.Active(PD.cur)
    local job = active and active.job
    local isRestore = job and (job.restoring or (job.opts and job.opts.routeSkeleton ~= nil))
    if not job or isRestore or job.finished or job.cancelled or job.invalid or job.status == "stopped" or job.status == "error" then
        if notice then notice:Hide(); notice.slug = nil end
        return false
    end
    if not notice then
        local hui = getHui()
        local LR = hui and hui.layer
        notice = CreateFrame("Frame", nil, PD.page, "BackdropTemplate")
        notice:SetAllPoints(PD.scroll or PD.page)
        local level = PD.page:GetFrameLevel()
        notice:SetFrameLevel((type(level) == "number" and level or 0) + 150)
        local scrim = (LR and LR.L0) or { 0.04, 0.05, 0.06, 1 }
        notice:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        notice:SetBackdropColor(scrim[1], scrim[2], scrim[3], 0.62)
        notice:EnableMouse(true)
        notice:EnableMouseWheel(true)
        notice:SetScript("OnMouseWheel", function() end)
        local panel = CreateFrame("Frame", nil, notice, "BackdropTemplate")
        panel:SetSize(440, 220)
        panel:SetPoint("CENTER", notice, "CENTER", 0, 0)
        if hui and hui.SkinPopup and LR then
            hui.SkinPopup(panel, 8, "both", LR.L1)
            if hui.SkinShadow then hui.SkinShadow(panel, nil, nil, 8) end
        else
            panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            panel:SetBackdropColor(0x10 / 255, 0x13 / 255, 0x1A / 255, 1)
            panel:SetBackdropBorderColor(1, 1, 1, 0.1)
        end
        notice.panel = panel
        local headInk = (hui and hui.TEXT and hui.TEXT[1]) or C_WHITE
        local title = MakeFS(panel, 16, headInk, "LEFT")
        title:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -16)
        title:SetWidth(408)
        title:SetText(L["正在计算升级路线…"])
        notice.title = title
        local message = MakeFS(panel, 14, C_TEXT, "LEFT")
        message:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -44)
        message:SetSize(408, 64)
        message:SetWordWrap(true)
        message:SetJustifyV("TOP")
        message:SetText(L["正在根据当前价格计算最省钱的升级路线，完成后自动关闭。"])
        notice.message = message
        local status = MakeFS(panel, 14, C_WHITE, "LEFT")
        status:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -116)
        status:SetWidth(408)
        notice.status = status
        local bar = CreateFrame("Frame", nil, panel)
        bar:SetSize(408, 6)
        bar:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -140)
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetAllPoints()
        local fill = bar:CreateTexture(nil, "ARTWORK")
        fill:SetPoint("LEFT", bar, "LEFT", 1, 0)
        notice.fill = fill
        local function paintBar()
            local tk = (LR and LR.L0) or { 0.04, 0.05, 0.06, 1 }
            track:SetColorTexture(tk[1], tk[2], tk[3], 1)
            local ac = PD.PCAccent()
            fill:SetColorTexture(ac[1], ac[2], ac[3], 1)
        end
        paintBar()
        if hui and hui.AddRepaint then hui.AddRepaint(notice, paintBar) end
        notice.stop = NewButton(panel, L["停止计算"], 144, 24, 14)
        notice.stop:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -16, 16)
        notice.stop:SetScript("OnClick", function()
            local slug = notice.slug
            if not slug or slug ~= PD.cur then return end
            PD.StopSolverRoute(slug)
            PD.UpdateCalculationNotice()
            PD.RequestRender()
        end)
        PD.__calculationNotice = notice
        PD.page:HookScript("OnHide", function() notice:Hide(); notice.slug = nil end)
        PD.page:HookScript("OnShow", function() PD.UpdateCalculationNotice() end)
    end
    notice.slug = PD.cur
    local text = PD.SolverText() or L["正在准备数据"]
    if notice.__status ~= text then notice.status:SetText(text); notice.__status = text end
    local fraction = math.max(0, math.min(1, tonumber(PD.solverFrac) or 0))
    local width = math.max(1, math.floor(406 * fraction + 0.5))
    if notice.__fillWidth ~= width then notice.fill:SetSize(width, 4); notice.__fillWidth = width end
    if not notice:IsShown() then notice:Show() end
    return true
end

function PD.PaintToolProgress(text, frac)
    PD.UpdateCalculationNotice()
    local rf = PD.__progFs
    if not rf then
        local holder = CreateFrame("Frame", nil, PD.page)
        holder:SetFrameLevel(PD.page:GetFrameLevel() + 100)
        holder:SetSize(400, PD.SUB_H)
        rf = MakeFS(holder, 14, C_WHITE, "RIGHT")
        rf:SetWordWrap(false)
        rf:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
        PD.__progFs = rf
        PD.__progHolder = holder
    end
    if text and text ~= "" then
        if PD.__staleHolder then PD.__staleHolder:Hide() end
        local holder = PD.__progHolder
        holder:ClearAllPoints()
        if PD.setGear then
            holder:SetPoint("RIGHT", PD.revertBt and PD.revertBt:IsShown() and PD.revertBt or PD.setGear, "LEFT", -8, 0)
        else
            holder:SetPoint("RIGHT", PD.page, "RIGHT", -(PD.LIST_PAD + 40), -(PD.SUB_Y + PD.SUB_H / 2))
        end
        rf:SetText(text)
        rf:Show()
        holder:Show()
    else
        PD.__progHolder:Hide()
    end
    PD.PaintToolBar(frac)
end

function PD.PaintToolBar(frac)
    local bar = PD.__progBar
    if not bar then
        local holder = PD.__progHolder
        if not holder then return end
        bar = CreateFrame("Frame", nil, holder)
        bar:SetSize(120, 6)
        bar:SetPoint("RIGHT", PD.__progFs, "LEFT", -8, 0)
        local bg = bar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        local fill = bar:CreateTexture(nil, "ARTWORK")
        fill:SetPoint("LEFT", bar, "LEFT", 1, 0)
        fill:SetSize(1, 4)
        local function paintBar()
            local tk = (getHui() and getHui().layer and getHui().layer.L0) or { 0.04, 0.05, 0.06, 1 }
            bg:SetColorTexture(tk[1], tk[2], tk[3], 1)
            local ac = PD.PCAccent()
            fill:SetColorTexture(ac[1], ac[2], ac[3], 1)
        end
        paintBar()
        if getHui() and getHui().AddRepaint then getHui().AddRepaint(bar, paintBar) end
        PD.__progBar = bar
        PD.__progFill = fill
    end
    if type(frac) ~= "number" then bar:Hide(); return end
    if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
    local w = bar:GetWidth()
    if not w or w < 1 then w = 120 end
    local fillW = math.max(1, math.floor((w - 2) * frac + 0.5))
    PD.__progFill:SetSize(fillW, 4)
    if not PD.__progHolder or not PD.__progHolder:IsShown() then bar:Hide() else bar:Show() end
end

function PD.PaintToolStale(text)
    local rf = PD.__staleFs
    if not rf then
        local holder = CreateFrame("Frame", nil, PD.page)
        holder:SetFrameLevel(PD.page:GetFrameLevel() + 100)
        holder:SetPoint("TOPRIGHT", PD.page, "TOPRIGHT", 0, 0)
        holder:SetSize(300, 20)
        rf = MakeFS(holder, 12, C_GOLD, "RIGHT")
        rf:SetWordWrap(false)
        rf:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
        PD.__staleFs = rf
        PD.__staleHolder = holder
    end
    if text and text ~= "" and PD.setGear and PD.setGear:IsShown()
       and not (PD.__progHolder and PD.__progHolder:IsShown()) then
        local holder = PD.__staleHolder
        holder:ClearAllPoints()
        holder:SetPoint("RIGHT", PD.revertBt and PD.revertBt:IsShown() and PD.revertBt or PD.setGear, "LEFT", -8, 0)
        rf:SetWidth(300)
        rf:SetText(text)
        rf:Show()
        holder:Show()
    else
        PD.__staleHolder:Hide()
    end
end

function PD.TipTile(tf, lines)
    tf:SetScript("OnEnter", function()
        if tf.__hov then for _, t in ipairs(tf.__hov) do t:Show() end end
        PD.TipShow(tf, lines)
    end)
    tf:SetScript("OnLeave", function()
        if tf.__hov then for _, t in ipairs(tf.__hov) do t:Hide() end end
        GameTooltip:Hide()
    end)
end

local function gatherProgressText(slug, curLv)
    if not curLv then return "-" end
    local ds = getDS()
    if slug == "fishing" then
        local guide = ds and ds.FishingGuide and ds.FishingGuide()
        local steps = guide and guide.fishingSteps or {}
        for index, step in ipairs(steps) do
            if curLv >= step.from and (curLv < step.to or (index == #steps and curLv == step.to)) then
                return format(L["%d - %d"], step.from, step.to)
            end
        end
        return "-"
    end
    local gg = ds and ds.GatheringGuide and ds.GatheringGuide(slug)
    local bands = gg and gg.bands or {}
    for i, b in ipairs(bands) do
        local lo = b.minSkill or 1
        local hi = b.maxSkill
        if not hi then
            local nxt = bands[i + 1] and bands[i + 1].minSkill
            hi = nxt and (nxt - 1) or 300
            if hi < lo then hi = lo end
        end
        if curLv >= lo and curLv <= hi then
            return (hi > lo) and format(L["%d - %d"], lo, hi) or tostring(lo)
        end
    end
    return "-"
end

function PD.PaintMiningGatherTiles()
    local tiles = PD.lvTiles
    if PD.tab ~= "leveling" or PD.setOpen then
        for _, k in ipairs(PD.chipOrder or { "mode", "scheme", "recBudget", "budget", "target", "spec" }) do
            if tiles[k] then
                tiles[k].__use = false
                tiles[k]:Hide()
            end
        end
        if PD.setCard then PD.setCard:Hide() end
        tiles.cost:Hide()
        return 0
    end
    if tiles.recBudget then tiles.recBudget.__use = false; tiles.recBudget:Hide() end
    tiles.target.__use = false; tiles.target:Hide()
    tiles.spec.__use = false; tiles.spec:Hide(); tiles.spec:SetScript("OnClick", nil)
    tiles.mode.__use, tiles.scheme.__use, tiles.budget.__use = true, true, true
    local _learned = PD.ProfLearned()
    local curLv = _learned and _learned.mining and _learned.mining.cur or nil
    local prog = gatherProgressText("mining", curLv)

    tiles.mode.label:SetText(L["模式"])
    tiles.mode.val:SetText(L["采集"])
    tiles.mode.val:SetTextColor(Unpack(C_WHITE))
    PD.PaintTileBorder(tiles.mode, { 1, 1, 1, 0.10 })
    tiles.mode:SetScript("OnClick", function()
        PD.ShowMiningModeMenu(tiles.mode)
        playSoundSafe(1)
    end)
    PD.TipTile(tiles.mode, {
        { L["采集路线：按技能区间推荐实地挖矿区域"], 1, 0.82, 0 },
        { L["点击在采集 / 熔炼之间切换"], 0.7, 0.7, 0.7 },
    })

    tiles.scheme.label:SetText(L["当前技能"])
    tiles.scheme.val:SetText(curLv and tostring(curLv) or L["未学"])
    tiles.scheme.val:SetTextColor(Unpack(C_WHITE))
    tiles.scheme:SetScript("OnClick", nil)
    PD.TipTile(tiles.scheme, { { L["读取角色当前的专业技能值"], 0.7, 0.7, 0.7 } })
    PD.PaintTileBorder(tiles.scheme, { 1, 1, 1, 0.10 })

    tiles.budget.label:SetText(L["路线进度"])
    tiles.budget.val:SetText(prog)
    tiles.budget.val:SetTextColor(Unpack(C_WHITE))
    tiles.budget:SetScript("OnClick", nil)
    PD.TipTile(tiles.budget, { { L["列表中绿色高亮行 = 推荐当前采集的区间"], 0.7, 0.7, 0.7 } })
    PD.PaintTileBorder(tiles.budget, { 1, 1, 1, 0.10 })

    tiles.cost.label:SetText(L["路线范围"])
    tiles.cost.val:SetText("1 - 300")
    tiles.cost.val:SetTextColor(Unpack(C_WHITE))
    PD.SetBadge(nil)
    PD.SetSub(nil)
    tiles.cost:SetScript("OnEnter", nil)
    tiles.cost:SetScript("OnLeave", nil)
    PD.PlaceCards(3)
    return PD.LV_TILE_H + 8
end

function PD.PaintGatherTiles()
    local tiles = PD.lvTiles
    if PD.tab ~= "leveling" or PD.setOpen then
        for _, k in ipairs(PD.chipOrder or { "mode", "scheme", "recBudget", "budget", "target", "spec" }) do
            if tiles[k] then
                tiles[k].__use = false
                tiles[k]:Hide()
            end
        end
        if PD.setCard then PD.setCard:Hide() end
        tiles.cost:Hide()
        return 0
    end
    if tiles.recBudget then tiles.recBudget.__use = false end
    if tiles.budget then tiles.budget.__use = false end
    tiles.target.__use = false
    tiles.spec.__use = false
    tiles.spec:SetScript("OnClick", nil)
    tiles.mode.__use, tiles.scheme.__use = true, true
    tiles.mode:SetScript("OnClick", nil)
    tiles.scheme:SetScript("OnClick", nil)
    local _learned = PD.ProfLearned()
    local curLv = _learned and _learned[PD.cur] and _learned[PD.cur].cur or nil
    local prog = gatherProgressText(PD.cur, curLv)
    tiles.mode.label:SetText(L["当前技能"])
    tiles.mode.val:SetText(curLv and tostring(curLv) or L["未学"])
    tiles.mode.val:SetTextColor(Unpack(C_WHITE))
    PD.TipTile(tiles.mode, { { L["读取角色当前的专业技能值"], 0.7, 0.7, 0.7 } })
    PD.PaintTileBorder(tiles.mode, { 1, 1, 1, 0.10 })
    tiles.scheme.label:SetText(L["路线进度"])
    tiles.scheme.val:SetText(prog)
    tiles.scheme.val:SetTextColor(Unpack(C_WHITE))
    PD.TipTile(tiles.scheme, { { L["列表中绿色高亮行 = 推荐当前采集的区间"], 0.7, 0.7, 0.7 } })
    PD.PaintTileBorder(tiles.scheme, { 1, 1, 1, 0.10 })
    tiles.cost.label:SetText(L["路线范围"])
    tiles.cost.val:SetText("1 - 300")
    tiles.cost.val:SetTextColor(Unpack(C_WHITE))
    PD.SetBadge(nil)
    PD.SetSub(nil)
    tiles.cost:SetScript("OnEnter", nil)
    tiles.cost:SetScript("OnLeave", nil)
    PD.PlaceCards(2)
    return PD.LV_TILE_H + 8
end

function PD.PaintLvTiles()
    local tiles = PD.lvTiles
    if not (tiles and tiles.mode) then return 0 end
    if PD.tab ~= "leveling" or PD.setOpen then
        for _, k in ipairs(PD.chipOrder or { "mode", "scheme", "recBudget", "budget", "target", "spec" }) do
            if tiles[k] then
                tiles[k].__use = false
                tiles[k]:Hide()
            end
        end
        if PD.setCard then PD.setCard:Hide() end
        tiles.cost:Hide()
        return 0
    end
    if PD.cur == "mining" and PD.GatherMode("mining") ~= "smelt" then
        return PD.PaintMiningGatherTiles()
    end
    if PD.IsGatherRoute() then return PD.PaintGatherTiles() end
    local isMiningSmelt = (PD.cur == "mining")
    for _, k in ipairs({ "mode", "scheme", "target" }) do tiles[k].__use = true end
    if isMiningSmelt then tiles.scheme.__use = false; tiles.scheme:Hide() end
    if tiles.recBudget then tiles.recBudget.__use = false end
    tiles.spec.__use = false
    tiles.spec:SetScript("OnClick", nil)
    local s = PD.lvSummary or {}
    local _,scanBlocked=PD.ReplicateScanWarning()
    local scanNotice=PD.ScanSnapshotText()
    local fishRoute = PD.CookingFishingMode()
    local v = PD.LvTarget()
    local auto = isMiningSmelt or PD.Setting("autoRoute")
    local warnAuto = s.autoSetting and (not s.ahOK or s.feasible == false)
    local fixedOnly = PD.FixedOnly()
    if isMiningSmelt then
        tiles.mode:SetScript("OnClick", function()
            PD.ShowMiningModeMenu(tiles.mode)
            playSoundSafe(1)
        end)
    elseif fixedOnly then
        tiles.mode:SetScript("OnClick", nil)
    else
        tiles.mode:SetScript("OnClick", function()
            if PD.CookingFishingMode() then
                PD.SetCookingRoute("standard")
                return
            end
            local on = not PD.Setting("autoRoute")
            PD.SetSettingRaw("autoRoute", on)
            if not on and (PD.autoPage == "recovery" or PD.autoPage == "exclusions") then
                if PD.autoPage == "exclusions" then PD.FlushPolicies() end
                PD.autoPage = "route"
            end
            local ra = getRA()
            if not on and ra and ra.Invalidate then ra.Invalidate() end
            PD.RequestRender()
            playSoundSafe(1)
        end)
    end
    local snapSec, snapDays = PD.SnapshotAge(s)
    local TipOn = PD.TipTile
    if isMiningSmelt then
        tiles.mode.label:SetText(L["模式"])
        tiles.mode.val:SetText(L["熔炼"])
        tiles.mode.val:SetTextColor(Unpack(C_WHITE))
        PD.PaintTileBorder(tiles.mode, { 1, 1, 1, 0.10 })
        local modeLines = {
            { L["熔炼路线：自动按最低成本计算熔炼升级方案"], 1, 0.82, 0 },
            { L["点击在采集 / 熔炼之间切换"], 0.7, 0.7, 0.7 },
        }
        if warnAuto then
            modeLines[#modeLines + 1] = { L["计算结果尚不完整，请查看路线中的缺价或配方提示。"],
                                          0.95, 0.75, 0.4 }
        end
        TipOn(tiles.mode, modeLines)
    elseif fixedOnly then
        tiles.mode.label:SetText(L["模式"])
        tiles.mode.val:SetText(L["固定"])
        tiles.mode.val:SetTextColor(Unpack(C_WHITE))
        PD.PaintTileBorder(tiles.mode, { 1, 1, 1, 0.10 })
        TipOn(tiles.mode, { { L["固定路线：按资料整理的分段练法逐段冲技能"], 0.7, 0.7, 0.7 } })
    else
        tiles.mode.label:SetText(L["模式"])
        tiles.mode.val:SetText(fishRoute and L["纯钓鱼"] or (auto and L["自动"] or L["固定"]))
        tiles.mode.val:SetTextColor(Unpack(C_WHITE))
        PD.PaintTileBorder(tiles.mode, { 1, 1, 1, 0.10 })
        local modeLines = {
            { fishRoute and L["鱼类自行钓取；其他材料比较 NPC 与拍卖行的实际采购费用。"]
                   or auto and L["自动计算：比较采购、自制与配方依赖"]
                   or L["固定路线：按资料整理的分段练法逐段冲技能"], 1, 0.82, 0 },
            { fishRoute and L["点击返回普通路线"] or L["点击在固定 / 自动之间切换"], 0.7, 0.7, 0.7 },
        }
        if warnAuto then
            modeLines[#modeLines + 1] = { L["计算结果尚不完整，请查看路线中的缺价或配方提示。"],
                                          0.95, 0.75, 0.4 }
        end
        TipOn(tiles.mode, modeLines)
    end
    local sch = isMiningSmelt and "cost" or ((auto and not fishRoute and PD.SettingRaw("autoScheme")) or (auto and s.scheme) or "cost")
    if sch == "cheapest" then sch = "cost" end
    if isMiningSmelt then
        tiles.scheme.__use = false
        tiles.scheme:SetScript("OnClick", nil)
    else
        tiles.scheme.label:SetText(L["路线方案"])
        local ra = raMod()
        tiles.scheme.val:SetText(fishRoute and L["钓鱼路线"]
            or (not auto and L["固定参考"])
            or ((ra and ra.SchemeLabel) and ra.SchemeLabel(sch) or L["最低成本"]))
        if fixedOnly then
            tiles.scheme:SetScript("OnClick", nil)
        else
            tiles.scheme:SetScript("OnClick", function() PD.ShowSchemeMenu(tiles.scheme) end)
        end
        tiles.scheme.val:SetTextColor(Unpack((auto or fishRoute) and C_WHITE or C_GREY))
        local schemeDesc = {
            cost = L["按材料采购、自制中间品与图纸总支出最低选路"],
            net = L["扣除剩余产物预计回血收入后，按净花费最低选路"],
        }
        local schemeLines = {}
        local sorder = (getRA() and getRA().SchemeOrder and getRA().SchemeOrder()) or {}
        for _, sk in ipairs(sorder) do
            local curK = auto and (not fishRoute) and (sk == sch)
            local nm = (getRA() and getRA().SchemeLabel) and getRA().SchemeLabel(sk) or sk
            local head = curK and "|cffffd100" or "|cffffffff"
            schemeLines[#schemeLines + 1] = {
                head .. nm .. "|r|cff8f8f8f：|r|cffb3b3b3" .. (schemeDesc[sk] or "") .. "|r",
                1, 1, 1,
            }
        end
        if fishRoute then
            schemeLines = {
                {L["1–225 参考烹饪指南；之后优先容易钓取的鱼。"], 1, 0.82, 0},
                {L["鱼类自行钓取；其他材料比较 NPC 与拍卖行的实际采购费用。"], 0.7, 0.7, 0.7},
                {L["鱼类不计金币成本；图纸仍按实际采购来源计费。"], 0.7, 0.7, 0.7},
                {L["点击可切换到其他路线方案"], 0.7, 0.7, 0.7},
            }
        else
            schemeLines[#schemeLines + 1] = { auto and L["点击切换路线方案"] or L["点击选择自动路线方案"], 0.7, 0.7, 0.7 }
        end
        TipOn(tiles.scheme, schemeLines)
    end
    tiles.budget.__use = PD.AutoRouteEnabled() and not fishRoute
    if tiles.budget.__use then
        local rmode = PD.SettingRaw("autoReserveMode", PD.cur)
        local isSafe = rmode ~= "expected"
        tiles.budget.label:SetText(L["备料方式"])
        tiles.budget.val:SetText(PD.ReserveModeShort(rmode))
        tiles.budget.val:SetTextColor(Unpack(C_WHITE))
        PD.PaintTileBorder(tiles.budget, { 1, 1, 1, 0.10 })
        if tiles.budget.RegisterForClicks then tiles.budget:RegisterForClicks("LeftButtonUp") end
        tiles.budget:SetScript("OnClick", function(self)
            PD.ShowReserveMenu(self)
        end)
        TipOn(tiles.budget, {
            { L["调整购物清单里黄、绿配方的材料购买量，不影响升级路线。"], 0.85, 0.85, 0.85 },
            { (isSafe and "|cffffd100" or "|cffffffff") .. L["多备余量"] .. "|r|cff8f8f8f：|r|cffb3b3b3"
                .. L["多买一些备用材料，尽量一次买齐冲完，少跑拍卖行补货。"] .. "|r", 1, 1, 1 },
            { ((not isSafe) and "|cffffd100" or "|cffffffff") .. L["基础用量"] .. "|r|cff8f8f8f：|r|cffb3b3b3"
                .. L["只按平均消耗采购，前期花钱更少，运气差时可能需要补买。"] .. "|r", 1, 1, 1 },
            { L["点击切换备料方式"], 0.7, 0.7, 0.7 },
        })
    else
        tiles.budget:SetScript("OnClick", nil)
    end
    if tiles.recBudget then
        local showRecBudget = auto and not fishRoute and not fixedOnly and not isMiningSmelt and sch == "net"
        tiles.recBudget.__use = showRecBudget
        if showRecBudget then
            local curBudget = tonumber(PD.SettingRaw("recoveryBudgetCopper", PD.cur)) or 0
            local hasBudget = curBudget > 0
            local isFallback = hasBudget
                and s.recoveryBudgetFallback == true
                and (tonumber(s.recoveryBudgetCopper) or 0) == curBudget
            tiles.recBudget.label:SetText(L["资金预算"])
            tiles.recBudget.val:SetText(PD.BudgetShortText(curBudget))
            if isFallback then
                tiles.recBudget.val:SetTextColor(0.98, 0.52, 0.38)
                PD.PaintTileBorder(tiles.recBudget, { 0.95, 0.45, 0.32, 0.65 })
            elseif hasBudget then
                tiles.recBudget.val:SetTextColor(Unpack(C_GOLD))
                PD.PaintTileBorder(tiles.recBudget, { 1, 0.82, 0, 0.45 })
            else
                tiles.recBudget.val:SetTextColor(Unpack(C_WHITE))
                PD.PaintTileBorder(tiles.recBudget, { 1, 1, 1, 0.10 })
            end
            local bTip = {
                { L["回血模式资金预算"], 1, 0.82, 0 },
                { hasBudget
                    and format(L["当前预算上限：%s（限制前期材料、图纸与工具现金支出）。"], PD.RecoveryMoney(curBudget))
                    or L["当前不限制启动资金，直接寻找预计净花费最低的回血路线。"], 0.85, 0.85, 0.85 },
            }
            if isFallback and type(s.recoveryBudgetMinCopper) == "number" then
                local short = tonumber(s.recoveryBudgetShortfallCopper) or math.max(0, s.recoveryBudgetMinCopper - curBudget)
                bTip[#bTip + 1] = {
                    format(L["预算不足：全程最低启动资金约 %s（还差 %s），已自动回退为最低花费路线。"],
                        PD.RecoveryMoney(s.recoveryBudgetMinCopper), PD.RecoveryMoney(short)),
                    0.98, 0.52, 0.38,
                }
            elseif hasBudget and s.recoveryBudgetStatus == "constrained"
                and (tonumber(s.recoveryBudgetCopper) or 0) == curBudget then
                if type(s.recoveryBudgetUnconstrainedGrossCopper) == "number"
                    and type(s.recoveryBudgetUnconstrainedNetCopper) == "number" then
                    bTip[#bTip + 1] = {
                        format(L["已按预算优化（无预算参考：总花费 %s · 净成本 %s）。"],
                            PD.RecoveryMoney(s.recoveryBudgetUnconstrainedGrossCopper),
                            PD.RecoveryMoney(s.recoveryBudgetUnconstrainedNetCopper)),
                        0.55, 0.85, 0.6,
                    }
                else
                    bTip[#bTip + 1] = { L["已按预算上限重新优化回血路线。"], 0.55, 0.85, 0.6 }
                end
            elseif hasBudget and s.recoveryBudgetStatus == "within_budget"
                and (tonumber(s.recoveryBudgetCopper) or 0) == curBudget then
                bTip[#bTip + 1] = { L["无预算最优回血路线已在当前预算内。"], 0.55, 0.85, 0.6 }
            end
            if hasBudget and not isFallback and s.reserveMode == "safe"
                and type(s.safePrepTotal) == "number" and s.safePrepTotal > curBudget then
                bTip[#bTip + 1] = {
                    format(L["提示：「多备余量」90%% 防脸黑采购参考为 %s，略高于预算；如需严控现金可切为「基础用量」。"],
                        PD.RecoveryMoney(s.safePrepTotal)),
                    0.95, 0.78, 0.42,
                }
            end
            bTip[#bTip + 1] = { L["点击选择预算、一键填入当前所持金币或自定义输入。"], 0.7, 0.7, 0.7 }
            TipOn(tiles.recBudget, bTip)
        end
    end
    tiles.cost.label:SetText(s.referenceOnly and L["材料参考价"] or s.useBagMaterials and L["预计额外支出"] or s.partial and L["已计算支出"] or L["预计总花费"])
    local costLines
    if s.referenceOnly then
        tiles.cost.val:SetText(PD.PlanCostText(s))
        tiles.cost.val:SetTextColor(Unpack(C_GOLD))
        costLines={{L["固定攻略参考；逐配方资料待补全。"],0.95,0.75,0.4}}
    elseif s.notCalculated then
        tiles.cost.val:SetText(L["—"])
        tiles.cost.val:SetTextColor(Unpack(C_GREY))
        costLines = { { L["尚未计算升级路线，点击「开始计算」按当前设置与行情生成。"], 0.95, 0.78, 0.42 } }
    elseif s.status == "selection_required" or s.status == "recalculate_required" or s.status == "infeasible" then
        tiles.cost.val:SetText(L["—"])
        tiles.cost.val:SetTextColor(Unpack(C_GREY))
        costLines = {{PD.PlanStatusText(s), 0.95, 0.75, 0.4}}
    elseif s.priced and s.total then
        tiles.cost.val:SetText(PD.PlanCostText(s))
        tiles.cost.val:SetTextColor(Unpack(C_GOLD))
        costLines = {}
        if s.recipes then
            local vendor = s.vendorTotal or 0
            local ra = getRA()
            if vendor > 0 then
                costLines[#costLines + 1] = { format(L["配方 %d 种 · %d 次制作 · 商人直售 %s"],
                    s.recipes, s.crafts or 0, (ra and ra.MoneyStr) and ra.MoneyStr(vendor) or tostring(vendor)) }
            else
                costLines[#costLines + 1] = { format(L["配方 %d 种 · %d 次制作"], s.recipes, s.crafts or 0) }
            end
        else
            costLines[#costLines + 1] = { format(L["材料 %d 种"], s.matsN or 0) }
        end
    else
        tiles.cost.val:SetText(L["—"])
        tiles.cost.val:SetTextColor(Unpack(C_GREY))
        costLines = { { scanNotice or PD.AuctionatorStatusText(), 0.7, 0.7, 0.7 } }
    end
    local recMode = PD.RecoveryModeActive(PD.cur, s)
    if s.routeRiskMode == "quantile" then
        costLines[#costLines+1]={L["已开启全程优先稳健配方"],0.7,0.85,1}
    end
    if s.reserveMode == "safe" and type(s.safePrepTotal) == "number" and s.safePrepTotal > (s.total or 0) then
        local ra = getRA()
        costLines[#costLines+1]={format(L["多备余量采购参考：%s"], (ra and ra.MoneyStr) and ra.MoneyStr(s.safePrepTotal, "copper") or tostring(s.safePrepTotal)),0.7,0.85,1}
    end
    if s.useBagMaterials then costLines[#costLines+1]={L["已计入背包材料"],0.55,0.85,0.6} end
    if (s.np or 0) > 0 then
        costLines[#costLines + 1] = { format(L["含无价材料 %d 种：花费为估算下限"], s.np),
                                      0.95, 0.75, 0.4 }
    end
    local ahState = PD.SnapshotBadgeState(s)
    if ahState == "missing" or ahState == "disabled" then
        costLines[#costLines + 1] = { PD.AuctionatorStatusText(), 0.95, 0.75, 0.4 }
    elseif ahState == "loading" then
        costLines[#costLines + 1] = { L["拍卖行价格读取中…"], 0.7, 0.7, 0.7 }
    elseif ahState == "stale" or ahState == "noprice" then
        costLines[#costLines + 1] = { PD.ScanSnapshotText(true)
            or L["请打开拍卖行完成一次完整扫描，再重新计算路线。"], 0.95, 0.75, 0.4 }
    end
    if recMode and type(s.recoveryTotal) == "number" and s.recoveryTotal > 0 then
        local net = s.netTotal or ((s.total or 0) - s.recoveryTotal)
        local netTxt = format(L["预计回血 %s · 净成本 %s"],
            PD.RecoveryMoney(s.recoveryTotal), PD.RecoveryMoney(net))
        if s.auctionRecoveryEnabled then
            netTxt = netTxt .. format(L["（拍卖行易卖清单/自选回血，扣 %d%% 手续费）"], s.recoveryFeePercent or 5)
        else
            netTxt = netTxt .. L["（仅按卖店回血计）"]
        end
        costLines[#costLines + 1] = { netTxt, 0.55, 0.85, 0.6 }
        if (s.recoveryMissing or 0) > 0 then
            costLines[#costLines + 1] = { format(L["其中 %d 种产物尚未计入回血；请打开拍卖行完成一次完整扫描后重新计算。"], s.recoveryMissing),
                                          0.95, 0.75, 0.4 }
        end
    end
    if recMode and (tonumber(s.recoveryBudgetCopper) or 0) > 0 then
        local bVal = tonumber(s.recoveryBudgetCopper) or 0
        if s.recoveryBudgetFallback and type(s.recoveryBudgetMinCopper) == "number" then
            local short = tonumber(s.recoveryBudgetShortfallCopper) or math.max(0, s.recoveryBudgetMinCopper - bVal)
            costLines[#costLines + 1] = {
                format(L["预算不足：预算 %s < 最低启动资金 %s（还差 %s），已回退为最低花费路线"],
                    PD.RecoveryMoney(bVal), PD.RecoveryMoney(s.recoveryBudgetMinCopper), PD.RecoveryMoney(short)),
                0.98, 0.52, 0.38,
            }
        elseif s.recoveryBudgetStatus == "constrained" then
            costLines[#costLines + 1] = {
                format(L["已按预算上限 %s 优化回血路线"], PD.RecoveryMoney(bVal)),
                0.55, 0.85, 0.6,
            }
        end
        if not s.recoveryBudgetFallback and s.reserveMode == "safe"
            and type(s.safePrepTotal) == "number" and s.safePrepTotal > bVal then
            costLines[#costLines + 1] = {
                format(L["多备余量防脸黑参考（%s）略高于预算，可切为「基础用量」严控现金"], PD.RecoveryMoney(s.safePrepTotal)),
                0.95, 0.78, 0.42,
            }
        end
    end
    if s.auctionDepthComplete==false then
        costLines[#costLines+1]={L["单价按方案估算，未用逐档行情"],0.7,0.7,0.7}
    end
    if s.planVersion == 2 then
        if s.completeCost == false then costLines[#costLines + 1] = { L["请打开拍卖行完成一次完整扫描，并在购物清单核对材料和图纸费用后开始追踪。"], 0.95, 0.75, 0.4 } end
    end
    tiles.target.label:SetText(L["目标等级"])
    tiles.target.val:SetText(v >= 300 and L["全程"] or tostring(v))
    tiles.target.val:SetTextColor(Unpack(C_WHITE))
    TipOn(tiles.target, { { L["每专业独立记忆；默认全程（300）。点击修改"], 0.7, 0.7, 0.7 } })
    local engG = getGates()
    if engG and engG.HasSpecializations and engG.HasSpecializations(PD.cur) then
        local st = PD.GetProfSpecDisplay(PD.cur)
        tiles.spec.__use = true
        tiles.spec.label:SetText(L["专精"])
        tiles.spec.val:SetText(st.shortLabel or L["不指定"])
        tiles.spec.val:SetTextColor(Unpack(C_WHITE))
        tiles.spec:SetScript("OnClick", function()
            PD.ShowSpecChoiceMenu(tiles.spec, PD.cur)
            playSoundSafe(1)
        end)
        local specTip = { { L["点击指定专业专精；不指定时使用角色已学会的专精配方"], 0.7, 0.7, 0.7 } }
        if st.isSet and st.fullLabel and st.fullLabel ~= st.shortLabel then
            specTip[#specTip + 1] = { format(L["已选专精计划：%s。"], st.fullLabel), 0.92, 0.86, 0.62 }
        end
        if st.actualConflict then
            specTip[#specTip + 1] = { L["当前已学专精存在冲突，需先重置其中一支。"], 0.88, 0.42, 0.38 }
        elseif not st.actualLabel and st.anyUnknown then
            specTip[#specTip + 1] = { L["角色专精状态尚未读取，请登录角色并打开对应专业面板后重试。"], 0.95, 0.75, 0.4 }
        elseif not st.isSet and st.actualLabel then
            specTip[#specTip + 1] = { format(L["当前已学专精：%s。"], st.actualLabel), 0.8, 0.9, 0.7 }
        elseif st.planMismatch and st.actualLabel then
            specTip[#specTip + 1] = { format(L["已学专精与计划不一致：已学%s。"], st.actualLabel), 0.88, 0.42, 0.38 }
        end
        TipOn(tiles.spec, specTip)
        PD.PaintTileBorder(tiles.spec, { 1, 1, 1, 0.10 })
    end
    if scanBlocked then
        tiles.cost.label:SetText(L["拍卖行扫描"])
        tiles.cost.val:SetText(L["请扫描拍卖行"])
        tiles.cost.val:SetTextColor(0.95,0.45,0.4)
    end
    local snapBadge, br, bg, bb = PD.SnapshotBadgeText(s)
    PD.SetBadge(snapBadge, br, bg, bb)
    local atxt
    if s.notCalculated then
        atxt = L["尚未计算升级路线，点击「开始计算」生成。"]
    elseif s.referenceOnly then
        atxt=PD.PlanStatusText(s)
    elseif s.planVersion == 2 then
        atxt = PD.PlanStatusText(s)
    elseif s.priced and snapDays then
        atxt = PD.MarketLineText(nil, snapDays)
    elseif s.priced and snapSec then
        atxt = PD.MarketLineText(snapSec)
    elseif s.priced then
        atxt = scanNotice or L["请扫描拍卖行"]
    end
    local detailText=atxt or scanNotice or PD.AuctionatorStatusText()
    local details = { { detailText, 0.7, 0.7, 0.7 } }
    if not s.referenceOnly and (snapSec or snapDays) then
        local market = snapSec and PD.MarketLineText(snapSec) or PD.MarketLineText(nil, snapDays)
        if market ~= detailText then details[#details + 1] = { market, 0.7, 0.7, 0.7 } end
    end
    local scanExtra = PD.ScanSnapshotText(true)
    if scanExtra and scanExtra ~= detailText then
        details[#details+1]={scanExtra,0.95,0.75,0.4}
    end
    local progress = PD.PlanProgressText(s)
    if progress then details[#details + 1] = { progress, 0.7, 0.7, 0.7 } end
    local cached = PD.PlanCacheText(s)
    if cached and cached~=detailText and cached~=scanNotice then details[#details + 1] = { cached, 0.95, 0.75, 0.4 } end
    if s.budgetLimited then details[#details + 1] = { L["已完成本轮计算，当前结果尚未证明最优。"], 0.95, 0.75, 0.4 } end
    if s.quotesRefreshed then details[#details + 1] = { L["数量或费率已更新，本轮数字已按最新价格重算。"], 0.7, 0.7, 0.7 } end
    for _, ln in ipairs(details) do costLines[#costLines + 1] = ln end
    if PD.autoPage == "log" and s.status ~= "recalculate_required" then
        local cost, madeCasts, wantCasts = PD.CraftLogCost(PD.cur)
        tiles.cost.label:SetText(L["当前总花费"])
        tiles.cost.val:SetText(cost ~= nil and PD.RecoveryMoney(cost) or L["请核对价格"])
        tiles.cost.val:SetTextColor(Unpack(madeCasts > 0 and C_GOLD or C_GREY))
        costLines = {
            { format(L["按实际制作次数计：%d 次（计划 %d 次）"], madeCasts, wantCasts) },
            { L["单价取自执行方案的采购成本，自制材料不重复计费"], 0.7, 0.7, 0.7 },
        }
        if cost == nil then costLines[#costLines + 1] = { L["请核对制作记录中的费用"], 0.95, 0.75, 0.4 } end
        PD.SetBadge(L["按方案单价估算"], 0.7, 0.7, 0.7)
    elseif recMode and PD.autoPage == "recovery" and s.status ~= "recalculate_required" then
        local rec = tonumber(s.recoveryTotal) or 0
        tiles.cost.label:SetText(L["预计总回血"])
        tiles.cost.val:SetText(PD.RecoveryMoney(rec))
        tiles.cost.val:SetTextColor(Unpack(rec > 0 and { 0.49, 0.82, 0.63 } or C_GREY))
        costLines = {
            { L["按当前方案的产物售价估算，未扣拍卖行手续费以外的损耗"], 0.7, 0.7, 0.7 },
        }
        if (s.recoveryMissing or 0) > 0 then
            costLines[#costLines + 1] = { format(L["其中 %d 种产物尚未计入回血；请打开拍卖行完成一次完整扫描后重新计算。"], s.recoveryMissing),
                                          0.95, 0.75, 0.4 }
        end
        PD.SetBadge(L["按快照售价估算"], 0.7, 0.7, 0.7)
    end
    if recMode and PD.autoPage ~= "log" and s.recoveryEstimated then
        costLines[#costLines + 1] = { L["回血暂按历史数据估算；重新计算可更新。"], 0.95, 0.75, 0.4 }
    end
    if PD.ScanModeAdvice() then
        costLines[#costLines+1]={PD.AHReplicateFix(),0.7,0.7,0.7}
    end
    tiles.cost:SetScript("OnEnter", nil)
    tiles.cost:SetScript("OnLeave", nil)
    if fixedOnly or isMiningSmelt then tiles.scheme.__use = false end
    local n = 0
    for _, k in ipairs(PD.chipOrder) do
        if tiles[k].__use then n = n + 1 end
    end
    PD.PlaceCards(n > 0 and n or 1)
    if recMode and PD.autoPage ~= "log" and type(s.recoveryTotal) == "number" and s.recoveryTotal > 0 then
        local recNet = s.netTotal or ((s.total or 0) - s.recoveryTotal)
        local netTxt
        if recNet < 0 then
            netTxt = format(L["净赚 %s"], PD.MoneyBrief(-recNet))
        else
            netTxt = format(L["净成本 %s"], PD.MoneyBrief(recNet))
        end
        if PD.autoPage == "recovery" then
            PD.SetSub(format(L["成本 %s · %s"], PD.MoneyBrief(s.total or 0), netTxt))
        else
            PD.SetSub(format(L["回血 %s · %s"], PD.MoneyBrief(s.recoveryTotal), netTxt))
        end
    else
        PD.SetSub(nil)
    end
    return PD.LV_TILE_H + 8
end

function PD.Layout(toolH)
    local top = PD.BodyTop() + (toolH or 0)
    local bot = PD.BODY_BOT
    PD.scroll:ClearAllPoints()
    PD.scroll:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X, -top)
    PD.scroll:SetPoint("BOTTOMRIGHT", PD.page, "BOTTOMRIGHT", -PD.CARD_INSET, bot)
    PD.listCard:ClearAllPoints()
    PD.listCard:SetPoint("TOPLEFT", PD.page, "TOPLEFT",
                         PD.RIGHT_X - PD.LIST_PAD, -PD.CARD_TOP)
    PD.listCard:SetPoint("BOTTOMRIGHT", PD.page, "BOTTOMRIGHT",
                         -PD.CARD_INSET, PD.CARD_INSET)
    PD.listCard:Show()
    local splitW
    if PD.lvSplit then splitW = PD.splitLW or PD.COL_LW
    elseif PD.gridSplit then splitW = PD.GRID_LW end
    if splitW and not PD.hideDivider then
        local gut = PD.lvSplit and PD.OV_GUT or PD.COL_GAP
        local mx = PD.RIGHT_X + PD.GRID_X + splitW + gut / 2
        PD.divider:ClearAllPoints()
        PD.divider:SetPoint("TOPLEFT", PD.page, "TOPLEFT", mx, -top)
        PD.divider:SetPoint("BOTTOMLEFT", PD.page, "BOTTOMLEFT", mx, bot)
        PD.divider:Show()
    else
        PD.divider:Hide()
    end
    if PD.sideScroll then
        if PD.sideFixed and splitW then
            local gut = PD.lvSplit and PD.OV_GUT or PD.COL_GAP
            local sideOffX = PD.GRID_X + splitW + math.floor(gut / 2)
            PD.__sideOffX = sideOffX
            PD.sideScroll:ClearAllPoints()
            PD.sideScroll:SetPoint("TOPLEFT", PD.page, "TOPLEFT", PD.RIGHT_X + sideOffX, -top)
            PD.sideScroll:SetPoint("BOTTOMRIGHT", PD.page, "BOTTOMRIGHT", -PD.CARD_INSET, bot)
            if PD.side then
                PD.side:SetWidth(math.max(100, PD.RIGHT_W - sideOffX))
            end
        else
            PD.__sideOffX = 0
            PD.sideScroll:Hide()
            if PD.sideTrack then PD.sideTrack:Hide() end
        end
    end
end

PD.SWEEP_AT = { 0.5, 1.5, 4, 9 }

function PD.SweepNames()
    if PD.sweeping or not PD.notReady then return end
    PD.sweeping = true
    local got = false
    local hb = getHostBridge()
    for _, id in ipairs(PD.notReady) do
        local _, ok = hb and hb.ItemName and hb.ItemName(id)
        if ok then got = true; break end
    end
    PD.notReady = nil
    if got then
        PD.RequestRender()
    end
    PD.sweeping = false
end

function PD.ScheduleSweep()
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    for _, t in ipairs(PD.SWEEP_AT) do
        C_Timer.After(t, function() PD.SweepNames() end)
    end
end

local C_ALLIANCE = { 0.40, 0.80, 0.94 }
local C_HORDE = { 1.00, 0.30, 0.25 }

function PD.RowsComprOverview(rows)
    local ds = getDS()
    local comp = ds and ds.Comprehension and ds.Comprehension()
    local tiers = comp and comp.tiers
    PushGap(rows, 4, 1)
    if tiers and #tiers > 0 then
        PushHead(rows, L["提升技能"], 1)
        PD.PushWideCard(rows, { flat = true,
            tx = L["不同卷轴的理解技能要求各不相同；未公布的门槛显示为“—”。"] })
        PushGap(rows, 6, 1)
        local list = {}
        for _, t in ipairs(tiers) do
            local sc = t.scrollItemIDs or t.unc or {}
            local tName = (t.tierKey and ds and ds.RawText and ds.RawText("comprehension_tier", t.tierKey))
                or t.tier or (sc[1] and PD.ItemName(sc[1])) or L["未翻译的卷轴"]
            list[#list + 1] = {
                name = tName,
                icon = sc[1],
                it = sc[1] and { sc[1] } or nil,
                tx = format("%s %s · %s %s", L["可破译于"], tostring(t.reqSkill or t.req or "—"),
                    L["变灰于"], tostring(t.greySkill or t.gray or "—")),
            }
        end
        PD.PushCardRow(rows, list)
        PushGap(rows, PD.OV_GUT, 1)
    end
    local bundle = comp and comp.bundle
    local drops = bundle and bundle.drops
    if drops and #drops > 0 then
        local title = L["「一捆卷轴」开出率"]
        if type(bundle.sampleCount) == "number" then
            title = title .. " · " .. format(L["样本数：%d"], bundle.sampleCount)
        end
        PushHead(rows, title, 1)
        local list = {}
        for _, b in ipairs(drops) do
            local iid = b.itemID or b[1]
            local pct = b.ratePct or b[2]
            if iid then
                list[#list + 1] = {
                    name = PD.ItemName(iid),
                    icon = iid,
                    it = { iid },
                    right = type(pct) == "number" and format("%g%%", pct) or "—",
                }
            end
        end
        PD.PushCardRow(rows, list)
        PushGap(rows, PD.OV_GUT, 1)
    end
end

local RACE_SLUG = {
    gnome = "侏儒", goblin = "地精", dwarf = "矮人", nightelf = "暗夜精灵",
    tauren = "牛头人", orc = "兽人", undead = "亡灵", troll = "巨魔",
    human = "人类", draenei = "德莱尼", bloodelf = "血精灵",
    worgen = "狼人", pandaren = "熊猫人",
}

function PD.RacialName(rc)
    local id = tostring(rc and (rc.key or rc[1]) or "")
    local slug = id:match("^racial%s*%-%s*(.-)%s*%-")
    if not slug then return nil end
    local cn = RACE_SLUG[slug:gsub("%-", "")]
    if not cn then return nil end
    local pro = profEntryOf(PD.cur)
    local pn = pro and pro.name or nil
    if type(pn) == "string" and pn ~= "" then return format("%s · %s", L[cn], pn) end
    return L[cn]
end

function PD.PerkTagText(pk)
    local ds = getDS()
    local note = pk.perkKey and ds and ds.RawText and ds.RawText("perk", pk.perkKey, "note")
    if type(note) == "string" and note ~= "" then return note end
    return pk.traitNodeID and ("Node #" .. tostring(pk.traitNodeID)) or nil
end

function PD.PerkTipLines(pk, lvs, cur)
    local tt = getTT()
    return tt and tt.PerkTipLines and tt.PerkTipLines(pk, lvs, cur) or nil
end

function PD.PushCardRow(rows, list, cols, colw)
    local cols = cols or PD.PC_COLS
    local W = colw or math.floor((PD.GRID_W - (cols - 1) * PD.PC_GAP) / cols)
    local i = 1
    while i <= #list do
        local h = 60
        for k = 0, cols - 1 do
            local d = list[i + k]
            if d then
                local hd = PD.PCHeight(d, W)
                if hd > h then h = hd end
            end
        end
        for k = 0, cols - 1 do
            local d = list[i + k]
            if d then
                rows[#rows + 1] = { kind = "pcard", col = k + 1, h = h, pc = d,
                                    noHover = true, noSpan = true,
                                    cols = cols, colw = W }
            end
        end
        i = i + cols
    end
end

function PD.PushWideCard(rows, d)
    local w = PD.GRID_W - PD.SEC_IN
    rows[#rows + 1] = { kind = "pcard", col = 1, span = true, h = PD.PCHeight(d, w),
                        pc = d, noHover = true }
end

function PD.PushPerkCards(rows, slug)
    PD.perkLv = PD.perkLv or {}
    local ds = getDS()
    local perks = ds and ds.LegacyPerks and ds.LegacyPerks() or {}
    local keys, seen = {}, {}
    local meta = ds and ds.Profession and ds.Profession(slug)
    if meta and type(meta.perkKeys) == "table" then
        for _, k in ipairs(meta.perkKeys) do
            if type(k) == "string" and k ~= "" and not seen[k] then
                seen[k] = true
                keys[#keys + 1] = k
            end
        end
    end
    local extra = {}
    for k, pk in pairs(perks) do
        if not seen[k] and type(pk) == "table" and type(pk.professions) == "table" then
            for _, ps in ipairs(pk.professions) do
                if ps == slug then
                    seen[k] = true
                    extra[#extra + 1] = k
                    break
                end
            end
        end
    end
    table.sort(extra, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(extra) do
        keys[#keys + 1] = k
    end
    local list = {}
    for _, pid in ipairs(keys) do
        local pk = perks[pid]
        if pk then
            local maxLv = tonumber(pk.maxRank) or 1
            if maxLv < 1 then maxLv = 1 end
            local entry = ds and ds.TextEntry and ds.TextEntry("perk", pid)
            local lvs = (type(entry) == "table" and entry.ranks) or {}
            local cur = PD.perkLv[pid]
            if type(cur) ~= "number" or cur < 1 or cur > maxLv then cur = maxLv end
            PD.perkLv[pid] = cur
            local pName = (ds and ds.PerkText and ds.PerkText(pid, "name")) or pid
            local desc = (ds and ds.RawText and (ds.RawText("perk", pid, "description") or ds.RawText("perk", pid, "desc"))) or ""
            list[#list + 1] = {
                key = pid,
                name = pName,
                icon = pk.icon,
                iconIsFileID = type(pk.icon) == "number" or (type(pk.icon) == "string" and pk.icon:match("^%d+$") ~= nil),
                right = format(L["满级 %s"], tostring(maxLv)),
                maxLv = maxLv,
                lv = cur,
                tx = lvs[cur] or desc,
                tags = PD.PerkTagText(pk),
                tipLines = PD.PerkTipLines(pk, lvs, cur),
                lvText = function(v) return lvs[v] or desc end,
            }
        end
    end
    PD.PushCardRow(rows, list)
end

function PD.CampTipLines(c)
    local tt = getTT()
    return tt and tt.CampTipLines and tt.CampTipLines(c) or nil
end

function PD.CampTagText(c)
    local meta = {}
    local repName = c.replacesCampKey and campNameByKey(c.replacesCampKey)
    local exName = c.exclusiveSpellID and SpellName(c.exclusiveSpellID)
    if type(repName) == "string" and repName ~= "" then meta[#meta + 1] = L["取代"] .. " " .. repName end
    if type(exName) == "string" and exName ~= "" then meta[#meta + 1] = L["互斥"] .. " " .. exName end
    if c.campfireCapacity and tostring(c.campfireCapacity) ~= "" then
        meta[#meta + 1] = L["容量"] .. " " .. tostring(c.campfireCapacity)
    end
    if c.formulaItemIDs and c.formulaItemIDs[1] then
        meta[#meta + 1] = format(L["图纸：%s"], PD.ItemName(c.formulaItemIDs[1]))
    end
    local lines = {}
    if #meta > 0 then lines[#lines + 1] = table.concat(meta, " · ") end
    local stKey = c.stationKey
    if type(stKey) == "string" and stKey ~= "" and not CAMP_STATION_EXCLUDED[stKey] then
        local stCnt = PD.CountRecipesByStation(c.profession, stKey)
        if stCnt > 0 then
            lines[#lines + 1] = "|cff73d9ff" .. format(L["需要此设施：%d 配方（点击筛选）"], stCnt) .. "|r"
        end
    end
    if #lines == 0 then return nil end
    return table.concat(lines, "\n")
end

function PD.PushCampCards(rows, slug)
    local ds = getDS()
    local camps = (ds and ds.CampObjectsByProfession and ds.CampObjectsByProfession(slug)) or {}
    local list = {}
    for _, c in ipairs(camps) do
        local nm = campNameOf(c)
        local card = PD.GuideReference({
            kind = c.itemID and "item" or "spell",
            id = c.itemID or c.spellID,
            name = nm,
            url = c.wowheadURL,
        }) or {}
        card.name = nm
        local hasCampIcon = c.icon ~= nil and c.icon ~= ""
        card.icon = (hasCampIcon and c.icon) or c.itemID or card.icon
        card.iconIsFileID = hasCampIcon and (type(c.icon) == "number" or (type(c.icon) == "string" and c.icon:match("^%d+$") ~= nil))
        card.right = ((type(c.tier) == "number" and c.tier > 0) and (format(L["档位 %d"], c.tier) .. " · ") or "") .. format(L["技能 %d"], c.reqSkill or 0)
        local campBuff = ds and c.campKey and ds.RawText and (ds.RawText("camp", c.campKey, "buff") or ds.RawText("camp", c.campKey, "effect"))
        local campDesc = ds and c.campKey and ds.RawText and (ds.RawText("camp", c.campKey, "description") or ds.RawText("camp", c.campKey, "desc"))
        card.tx = (type(campBuff) == "string" and campBuff ~= "" and campBuff) or campDesc or ""
        card.tags = PD.CampTagText(c)
        card.tipLines = PD.CampTipLines(c)
        local stKey = c.stationKey
        if type(stKey) == "string" and stKey ~= "" and not CAMP_STATION_EXCLUDED[stKey] then
            local stCnt = PD.CountRecipesByStation(slug, stKey)
            if stCnt > 0 then
                local origUrl = c.wowheadURL
                card.act = function()
                    if IsShiftKeyDown and IsShiftKeyDown() and origUrl then
                        PD.ShowGuideSource(origUrl)
                        return
                    end
                    PD.FilterByCampStation(slug, stKey)
                end
            end
        end
        list[#list + 1] = card
    end
    PD.PushCardRow(rows, list)
end

function PD.PushCampNavCards()
end

function PD.ShowGuideSource(url)
    if type(url) ~= "string" or not url:match("^https://www%.wowhead%.com/forever/") then return false end
    if not StaticPopupDialogs or not StaticPopup_Show then return false end
    StaticPopupDialogs.DF_PROF_GUIDE_SOURCE = StaticPopupDialogs.DF_PROF_GUIDE_SOURCE or {
        text = L["Wowhead 资料来源 · Ctrl+C 复制链接"],
        button1 = L["关闭"], hasEditBox = true, editBoxWidth = 420,
        timeout = 0, whileDead = true, hideOnEscape = true,
        OnShow = function(self, data)
            local edit = self.editBox or self.EditBox
            if edit then
                edit:SetText(data or self.data or "")
                edit:SetFocus()
                edit:HighlightText()
            end
        end,
        EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
    }
    StaticPopup_Show("DF_PROF_GUIDE_SOURCE", nil, nil, url)
    return true
end

function PD.GuideReference(ref)
    if type(ref) ~= "table" then return nil end
    local id = tonumber(ref.id)
    local kind = ref.kind
    local kinds = { item=true, spell=true, quest=true, npc=true, skill=true,
                    zone=true, faction=true, object=true, currency=true }
    if not kinds[kind] or not id or id <= 0 or id ~= math.floor(id) then return nil end
    local name = type(ref.name) == "string" and ref.name ~= "" and ref.name or kind .. " #" .. id
    local url = ref.url or "https://www.wowhead.com/forever/" .. kind .. "=" .. id
    return {
        name = name, right = "#" .. id,
        icon = kind == "item" and id or nil,
        it = kind == "item" and { id } or nil,
        spell = kind == "spell" and id or nil,
        tags = L["点击查看来源链接"],
        tipLines = { { name, 1, 0.82, 0 }, { kind .. " #" .. id }, { L["点击查看来源链接"] } },
        act = function() PD.ShowGuideSource(url) end,
    }
end

function PD.PushGuideTopics(rows, p)
    for _, topic in ipairs(p.guideTopics or {}) do
        PushHead(rows, topic.title or L["专业指南"], 1)
        local text, references, seen = {}, {}, {}
        local function reference(ref)
            local card = PD.GuideReference(ref)
            local key = card and ref.kind .. ":" .. tostring(ref.id)
            if key and not seen[key] then
                references[#references + 1] = card
                seen[key] = true
            end
        end
        for _, fact in ipairs(topic.facts or {}) do
            local values = {}
            if fact.value ~= nil and tostring(fact.value) ~= "" then values[#values + 1] = tostring(fact.value) end
            for _, ref in ipairs(fact.entities or {}) do
                local card = PD.GuideReference(ref)
                if card then values[#values + 1] = card.name end
                reference(ref)
            end
            if #values > 0 then
                local label = type(fact.label) == "string" and fact.label ~= "" and fact.label .. ": " or ""
                text[#text + 1] = label .. table.concat(values, " · ")
            end
        end
        for _, note in ipairs(topic.notes or {}) do
            if type(note) == "string" and note ~= "" then text[#text + 1] = note end
        end
        local url = topic.sourceURL
        PD.PushWideCard(rows, {
            flat = true, tx = table.concat(text, "\n"),
            tags = url and L["点击查看来源链接"] or nil,
            tipLines = url and { { L["点击查看来源链接"] }, { url } } or nil,
            act = url and function() PD.ShowGuideSource(url) end or nil,
        })
        for _, ref in ipairs(topic.references or {}) do reference(ref) end
        PD.PushCardRow(rows, references)
        PushGap(rows, PD.OV_GUT, 1)
    end
    local ds = getDS()
    local cert = ds and ds.Certification and ds.Certification(PD.cur)
    if type(cert) == "table" and cert.itemID then
        PushHead(rows, L["专业认证"], 1)
        local cname = PD.ItemName(cert.itemID)
        local card = PD.GuideReference({ kind = "item", id = cert.itemID, name = cname })
        if card then
            local hasCertIcon = cert.icon ~= nil and cert.icon ~= ""
            card.icon = (hasCertIcon and cert.icon) or cert.itemID
            card.iconIsFileID = hasCertIcon and (type(cert.icon) == "number" or (type(cert.icon) == "string" and cert.icon:match("^%d+$") ~= nil))
            local text = {}
            if cert.reqSkill then text[#text + 1] = format(L["技能要求：%s"], tostring(cert.reqSkill)) end
            local title = ds.RawText and ds.RawText("certification", PD.cur, "title")
            if title and title ~= "" then text[#text + 1] = format(L["解锁称号：%s"], tostring(title)) end
            card.tx = table.concat(text, "\n")
            PD.PushWideCard(rows, card)
        end
        PushGap(rows, PD.OV_GUT, 1)
    end
    if p and p.unknowns and #p.unknowns > 0 then
        PushHead(rows, L["尚缺资料"], 1)
        PD.PushWideCard(rows, { flat=true, tx=table.concat(p.unknowns, "\n") })
        PushGap(rows, PD.OV_GUT, 1)
    end
end

function PD.PushStepCards(rows, p)
    local list = {}
    for i, st in ipairs(p.steps or {}) do
        list[#list + 1] = {
            idx = i,
            name = st[1] or "",
            tx = st[2] or "",
            tipLines = { { st[1] or "", 1, 0.82, 0 }, { st[2] or "", 0.85, 0.85, 0.85 } },
        }
    end
    PD.PushCardRow(rows, list)
end

function PD.PushRacialCards(rows, p)
    local list = {}
    for _, rc in ipairs(p.racials or {}) do
        local nm = PD.RacialName(rc)
        list[#list + 1] = {
            name = nm or L["种族相关"],
            icon = rc[1],
            right = L["种族"],
            tx = rc[3] or "",
            tipLines = { { nm or L["种族相关"], 1, 0.82, 0 }, { rc[3] or "" } },
        }
    end
    PD.PushCardRow(rows, list)
end

function PD.RowsOverview(rows)
    local ds = getDS()
    local p = profEntryOf(PD.cur)
    if not p then return end
    PD.pcSpanAll = true
    if PD.cur == "comprehension" then
        PD.RowsComprOverview(rows)
    else
        PushGap(rows, 4, 1)

        local meta = ds and ds.Profession and ds.Profession(PD.cur)
        local hasPerks = meta and meta.perkKeys and #meta.perkKeys > 0
        if not hasPerks and ds and ds.LegacyPerks then
            for _, pk in pairs(ds.LegacyPerks()) do
                if type(pk) == "table" and type(pk.professions) == "table" then
                    for _, ps in ipairs(pk.professions) do
                        if ps == PD.cur then hasPerks = true; break end
                    end
                end
                if hasPerks then break end
            end
        end
        if hasPerks then
            PushHead(rows, L["传承"], 1)
            PD.PushPerkCards(rows, PD.cur)
            PushGap(rows, PD.OV_GUT, 1)
        end

        local camps = ds and ds.CampObjectsByProfession and ds.CampObjectsByProfession(PD.cur)
        if type(camps) == "table" and #camps > 0 then
            PushHead(rows, L["营地"], 1)
            PD.PushCampCards(rows, PD.cur)
            PushGap(rows, PD.OV_GUT, 1)
        end
    end
    PD.PushGuideTopics(rows, p)

    local secN = 0
    for _, sp in ipairs(rows) do
        if sp.kind == "head" and not sp.noSec then
            secN = secN + 1
            sp.sec = secN
        elseif sp.kind ~= "gap" then
            sp.sec = secN
        end
    end
    PD.secCount = secN
end

function PD.SyncSubTab(slug)
    PD.subTabSlug = slug
    if not slug or not PD.HasOverviewSubtabs(slug) then
        PD.subTab = "doc"
        return
    end
    local db = ProfDB()
    local mem = type(db.subTab) == "table" and db.subTab[slug] or nil
    if mem == "mgr" and PD.HasCooldownRecipes(slug) then
        PD.subTab = "mgr"
        return
    end
    if type(db.subTab) == "table" and db.subTab[slug] == "watch" then
        db.subTab[slug] = "doc"
    end
    PD.subTab = "doc"
end

function PD.SetSubTab(key)
    if key ~= "doc" and key ~= "mgr" then return end
    if key == "mgr" and not PD.HasCooldownRecipes(PD.cur) then return end
    if PD.subTab == key then return end
    PD.subTab = key
    local db = ProfDB()
    if type(db.subTab) ~= "table" then db.subTab = {} end
    if PD.cur and PD.cur ~= "__index" then db.subTab[PD.cur] = key end
    PD.RequestRender(true)
    playSoundSafe(1)
end

function PD.RowsWatchMgr(rows)
    PushGap(rows, 4, 1)
    local W = getCDWatch()
    if not (type(W) == "table" and type(W.Manage) == "function") then
        PushHead(rows, L["冷却管理"], 1)
        PushText(rows, L["专业冷却模块尚未就绪"], 14, C_GREY, 1)
        return
    end
    local list = W.Manage(PD.cur)
    if #list == 0 then
        PushHead(rows, L["冷却管理"], 1)
        PushText(rows, L["还没有扫描到带冷却的配方"], 14, C_GREY, 1)
        PushText(rows, L["打开这个页面会自动扫描当前角色的冷却配方。"], 14, C_GREY, 1)
        return
    end
    local todo = 0
    for i = 1, #list do
        if list[i].todo then todo = todo + 1 end
    end
    PushHead(rows, L["冷却管理"], 1, nil,
             format(L["共 %d 项 · 地图待办 %d 项 · 冷却就绪时在左侧地图待办提醒"], #list, todo), 112)
    local cards = {}
    for i = 1, #list do
        local it = list[i]
        local spell = it.spell
        local wantTodo = not it.todo
        local charRows = (type(it.rows) == "table" and #it.rows > 0) and it.rows or {
            { name = L["暂无已学角色"], text = "", empty = true },
        }
        cards[#cards + 1] = {
            icon = it.item,
            it = it.item and { it.item } or nil,
            spell = spell,
            name = it.name,
            rows = charRows,
            headerBtn = {
                text = it.todo and L["待办中"] or L["加入待办"],
                on = it.todo == true,
                tip = it.todo
                    and L["已加入左侧地图待办：本账号任意已学角色冷却就绪时自动提醒。点击关闭。"]
                    or L["点击加入左侧地图待办：本账号任意已学角色冷却就绪时自动提醒。"],
                act = function()
                    local cw = getCDWatch()
                    if cw and cw.SetTodo then cw.SetTodo(spell, wantTodo) end
                end,
            },
        }
    end
    PD.PushCardRow(rows, cards, 3)
end

local function MapIDAlive(mapID)
    if not mapID then return false end
    if not (C_Map and C_Map.GetMapInfo) then return true end
    local ok, mi = pcall(C_Map.GetMapInfo, mapID)
    return ok and mi ~= nil
end

local function RestoreMainFrameStrata()
    PD.__mapGuard = nil
    local hb = getBridge()
    local mf = hb and hb.MainFrame and hb.MainFrame() or nil
    if mf and PD.__mapYieldStrata then
        local prev = PD.__mapYieldStrata
        PD.__mapYieldStrata = nil
        if mf.SetFrameStrata then pcall(mf.SetFrameStrata, mf, prev) end
    end
end

local function YieldMainFrameForWorldMap()
    local hb = getBridge()
    local mf = hb and hb.MainFrame and hb.MainFrame() or nil
    if not (mf and mf.IsShown and mf:IsShown() and mf.GetFrameStrata and mf.SetFrameStrata) then return end
    local cur = mf:GetFrameStrata()
    if cur == "HIGH" or cur == "DIALOG" or cur == "FULLSCREEN" or cur == "FULLSCREEN_DIALOG" or cur == "MEDIUM" then
        if not PD.__mapYieldStrata then PD.__mapYieldStrata = cur end
        pcall(mf.SetFrameStrata, mf, "LOW")
        if WorldMapFrame and WorldMapFrame.HookScript and not PD.__mapYieldHooked then
            PD.__mapYieldHooked = true
            pcall(WorldMapFrame.HookScript, WorldMapFrame, "OnHide", function() RestoreMainFrameStrata() end)
        end
        if mf.HookScript and not mf.__dfProfMapYieldHide then
            mf.__dfProfMapYieldHide = true
            pcall(mf.HookScript, mf, "OnHide", function() RestoreMainFrameStrata() end)
        end
    end
end

local function FocusOpenMapView(mapID, x, y)
    local api = _G.OpenMapAPI
    if not (type(api) == "table" and type(api.IsStitched) == "function"
        and type(api.WorldFromMap) == "function" and type(api.ShowWorld) == "function") then
        return false
    end
    local okS, stitched = pcall(api.IsStitched)
    if not (okS and stitched) then return false end
    local nx = (type(x) == "number" and x >= 0 and x <= 100) and (x / 100) or 0.5
    local ny = (type(y) == "number" and y >= 0 and y <= 100) and (y / 100) or 0.5
    local okUV, u, v = pcall(api.WorldFromMap, mapID, nx, ny)
    if not (okUV and type(u) == "number" and type(v) == "number") then
        return false
    end
    local zoom
    local om = _G.OpenMap
    local mod = type(om) == "table" and type(om.GetModule) == "function" and om:GetModule("worldmap") or nil
    if type(mod) == "table" and type(mod.FitZoom) == "function" then
        local okZ, fz = pcall(mod.FitZoom, mapID)
        if okZ and type(fz) == "number" and fz > 0 then zoom = fz end
    end
    local okShow, moved = pcall(api.ShowWorld, u, v, zoom)
    return okShow and moved and true or false
end

local function OpenBlizzWorldMap(mapID)
    if C_Map and C_Map.OpenWorldMap then
        pcall(C_Map.OpenWorldMap, mapID)
    elseif OpenWorldMap then
        pcall(OpenWorldMap, mapID)
    elseif WorldMapFrame and WorldMapFrame.SetMapID then
        if WorldMapFrame.Show then pcall(WorldMapFrame.Show, WorldMapFrame) end
        pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
    end
end

local function EnsureMapGuardHook()
    if PD.__mapGuardHooked or not (WorldMapFrame and type(hooksecurefunc) == "function") then return end
    PD.__mapGuardHooked = true
    pcall(hooksecurefunc, WorldMapFrame, "SetMapID", function(_, newID)
        local g = PD.__mapGuard
        if not g then return end
        local now = type(GetTime) == "function" and GetTime() or 0
        if now > g.untilT then
            PD.__mapGuard = nil
            return
        end
        if newID == g.mapID then return end
        PD.__mapGuard = nil
        if C_Timer and C_Timer.After then
            local targetID, tx, ty, seq = g.mapID, g.x, g.y, g.seq
            C_Timer.After(0, function()
                if seq ~= PD.__mapOpenSeq then return end
                if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
                if not (WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()) then return end
                if WorldMapFrame.GetMapID and WorldMapFrame:GetMapID() ~= targetID then
                    OpenBlizzWorldMap(targetID)
                end
                C_Timer.After(0, function()
                    if seq ~= PD.__mapOpenSeq then return end
                    if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown() then
                        FocusOpenMapView(targetID, tx, ty)
                    end
                end)
            end)
        end
    end)
    if WorldMapFrame.HookScript and not PD.__mapYieldHooked then
        PD.__mapYieldHooked = true
        pcall(WorldMapFrame.HookScript, WorldMapFrame, "OnHide", function() RestoreMainFrameStrata() end)
    end
end

function PD.OpenMapID(mapID, x, y)
    if not mapID then return end
    local wasShown = WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown() or false
    PD.__mapOpenSeq = (PD.__mapOpenSeq or 0) + 1
    local seq = PD.__mapOpenSeq
    if not wasShown then
        EnsureMapGuardHook()
        local now = type(GetTime) == "function" and GetTime() or 0
        PD.__mapGuard = { mapID = mapID, x = x, y = y, seq = seq, untilT = now + 0.4 }
    else
        PD.__mapGuard = nil
    end
    OpenBlizzWorldMap(mapID)
    YieldMainFrameForWorldMap()
    if wasShown then
        FocusOpenMapView(mapID, x, y)
        return
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0.05, function()
            if seq ~= PD.__mapOpenSeq then return end
            if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
            if not (WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()) then return end
            if WorldMapFrame.GetMapID and WorldMapFrame:GetMapID() == mapID then
                FocusOpenMapView(mapID, x, y)
            end
        end)
        C_Timer.After(0.2, function()
            if seq ~= PD.__mapOpenSeq then return end
            if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
            if not (WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()) then return end
            if WorldMapFrame.GetMapID and WorldMapFrame:GetMapID() ~= mapID then
                PD.__mapGuard = nil
                OpenBlizzWorldMap(mapID)
                C_Timer.After(0, function()
                    if seq ~= PD.__mapOpenSeq then return end
                    if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown() then
                        FocusOpenMapView(mapID, x, y)
                    end
                end)
            end
        end)
    end
end

function PD.MarkMapPoint(mapID, x, y)
    if not MapIDAlive(mapID) then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该位置的地图"], 1, 0.4, 0.4)
        end
        return
    end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D then
        local pt = { uiMapID = mapID, position = _G.CreateVector2D((x or 0) / 100, (y or 0) / 100) }
        pcall(C_Map.SetUserWaypoint, pt)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    PD.OpenMapID(mapID, x, y)
end

function PD.MarkCampPoint(areaID, x, y)
    local ds = getDS()
    local z = areaID and ds and ds.Zone and ds.Zone(areaID)
    local mapID = z and z.uiMapID or nil
    if not MapIDAlive(mapID) then
        mapID = nil
        if areaID and C_Map and C_Map.GetMapInfoFromAreaID then
            local ok, mi = pcall(C_Map.GetMapInfoFromAreaID, areaID)
            mapID = ok and mi and mi.mapID or nil
        end
        if not MapIDAlive(mapID) then mapID = nil end
    end
    PD.MarkMapPoint(mapID, x, y)
end

function PD.MarkVendorLoc(loc)
    if not loc then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["该商人的位置暂未收录"], 1, 0.4, 0.4)
        end
        return
    end
    local ds = getDS()
    local mapID = loc[2]
    if not MapIDAlive(mapID) and loc[1] then
        local z = ds and ds.Zone and ds.Zone(loc[1])
        mapID = z and z.uiMapID or nil
    end
    PD.MarkMapPoint(mapID, loc[3], loc[4])
end

function PD.VendorListOf(src)
    local all = (src and src.vendors) or {}
    if #all == 0 then return all end
    local f
    if UnitFactionGroup then
        local ok, eng = pcall(UnitFactionGroup, "player")
        if ok and eng == "Alliance" then
            f = "a"
        elseif ok and eng == "Horde" then
            f = "h"
        end
    end
    if not f then return all end
    local out = {}
    for i = 1, #all do
        local v = all[i]
        local side = PD.VendorSideOf and PD.VendorSideOf(v) or (type(v.side) == "string" and string.lower(v.side) or "n")
        if side == "a" or side == "h" then
            if side == f then out[#out + 1] = v end
        else
            out[#out + 1] = v
        end
    end
    if #out == 0 then return all end
    return out
end

function PD.VendorName(v)
    if not v then return "?" end
    local ds = getDS()
    local id = v.id or v.npcID
    local cn = id and ds and ds.RawText and ds.RawText("npc", id)
    if cn and cn ~= "" then return cn end
    return tostring(v.name or (id and ("#" .. tostring(id))) or "?")
end

function PD.VendorLocOf(src)
    local ds = getDS()
    local vs = PD.VendorListOf(src)
    if not vs then return nil end
    for _, v in ipairs(vs) do
        local id = v.id or v.npcID
        local npc = id and ds and ds.Npc and ds.Npc(id)
        local sp = npc and npc.spawns and npc.spawns[1]
        local aid = sp and (sp.areaID or sp.zoneID) or nil
        if sp and (sp.uiMapID or aid) then
            return { aid, sp.uiMapID, sp.x, sp.y }, PD.VendorName(v)
        end
    end
    return nil
end

function PD.CampZoneName(areaID, fallback)
    if areaID then
        local ds = getDS()
        local zn = ds and ds.RawText and ds.RawText("zone", areaID)
        if type(zn) == "string" and zn ~= "" then return zn end
    end
    local f = C_Map and C_Map.GetMapInfoFromAreaID
    if f and areaID then
        local ok, mi = pcall(f, areaID)
        if ok and mi and mi.name and mi.name ~= "" then return mi.name end
    end
    local g = C_Map and C_Map.GetAreaInfo
    if g and areaID then
        local ok, name = pcall(g, areaID)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
    return fallback
end

function PD.MapName(uiMap, fallback)
    if uiMap and C_Map and C_Map.GetMapInfo then
        local ok, mi = pcall(C_Map.GetMapInfo, uiMap)
        if ok and type(mi) == "table" and mi.name and mi.name ~= "" then return mi.name end
    end
    return fallback
end

function PD.MatIconTex(id, px)
    local ex = getEX()
    if ex and type(ex.MatIconTex) == "function" then return ex.MatIconTex(id, px) end
    px = px or 14
    local ic = PD.NormTexIcon(PD.ItemIcon(id) or FALLBACK_ICON) or FALLBACK_ICON
    return format("|T%s:%d:%d|t", ic, px, px)
end

function PD.MatCol(list, fs, budget)
    if not list or #list == 0 then return "", 0, 0, nil end
    local gap, px = 0, PD.MAT_ICON_PX
    local out, w, n, segs = {}, 0, 0, {}
    for i = 1, #list do
        local m = list[i]
        local name = PD.ItemName(m[1])
        local cw = px + PD.TextW(name, fs)
        if n > 0 and w + gap + cw > budget then
            local avail = budget - w - gap - px
            if avail >= PD.MAT_TAIL_MIN then
                local piece2 = PD.MatIconTex(m[1], px) .. PD.Fit(name, fs, avail)
                out[#out + 1] = piece2
                segs[#segs + 1] = { id = m[1], cnt = m[2] or 1, text = piece2 }
            else
                out[#out + 1] = "…"
                segs[#segs + 1] = { text = "…" }
            end
            break
        end
        if n == 0 and cw > budget then
            name = PD.Fit(name, fs, budget - px)
            cw = px + PD.TextW(name, fs)
        end
        local piece = PD.MatIconTex(m[1], px) .. name
        out[#out + 1] = piece
        segs[#segs + 1] = { id = m[1], cnt = m[2] or 1, text = piece }
        w = w + (n > 0 and gap or 0) + cw
        n = n + 1
    end
    return table.concat(out, ""), w, n, segs
end

function PD.MatText(list, maxN)
    if not list or #list == 0 then return "" end
    local t = {}
    for i, m in ipairs(list) do
        if maxN and i > maxN then t[#t + 1] = "…"; break end
        t[#t + 1] = format("%d×%s%s", m[2] or 1, PD.MatIconTex(m[1]), tostring(PD.ItemName(m[1]) or ""))
    end
    return table.concat(t, "  ")
end

function PD.RecipeMatSegs(list)
    local out = {}
    if not list then return out end
    for i = 1, #list do
        local m = list[i]
        local name = PD.ItemName(m[1]) or ""
        out[i] = { id = m[1], cnt = m[2] or 1, name = name,
                   tw = PD.TextW(name, PD.REC_MAT_FS) }
    end
    return out
end

function PD.PackRecipeMats(segs, budget)
    budget = budget + PD.REC_MAT_ITEM_GAP
    local out = { {}, {} }
    local total = #segs
    local line, used, placed = 1, 0, 0
    local i, more = 1, nil
    while i <= total do
        local seg = segs[i]
        local b = { id = seg.id, cnt = seg.cnt, name = seg.name, tw = seg.tw }
        local bw = PD.REC_MAT_ICON + PD.REC_MAT_GAP + b.tw + PD.REC_MAT_ITEM_GAP
        if placed >= PD.REC_MAT_SLOTS then
            more = total - i + 1
            break
        end
        if used + bw > budget and #out[line] > 0 then
            if line == 2 then
                more = total - i + 1
                break
            end
            line, used = 2, 0
        end
        if used + bw > budget and #out[line] == 0 then
            local room = budget - PD.REC_MAT_ICON - PD.REC_MAT_GAP - PD.REC_MAT_ITEM_GAP
            b.name = PD.Fit(seg.name or "", PD.REC_MAT_FS, room)
            b.tw = PD.TextW(b.name, PD.REC_MAT_FS)
            bw = PD.REC_MAT_ICON + PD.REC_MAT_GAP + b.tw + PD.REC_MAT_ITEM_GAP
        end
        out[line][#out[line] + 1] = b
        used = used + bw
        placed = placed + 1
        i = i + 1
    end
    if more then
        local tail = (#out[2] > 0) and 2 or 1
        while true do
            local tw = PD.TextW("… +" .. tostring(more), PD.REC_MAT_FS)
            local w = 0
            for k = 1, #out[tail] do
                w = w + PD.REC_MAT_ICON + PD.REC_MAT_GAP + out[tail][k].tw + PD.REC_MAT_ITEM_GAP
            end
            if w + tw + PD.REC_MAT_ITEM_GAP <= budget or #out[tail] == 0 then
                out[tail][#out[tail] + 1] = { more = more, tw = tw }
                break
            end
            out[tail][#out[tail]] = nil
            more = more + 1
        end
    end
    return out
end

function PD.RecipeRowHeight(s)
    return PD.REC_ROW_H
end

function PD.RecipeRowLayout(s)
    if not s then return s end
    s.recipe = true
    s.fs = PD.REC_FS
    s.subFs = PD.REC_SUB_FS
    if not s._matSegs then s._matSegs = PD.RecipeMatSegs(s._mats) end
    s.matLines = PD.PackRecipeMats(s._matSegs, PD.MAT_W)
    s.h = PD.RecipeRowHeight(s)
    return s
end

function PD.MatBlockTex(r, i)
    if type(r.mic) ~= "table" then r.mic = {} end
    local t = r.mic[i]
    if not t then
        t = r:CreateTexture(nil, "ARTWORK", nil, 1)
        t:SetSize(PD.REC_MAT_ICON, PD.REC_MAT_ICON)
        t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if getHui() and getHui().RoundIcon then getHui().RoundIcon(t) end
        r.mic[i] = t
    end
    return t
end

function PD.MatBlockFS(r, i)
    if type(r.mtx) ~= "table" then r.mtx = {} end
    local fs = r.mtx[i]
    if not fs then
        fs = MakeFS(r, PD.REC_MAT_FS, C_GREY, "LEFT")
        fs:SetWordWrap(false)
        r.mtx[i] = fs
    end
    return fs
end

function PD.MatBlockCnt(r, i)
    if type(r.mcx) ~= "table" then r.mcx = {} end
    local fs = r.mcx[i]
    if not fs then
        fs = r:CreateFontString(nil, "OVERLAY")
        fs:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.REC_MAT_CNT_FS, "THICKOUTLINE")
        fs:SetWordWrap(false)
        fs:SetTextColor(1, 1, 1)
        r.mcx[i] = fs
    end
    return fs
end

function PD.MatBlockZone(r, i)
    if type(r.mrz) ~= "table" then r.mrz = {} end
    local z = r.mrz[i]
    if not z then
        z = CreateFrame("Button", nil, r)
        PD.WireTipZone(z, r)
        r.mrz[i] = z
    end
    return z
end

function PD.ClearRecipeMats(r)
    if type(r.mic) == "table" then
        for _, t in ipairs(r.mic) do
            t:Hide()
            if getHui() and getHui().SetIconRing then getHui().SetIconRing(t, nil) end
        end
    end
    if type(r.mtx) == "table" then
        for _, fs in ipairs(r.mtx) do fs:SetText("") fs:Hide() end
    end
    if type(r.mcx) == "table" then
        for _, fs in ipairs(r.mcx) do fs:SetText("") fs:Hide() end
    end
    if type(r.mrz) == "table" then
        for _, z in ipairs(r.mrz) do z:Hide() end
    end
end

function PD.RecMatLineH()
    local h = PD.recMatLineH
    if h then return h end
    h = PD.REC_MAT_FS
    if PD.page then
        local fs = PD.mfsMat
        if not fs then
            fs = PD.page:CreateFontString(nil, "OVERLAY")
            if fs then
                fs:Hide()
                PD.mfsMat = fs
            end
        end
        if fs then
            local flags = (getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE")) or "OUTLINE"
            fs:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.REC_MAT_FS, flags)
            fs:SetText("吸收")
            local got = fs:GetStringHeight()
            if type(got) == "number" and got >= 8 and got <= 32 then h = got end
            fs:SetText("")
        end
    end
    if h < PD.REC_MAT_ICON then h = PD.REC_MAT_ICON end
    PD.recMatLineH = h
    return h
end

function PD.RecMatMetrics()
    local lineH = PD.RecMatLineH()
    local gap = PD.REC_MAT_ROW_GAP
    if lineH * 2 + gap > PD.REC_ROW_H then gap = 0 end
    local blockH = lineH * 2 + gap
    local top = math.floor((PD.REC_ROW_H - blockH) / 2)
    if top < 0 then top = 0 end
    return lineH, gap, top
end

PD.SORT_UP, PD.SORT_DN = hostConst("SORT_UP"), hostConst("SORT_DN")
local SORT_UP, SORT_DN = PD.SORT_UP, PD.SORT_DN
local C_ARR_DIM = { 0.34, 0.36, 0.40 }
local SORT_W = 11
local SORT_H = SORT_W / 1.3
local SORT_CY = SORT_H * 1.15

function PD.HeadArrow(r, i)
    local key = "__ha" .. tostring(i)
    local s = r[key]
    if not s then
        local up = r:CreateTexture(nil, "ARTWORK")
        local dn = r:CreateTexture(nil, "ARTWORK")
        local su = SORT_UP or hostConst("SORT_UP")
        local sd = SORT_DN or hostConst("SORT_DN")
        if su then up:SetTexture(su) end
        if sd then dn:SetTexture(sd) end
        up:SetSize(SORT_W, SORT_H)
        dn:SetSize(SORT_W, SORT_H)
        up:Hide()
        dn:Hide()
        s = { up, dn }
        r[key] = s
    end
    return s[1], s[2]
end

function PD.PaintHeadArrow(up, dn, on, desc)
    if not (up and dn) then return end
    if on then
        local r1, g1, b1 = PD.NavAccent()
        if desc then
            dn:SetVertexColor(r1, g1, b1, 1)
            up:SetVertexColor(Unpack(C_ARR_DIM))
        else
            up:SetVertexColor(r1, g1, b1, 1)
            dn:SetVertexColor(Unpack(C_ARR_DIM))
        end
    else
        up:SetVertexColor(Unpack(C_GREY))
        dn:SetVertexColor(Unpack(C_GREY))
    end
    up:SetShown(true)
    dn:SetShown(true)
end

function PD.LayoutHeaderArrow(up, dn, fs, dx)
    if not (up and dn and fs) then return end
    local cx = (dx or -3) - SORT_W / 2
    up:ClearAllPoints()
    up:SetPoint("TOP", fs, "LEFT", cx, SORT_CY)
    up:SetSize(SORT_W, SORT_H)
    dn:ClearAllPoints()
    dn:SetPoint("BOTTOM", fs, "LEFT", cx, -SORT_CY)
    dn:SetSize(SORT_W, SORT_H)
end

function PD.PaintHeadRow(r)
    if not (r and r.__ha1) then return end
    local spec = r.__spec
    if not spec then return end
    if spec.kind == "colhead" and spec.watchCols then
        for i = 1, #spec.watchCols do
            local c = spec.watchCols[i]
            local fs = r[c.fs]
            if fs then
                if c.sortKey and PD.wlSort == c.sortKey then
                    local _nr, _ng, _nb = PD.NavAccent()
                    fs:SetTextColor(_nr, _ng, _nb)
                else
                    fs:SetTextColor(Unpack(C_GREY))
                end
            end
            if c.arrow and r["__ha" .. c.arrow] then
                r["__ha" .. c.arrow][1]:Hide()
                r["__ha" .. c.arrow][2]:Hide()
            end
        end
        return
    end
    if spec.kind == "rechead" then
        local u1, d1 = r.__ha1[1], r.__ha1[2]
        local u2, d2 = r.__ha2[1], r.__ha2[2]
        local u3, d3 = r.__ha3[1], r.__ha3[2]
        PD.PaintHeadArrow(u1, d1, PD.recipeSort == "ah", PD.recipeSortDesc)
        PD.PaintHeadArrow(u2, d2, PD.recipeSort == "cost", PD.recipeSortDesc)
        PD.PaintHeadArrow(u3, d3, PD.recipeSort == "diff", PD.recipeSortDesc)
        if r.__ha4 then PD.PaintHeadArrow(r.__ha4[1], r.__ha4[2], PD.recipeSort == "gap", PD.recipeSortDesc) end
    elseif spec.kind == "colhead" then
        if spec.act then PD.PaintHeadArrow(r.__ha1[1], r.__ha1[2], spec.sortOn, false) end
        if spec.ownAct then PD.PaintHeadArrow(r.__ha2[1], r.__ha2[2], spec.ownOn, false) end
        if spec.craftAct then PD.PaintHeadArrow(r.__ha3[1], r.__ha3[2], spec.craftOn, false) end
        if spec.unitAct and r.__ha4 then PD.PaintHeadArrow(r.__ha4[1], r.__ha4[2], spec.unitOn, false) end
    end
end

function PD.RegHeadRepaint(r)
    if not (r and getHui() and getHui().AddRepaint) then return end
    if r.__hdrReg then return end
    r.__hdrReg = true
    local hui = getHui()
    if hui and hui.AddRepaint then
        hui.AddRepaint(r, function() PD.PaintHeadRow(r) end)
    end
end

function PD.RestoreHeaderArrows(r)
    if not r then return end
    local u1, d1 = PD.HeadArrow(r, 1)
    local u2, d2 = PD.HeadArrow(r, 2)
    local u3, d3 = PD.HeadArrow(r, 3)
    local u4, d4 = PD.HeadArrow(r, 4)
    PD.LayoutHeaderArrow(u1, d1, r.h3)
    PD.LayoutHeaderArrow(u2, d2, r.h4)
    PD.LayoutHeaderArrow(u3, d3, r.h5)
    PD.LayoutHeaderArrow(u4, d4, r.h6)
end

function PD.HideRowChips(r)
    if not r then return end
    if r.tagChip then r.tagChip:Hide() end
    if r.tagFs then r.tagFs:Hide() end
    if r.__doneChip then r.__doneChip:Hide() end
    if r.__wbtn then r.__wbtn:Hide() end
    if r.__favMark then r.__favMark:Hide() end
    if r.__skchip then r.__skchip:Hide() end
    if r.__scanChip then r.__scanChip:Hide() end
    if r.__watchTag then r.__watchTag:Hide() end
    if r.__pct then r.__pct:Hide() end
    if r.__cardBg then r.__cardBg:Hide() end
    if type(r.__subLinks) == "table" then
        for k = 1, #r.__subLinks do r.__subLinks[k]:Hide() end
    end
    if type(r.segBtns) == "table" then
        for _, sb in pairs(r.segBtns) do sb:Hide() end
    end
end

function PD.RowVisibleChain(f)
    local cur = f
    local guard = 0
    while cur and guard < 12 do
        guard = guard + 1
        if cur.IsShown then
            local ok, v = pcall(cur.IsShown, cur)
            if ok and v == false then return false end
        end
        cur = cur.GetParent and cur:GetParent() or nil
    end
    return true
end

function PD.DumpVisiblePieces()
    local hdr
    for i = 1, #(PD.curRows or {}) do
        if PD.curRows[i] and PD.curRows[i].kind == "rechead" then hdr = PD.rows[i] break end
    end
    if not hdr then print("|cffff7a66DF:|r 没找到表头行") return end
    local function num(v) return type(v) == "number" and v or nil end
    local hl, ht = num(hdr:GetLeft()), num(hdr:GetTop())
    local hw, hh = num(hdr:GetWidth()), num(hdr:GetHeight())
    if not (hl and ht and hw and hh) then print("|cffff7a66DF:|r 表头没有有效矩形") return end
    local hb, hr = ht - hh, hl + hw
    local seen, hit, total = {}, 0, 0
    local function pathOf(f)
        local parts = {}
        local cur = f
        while cur and #parts < 8 do
            local nm = cur.GetName and cur:GetName() or nil
            if nm then parts[#parts + 1] = nm end
            cur = cur.GetParent and cur:GetParent() or nil
        end
        return table.concat(parts, " < ")
    end
    local function walk(f, depth)
        if depth > 9 or not f then return end
        if f.GetRegions then
            local regs = { f:GetRegions() }
            for i = 1, #regs do
                local t = regs[i]
                if t and t.__huiPiece and not seen[t] and t.IsShown and t:IsShown() then
                    seen[t] = true
                    if PD.RowVisibleChain(t) then
                        total = total + 1
                        local l, top = num(t:GetLeft()), num(t:GetTop())
                        local w, h = num(t:GetWidth()), num(t:GetHeight())
                        if l and top and w and h then
                            local b, r2 = top - h, l + w
                            if r2 > hl and l < hr and top > hb and b < ht then
                                hit = hit + 1
                                print(format("|cffff7a66DF 表头相交:|r %.0fx%.0f L=%.0f T=%.0f parent=%s shadow=%s",
                                    w, h, l, top, pathOf(t), tostring(t.__huiShadowPiece and true or false)))
                            end
                        end
                    end
                end
            end
        end
        if f.GetChildren then
            local ch = { f:GetChildren() }
            for i = 1, #ch do walk(ch[i], depth + 1) end
        end
    end
    walk(UIParent, 1)
    print(format("|cff7fdc7fDF 真可见 huiPiece=%d，其中与表头矩形相交=%d|r", total, hit))
end

function PD.DumpHeaderChildren()
    local hdr
    for i = 1, #(PD.curRows or {}) do
        if PD.curRows[i] and PD.curRows[i].kind == "rechead" then hdr = PD.rows[i] break end
    end
    if not hdr then print("|cffff7a66DF:|r 没找到表头行") return end
    print("|cff7fdc7fDF 表头子件：|r")
    local ch = hdr.GetChildren and { hdr:GetChildren() } or {}
    for i = 1, #ch do
        local c = ch[i]
        local w, h = c:GetWidth(), c:GetHeight()
        print(format("  #%d %s w=%.0f h=%.0f shown=%s level=%s",
            i, tostring(c), w, h, tostring(c:IsShown()), tostring(c:GetFrameLevel())))
    end
    local reg = hdr.GetRegions and { hdr:GetRegions() } or {}
    for i = 1, #reg do
        local c = reg[i]
        if c.IsShown and c:IsShown() then
            print(format("  R%d %s shown=%s", i, tostring(c), tostring(c:IsShown())))
        end
    end
end

function PD.PaintRecipeMats(r, spec)
    PD.ClearRecipeMats(r)
    local lines = spec and spec.matLines
    if not lines then return end
    local lineH, gap, top = PD.RecMatMetrics()
    local iconDy = math.floor((lineH - PD.REC_MAT_ICON) / 2)
    local textDy = math.floor((lineH - PD.REC_MAT_FS) / 2)
    local y = -top
    local slot = 0
    for ln = 1, 2 do
        local blocks = lines[ln]
        if blocks and #blocks > 0 then
            local x = 0
            for k = 1, #blocks do
                local b = blocks[k]
                slot = slot + 1
                if b.more then
                    local fs = PD.MatBlockFS(r, slot)
                    fs:SetText("… +" .. tostring(b.more))
                    fs:SetTextColor(Unpack(C_GREY))
                    fs:ClearAllPoints()
                    fs:SetPoint("TOPLEFT", r, "TOPLEFT", PD.MAT_X + x, y - textDy)
                    fs:Show()
                    x = x + (b.tw or 0) + PD.REC_MAT_ITEM_GAP
                else
                    local t = PD.MatBlockTex(r, slot)
                    SetIcon(t, PD.ItemIcon(b.id))
                    t:ClearAllPoints()
                    t:SetPoint("TOPLEFT", r, "TOPLEFT", PD.MAT_X + x, y - iconDy)
                    if getHui() and getHui().SetIconRing then
                        local q = PD.QualCached(b.id)
                        getHui().SetIconRing(t, q and getHui().QColor and { getHui().QColor(q) } or nil)
                    end
                    t:Show()
                    local cn = PD.MatBlockCnt(r, slot)
                    cn:SetText(tostring(b.cnt or 1))
                    cn:ClearAllPoints()
                    cn:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", 1, -1)
                    cn:Show()
                    local fs = PD.MatBlockFS(r, slot)
                    fs:SetText(b.name or "")
                    fs:SetTextColor(Unpack(C_GREY))
                    fs:ClearAllPoints()
                    fs:SetPoint("LEFT", t, "RIGHT", PD.REC_MAT_GAP, 0)
                    fs:Show()
                    local z = PD.MatBlockZone(r, slot)
                    z.__it = { b.id }
                    z.__tipLines = nil
                    z.__act = nil
                    z:ClearAllPoints()
                    z:SetPoint("TOPLEFT", t, "TOPLEFT", -2, 2)
                    z:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", 2, -2)
                    z:Show()
                    x = x + PD.REC_MAT_ICON + PD.REC_MAT_GAP + (b.tw or 0) + PD.REC_MAT_ITEM_GAP
                end
            end
            y = y - (lineH + gap)
        end
    end
end

function PD.IconZone(r)
    if r.__iconZone then return r.__iconZone end
    local z = CreateFrame("Button", nil, r)
    z:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    PD.WireTipZone(z, r)
    r.__iconZone = z
    return z
end

function PD.WarnChip(r, plainTip)
    if r.__warn then return r.__warn end
    local z = CreateFrame("Button", nil, r)
    z:SetSize(26, 20)
    if plainTip then
        z:SetScript("OnEnter", function(self)
            PD.TipShow(self, self.__tipLines)
        end)
        z:SetScript("OnLeave", function() GameTooltip:Hide() end)
    else
        PD.WireTipZone(z, r)
    end
    local tex = z:CreateTexture(nil, "OVERLAY", nil, 2)
    tex:SetTexture(hostMedia("WarnTri"))
    tex:SetSize(18, 18)
    tex:SetPoint("CENTER", z, "CENTER", 0, 0)
    r.__warn = z
    return z
end

function PD.PctChip(r)
    if r.__pct then return r.__pct end
    local f = CreateFrame("Frame", nil, r)
    local hui = getHui()
    if hui and hui.BuildRoundedBG and hui.layer then
        hui.BuildRoundedBG(f, 4, hui.layer.L2, "both", true, 1)
    end
    local fs = MakeFS(f, 10, C_TEXT, "CENTER")
    fs:SetPoint("LEFT", f, "LEFT", 4, 0)
    fs:SetPoint("RIGHT", f, "RIGHT", -4, 0)
    fs:SetPoint("TOP", f, "TOP", 0, -2)
    fs:SetPoint("BOTTOM", f, "BOTTOM", 0, 2)
    f.fs = fs
    r.__pct = f
    return f
end

function PD.PaintTag(r, tag)
    local chip, fs = r.tagChip, r.tagFs
    local ink = tag.color or { 0.42, 0.94, 0.62 }
    local tfill = chip.__chipFill or chip.__fillPieces
    fs:SetText(tag.text or "")
    local hui = getHui()
    if hui and hui.PaintSolidFill and hui.ChipSolidBase and tfill then
        fs:SetTextColor(1, 1, 1)
        hui.PaintSolidFill(tfill, hui.ChipSolidBase(ink))
        if chip.__chipBorder then
            for _, t in ipairs(chip.__chipBorder) do
                t:SetVertexColor(ink[1], ink[2], ink[3])
                t:SetAlpha(1)
            end
        end
    else
        fs:SetTextColor(Unpack(ink))
    end
    local pad = (hui and hui.CHIP_S_PAD) or 5
    local minw = (hui and hui.CHIP_S_MIN_W) or 24
    chip:SetSize(math.max(FSW(fs) + pad * 2, minw), hui and hui.ChipH and hui.ChipH(13) or 15)
    chip:ClearAllPoints()
    chip:SetPoint("LEFT", r.a, "LEFT", FSW(r.a) + 8, (hui and hui.ChipDY and hui.ChipDY(13)) or -0.8)
    if r.__spec and r.__spec.kind == "head" and r.__spec.col == 2 then
        chip:ClearAllPoints()
        chip:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.a:SetWidth(math.max(1, (r:GetWidth() or 0) - (chip:GetWidth() or 0) - 52))
        r.a:SetWordWrap(false)
    end
    chip:Show()
    fs:Show()
end

function PD.SkillChip(r)
    if r.__skchip then return r.__skchip end
    local f
    local hui = getHui()
    if hui and hui.MakeSolidChip then
        f = hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 2, (hui.ChipH and hui.ChipH(13)) or 15)
        f.fs = f.t
    else
        f = CreateFrame("Frame", nil, r)
        f:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(f, 4, hui.layer.L2, "both", true, 1)
        end
        local fs = MakeFS(f, 11, C_TEXT, "CENTER")
        fs:SetPoint("LEFT", f, "LEFT", 4, 0)
        fs:SetPoint("RIGHT", f, "RIGHT", -4, 0)
        fs:SetPoint("TOP", f, "TOP", 0, -2)
        fs:SetPoint("BOTTOM", f, "BOTTOM", 0, 2)
        f.fs = fs
    end
    f:Hide()
    r.__skchip = f
    return f
end

function PD.DoneChip(r)
    if r.__doneChip then return r.__doneChip end
    local f
    local hui = getHui()
    if hui and hui.MakeSolidChip then
        f = hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 2, (hui.ChipH and hui.ChipH(13)) or 15)
        f.fs = f.t
    else
        f = CreateFrame("Frame", nil, r)
        f:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(f, 4, hui.layer.L2, "both", true, 1)
        end
        local fs = MakeFS(f, 11, C_TEXT, "CENTER")
        fs:SetPoint("LEFT", f, "LEFT", 4, 0)
        fs:SetPoint("RIGHT", f, "RIGHT", -4, 0)
        fs:SetPoint("TOP", f, "TOP", 0, -2)
        fs:SetPoint("BOTTOM", f, "BOTTOM", 0, 2)
        f.fs = fs
    end
    f:Hide()
    r.__doneChip = f
    return f
end

function PD.FavMark(r)
    if r.__favMark then return r.__favMark end
    local b = CreateFrame("Button", nil, r)
    b:SetFrameLevel((r:GetFrameLevel() or 0) + 3)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    PD.WireTipZone(b, r)
    b.lab = MakeFS(b, 14, C_TEXT, "CENTER")
    b.lab:SetPoint("CENTER", b, "CENTER", 0, 0)
    b:HookScript("OnEnter", function(self)
        if self.__act and not self.__fav and self.lab then
            self.lab:SetTextColor(1, 0.90, 0.45)
        end
    end)
    b:HookScript("OnLeave", function(self)
        if self.__act and self.lab then
            if self.__fav then
                self.lab:SetTextColor(1, 0.82, 0)
            else
                self.lab:SetTextColor(0.45, 0.47, 0.50)
            end
        end
    end)
    b:Hide()
    r.__favMark = b
    return b
end

function PD.SubChip(z)
    if z.__chip then return z.__chip end
    local f
    local hui = getHui()
    if hui and hui.MakeSolidChip then
        f = hui.MakeSolidChip(z, (z:GetFrameLevel() or 0) + 2, (hui.ChipH and hui.ChipH(13)) or 15)
        f.fs = f.t
    else
        f = CreateFrame("Frame", nil, z)
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(f, 4, hui.layer.L2, "both", true, 1)
        end
        local fs = MakeFS(f, 11, C_TEXT, "CENTER")
        fs:SetPoint("LEFT", f, "LEFT", 4, 0)
        fs:SetPoint("RIGHT", f, "RIGHT", -4, 0)
        fs:SetPoint("TOP", f, "TOP", 0, -2)
        fs:SetPoint("BOTTOM", f, "BOTTOM", 0, 2)
        f.fs = fs
    end
    f:Hide()
    z.__chip = f
    return f
end

function PD.SubLinkAt(r, k)
    r.__subLinks = r.__subLinks or {}
    local z = r.__subLinks[k]
    if z then return z end
    z = CreateFrame("Button", nil, r)
    z:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
    z:SetHeight(16)
    PD.WireTipZone(z, r)
    local fs = MakeFS(z, 11, C_GOLD, "LEFT")
    fs:SetWordWrap(false)
    fs:SetPoint("LEFT", z, "LEFT", 0, 0)
    fs:SetPoint("RIGHT", z, "RIGHT", 0, 0)
    z.fs = fs
    z:Hide()
    r.__subLinks[k] = z
    return z
end

function PD.SubLink(r)
    return PD.SubLinkAt(r, 1)
end

PD.VS_CARD_H, PD.VS_GAP = 84, 8
function PD.VsHeight(w)
    return PD.VS_CARD_H
end
function PD.VsBlock(r)
    if r.__vs then return r.__vs end
    local base = tonumber(r.GetFrameLevel and r:GetFrameLevel()) or 0
    local cards, zones = {}, {}
    local hui = getHui()
    for k = 1, 2 do
        local c = CreateFrame("Frame", nil, r)
        c:SetFrameLevel(base + 2)
        if hui and hui.BuildRoundedBG and hui.layer then
            local _, border = hui.BuildRoundedBG(c, 6, hui.layer.L2, "both", true, 1)
            c.__border = border or {}
        end
        local host = CreateFrame("Frame", nil, c)
        host:SetFrameLevel(base + 3)
        host:SetPoint("TOPLEFT", c, "TOPLEFT", 0, 0)
        host:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 0, 0)
        local lab = MakeFS(host, 12, C_GREY, "LEFT")
        lab:SetPoint("TOPLEFT", host, "TOPLEFT", 8, -9)
        lab:SetWordWrap(false)
        local price = MakeFS(host, 15, C_GOLD, "LEFT")
        price:SetPoint("TOPLEFT", host, "TOPLEFT", 8, -30)
        price:SetWordWrap(false)
        local div = host:CreateTexture(nil, "ARTWORK")
        div:SetHeight(1)
        div:SetColorTexture(1, 1, 1, 0.08)
        div:SetPoint("TOPLEFT", host, "TOPLEFT", 8, -52)
        div:SetPoint("TOPRIGHT", host, "TOPRIGHT", -8, -52)
        local ic = host:CreateTexture(nil, "OVERLAY", nil, 2)
        ic:SetSize(18, 18)
        ic:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 8, 7)
        if hui and hui.IconRing then hui.IconRing(ic) end
        ic:Hide()
        local nm = MakeFS(host, 11, C_TEXT, "LEFT")
        nm:SetWordWrap(false)
        c.lab, c.ic, c.nm, c.price, c.div, c.host = lab, ic, nm, price, div, host
        if hui and hui.MakeSolidChip then
            local chip = hui.MakeSolidChip(host, base + 5, 16)
            chip:SetPoint("TOPRIGHT", host, "TOPRIGHT", -8, -7)
            chip:EnableMouse(false)
            chip:Hide()
            c.badgeChip = chip
        else
            local bd = CreateFrame("Frame", nil, host)
            bd:SetFrameLevel(base + 5)
            if hui and hui.BuildRoundedBG and hui.layer then
                hui.BuildRoundedBG(bd, 4, hui.layer.L4, "both", true, 1)
            end
            local bdFs = MakeFS(bd, 10, { 0.42, 0.94, 0.62 }, "CENTER")
            bdFs:SetPoint("CENTER", bd, "CENTER", 0, 0)
            bd:SetSize(32, 16)
            bd:SetPoint("TOPRIGHT", host, "TOPRIGHT", -8, -7)
            bd:Hide()
            c.badge, c.badgeFs = bd, bdFs
        end
        cards[k] = c
        local z = CreateFrame("Button", nil, r)
        z:SetFrameLevel(base + 4)
        PD.WireTipZone(z, r)
        zones[k] = z
    end
    r.__vs = { cards = cards, zones = zones }
    return r.__vs
end

function PD.WireTipZone(z, r)
    z:EnableMouseWheel(true)
    if z.RegisterForClicks and not z.__clicksWired then
        z.__clicksWired = true
        z:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    end
    z:SetScript("OnEnter", function(self)
        if not self.__noHover then PD.SetRowHover(r, true) end
        if self.__it then PD.hoverRow = self end
        local lines = self.__tipLines
        if type(lines) == "function" then lines = lines() end
        if lines then
            PD.TipShow(self, lines)
        elseif self.__spell and PD.ShowSpellTip then
            local extra = self.__tipExtra
            if type(extra) == "function" then extra = extra() end
            local tt = getTT()
            if not PD.ShowSpellTip(self, extra) and self.__it and tt and tt.ShowItemTip then
                tt.ShowItemTip(self, self.__it, extra)
            end
        elseif self.__it then
            local extra = self.__tipExtra
            if type(extra) == "function" then extra = extra() end
            local tt = getTT()
            if tt and tt.ShowItemTip then tt.ShowItemTip(self, self.__it, extra) end
        end
    end)
    z:SetScript("OnLeave", function(self)
        if not self.__noHover then PD.SetRowHover(r, false) end
        if PD.hoverRow == self then PD.hoverRow = nil end
        GameTooltip:Hide()
    end)
    z:SetScript("OnClick", function(self, button)
        local hb = getHostBridge()
        if button == "LeftButton" and PD.tab == "recipe"
           and type(IsAltKeyDown) == "function" and IsAltKeyDown()
           and r and r.__spec and PD.RecipeFavFlip then
            local _, handled = PD.RecipeFavFlip(r.__spec)
            if handled then return end
        end
        if button == "LeftButton" and type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
            local sp = self.__spell
            if sp and PD.InsertSpellLink(sp) then return end
            if self.__it then
                if hb and hb.ItemShiftClick then hb.ItemShiftClick(self, button) end
                return
            end
            if r and r.__spell and PD.InsertSpellLink(r.__spell) then return end
            if r and r.__it and hb and hb.InsertItemLink then
                hb.InsertItemLink(r.__it[1])
                return
            end
        end
        if self.__act then
            self.__act(self, button)
            return
        end
        if button == "LeftButton" and type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
            if self.__spell then
                PD.InsertSpellLink(self.__spell)
                return
            end
        end
        if hb and hb.ItemShiftClick then hb.ItemShiftClick(self, button) end
    end)
    z:SetScript("OnMouseWheel", function(self, delta)
        PD.HideVendorPick()
        local hb = getHostBridge()
        if r and r.GetParent and r:GetParent() == PD.side and PD.sideScroll and PD.side then
            if hb and hb.WheelScroll then hb.WheelScroll(PD.sideScroll, PD.side, delta) end
            if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
            return
        end
        if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
    end)
end

function PD.ExCard(r, k)
    r.__ex = r.__ex or {}
    local c = r.__ex[k]
    if c then return c end
    local base = tonumber(r.GetFrameLevel and r:GetFrameLevel()) or 0
    local hui = getHui()
    c = CreateFrame("Frame", nil, r)
    c:SetFrameLevel(base + 2)
    if hui and hui.BuildRoundedBG and hui.layer then
        hui.BuildRoundedBG(c, 6, hui.layer.L2, "both", true, 1)
    end
    local ic = c:CreateTexture(nil, "ARTWORK", nil, 2)
    ic:SetSize(24, 24)
    ic:SetPoint("LEFT", c, "LEFT", 8, 0)
    if hui and hui.RoundIcon then hui.RoundIcon(ic) end
    local nm = MakeFS(c, 14, C_TEXT, "LEFT")
    nm:SetWordWrap(false)
    nm:SetPoint("TOPLEFT", c, "TOPLEFT", 38, -6)
    nm:SetPoint("RIGHT", c, "RIGHT", -76, 0)
    local st = MakeFS(c, 14, C_GREY, "RIGHT")
    st:SetPoint("TOPRIGHT", c, "TOPRIGHT", -7, -6)
    local src = MakeFS(c, 12, C_GREY, "LEFT")
    src:SetWordWrap(false)
    src:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", 38, 6)
    src:SetPoint("RIGHT", c, "RIGHT", -8, 0)
    local z = CreateFrame("Button", nil, c)
    z:SetFrameLevel(base + 3)
    z:SetPoint("TOPLEFT", c, "TOPLEFT", 0, 0)
    z:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 0, 0)
    PD.WireTipZone(z, r)
    z.__noHover = true
    c.ic, c.nm, c.st, c.src, c.z = ic, nm, st, src, z
    r.__ex[k] = c
    return c
end

function PD.MatSeg(r, i)
    if i == 1 then return r.f end
    local fs = r.mn[i]
    if not fs then
        fs = MakeFS(r, PD.MAT_FS, C_TEXT, "LEFT")
        fs:SetWordWrap(false)
        r.mn[i] = fs
    end
    return fs
end

function PD.MatZone(r, i)
    local z = r.mz[i]
    if not z then
        z = CreateFrame("Button", nil, r)
        PD.WireTipZone(z, r)
        r.mz[i] = z
    end
    return z
end

function PD.MatCnt(r, i)
    r.mcnt = r.mcnt or {}
    local c = r.mcnt[i]
    if not c then
        c = MakeFS(r, 10, C_WHITE, "RIGHT")
        local f, s = c:GetFont()
        c:SetFont(f, s, "OUTLINE")
        c:SetShadowColor(0, 0, 0, 1)
        c:SetShadowOffset(1, -1)
        c:SetWordWrap(false)
        r.mcnt[i] = c
    end
    return c
end

function PD.ClearMatSegs(r)
    if r.f then r.f:SetText("") end
    if r.mn then
        for _, fs in pairs(r.mn) do
            fs:SetText("")
            fs:Hide()
        end
    end
    if r.mz then
        for j = 1, #r.mz do r.mz[j]:Hide() end
    end
    if r.mcnt then
        for _, c in pairs(r.mcnt) do
            c:SetText("")
            c:Hide()
        end
    end
    if r.dv then r.dv:SetText(""); r.dv:Hide() end
end

local _qCache = {}
function PD.QualCached(id)
    if id == nil then return nil end
    local v = _qCache[id]
    if v == nil then
        local hb = getHostBridge()
        if hb and hb.ItemQuality then
            v = hb.ItemQuality(id)
        end
        if v == nil then
            local ds = getDS()
            local it = ds and ds.Item and ds.Item(id)
            v = it and it.quality or nil
        end
        if v ~= nil then _qCache[id] = v end
    end
    return v
end

function PD.PaintMatSegs(r, segs, color, budget)
    local col = color or C_TEXT
    local prev,used=nil,0
    budget=math.max(0,budget or PD.MAT_W)
    for i = 1, #segs do
        if budget-used<4 then break end
        local fs = PD.MatSeg(r, i)
        fs:SetWidth(0)
        local scol = col
        if segs[i].id then
            local q = PD.QualCached(segs[i].id)
            local hb = getHostBridge()
            if q and hb and hb.QColor then scol = { hb.QColor(q) } end
        end
        fs:SetTextColor(Unpack(scol))
        fs:SetText(segs[i].text or "")
        local natural=FSW(fs)
        local width=math.min(natural,budget-used)
        local clipped=natural>width
        if width<PD.MAT_ICON_PX and segs[i].id then fs:SetText("…");clipped=true end
        fs:SetWidth(math.max(1,width))
        fs:ClearAllPoints()
        if i == 1 then
            fs:SetPoint("LEFT", r, "LEFT", PD.MAT_X, 0)
        else
            fs:SetPoint("LEFT", prev, "RIGHT", 0, 0)
        end
        fs:Show()
        prev = fs
        local z = PD.MatZone(r, i)
        if clipped then
            z.__it=nil;z.__act=nil;z.__tipLines={{L["材料"]}}
            for _,mat in ipairs(r.__spec and r.__spec._mats or {}) do
                z.__tipLines[#z.__tipLines+1]={format("%d × %s",mat[2] or 1,PD.ItemName(mat[1])),0.8,0.8,0.8}
            end
            z:ClearAllPoints();z:SetAllPoints(fs);z:Show()
            if r.mcnt and r.mcnt[i] then r.mcnt[i]:Hide() end
        elseif segs[i].id then
            z.__it = { segs[i].id }
            z.__tipLines = nil
            z.__act = nil
            z:ClearAllPoints()
            z:SetPoint("TOPLEFT", fs, "TOPLEFT", 0, 1)
            z:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", 0, -1)
            z:Show()
            local c = PD.MatCnt(r, i)
            c:SetText(tostring(segs[i].cnt or 1))
            c:ClearAllPoints()
            c:SetPoint("BOTTOMRIGHT", fs, "BOTTOMLEFT", PD.MAT_ICON_PX - 1, 1)
            c:Show()
        else
            z:Hide()
            if r.mcnt and r.mcnt[i] then r.mcnt[i]:Hide() end
        end
        used=used+width
        if clipped then break end
    end
end

PD.SB_H  = 12
PD.SB_DY = -8
PD.SB_FS = 11
PD.SB_EDGE = 4
PD.CARD_PAD, PD.CARD_GAP = 5, 6
PD.LV_CARD_FIXW = 44
PD.SB_COL = {
    { 1.00, 0.50, 0.25 },
    { 1.00, 0.82, 0.00 },
    { 0.25, 0.75, 0.25 },
    { 0.55, 0.58, 0.64 },
}
PD.SB_INK = {
    { 0.10, 0.06, 0.02 },
    { 0.12, 0.09, 0.00 },
    { 0.04, 0.12, 0.03 },
    { 1.00, 1.00, 1.00 },
}
PD.CARD_COL = {
    auto     = { 0.12, 0.34, 0.15 },
    trainer  = { 0.10, 0.22, 0.42 },
    vendor   = { 0.40, 0.30, 0.06 },
    drop     = { 0.40, 0.30, 0.06 },
    both     = { 0.40, 0.30, 0.06 },
    currency = { 0.40, 0.30, 0.06 },
    quest    = { 0.40, 0.30, 0.06 },
    ah       = { 0.40, 0.30, 0.06 },
    acquire  = { 0.40, 0.30, 0.06 },
    item     = { 0.40, 0.30, 0.06 },
    owned    = { 0.12, 0.34, 0.15 },
    unknown  = { 0.42, 0.12, 0.12 },
}
PD.CARD_INK = {
    auto     = { 0.55, 0.95, 0.55 },
    trainer  = { 0.45, 0.70, 1.00 },
    vendor   = { 1.00, 0.80, 0.28 },
    drop     = { 1.00, 0.80, 0.28 },
    both     = { 1.00, 0.80, 0.28 },
    currency = { 1.00, 0.80, 0.28 },
    quest    = { 1.00, 0.80, 0.28 },
    ah       = { 1.00, 0.80, 0.28 },
    acquire  = { 1.00, 0.80, 0.28 },
    item     = { 1.00, 0.80, 0.28 },
    owned    = { 0.55, 0.95, 0.55 },
    unknown  = { 1.00, 0.45, 0.40 },
}

PD.TAG_INK = {
    ah      = { 0.46, 0.72, 1.00 },
    vendor  = { 1.00, 0.82, 0.36 },
    shop    = { 0.92, 0.60, 0.40 },
    tool    = { 0.55, 0.90, 0.90 },
    spec    = { 0.80, 0.66, 1.00 },
    unknown = { 0.62, 0.62, 0.68 },
    none    = { 0.62, 0.62, 0.68 },
}

function PD.PurchaseSourceKind(entry)
    if not entry then return nil end
    local source=entry.source or entry.sourceType
    if source~=nil then return source end
    return entry.vendor and "vendor" or nil
end

function PD.TagInkOf(e)
    if not e then return PD.TAG_INK.unknown end
    if e.tool then return PD.TAG_INK.tool end
    if e.spec then return PD.TAG_INK.spec end
    local source=PD.PurchaseSourceKind(e)
    if source == "vendor" or source == "npc" then return PD.TAG_INK.vendor end
    if source == "ah" or source == "auction" then return PD.TAG_INK.ah end
    return PD.TAG_INK.unknown
end

function PD.LvTier(skill, learn, yellow, green, grey)
    if not skill then return nil end
    if not (learn or yellow or green or grey) then return nil end
    if grey and skill >= grey then return 4 end
    if green and skill >= green then return 3 end
    if yellow and skill >= yellow then return 2 end
    return 1
end

function PD.SBValPos(skill, learn, yellow, green, grey, up)
    if not skill or not (learn and yellow and green and grey) then return nil end
    if up then
        local thr = { learn, yellow, green, grey }
        local k = nil
        for j = 1, 4 do
            if type(thr[j]) == "number" and skill <= thr[j] then k = j break end
        end
        if not k then return 0.75 end
        while k < 4 and thr[k + 1] == thr[k] do k = k + 1 end
        return (k - 1) / 4
    end
    local t = PD.LvTier(skill, learn, yellow, green, grey)
    if not t then return nil end
    return (t - 1) / 4
end

function PD.PaintSkillBar(r, vals, lvLo, lvHi, dim)
    local seg = PD.LV_NAME_W / 4
    local a1, a2 = dim and 0.35 or 1, dim and 0.55 or 1
    for k = 1, 4 do
        local bg, tx = r.__sbBg[k], r.__sbTx[k]
        bg:ClearAllPoints()
        bg:SetPoint("LEFT", r, "LEFT", PD.LV_NAME_X + (k - 1) * seg, PD.SB_DY)
        bg:SetSize(seg, PD.SB_H)
        bg:SetColorTexture(Unpack(PD.SB_COL[k]))
        bg:SetAlpha(a1)
        bg:Show()
        tx:ClearAllPoints()
        tx:SetPoint("CENTER", bg, "CENTER", 0, 0)
        tx:SetTextColor(Unpack(PD.SB_INK[k]))
        tx:SetAlpha(a2)
        tx:SetText(tostring(vals[k] or "—"))
        tx:Show()
    end
    local lvs = { lvLo, lvHi }
    local xa = PD.SBValPos(lvs[1], vals[1], vals[2], vals[3], vals[4], false)
    local xb = PD.SBValPos(lvs[2], vals[1], vals[2], vals[3], vals[4], true)
    if xa and xb and xb < xa then xb = xa end
    for k = 1, 2 do
        local p = r.__sbPin[k]
        local x = (k == 1) and xa or xb
        if x then
            p:ClearAllPoints()
            p:SetPoint("CENTER", r, "LEFT", PD.LV_NAME_X + x * PD.LV_NAME_W, PD.SB_DY)
            p:SetSize(2, PD.SB_H + 6)
            p:SetAlpha(dim and 0.35 or 1)
            p:Show()
        else
            p:Hide()
        end
    end
end

function PD.HideSkillBar(r)
    for k = 1, 4 do
        r.__sbBg[k]:Hide()
        r.__sbTx[k]:SetText("")
        r.__sbTx[k]:Hide()
    end
    for k = 1, 2 do r.__sbPin[k]:Hide() end
end

function PD.PaintCard(r, card)
    local z, bg, tx = r.__cardZone, r.__cardBg, r.__cardTx
    if not card then
        z:Hide()
        bg:Hide()
        tx:SetText("")
        tx:Hide()
        z.__tipLines, z.__act, z.__it = nil, nil, nil
        return
    end
    local x = PD.LV_RNG_X or 6
    local w = math.max(PD.TextW(card.text or "", 11) + 2 * PD.CARD_PAD,
        (getHui() and getHui().CHIP_S_MIN_W) or 24)
    local ink = PD.CARD_INK[card.kind] or PD.CARD_INK.trainer
    local col = PD.CARD_COL[card.kind] or PD.CARD_COL.trainer
    local hui = getHui()
    local solid = hui and hui.PaintSolidFill and hui.ChipSolidBase and bg.__pieces and bg.__pieces.__huiBaseCap ~= nil
    tx:ClearAllPoints()
    tx:SetPoint("CENTER", r, "LEFT", x + w / 2, PD.SB_DY + (solid and ((hui and hui.ChipLabelDY and hui.ChipLabelDY(11)) or 0.5) or 0))
    if solid then
        tx:SetTextColor(1, 1, 1)
    else
        tx:SetTextColor(Unpack(ink))
    end
    tx:SetText(card.text or "")
    tx:Show()
    local chH = (hui and hui.ChipH and hui.ChipH(13)) or (tx:GetStringHeight() or 12)
    local half = chH / 2
    bg:ClearAllPoints()
    bg:SetPoint("TOPLEFT", r, "LEFT", x, PD.SB_DY + half)
    bg:SetPoint("BOTTOMRIGHT", r, "LEFT", x + w, PD.SB_DY - half)
    if solid then
        hui.PaintSolidFill(bg.__pieces, hui.ChipSolidBase(ink))
        if bg.__border then
            for _, tex in ipairs(bg.__border) do
                tex:SetVertexColor(ink[1], ink[2], ink[3])
                tex:SetAlpha(1)
            end
        end
    else
        for _, tex in ipairs(bg.__pieces or {}) do
            tex:SetVertexColor(col[1], col[2], col[3])
            tex:SetAlpha(1)
        end
    end
    bg:Show()
    z.__tipLines = (type(card.lines) == "table" and #card.lines > 0) and card.lines or nil
    z.__act = card.act
    z.__it = card.fid and { card.fid } or nil
    z:ClearAllPoints()
    z:SetPoint("TOPLEFT", r, "LEFT", x, PD.SB_DY + half + 1)
    z:SetPoint("BOTTOMRIGHT", r, "LEFT", x + w, PD.SB_DY - half - 1)
    z:Show()
end

local TRAINER_CARD = {
    kind = "trainer", text = L["训练师"],
    lines = {},
}
local AUTO_SKILL_CARD = {
    kind = "auto", text = L["初始技能"],
    lines = {},
}

PD.LEARNING_GAP_LABELS={
        sourceMissing=L["来源未提供该记录"],sourceBlocked=L["资料来源暂时无法访问"],
        parseError=L["来源格式变化，字段暂未解析"],notFetched=L["该来源尚未采集"],
        learningSourceMissing=L["学习来源尚未确认"],itemDetailsMissing=L["教材详情缺失"],
        learningRequirementsUnknown=L["学习条件字段尚未核实"],acquisitionSourceMissing=L["教材获取方式尚未确认"],
        unsupportedRaceMask=L["种族条件尚未解读"],unsupportedClassMask=L["职业条件尚未解读"],
        unsupportedPlayerCondition=L["附加学习条件尚未解读"],sourceConflict=L["学习来源资料存在冲突"],
}
function PD.LearningGapReason(reason)
    if type(reason)=="table" then reason=reason.code or reason.reason or reason.kind end
    return PD.LEARNING_GAP_LABELS[reason] or L["学习条件字段尚未核实"]
end

function PD.LearningGapText(diagnostic)
    local parts,seen={},{}
    for _,reason in ipairs(diagnostic and diagnostic.missingReasons or {}) do
        local text=PD.LearningGapReason(reason)
        if not seen[text] then parts[#parts+1]=text;seen[text]=true end
    end
    if #parts==0 then parts[1]=L["学习来源尚未确认"] end
    local spell=diagnostic and diagnostic.spell
    local identity=spell and (SpellName(spell).." (#"..tostring(spell)..")") or L["配方"]
    if diagnostic and diagnostic.item then identity=identity.." · "..format(L["教材 #%d"],diagnostic.item) end
    if diagnostic and not diagnostic.item then
        for _,id in ipairs(diagnostic.missingItemIDs or {}) do identity=identity.." · "..format(L["教材 #%d"],id) end
    end
    return identity.."："..table.concat(parts,"；")
end

PD.CARD_FIXW = nil
function PD.CardFixW()
    if not PD.CARD_FIXW then
        PD.CARD_FIXW = math.ceil(math.max(
            PD.TextW(L["训练师"], 11),
            PD.TextW(L["图纸|掉落"], 11),
            PD.TextW(L["图纸|商人"], 11),
            PD.TextW(L["随专业技能获得"], 11),
            PD.TextW(L["图纸|兑换"], 11),
            PD.TextW(L["图纸|商人掉落"], 11))) + 2 * PD.CARD_PAD
    end
    return PD.CARD_FIXW
end

function PD.RecipeLearningView(recipe, frozen)
    local E = getEco()
    if not (recipe and E and E.SelectLearningRoute) then return end
    local route,quote
    if frozen then route,quote=recipe.selectedLearningRoute,recipe.learningQuote end
    if not route and frozen and PD.autoSnapshotSlug==recipe.profession then
        local key=recipe.key or recipe.profession..":"..tostring(recipe.spell)
        for _,entry in ipairs(PD.autoSnapshot and PD.autoSnapshot.formulas or {}) do
            local matches=entry.recipeKey==key
            for _,owner in ipairs(entry.recipes or {}) do
                if owner.key==key or owner.profession==recipe.profession and owner.spell==recipe.spell then matches=true;break end
            end
            if matches and entry.learningRoute then route,quote=entry.learningRoute,entry;break end
        end
    end
    if route then return {allowed=true,status="allowed",route=route,quote=quote,frozen=true} end
    local skill=tonumber(recipe.learn)
    local state=skill and {skill={[recipe.profession]=skill}} or nil
    local pricing={allowLimitedFormulas=PD.Setting("autoBuyLimitedFormulas",recipe.profession),
        allowDropFormulas=PD.Setting("autoAllowDropFormulas",recipe.profession),
        allowCurrencyFormulas=PD.Setting("autoAllowCurrencyFormulas",recipe.profession),
        excludeQuestRecipes=PD.Setting("autoExcludeQuestRecipes",recipe.profession),
        excludeQuestTrainers=PD.Setting("autoExcludeQuestTrainers",recipe.profession),
        excludeQuestVendors=PD.Setting("autoExcludeQuestVendors",recipe.profession),
        excludeInstanceVendors=PD.Setting("autoExcludeInstanceVendors",recipe.profession),
        excludeInstanceTrainers=PD.Setting("autoExcludeInstanceTrainers",recipe.profession)}
    local allowed,reason,detail=E.SelectLearningRoute(recipe,nil,state,nil,nil,pricing)
    local view={allowed=allowed,reason=reason,status=detail and detail.status,
        route=detail and detail.route,quote=detail and detail.quote,detail=detail}
    return view
end

function PD.FactionTag(fac)
    local f = normalizeFaction(fac)
    if f == "A" then return "[" .. L["联盟"] .. "]" end
    if f == "H" then return "[" .. L["部落"] .. "]" end
    if f == "N" then return "[" .. L["中立"] .. "]" end
    return nil
end

PD._STANDING_LABELS = {
    [1] = "仇恨",
    [2] = "敌对",
    [3] = "冷淡",
    [4] = "中立",
    [5] = "友善",
    [6] = "尊敬",
    [7] = "崇敬",
    [8] = "崇拜",
}

function PD.StandingName(standing)
    local n = tonumber(standing)
    local key = n and PD._STANDING_LABELS[n]
    return key and L[key] or tostring(standing or "")
end

function PD.ZoneTypeTag(areaID)
    if type(areaID) ~= "number" or areaID <= 0 then return nil end
    local ds = getDS()
    local z = ds and ds.Zone and ds.Zone(areaID)
    local zt = z and z.zoneType
    if zt == "raid" then return L["团本"] end
    if zt == "dungeon" then return L["地下城"] end
    if zt == "pvp" or zt == "arena" then return L["战场"] end
    if zt == "world" then return L["大世界"] end
    return nil
end

function PD.NpcAreaIDs(npc)
    local out, seen = {}, {}
    if type(npc) ~= "table" then return out end
    for _, sp in ipairs(npc.spawns or {}) do
        local aid = type(sp) == "table" and (sp.areaID or sp.zoneID) or nil
        if type(aid) == "number" and aid > 0 and not seen[aid] then
            seen[aid] = true
            out[#out + 1] = aid
        end
    end
    for _, aid in ipairs(npc.areaIDs or {}) do
        if type(aid) == "number" and aid > 0 and not seen[aid] then
            seen[aid] = true
            out[#out + 1] = aid
        end
    end
    return out
end

function PD.NpcZoneLabel(npcID)
    if type(npcID) ~= "number" or npcID <= 0 then return nil end
    local ds = getDS()
    local npc = ds and ds.Npc and ds.Npc(npcID)
    if type(npc) ~= "table" then return nil end
    local aids = PD.NpcAreaIDs(npc)
    local aid = aids[1]
    if not aid then return nil end
    local zn = ds and ds.RawText and ds.RawText("zone", aid)
    if not zn or zn == "" then return nil end
    local zt = PD.ZoneTypeTag(aid)
    if zt and zt ~= L["大世界"] then
        return "[" .. zt .. "·" .. tostring(zn) .. "]"
    end
    return tostring(zn)
end

PD.__instNpcMemo = setmetatable({}, { __mode = "k" })
function PD.IsInstanceNpc(npcID)
    if type(npcID) ~= "number" or npcID <= 0 then return false end
    local ds = getDS()
    if not (ds and ds.Npc and ds.Zone) then return false end
    local npc = ds.Npc(npcID)
    if type(npc) ~= "table" then return false end
    local memo = PD.__instNpcMemo
    local cached = memo[npc]
    if cached ~= nil then return cached end
    for _, aid in ipairs(PD.NpcAreaIDs(npc)) do
        local z = ds.Zone(aid)
        if type(z) == "table" and (z.zoneType == "dungeon" or z.zoneType == "raid") then
            memo[npc] = true
            return true
        end
    end
    memo[npc] = false
    return false
end

function PD.ConditionsHaveQuestGate(conds)
    if type(conds) ~= "table" then return false end
    for _, c in ipairs(conds) do
        if type(c) == "table" then
            if c.kind == "questGroup" or c.kind == "quest" then return true end
            if type(c.textKey) == "string" and c.textKey:sub(1, 18) == "cond:quest_unlock:" then
                return true
            end
            if PD.ConditionsHaveQuestGate(c.any)
                or PD.ConditionsHaveQuestGate(c.all)
                or PD.ConditionsHaveQuestGate(c.conditions) then
                return true
            end
        end
    end
    return false
end

function PD.RecipeHasQuestUnlock(r)
    local ds = getDS()
    local spell = type(r) == "table" and (r.spellID or r.spell or r[1]) or nil
    if type(spell) ~= "number" or not (ds and ds.LearningRoutes) then return false end
    local lr = ds.LearningRoutes(spell)
    local routes = (type(lr) == "table" and lr.routes) or lr
    if type(routes) ~= "table" then return false end
    for _, rt in ipairs(routes) do
        if type(rt) == "table" then
            if rt.kind == "quest" then return true end
            if type(rt.questIDs) == "table" and #rt.questIDs > 0 then return true end
            if PD.ConditionsHaveQuestGate(rt.conditions) then return true end
            if rt.kind == "trainer" then
                for _, tr in ipairs(rt.trainers or {}) do
                    local nid = type(tr) == "table" and tr.npcID or tr
                    if type(tr) == "table" and PD.ConditionsHaveQuestGate(tr.conditions) then return true end
                    local npc = type(nid) == "number" and ds.Npc and ds.Npc(nid) or nil
                    if npc and PD.ConditionsHaveQuestGate(npc.accessConditions) then return true end
                end
            elseif rt.kind == "item" and type(rt.teachingItemID) == "number" then
                local vo = ds.VendorOffers and ds.VendorOffers(rt.teachingItemID)
                local offers = (type(vo) == "table" and vo.offers) or vo
                for _, o in ipairs(type(offers) == "table" and offers or {}) do
                    if type(o) == "table" then
                        if PD.ConditionsHaveQuestGate(o.conditions) then return true end
                        local npc = type(o.npcID) == "number" and ds.Npc and ds.Npc(o.npcID) or nil
                        if npc and PD.ConditionsHaveQuestGate(npc.accessConditions) then return true end
                    end
                end
            end
        end
    end
    return false
end

function PD.RecipeHasInstanceVendor(r)
    local ds = getDS()
    local spell = type(r) == "table" and (r.spellID or r.spell or r[1]) or nil
    if type(spell) ~= "number" or not (ds and ds.LearningRoutes) then return false end
    local lr = ds.LearningRoutes(spell)
    local routes = (type(lr) == "table" and lr.routes) or lr
    if type(routes) ~= "table" then return false end
    for _, rt in ipairs(routes) do
        if type(rt) == "table" and rt.kind == "item" and type(rt.teachingItemID) == "number" then
            local vo = ds.VendorOffers and ds.VendorOffers(rt.teachingItemID)
            local offers = (type(vo) == "table" and vo.offers) or vo
            for _, o in ipairs(type(offers) == "table" and offers or {}) do
                if type(o) == "table" and PD.IsInstanceNpc(o.npcID) then
                    return true
                end
            end
        end
    end
    return false
end

function PD.RecipeHasInstanceTrainer(r)
    local ds = getDS()
    local spell = type(r) == "table" and (r.spellID or r.spell or r[1]) or nil
    if type(spell) ~= "number" or not (ds and ds.LearningRoutes) then return false end
    local lr = ds.LearningRoutes(spell)
    local routes = (type(lr) == "table" and lr.routes) or lr
    if type(routes) ~= "table" then return false end
    for _, rt in ipairs(routes) do
        if type(rt) == "table" and rt.kind == "trainer" then
            for _, tr in ipairs(rt.trainers or {}) do
                local nid = type(tr) == "table" and tr.npcID or tr
                if PD.IsInstanceNpc(nid) then return true end
            end
            for _, nid in ipairs(rt.trainerIDs or rt.npcIDs or {}) do
                if PD.IsInstanceNpc(nid) then return true end
            end
        end
    end
    return false
end

function PD.NpcClassTag(cls)
    local c = tonumber(cls)
    if c == 3 then return L["首领"] end
    if c == 2 then return L["稀有精英"] end
    if c == 1 then return L["精英"] end
    if c == 4 then return L["稀有"] end
    return L["小怪"]
end

function PD.QuestLines(questIDs)
    local out = {}
    if type(questIDs) ~= "table" or #questIDs == 0 then return out end
    local ds = getDS()
    local seen = {}
    for _, qid in ipairs(questIDs) do
        local id = type(qid) == "table" and (qid.questID or qid.id) or tonumber(qid)
        if id and id > 0 and not seen[id] then
            seen[id] = true
            local q = ds and ds.Quest and ds.Quest(id)
            local qName = (ds and ds.RawText and ds.RawText("quest", id)) or ("#" .. tostring(id))
            local parts = { format(L["任务：%s"], qName) }
            local ftag = q and PD.FactionTag(q.faction)
            if ftag then parts[#parts + 1] = ftag end
            local zn = q and q.areaID and ds and ds.RawText and ds.RawText("zone", q.areaID)
            if type(zn) == "string" and zn ~= "" then
                local zt = PD.ZoneTypeTag(q.areaID)
                parts[#parts + 1] = zt and ("[" .. zt .. "·" .. zn .. "]") or zn
            end
            if q and type(q.minLevel) == "number" and q.minLevel > 0 then
                parts[#parts + 1] = format(L["需 %d 级"], q.minLevel)
            end
            out[#out + 1] = { table.concat(parts, " · "), 0.78, 0.88, 0.98 }
            if q and type(q.startNpcIDs) == "table" and #q.startNpcIDs > 0 then
                local nms = {}
                for _, nid in ipairs(q.startNpcIDs) do
                    local nn = ds and ds.RawText and ds.RawText("npc", nid)
                    if type(nn) == "string" and nn ~= "" then nms[#nms + 1] = nn end
                end
                if #nms > 0 then
                    out[#out + 1] = { "  " .. format(L["接取 NPC：%s"], table.concat(nms, " / ")), 0.72, 0.76, 0.82 }
                end
            end
            if q and type(q.endNpcIDs) == "table" and #q.endNpcIDs > 0 then
                local nms = {}
                for _, nid in ipairs(q.endNpcIDs) do
                    local nn = ds and ds.RawText and ds.RawText("npc", nid)
                    if type(nn) == "string" and nn ~= "" then nms[#nms + 1] = nn end
                end
                if #nms > 0 then
                    out[#out + 1] = { "  " .. format(L["交付 NPC：%s"], table.concat(nms, " / ")), 0.72, 0.76, 0.82 }
                end
            end
        end
    end
    return out
end

function PD.QuestShortText(questIDs)
    if type(questIDs) ~= "table" or #questIDs == 0 then return nil end
    local ds = getDS()
    local first = questIDs[1]
    local id = type(first) == "table" and (first.questID or first.id) or tonumber(first)
    if not (id and id > 0) then return nil end
    local q = ds and ds.Quest and ds.Quest(id)
    local qName = (ds and ds.RawText and ds.RawText("quest", id)) or ("#" .. tostring(id))
    local zn = q and q.areaID and ds and ds.RawText and ds.RawText("zone", q.areaID)
    local res = qName
    if type(zn) == "string" and zn ~= "" then res = res .. "(" .. zn .. ")" end
    if #questIDs > 1 then res = res .. format(L[" 等 %d 个"], #questIDs) end
    return res
end

PD._EXTRA_SOURCE_LABELS = {
    contained_in_object = "宝箱/容器",
    contained_in_item = "开自物品",
    fished = "钓鱼",
    mined = "采矿",
    gathered = "采药",
    skinned = "剥皮",
    pickpocketed = "偷窃",
    disenchant = "分解",
}

function PD.ExtraSourceLines(extras)
    local out = {}
    if type(extras) ~= "table" or #extras == 0 then return out end
    local seen = {}
    for i = 1, math.min(#extras, 6) do
        local e = extras[i]
        if type(e) == "table" then
            local kindLab = L[PD._EXTRA_SOURCE_LABELS[e.sourceKind] or "特殊来源"]
            local target = e.targetName or (e.targetID and ("#" .. tostring(e.targetID))) or ""
            local zn = e.zone or ""
            local zt = e.areaID and PD.ZoneTypeTag(e.areaID)
            local locPart = ""
            if zt and zn ~= "" then locPart = "[" .. zt .. "·" .. zn .. "]"
            elseif zn ~= "" then locPart = zn end
            local parts = { kindLab .. "：" .. target }
            if locPart ~= "" then parts[#parts + 1] = locPart end
            if type(e.dropRatePct) == "number" and e.dropRatePct > 0 then
                parts[#parts + 1] = format("%.1f%%", e.dropRatePct)
            end
            local line = table.concat(parts, " · ")
            if not seen[line] then
                seen[line] = true
                out[#out + 1] = { line, 0.78, 0.84, 0.90 }
            end
        end
    end
    return out
end

function PD.ExtraSrcShortText(extras)
    if type(extras) ~= "table" or #extras == 0 then return nil, nil end
    local e = extras[1]
    if type(e) ~= "table" then return nil, nil end
    local kindLab = L[PD._EXTRA_SOURCE_LABELS[e.sourceKind] or "特殊来源"]
    local target = e.targetName or (e.targetID and ("#" .. tostring(e.targetID))) or ""
    local zn = e.zone or ""
    local val = target
    if zn ~= "" then val = val .. "(" .. zn .. ")" end
    return L["图纸"] .. "·" .. kindLab .. ":", val
end

function PD.ConditionSummaryLines(conditions)
    local out, seen = {}, {}
    if type(conditions) ~= "table" or #conditions == 0 then return out end
    local ds = getDS()
    local function add(text, r, g, b)
        if type(text) == "string" and text ~= "" and not seen[text] then
            seen[text] = true
            out[#out + 1] = { text, r or 0.95, g or 0.80, b or 0.45 }
        end
    end
    for _, c in ipairs(conditions) do
        if type(c) == "table" then
            if c.kind == "reputation" and c.factionID then
                local fname = (ds and ds.RawText and ds.RawText("faction", c.factionID))
                    or (ds and ds.FactionName and ds.FactionName(c.factionID))
                    or ("#" .. tostring(c.factionID))
                local stName = PD.StandingName(c.minStanding or 5)
                add(format(L["声望要求：%s · %s"], fname, stName), 0.55, 0.88, 0.62)
            elseif c.kind == "faction" and c.side then
                local ft = PD.FactionTag(c.side)
                if ft then add(format(L["阵营要求：%s"], ft), 0.75, 0.82, 0.95) end
            elseif c.kind == "ability" and c.spellID then
                local sname = SpellName(c.spellID) or ("#" .. tostring(c.spellID))
                add(format(L["需要专精/技能：%s"], sname), 0.88, 0.78, 0.50)
            elseif c.kind == "hasItem" and c.itemID then
                local iname = PD.ItemName(c.itemID) or ("#" .. tostring(c.itemID))
                local cnt = tonumber(c.count) or 1
                add(cnt > 1 and format(L["需要物品：%s ×%d"], iname, cnt) or format(L["需要物品：%s"], iname), 0.82, 0.82, 0.86)
            elseif c.kind == "level" and c.min then
                add(format(L["需要等级：%d"], c.min), 0.75, 0.75, 0.78)
            end
        end
    end
    return out
end

function PD.LearningOriginCard(recipe,view)
    local E=getEco()
    local ds = getDS()
    local info=recipe.learningInfo or (E and E.GetLearningInfo and E.GetLearningInfo(recipe.profession,recipe.spell))
    local autoRoute,trainerRoute,itemRoute,questRoute
    for _,candidate in ipairs(info and info.routes or {})do
        if candidate.kind=="autoGrant" and candidate.status=="confirmed" and not autoRoute then
            autoRoute=candidate
        elseif candidate.kind=="trainer" and candidate.status=="confirmed" and not trainerRoute then
            trainerRoute=candidate
        elseif candidate.kind=="item" and (not itemRoute or candidate.teachingItemID==recipe.formula) then
            itemRoute=candidate
        elseif candidate.kind=="quest" and not questRoute then
            questRoute=candidate
        end
    end
    local route=autoRoute or trainerRoute or itemRoute or questRoute or (view and view.route)
    if route and route.kind=="autoGrant" then
        return {kind=AUTO_SKILL_CARD.kind,text=AUTO_SKILL_CARD.text,lines={}}
    end
    if (route and route.kind=="trainer") or recipe.trainerObserved then
        if not recipe.trainerObserved and route and route.acquisition and route.acquisition.kind=="skillGrant" then
            return {kind=AUTO_SKILL_CARD.kind,text=AUTO_SKILL_CARD.text,lines={}}
        end
        return PD.TrainerCard(recipe.spell)
    end
    if route and route.kind=="quest" then
        local qids = route.questIDs or (route.acquisition and route.acquisition.quests) or {}
        local qlines = PD.QuestLines(qids)
        for _, cl in ipairs(PD.ConditionSummaryLines(route.conditions)) do qlines[#qlines + 1] = cl end
        if #qlines == 0 then qlines[1] = { L["完成对应任务习得"], 0.78, 0.88, 0.98 } end
        return { kind = "quest", text = L["任务习得"], quests = qids, lines = qlines }
    end
    local fid=route and route.teachingItemID or recipe.formula or recipe.formulaID
    if not fid then return end
    local acquisition=route and route.acquisition or {}
    local routeConds = route and route.conditions
    local src={vendors={},drops={},quests={},extraSources={}};local byID={}
    local function vendors(list)
        for _,value in ipairs(list or {})do
            local id=value.id or value.npcID
            if type(id)=="number" and id>0 then
                local row=byID[id]
                if not row then row={id=id};byID[id]=row;src.vendors[#src.vendors+1]=row end
                for key,v in pairs(value)do if row[key]==nil then row[key]=v end end
                local vName = ds and ds.RawText and ds.RawText("npc", id)
                row.name=vName or row.name or "#"..id
                row.cur=row.cur or row.currencyID;row.amt=row.amt or row.currencyAmount
            end
        end
    end
    local native=recipe.formula==fid and recipe.source or {}
    vendors(native and native.vendors)
    local merge=getMerge()
    local reference=merge and merge.SourceOf and merge.SourceOf(fid)
    vendors(reference and (reference.vendors or reference.v))
    vendors(acquisition.vendors)
    src.drops=native and native.drops or {}
    if #src.drops==0 and reference then src.drops=reference.drops or reference.d or {} end
    src.extraSources = (reference and reference.extraSources) or (native and native.extraSources) or {}
    local rawQuests = (route and route.questIDs) or acquisition.quests or (native and native.quests) or (questRoute and questRoute.questIDs) or {}
    if type(rawQuests) == "table" and #rawQuests > 0 then src.quests = rawQuests end
    local craftSpells = ds and ds.CraftIndex and ds.CraftIndex(fid)
    local hasCraft = type(craftSpells) == "table" and #craftSpells > 0
    local count=acquisition.dropSourceCount or #src.drops
    src.worldDrop=native and native.worldDrop or reference and reference.worldDrop or acquisition.worldDrop
    local hasDrop=count>0 or src.worldDrop==true
    local hasVendor=#src.vendors>0
    local hasQuest=#src.quests>0
    local hasExtra=#src.extraSources>0
    local currency,gold=false,false
    for _,vendor in ipairs(src.vendors)do
        local exchange=(vendor.cur or 0)>0 or vendor.hasExtendedCost==true
            or #(vendor.currencies or {})>0 or #(vendor.costItems or {})>0
        currency=currency or exchange
        gold=gold or not exchange and (vendor.price or 0)>0
    end
    local kind=hasVendor and (currency and not gold and "currency" or hasDrop and "both" or "vendor")
        or hasDrop and "drop"
        or hasQuest and "quest"
        or hasExtra and "extra"
        or hasCraft and "crafted"
        or "unknown"
    local text=kind=="currency" and L["图纸|兑换"] or kind=="both" and L["图纸|商人掉落"]
        or kind=="vendor" and L["图纸|商人"] or kind=="drop" and L["图纸|掉落"]
        or kind=="quest" and L["图纸|任务"]
        or kind=="extra" and L["图纸|容器"]
        or kind=="crafted" and L["图纸|制造"]
        or L["图纸|未知"]
    if kind=="unknown" and view and view.quote and view.quote.usable then
        if view.quote.source=="ah"then kind,text="ah",L["图纸|拍卖行"]
        elseif view.quote.source=="owned"then kind,text="owned",L["已拥有图纸"]end
    end
    local lines={{format(L["图纸：%s"],tostring(PD.ItemName(fid) or "")),1,0.82,0.35}}
    if hasVendor then
        for _,line in ipairs(PD.VendorLines(src,fid,routeConds))do lines[#lines+1]=line end
    end
    if hasDrop then
        local dlines = PD.DropLines(src)
        if #dlines > 0 then
            for _, line in ipairs(dlines) do lines[#lines + 1] = line end
        elseif count > 0 then
            lines[#lines + 1] = { format(L["掉落 %d 处"], count), 0.75, 0.75, 0.75 }
        end
    end
    if hasQuest then
        for _, line in ipairs(PD.QuestLines(src.quests)) do lines[#lines + 1] = line end
    end
    if hasExtra then
        for _, line in ipairs(PD.ExtraSourceLines(src.extraSources)) do lines[#lines + 1] = line end
    end
    if hasCraft then
        local csid = craftSpells[1]
        local cprof = ds and ds.RecipeProfession and ds.RecipeProfession(csid)
        local cpName = cprof and ds.ProfessionName and ds.ProfessionName(cprof) or ""
        local csName = SpellName(csid) or ("#" .. tostring(csid))
        lines[#lines + 1] = { format(L["专业制造：%s（%s）"], csName, cpName), 0.78, 0.88, 0.78 }
    end
    if not hasVendor and routeConds then
        for _, cl in ipairs(PD.ConditionSummaryLines(routeConds)) do lines[#lines + 1] = cl end
    end
    local ah=PD.FormulaAuctionLine(fid);if ah then lines[#lines+1]=ah end
    local act = (hasVendor and PD.VendorAct(src)) or (hasDrop and PD.DropAct(src)) or nil
    return {kind=kind,text=text,fid=fid,source=src,quests=src.quests,extraSources=src.extraSources,
        craftSpells=craftSpells,routeConds=routeConds,lines=lines,act=act}
end

function PD.RecipeLearningCard(recipe, frozen)
    local view=PD.RecipeLearningView(recipe,frozen)
    if not view then return end
    if not view.frozen then
        local origin=PD.LearningOriginCard(recipe,view)
        if origin then
            return origin
        end
    end
    if not view.allowed then
        local reason=view.reason
        if reason=="clientUnavailable" then
            return {kind="unknown",text=L["未实装"],lines={}}
        end
        local E = getEco()
        local info = recipe.learningInfo or (E and E.GetLearningInfo and E.GetLearningInfo(recipe.profession, recipe.spell))
        local missingRoutes = not (type(info) == "table" and type(info.routes) == "table" and #info.routes > 0)
        if reason=="learningDataMissing" or missingRoutes then
            return {kind="unknown",text=L["资料待补"],lines={}}
        end
        local why=(E and E.DiagnosticText and E.DiagnosticText(reason)) or nil
        return {kind="unknown",text=L["条件未满足"],lines=why and {{why,0.95,0.75,0.4}} or {}}
    end
    if view.status=="learned" then
        return {kind="auto",text=L["已学会"],lines={}}
    end
    local route,quote=view.route,view.quote
    if route and route.kind=="autoGrant" then
        return AUTO_SKILL_CARD
    end
    if route and route.kind=="trainer" then
        return (quote and quote.automatic or route.acquisition and route.acquisition.kind=="skillGrant")
            and AUTO_SKILL_CARD or PD.TrainerCard(recipe.spell)
    end
    if route and route.kind=="quest" then
        local qids = route.questIDs or (route.acquisition and route.acquisition.quests) or {}
        local qlines = PD.QuestLines(qids)
        for _, cl in ipairs(PD.ConditionSummaryLines(route.conditions)) do qlines[#qlines + 1] = cl end
        if #qlines == 0 then qlines[1] = { L["完成对应任务习得"], 0.78, 0.88, 0.98 } end
        return { kind = "quest", text = L["任务习得"], quests = qids, lines = qlines }
    end
    local fid=route and (route.teachingItemID or route.itemID)
    if not fid then
        return {kind="unknown",text=L["资料待补"],lines={}}
    end
    local source=quote and quote.source
    local merge=getMerge()
    local refSrc = merge and merge.SourceOf and merge.SourceOf(fid)
    local src={}
    if source=="vendor" or source=="acquire" then
        src.vendors={}
        local offers = (source=="vendor" and (quote.vendorOffers or (quote.offer and {quote.offer})))
            or (source=="acquire" and quote.acquisitionOffers)
            or {}
        local seenNpc = {}
        for _,offer in ipairs(offers) do
            local npc=offer.npcID or offer.id
            if type(npc)=="number" and npc>0 and not seenNpc[npc] then
                seenNpc[npc] = true
                local original
                for _,v in ipairs((refSrc and refSrc.vendors) or (recipe.source and recipe.source.vendors) or {}) do
                    if (v.id or v.npcID)==npc then original=v;break end
                end
                src.vendors[#src.vendors+1]=original or offer
            end
        end
        if #src.vendors == 0 and refSrc and refSrc.vendors and #refSrc.vendors > 0 then
            src.vendors = refSrc.vendors
        end
        if refSrc and refSrc.drops and #refSrc.drops > 0 then src.drops = refSrc.drops end
    end
    local lines={{format(L["图纸：%s"],tostring(PD.ItemName(fid) or "")),1,0.82,0.35}}
    if source=="vendor" then
        for _,line in ipairs(PD.VendorLines(src,fid,route and route.conditions)) do lines[#lines+1]=line end
    elseif source=="ah" then
        local line=PD.FormulaAuctionLine(fid);if line then lines[#lines+1]=line end
    elseif source=="acquire" then
        if src.vendors and #src.vendors > 0 then
            for _,line in ipairs(PD.VendorLines(src,fid,route and route.conditions)) do lines[#lines+1]=line end
        end
        if src.drops and #src.drops > 0 then
            for _,line in ipairs(PD.DropLines(src)) do lines[#lines+1]=line end
        end
    end
    local kind=source=="vendor" and "vendor" or source=="owned" and "owned" or source=="ah" and "ah"
        or source=="acquire" and "acquire" or "unknown"
    local text=kind=="vendor" and L["图纸|商人"] or kind=="owned" and L["已拥有图纸"]
        or kind=="ah" and L["图纸|拍卖行"] or kind=="acquire" and PD.PurchaseSource(quote) or L["图纸|未知"]
    local act = (src.vendors and #src.vendors > 0 and PD.VendorAct(src))
        or (src.drops and #src.drops > 0 and PD.DropAct(src)) or nil
    return {kind=kind,text=text,fid=fid,source=src,routeConds=route and route.conditions,lines=lines,act=act}
end

function PD.CardOf(rec, ri, resolved, profession, frozen)
    if frozen==nil then frozen=resolved~=nil end
    if not rec then
        local card=resolved and PD.RecipeLearningCard(resolved,frozen)
        if card then return card end
        return (ri and ri.trainer) and TRAINER_CARD or nil
    end
    local economy=getEco()
    resolved=resolved or (rec.spell and rec)
    if not resolved and economy and economy.FindRecipe then
        resolved=economy.FindRecipe(profession or PD.cur,rec[1])
    end
    local learningCard=resolved and PD.RecipeLearningCard(resolved,frozen)
    if learningCard then return learningCard end
    if resolved and economy and economy.LearningSource and economy.LearningSource(resolved)=="trainer" then
        return TRAINER_CARD
    end
    local fid = resolved and resolved.formula or rec.formula or (rec[13] and rec[13][1])
    if not fid then return TRAINER_CARD end
    local src = resolved and resolved.source or rec.source or rec[14]
    local hasDrop = src and src.drops and #src.drops > 0
    local hasVendor = src and src.vendors and #src.vendors > 0
    local lines = { { format(L["图纸：%s"], tostring(PD.ItemName(fid) or "")), 1, 0.82, 0.35 } }
    if hasDrop then
        lines[#lines + 1] = { format(L["掉落 %d 处"], #src.drops), 0.75, 0.75, 0.75 }
        local dl = PD.DropLines(src)
        for i = 1, #dl do lines[#lines + 1] = dl[i] end
    end
    local vl = PD.VendorLines(src, fid)
    for i = 1, #vl do lines[#lines + 1] = vl[i] end
    local ahLine = PD.FormulaAuctionLine(fid)
    if ahLine then lines[#lines + 1] = ahLine end
    local kind = (hasDrop and hasVendor and "both") or (hasVendor and "vendor") or "drop"
    local text = (kind == "both" and L["图纸|商人掉落"])
        or (kind == "vendor" and L["图纸|商人"])
        or L["图纸|掉落"]
    return {
        kind = kind,
        text = text, fid = fid, lines = lines,
        act = hasVendor and PD.VendorAct(src) or nil,
    }
end

function PD.RowBlk(r, j)
    local b = r.blk[j]
    if b then return b end
    b = {}
    b.ic = r:CreateTexture(nil, "ARTWORK")
    b.ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if getHui() and getHui().RoundIcon then getHui().RoundIcon(b.ic) end
    b.ic:SetSize(PD.TBL_ICON, PD.TBL_ICON)
    b.nm = MakeFS(r, 12, C_TEXT, "LEFT")
    b.ct = MakeFS(r, PD.TBL_MAT_CNT_FS, C_GOLD, "LEFT")
    b.ct:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), PD.TBL_MAT_CNT_FS, "THICKOUTLINE")
    b.ct:SetShadowColor(0, 0, 0, 1)
    b.ct:SetShadowOffset(1, -1)
    b.nm:SetWordWrap(false)
    b.ct:SetWordWrap(false)
    b.tag = MakeFS(r, 12, C_TEXT, "CENTER")
    b.tag:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 12, "THICKOUTLINE")
    b.tag:SetPoint("TOP", b.ic, "TOP", 0, -1)
    b.tag:SetShadowColor(0, 0, 0, 1)
    b.tag:SetShadowOffset(1, -1)
    b.tag:SetWordWrap(false)
    b.tag:Hide()
    b.zone = CreateFrame("Button", nil, r)
    b.zone:Hide()
    PD.WireTipZone(b.zone, r)
    r.blk[j] = b
    return b
end

function PD.ClearMats(r)
    for j = 1, #r.blk do
        local b = r.blk[j]
        b.ic:Hide()
        if getHui() and getHui().SetIconRing then getHui().SetIconRing(b.ic, nil) end
        b.nm:Hide()
        b.ct:Hide()
        if b.tag then b.tag:Hide() end
        if b.zone then b.zone:Hide() end
    end
end

function PD.WipeRow(r, keepShown)
    if not r then return end
    if r.__wiped and not keepShown then return end
    r.__spec = nil
    PD.ClearMats(r); PD.ClearMatSegs(r)
    PD.ClearRecipeMats(r)
    PD.PaintDiffBar(r, nil)
    PD.HideRowChips(r)
    if r.__pcOk then PD.PCWipe(r) end
    if r.__costWhy then r.__costWhy:Hide() end
    if r.__cntSub then r.__cntSub:SetText(""); r.__cntSub:Hide() end
    if r.__toolBadge then r.__toolBadge:Hide() end
    if r.__roleBadge then r.__roleBadge:Hide() end
    if r.__stationBadge then r.__stationBadge:Hide() end
    if r.icon4 then r.icon4:Hide() end
    for i = 1, 6 do local fs = r["h" .. i]; if fs then fs:Hide() end end
    for i = 1, 4 do
        local arrows = r["__ha" .. i]
        if arrows then arrows[1]:Hide(); arrows[2]:Hide() end
    end
    if r.hsOwn then r.hsOwn:Hide() end
    if r.hsTot then r.hsTot:Hide() end
    if r.hsCraft then r.hsCraft:Hide() end
    if r.hsGap then r.hsGap:Hide() end
    if r.foldZone then r.foldZone:Hide() end
    if r.foldArrD then r.foldArrD:Hide() end
    if r.foldArrU then r.foldArrU:Hide() end
    if r.icon then r.icon:Hide() end
    if getHui() and getHui().SetIconRing then getHui().SetIconRing(r.icon, nil) end
    if r.gic then
        for _, g in ipairs(r.gic) do
            g:Hide()
            if getHui() and getHui().SetIconRing then getHui().SetIconRing(g, nil) end
        end
    end
    local iz = r.__iconZone; if iz then iz:Hide() end
    if r.__vs then
        for _, c in ipairs(r.__vs.cards) do c:Hide() end
        for _, z in ipairs(r.__vs.zones) do z:Hide() end
    end
    if r.__ex then
        for _, c in pairs(r.__ex) do c:Hide() end
    end
    if r.__pct then r.__pct:Hide() end
    if r.__warn then r.__warn:Hide(); r.__warn.__tipLines = nil end
    if r.sep then r.sep:Hide() end
    if r.tagFs then r.tagFs:Hide() end
    if r.tagBg then r.tagBg:Hide() end
    if r.__doneChip then r.__doneChip:Hide() end
    if r.__wbtn then r.__wbtn.__act = nil; r.__wbtn.__tipLines = nil; r.__wbtn:Hide() end
    if r.__favMark then r.__favMark.__act = nil; r.__favMark.__fav = nil; r.__favMark:Hide() end
    if r.dv then r.dv:SetText(""); r.dv:Hide() end
    if r.__sbBg then PD.HideSkillBar(r) end
    if r.__cardZone then PD.PaintCard(r, nil) end
    if r.__costZone then r.__costZone:Hide() end
    if r.a then r.a:SetText("") end
    if r.b then r.b:SetText("") end
    if r.c then r.c:SetText("") end
    if r.c2 then r.c2:SetText("") end
    if r.d then r.d:SetText("") end
    if r.e then r.e:SetText("") end
    if r.f then r.f:SetText("") end
    r.__noHover = nil
    r.__noTip = nil
    r.__lines = nil
    r.__mkLines = nil
    r.__linesFirst = nil
    r.__it = nil
    r.__spell = nil
    r.__act = nil
    r.__rightAct = nil
    r.__routePolicy = nil
    r.__tipTitle = nil
    r.__tipExtra = nil
    if not keepShown then
        r:Hide()
        r.__wiped = true
    end
end

function PD.PackMats(list, budget)
    local out, total, n = {}, 0, 0
    if not list or #list == 0 or not budget or budget <= 0 then return out, 0, false end
    for i = 1, #list do
        if n >= PD.TBL_BLK_MAX then break end
        local cnt = list[i][2] or 1
        local w = math.max(PD.TBL_ICON, PD.TextW(format("%d", cnt), PD.TBL_MAT_CNT_FS))
        local step = w + ((n > 0) and PD.TBL_BLK_GAP or 0)
        if total + step + PD.TBL_MARK_W > budget then
            return out, total, true
        end
        total = total + step
        out[#out + 1] = { id = list[i][1], cnt = cnt, w = w }
        n = n + 1
    end
    return out, total, n < #list
end

function PD.PaintMats(r, blocks, cut, grey, rightX)
    local n = blocks and #blocks or 0
    local W = PD.LV_ROW_W or PD.COL_LW
    local right = (rightX and rightX > 0) and rightX or (W - PD.TBL_MAT_RPAD)
    if cut then
        local b = PD.RowBlk(r, n + 1)
        b.ic:Hide()
        if b.tag then b.tag:Hide() end
        if getHui() and getHui().SetIconRing then getHui().SetIconRing(b.ic, nil) end
        b.ct:SetText("")
        b.ct:Hide()
        b.nm:SetTextColor(Unpack(grey and C_DIM or C_TEXT))
        b.nm:SetText("…")
        b.nm:ClearAllPoints()
        b.nm:SetPoint("RIGHT", r, "RIGHT", -(W - right), PD.TBL_NAME_DY)
        b.nm:Show()
        b.zone:Hide()
        right = right - PD.TBL_MARK_W - PD.TBL_BLK_GAP
    end
    for k = n, 1, -1 do
        local blk = blocks[k]
        local b = PD.RowBlk(r, k)
        SetIcon(b.ic, PD.ItemIcon(blk.id))
        b.ic:SetDesaturated(grey and true or false)
        if getHui() and getHui().SetIconRing then
            local bq = PD.QualCached(blk.id)
            getHui().SetIconRing(b.ic, bq and getHui().QColor and { getHui().QColor(bq) } or nil)
        end
        b.ic:ClearAllPoints()
        b.ic:SetPoint("RIGHT", r, "RIGHT", -(W - right), 0)
        b.nm:Hide()
        b.ct:SetTextColor(Unpack(grey and C_DIM or C_GOLD))
        b.ct:SetText(format("%d", blk.cnt))
        b.ct:ClearAllPoints()
        b.ct:SetPoint("RIGHT", r, "RIGHT", -(W - right), PD.TBL_MAT_CNT_DY)
        b.zone.__it = { blk.id }
        b.zone:ClearAllPoints()
        b.zone:SetPoint("RIGHT", r, "RIGHT", -(W - right), 0)
        b.zone:SetSize(PD.TBL_ICON, PD.TBL_ICON)
        b.ic:Show(); b.ct:Show(); b.zone:Show()
        if b.tag then
            if blk.tag then b.tag:SetText(blk.tag); b.tag:Show() else b.tag:Hide() end
        end
        right = right - blk.w - PD.TBL_BLK_GAP
    end
    for k = n + (cut and 1 or 0) + 1, #r.blk do
        local b = r.blk[k]
        b.ic:Hide(); b.nm:Hide(); b.ct:Hide(); b.zone:Hide()
        if b.tag then b.tag:Hide() end
        if getHui() and getHui().SetIconRing then getHui().SetIconRing(b.ic, nil) end
    end
end

function PD.LevelSrc(rec, profession, resolved, frozen)
    if not rec then return nil, nil, nil end
    local E=getEco()
    resolved=resolved or (rec.spell and rec) or (E and E.FindRecipe and E.FindRecipe(profession or PD.cur, rec[1] or rec.spellID))
    local card=resolved and PD.RecipeLearningCard(resolved,frozen==true)
    if card then
        local text=card.kind=="trainer" and card.text==L["训练师"] and L["训练师"] or card.text
        local detail=card.kind=="unknown" and card.lines[1] and card.lines[1][1] or nil
        if type(detail)=="string" then
            local pfx=format(L["图纸：%s"],"")
            if #pfx>0 and detail:sub(1,#pfx)==pfx then detail=detail:sub(#pfx+1) end
        end
        return text,detail,card.kind
    end
    local src = rec[14]
    local f = rec[13]
    local fid = f and f[1]
    if type(fid) ~= "number" then return L["训练师"], nil, nil end
    local SM = getMerge()
    local raw = (SM and SM.SourceOf) and SM.SourceOf(fid) or nil
    local view = raw or (type(src) == "table" and src or nil)
    local kind = (SM and SM.Primary) and SM.Primary(view) or nil
    if not kind then
        view = type(src) == "table" and src or nil
        kind = (SM and SM.Primary) and SM.Primary(view) or nil
    end
    local drops = view and (view.drops or view.d) or nil
    local nDrop = (type(drops) == "table") and #drops or 0
    local name = tostring(PD.ItemName(fid) or "")
    if kind == "vendor" then
        local detail
        if nDrop > 0 then detail = format(L["%s · 掉落 %d 处"], name, nDrop) end
        return L["图纸|商人"], detail, kind
    elseif kind == "currency" then
        local nCur = (SM and SM.CurrencyCount) and SM.CurrencyCount(view) or 0
        return L["图纸|兑换"], format(L["%s · 兑换 %d 处"], name, nCur), kind
    elseif kind == "drop" then
        return L["图纸|掉落"], nDrop>0 and format(L["%s · 掉落 %d 处"], name, nDrop) or name, kind
    elseif kind == "quest" then
        return L["图纸|任务"], nil, kind
    end
    return L["图纸|未知"], nil, kind
end

function PD.SourceParts(s)
    local out, extra = {}, {}
    if not s then return out, extra end
    if s.skill then
        out[#out + 1] = { text = format(L["技能 %s"], tostring(s.skill)), kind = "skill" }
    end
    local vs = PD.VendorListOf(s)
    local nVendor = (type(vs) == "table") and #vs or 0
    local nDrop = (type(s.drops) == "table") and #s.drops or 0
    if nVendor > 0 then
        if nVendor > 1 then
            out[#out + 1] = { text = format(L["商人：%s 等 %d 人"], PD.VendorName(vs[1]), nVendor), vendor = true }
        elseif nVendor == 1 then
            local v = vs[1]
            out[#out + 1] = { text = format(L["商人：%s"], PD.VendorName(v)), vendor = true }
        end
        if nDrop > 0 then
            extra[#extra + 1] = { text = format(L["另有掉落 %d 处"], nDrop), kind = "drop" }
        end
    elseif nDrop > 0 then
        out[#out + 1] = { text = format(L["掉落 %d 处"], nDrop), kind = "drop" }
    end
    return out, extra
end

function PD.SourceText(s)
    local p = PD.SourceParts(s)
    if #p == 0 then return nil end
    local t = {}
    for i = 1, #p do t[i] = p[i].text end
    return table.concat(t, " · ")
end

function PD.SourceExtraText(s)
    local _, extra = PD.SourceParts(s)
    if type(extra) ~= "table" or #extra == 0 then return nil end
    local t = {}
    for i = 1, #extra do t[i] = extra[i].text end
    return table.concat(t, " · ")
end

function PD.FormulaOffersByNpc(fid)
    if not fid then return nil end
    local S = getSupply()
    local list = S and S.DisplayList and S.DisplayList(fid) or nil
    if type(list) ~= "table" then return nil end
    local map = {}
    for _, o in ipairs(list) do
        if o.npcID then
            local cur = map[o.npcID]
            if not cur then
                map[o.npcID] = o
            else
                if not cur.options then cur = {options={cur}}; map[o.npcID] = cur end
                cur.options[#cur.options + 1] = o
            end
        end
    end
    return map
end

function PD.VendorLines(s, fid, routeConds)
    local out = {}
    if not (s and s.vendors and #s.vendors > 0) then return out end
    local vs = PD.VendorListOf(s)
    if #vs == 0 then return out end
    local ds = getDS()
    local offers = PD.FormulaOffersByNpc(fid)
    local seen = {}
    for i = 1, #vs do
        local v = vs[i]
        local id = v and (v.id or v.npcID)
        if v and (v.name or v.zone) and not (id and seen[id]) then
            if id then seen[id] = true end
            local npc = id and ds and ds.Npc and ds.Npc(id)
            local ftag = PD.FactionTag(v.faction or (npc and npc.faction))
            local nm = format(L["商人：%s"], PD.VendorName(v))
            if ftag then nm = nm .. " " .. ftag end
            local zn = v.zone
            local areaID = v.areaID or v.area
            if (not zn or zn == "") and npc then
                if npc.spawns and npc.spawns[1] then
                    areaID = npc.spawns[1].areaID or areaID
                elseif npc.areaIDs and npc.areaIDs[1] then
                    areaID = npc.areaIDs[1] or areaID
                end
                zn = areaID and ds and ds.RawText and ds.RawText("zone", areaID)
            end
            if zn and zn ~= "" then
                local zt = areaID and PD.ZoneTypeTag(areaID)
                nm = nm .. " · " .. (zt and zt ~= L["大世界"] and ("[" .. zt .. "·" .. tostring(zn) .. "]") or tostring(zn))
            end
            local o = offers and offers[id]
            if not o and ((v.price or 0) > 0 or (v.cur or v.currencyID or 0) > 0 or v.hasExtendedCost
                or #(v.currencies or {})>0 or #(v.costItems or {})>0) then
                o = { price = v.price or 0, currencyID = v.cur or v.currencyID or 0,
                      currencyAmount = v.amt or v.currencyAmount or 0, quantity = v.quantity or 1,
                      maxStock = v.maxStock or v.stock,
                      currencies=v.currencies,costItems=v.costItems,conditions=v.conditions }
            end
            if o then
                nm = nm .. " · " .. PD.FormulaCostText(o)
                local ms = o.maxStock ~= nil and o.maxStock or o.stock
                if type(ms) == "number" and ms >= 0 then
                    nm = nm .. " · " .. format(L["限量 ×%d"], ms)
                end
            end
            out[#out + 1] = { nm, 0.78, 0.78, 0.78 }
            PD.PurchaseConditionLines(out, id, fid, o or v, routeConds)
        end
    end
    local ents = PD.VendorEntries(s)
    if #ents == 1 then
        out[#out + 1] = { L["点击：在地图上标记该 NPC"], 1, 0.82, 0 }
    elseif #ents > 1 then
        out[#out + 1] = { L["点击：选择要标记的 NPC"], 1, 0.82, 0 }
    end
    return out
end

function PD.FormulaCostText(offer)
    if type(offer) ~= "table" then return L["请核对价格"] end
    if offer.options then
        local options = {}
        for _, option in ipairs(offer.options) do options[#options + 1] = "(" .. PD.FormulaCostText(option) .. ")" end
        return table.concat(options, " / ")
    end
    local parts = {}
    local curID = tonumber(offer.currencyID) or 0
    if type(offer.currencies)=="table" and #offer.currencies>0 then
        for _,cost in ipairs(offer.currencies)do
            parts[#parts+1]=PD.FormulaCostText({currencyID=cost.id,currencyAmount=cost.count})
        end
    elseif curID > 0 then
        local ds = getDS()
        local name = ds and ds.RawText and ds.RawText("currency", curID)
        local icon
        if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
            local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, curID)
            if ok and type(info) == "table" then
                name = name or info.name
                if type(info.iconFileID) == "number" and info.iconFileID > 0 then
                    icon = info.iconFileID
                end
            end
        end
        if not icon then
            local curMeta = ds and ds.Currency and ds.Currency(curID)
            icon = curMeta and curMeta.icon
        end
        if not name then name = format(L["通货 #%d"], curID) end
        local amt = tonumber(offer.currencyAmount) or 0
        local texIcon = PD.NormTexIcon(icon)
        parts[#parts + 1] = (texIcon and format("|T%s:14:14|t", texIcon) or "") .. name .. " ×" .. tostring(amt)
    end
    for _,cost in ipairs(offer.costItems or {})do
        parts[#parts+1]=(PD.ItemName(cost.id) or ("item #"..tostring(cost.id))).." ×"..tostring(cost.count)
    end
    local ra = getRA()
    if (tonumber(offer.price) or 0)>0 then parts[#parts+1]=(ra and ra.MoneyStr) and ra.MoneyStr(offer.price,"copper") or tostring(offer.price) end
    if #parts == 0 then
        if offer.price == 0 and offer.priceVerified then parts[1] = (ra and ra.MoneyStr) and ra.MoneyStr(0,"copper") or "0"
        else return L["请核对价格"] end
    end
    local qty = tonumber(offer.quantity) or 0
    if qty > 1 then parts[#parts + 1] = format(L["每组 %d 件"], qty) end
    if #parts == 0 then return L["请核对价格"] end
    return table.concat(parts, " · ")
end

function PD.FormulaAuctionLine(fid)
    if not fid then return nil end
    local RAmod = getRA()
    local p = RAmod and RAmod.AHPriceOf and RAmod.AHPriceOf(fid)
    if type(p) ~= "number" or p <= 0 then return nil end
    return { format(L["拍卖行：%s"], RAmod.MoneyStr(p, "copper")), 0.72, 0.72, 0.88 }
end

function PD.VendorEntries(s)
    local out = {}
    local ds = getDS()
    local vs = PD.VendorListOf(s)
    for i = 1, #vs do
        local v = vs[i]
        local vid = v.id or v.npcID
        local npc = vid and ds and ds.Npc and ds.Npc(vid)
        local sp = npc and npc.spawns and npc.spawns[1]
        local aid = sp and (sp.areaID or sp.zoneID) or nil
        local loc = sp and (sp.uiMapID or aid) and { aid, sp.uiMapID, sp.x, sp.y } or nil
        if loc then
            local zone = v.zone
            if not zone or zone == "" then
                zone = (loc[2] and PD.MapName(loc[2], PD.CampZoneName(loc[1], ""))) or PD.CampZoneName(loc[1], "")
            end
            out[#out + 1] = { loc = loc, name = PD.VendorName(v), zone = zone }
        end
    end
    return out
end

function PD.VendorAct(s)
    return function(zone)
        local ents = PD.VendorEntries(s)
        if #ents == 0 then
            PD.MarkVendorLoc(nil)
        elseif #ents == 1 then
            PD.HideVendorPick()
            PD.MarkVendorLoc(ents[1].loc)
        else
            PD.VendorPickToggle(zone, ents)
        end
    end
end

PD.TEACH_SHOW = 10
PD.TEACH_CACHE = {}

function PD.TeachRoster(spell)
    local ds = getDS()
    local lr = spell and ds and ds.LearningRoutes and ds.LearningRoutes(tonumber(spell) or spell)
    local routes = type(lr) == "table" and lr.routes or lr
    if type(routes) ~= "table" then return nil end
    local ids, seen = {}, {}
    for _, rt in ipairs(routes) do
        if type(rt) == "table" and rt.kind == "trainer" then
            if type(rt.npcID) == "number" and not seen[rt.npcID] then
                seen[rt.npcID] = true
                ids[#ids + 1] = rt.npcID
            end
            for _, nid in ipairs(rt.npcIDs or {}) do
                if type(nid) == "number" and not seen[nid] then
                    seen[nid] = true
                    ids[#ids + 1] = nid
                end
            end
            for _, tr in ipairs(rt.trainers or {}) do
                local nid = type(tr) == "table" and tr.npcID or tr
                if type(nid) == "number" and not seen[nid] then
                    seen[nid] = true
                    ids[#ids + 1] = nid
                end
            end
        end
    end
    if #ids == 0 then return nil end
    local out = {}
    for _, nid in ipairs(ids) do
        local npc = ds.Npc and ds.Npc(nid)
        local sp = npc and npc.spawns and npc.spawns[1]
        local mp = sp and sp.uiMapID
        local aid = (sp and (sp.areaID or sp.zoneID)) or (npc and npc.areaIDs and npc.areaIDs[1]) or nil
        local loc = (sp and (mp or aid) and sp.x and sp.y) and { aid, mp, sp.x, sp.y } or nil
        local zn = (aid and ds.RawText and ds.RawText("zone", aid))
            or (mp and PD.MapName(mp, "")) or ""
        if zn ~= "" and aid then
            local zt = PD.ZoneTypeTag(aid)
            if zt and zt ~= L["大世界"] then
                zn = "[" .. zt .. "·" .. tostring(zn) .. "]"
            end
        end
        out[#out + 1] = {
            npcID = nid,
            name = (ds.NpcName and ds.NpcName(nid)) or ("#" .. tostring(nid)),
            loc = loc,
            zone = zn,
        }
    end
    return #ids, out
end

function PD.TeachInfo(spell)
    spell = tonumber(spell) or spell
    local cache = PD.TEACH_CACHE
    local hit = spell and cache[spell]
    if hit ~= nil then
        if hit == false then return nil end
        return hit[1], hit[2]
    end
    local cnt, list = PD.TeachRoster(spell)
    local out = {}
    if cnt and cnt <= PD.TEACH_SHOW then
        for i = 1, #(list or {}) do
            if list[i].loc or (list[i].zone and list[i].zone ~= "") then
                out[#out + 1] = list[i]
            end
        end
    end
    if (not cnt) or #out == 0 then
        if spell then cache[spell] = false end
        return nil
    end
    if spell then cache[spell] = { cnt, out } end
    return cnt, out
end

function PD.TeachVal(spell)
    local cnt, list = PD.TeachInfo(spell)
    if not cnt then return nil end
    if #list <= 1 then return list[1].name end
    return format(L["%s 等 %d 人"], list[1].name, #list)
end

function PD.TeachLines(spell, plain)
    local cnt, list = PD.TeachInfo(spell)
    if not cnt then return nil end
    local out, locCnt = {}, 0
    for i = 1, #list do
        local e = list[i]
        if e.loc then locCnt = locCnt + 1 end
        local nm = format(L["训练师：%s"], e.name)
        if e.zone ~= "" then nm = nm .. " · " .. e.zone end
        out[#out + 1] = { nm, 0.75, 0.75, 0.75 }
        if e.npcID then
            local quest=PD.SourceQuestText("trainer",e.npcID,spell)
            local access=PD.SourceAccessText("trainer",e.npcID,spell)
            if quest then out[#out+1]={"  "..quest,0.81,0.85,0.89} end
            if access then out[#out+1]={"  "..access,0.81,0.85,0.89} end
        end
    end
    if not plain and locCnt > 0 then
        out[#out + 1] = { locCnt == 1 and L["点击：在地图上标记该 NPC"]
            or L["点击：选择要标记的 NPC"], 1, 0.82, 0 }
    end
    return out
end

function PD.TeachAct(spell)
    return function(zone)
        local cnt, list = PD.TeachInfo(spell)
        if not (list and #list > 0) then return end
        local pinned = {}
        for i = 1, #list do
            if list[i].loc then pinned[#pinned + 1] = list[i] end
        end
        if #pinned == 0 then
            PD.MarkVendorLoc(nil)
        elseif #pinned == 1 then
            PD.HideVendorPick()
            PD.MarkVendorLoc(pinned[1].loc)
        else
            PD.VendorPickToggle(zone, pinned, L["选择要标记的训练师"])
        end
    end
end

function PD.TrainerCard(spell)
    local lines = {}
    local extra = PD.TeachLines(spell)
    if extra then
        for i = 1, #extra do lines[#lines + 1] = extra[i] end
    end
    return {
        kind = "trainer", text = TRAINER_CARD.text, lines = lines,
        act = extra and PD.TeachAct(spell) or nil,
    }
end

function PD.DropName(dd)
    if not dd then return "?" end
    local ds = getDS()
    local id = dd.npcID or dd.id
    local nm = id and ds and ds.RawText and ds.RawText("npc", id)
    if nm and nm ~= "" then return nm end
    return tostring(dd.npc or (id and ("#" .. tostring(id))) or "?")
end

function PD.DropZone(dd, uiMap)
    if dd and dd.zone and dd.zone ~= "" then return dd.zone end
    local ds = getDS()
    local aid = dd and (dd.areaID or dd.zoneID) or nil
    local zn = aid and ds and ds.RawText and ds.RawText("zone", aid)
    if zn and zn ~= "" then return zn end
    local z = uiMap and PD.MapName(uiMap, nil) or nil
    return z or ""
end

function PD.DropEntries(s)
    local out, seen = {}, {}
    if not (s and s.drops) then return out end
    local ds = getDS()
    for _, dd in ipairs(s.drops) do
        local nid = dd.npcID or dd.id
        local npc = nid and ds and ds.Npc and ds.Npc(nid)
        local sp = npc and npc.spawns and npc.spawns[1]
        local ui = sp and sp.uiMapID
        local x, y = sp and sp.x, sp and sp.y
        if ui and type(x) == "number" and type(y) == "number" and x > 0 and y > 0 then
            local key = tostring(nid or dd.npc or "?") .. "|" .. tostring(ui)
            if not seen[key] then
                seen[key] = true
                out[#out + 1] = {
                    loc = { sp.areaID or sp.zoneID, ui, x, y },
                    name = PD.DropName(dd),
                    zone = PD.DropZone(dd, ui),
                }
            end
        end
    end
    return out
end

function PD.DropAct(s)
    return function(zone)
        local ents = PD.DropEntries(s)
        if #ents == 0 then
            PD.MarkVendorLoc(nil)
        elseif #ents == 1 then
            PD.HideVendorPick()
            PD.MarkVendorLoc(ents[1].loc)
        else
            PD.HideVendorPick()
            PD.VendorPickToggle(zone, ents, L["选择要标记的 NPC"])
        end
    end
end

function PD.DropSrcLine(s)
    if not (s and type(s.drops) == "table") then return nil end
    if #s.drops == 0 then
        if s.worldDrop then
            return L["图纸·掉落:"], L["[大世界] 世界掉落"], L["[大世界] 世界掉落"]
        end
        return nil
    end
    local dd = s.drops[1]
    local ds = getDS()
    local nid = dd.npcID or dd.id
    local npc = nid and ds and ds.Npc and ds.Npc(nid)
    local cls = dd.classification ~= nil and dd.classification or (npc and npc.classification)
    local clsTag = PD.NpcClassTag(cls)
    local aid = dd.areaID or dd.area
    if not aid and npc and npc.spawns and npc.spawns[1] then aid = npc.spawns[1].areaID end
    local zt = aid and PD.ZoneTypeTag(aid)
    local zn = PD.DropZone(dd, nil)
    local loc = ""
    if zt and zn ~= "" then loc = "[" .. zt .. "·" .. zn .. "] "
    elseif zn ~= "" then loc = "[" .. zn .. "] "
    elseif zt then loc = "[" .. zt .. "] " end
    local nm = PD.DropName(dd)
    local summary = loc .. clsTag .. "·" .. nm
    if dd.chance then
        local pct = dd.chance
        if pct > 0 and pct <= 1 then pct = pct * 100 end
        if pct >= 1 then
            summary = summary .. format(" %.0f%%", pct)
        elseif pct > 0 then
            summary = summary .. format(" %.1f%%", pct)
        end
    end
    local pre = L["图纸·掉落"]
    if #s.drops > 1 then pre = pre .. format(L["(%d处)"], #s.drops) end
    pre = pre .. ":"
    return pre, summary, summary
end

function PD.DropLines(s)
    local out, seen = {}, {}
    if not s then return out end
    if not (s.drops and #s.drops > 0) then
        if s.worldDrop then
            out[#out + 1] = { L["掉落：[大世界] 世界随机掉落"], 0.75, 0.75, 0.75 }
        end
        return out
    end
    local ds = getDS()
    local ents = PD.DropEntries(s)
    local located = {}
    for i = 1, #ents do located[ents[i].name] = true end
    for i = 1, math.min(#s.drops, 8) do
        local dd = s.drops[i]
        if dd and (dd.npc or dd.npcID or dd.id or dd.zone) then
            local nm = PD.DropName(dd)
            local nid = dd.npcID or dd.id
            local npc = nid and ds and ds.Npc and ds.Npc(nid)
            local cls = dd.classification ~= nil and dd.classification or (npc and npc.classification)
            local clsTag = PD.NpcClassTag(cls)
            local aid = dd.areaID or dd.area
            if not aid and npc and npc.spawns and npc.spawns[1] then aid = npc.spawns[1].areaID end
            local zn = PD.DropZone(dd, nil)
            local zt = aid and PD.ZoneTypeTag(aid)
            local key = nm .. "|" .. tostring(zn or "")
            if not seen[key] then
                seen[key] = true
                local loc = ""
                if zt and zn ~= "" then loc = "[" .. zt .. "·" .. zn .. "] "
                elseif zn ~= "" then loc = "[" .. zn .. "] "
                elseif zt then loc = "[" .. zt .. "] " end
                local line = L["掉落："] .. loc .. clsTag .. "·" .. nm
                if dd.chance then
                    local pct = dd.chance
                    if pct > 0 and pct <= 1 then pct = pct * 100 end
                    if pct >= 1 then
                        line = line .. format(L[" · %d%%"], math.min(100, math.floor(pct + 0.5)))
                    elseif pct > 0 then
                        line = line .. format(" · %.2f%%", pct)
                    end
                end
                if not located[nm] and zt ~= L["团本"] and zt ~= L["地下城"] then
                    line = line .. " · " .. L["暂无坐标"]
                end
                out[#out + 1] = { line, 0.78, 0.78, 0.78 }
            end
        end
    end
    if #s.drops > 8 then
        out[#out + 1] = { format(L["…等 %d 处"], #s.drops), 0.6, 0.6, 0.6 }
    end
    if #ents == 1 then
        out[#out + 1] = { L["点击：在地图上标记该 NPC"], 1, 0.82, 0 }
    elseif #ents > 1 then
        out[#out + 1] = { L["点击：选择要标记的 NPC"], 1, 0.82, 0 }
    end
    return out
end

function PD.DropZoneText(s, maxN)
    if not (s and type(s.drops) == "table") then return nil end
    local seen, order = {}, {}
    for i = 1, #s.drops do
        local dd = s.drops[i]
        local area = (type(dd) == "table") and dd.area or nil
        if type(area) == "number" then
            local rec = seen[area]
            if rec then
                rec[2] = rec[2] + 1
            else
                rec = { area, 1 }
                seen[area] = rec
                order[#order + 1] = rec
            end
        end
    end
    if #order == 0 then return nil end
    table.sort(order, function(a, b)
        if a[2] ~= b[2] then return a[2] > b[2] end
        return a[1] < b[1]
    end)
    return PD.ZoneText(order, maxN or 3)
end

local PICK_W, PICK_ROW_H, PICK_GAP, PICK_PAD = 210, 24, 2, 6

function PD.HideVendorPick()
    local pick = PD.vendorPick
    if not pick then return end
    if pick:IsShown() then pick:Hide() end
    if pick.__shield then pick.__shield:Hide() end
end

function PD.VendorPickToggle(zone, ents, title)
    local pick = PD.vendorPick
    if pick and pick:IsShown() and pick.__zone == zone then
        pick:Hide()
        return
    end
    if not (getHui() and getHui().layer and getHui().BuildRoundedBG) then
        PD.MarkVendorLoc(ents[1].loc)
        return
    end
    if not pick then
        pick = CreateFrame("Button", nil, PD.page, "BackdropTemplate")
        pick:EnableMouse(true)
        pick:SetFrameLevel(515)
        local shield = CreateFrame("Frame", nil, PD.page)
        shield:EnableMouse(true)
        shield:EnableMouseWheel(true)
        shield:SetAllPoints(PD.page)
        shield:SetScript("OnMouseDown", function() PD.HideVendorPick() end)
        shield:SetScript("OnMouseWheel", function(self, delta)
            PD.HideVendorPick()
            local hb = getHostBridge(); if hb and hb.WheelScroll then hb.WheelScroll(PD.scroll, PD.child, delta) end
        end)
        pick.__shield = shield
        local hui = getHui()
        if hui and hui.BuildRoundedBG and hui.layer then
            hui.BuildRoundedBG(pick, 6, hui.layer.L3, "both", true, 1)
        end
        pick.title = MakeFS(pick, 11, C_GOLD, "LEFT")
        pick.title:SetPoint("TOPLEFT", pick, "TOPLEFT", PICK_PAD + 4, -PICK_PAD)
        pick.__rows = {}
        PD.vendorPick = pick
    end
    local rows = pick.__rows
    local hui = getHui()
    for k = 1, #ents do
        local e = ents[k]
        local r = rows[k]
        if not r then
            r = CreateFrame("Button", nil, pick, "BackdropTemplate")
            r:SetHeight(PICK_ROW_H)
            r.txt = MakeFS(r, 11, C_TEXT, "LEFT")
            r.txt:SetWordWrap(false)
            r.txt:SetPoint("LEFT", r, "LEFT", 6, 0)
            r.txt:SetPoint("RIGHT", r, "RIGHT", -6, 0)
            if hui and hui.BuildCapsule and hui.layer then
                r.__hov = hui.BuildCapsule(r, 4, hui.layer.L5, 0, 2)
                for _, ht in ipairs(r.__hov) do ht:Hide() end
            end
            r:SetScript("OnEnter", function(self)
                if self.__hov then
                    for _, ht in ipairs(self.__hov) do ht:Show() end
                end
            end)
            r:SetScript("OnLeave", function(self)
                if self.__hov then
                    for _, ht in ipairs(self.__hov) do ht:Hide() end
                end
            end)
            rows[k] = r
        end
        r.txt:SetText(e.zone and e.zone ~= ""
                      and (tostring(e.name or "?") .. " · " .. tostring(e.zone))
                      or tostring(e.name or "?"))
        r:SetScript("OnClick", function()
            PD.HideVendorPick()
            PD.MarkVendorLoc(e.loc)
        end)
        r:ClearAllPoints()
        if k == 1 then
            r:SetPoint("TOPLEFT", pick, "TOPLEFT", PICK_PAD, -(PICK_PAD + 18))
        else
            r:SetPoint("TOPLEFT", rows[k - 1], "BOTTOMLEFT", 0, -PICK_GAP)
        end
        r:SetPoint("RIGHT", pick, "RIGHT", -PICK_PAD, 0)
        r:Show()
    end
    for k = #ents + 1, #rows do
        rows[k]:Hide()
    end
    pick:SetWidth(PICK_W)
    pick:SetHeight(PICK_PAD + 18 + #ents * PICK_ROW_H + (#ents - 1) * PICK_GAP + PICK_PAD)
    pick.title:SetText(title or L["选择要标记的商人"])
    pick:ClearAllPoints()
    pick:SetPoint("TOPRIGHT", zone, "BOTTOMRIGHT", 0, -4)
    if pick.__shield then
        pick.__shield:SetFrameLevel(pick:GetFrameLevel() - 1)
        pick.__shield:Show()
    end
    pick:Show()
end

local function reagentsToMats(reagents)
    if type(reagents) ~= "table" then return {} end
    local mats = {}
    for i = 1, #reagents do
        local m = reagents[i]
        if type(m) == "table" then
            local iid = m.itemID or m[1]
            local cnt = m.count or m[2] or 1
            if type(iid) == "number" then
                mats[#mats + 1] = { iid, cnt }
            end
        end
    end
    return mats
end

local function isV2Recipe(row)
    return type(row) == "table" and type(row.spellID) == "number"
end

local function v2ToCompatRow(rec)
    return {
        rec.spellID,
        rec.outputItemID,
        rec.outputCountMin or 1,
        rec.categoryKey or "",
        "",
        "",
        rec.learnedAt,
        rec.yellow,
        rec.green,
        rec.grey,
        rec.isNew,
        reagentsToMats(rec.reagents),
    }
end

function PD.RecipeData(row, kind, slug)
    local curSlug = slug or PD.cur
    local E = getEco()
    if E and E.Normalize then
        local resolved = E.Normalize(row, curSlug, kind or "rows")
        if resolved then
            if E.AttachLearningInfo then E.AttachLearningInfo(resolved, E.Known and E.Known(resolved.spell)) end
            if isV2Recipe(row) and row.availability ~= "live" then
                resolved.clientUnavailable = true
            end
            return resolved
        end
    end
    if isV2Recipe(row) then
        local mats = reagentsToMats(row.reagents)
        local r = {
            profession = row.profession or curSlug,
            spell = row.spellID,
            item = row.outputItemID,
            count = row.outputCountMin or 1,
            outputMin = row.outputCountMin,
            outputMax = row.outputCountMax,
            mats = mats,
            orange = row.orange,
            learn = row.learnedAt,
            yellow = row.yellow,
            green = row.green,
            grey = row.grey,
            availability = row.availability,
            clientUnavailable = (row.availability ~= nil and row.availability ~= "live") or nil,
        }
        if E and E.ResolveRecipe then return E.ResolveRecipe(r, curSlug) end
        r.dataSource = "catalogue"
        return r
    end
    local r
    if kind == "enchants" then
        r = { spell = row[14], item = row[15], count = 1, mats = row[9], learn = row[5], yellow = row[6], green = row[7], grey = row[8] }
    elseif kind == "crafted" then
        r = { spell = row[1], item = row[2], count = row[3], mats = row[8], learn = row[4], yellow = row[5], green = row[6], grey = row[7] }
    else
        r = { spell = row[1], item = row[2], count = row[3], mats = row[12], learn = row[7], yellow = row[8], green = row[9], grey = row[10] }
    end
    r.orange = row.orange
    if E and E.ResolveRecipe then return E.ResolveRecipe(r, curSlug) end
    r.dataSource = "catalogue"
    r.clientPending = type(r.mats) ~= "table" or (r.item and not r.count)
    return r
end

function PD.RecipeOutputText(r)
    local lo, hi = r and tonumber(r.outputMin), r and tonumber(r.outputMax)
    if r and r.variableOutput and lo and hi and lo > 0 and hi > lo then
        return format(L["每次产量：%d–%d；按最低产量计算，实际多产可减少后续材料需求。"], lo, hi)
    end
    if r and r.variableOutput and r.outputBasis=="reference" then
        return format(L["随机产量范围暂未读取；按已有资料每次 %d 件估算。"], r.count or r[3] or 1)
    end
end

function PD.RecipeSourceLines(lines, r)
    local tt = getTT()
    return tt and tt.RecipeSourceLines and tt.RecipeSourceLines(lines, r) or (lines or {})
end

function PD.RecipeVisible(spell, slug)
    local ds = getDS()
    local rec = type(spell) == "number" and ds and ds.Recipe and ds.Recipe(spell)
    if rec then
        if rec.availability ~= "live" then
            return PD.moneyKey == PD.SRC_NIP_KEY
        end
        return true
    end
    if (slug or PD.cur) == "poisons" then return true end
    local E = getEco()
    if E and E.ResolveRecipe then
        local resolved = E.ResolveRecipe({ spell = spell }, slug or PD.cur)
        return not resolved.clientUnavailable
    end
    return true
end

function PD.UniqList(list)
    local out, seen = {}, {}
    if type(list) ~= "table" then return out end
    for i = 1, #list do
        local v = list[i]
        if type(v) == "string" and v ~= "" and not seen[v] then
            seen[v] = true
            out[#out + 1] = v
        end
    end
    return out
end

PD.spellNameMemo, PD.spellNameN = {}, 0

function PD.SpellName(id)
    id = tonumber(id)
    if not id then return nil end
    local m = PD.spellNameMemo[id]
    if m ~= nil then
        if m == false then return nil end
        return m
    end
    local ds = getDS()
    local nm = ds and ds.RawText and ds.RawText("spell", id)
    if not nm and C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
            nm = info.name
        end
    end
    if not nm and type(GetSpellInfo) == "function" then
        local ok, v = pcall(GetSpellInfo, id)
        if ok and type(v) == "string" and v ~= "" then nm = v end
    end
    if PD.spellNameN >= 4096 then
        PD.spellNameMemo, PD.spellNameN = {}, 0
    end
    if nm then
        PD.spellNameMemo[id] = nm
        PD.spellNameN = PD.spellNameN + 1
        return nm
    end
    PD.spellNameMemo[id] = false
    return nil
end

function PD.SpellTitle(id)
    local full = PD.SpellName(id)
    if not full then return nil end
    local tail = full:match("^.+%-%s*(.+)$")
    if type(tail) == "string" and tail ~= "" then return tail end
    return nil
end

function PD.SpellLink(id)
    id = tonumber(id)
    if not id then return nil end
    if C_Spell and C_Spell.GetSpellLink then
        local okL, l = pcall(C_Spell.GetSpellLink, id)
        if okL then
            if type(l) == "string" and l ~= "" then return l end
            if type(l) == "table" and type(l.link) == "string" and l.link ~= "" then return l.link end
        end
    end
    local nm = PD.SpellName(id)
    if not nm then return nil end
    return "|cff71d5ff|Hspell:" .. id .. ":0|h[" .. nm .. "]|h|r"
end

function PD.InsertSpellLink(id)
    id = tonumber(id)
    if not id then return false end
    local link = PD.SpellLink(id)
    if not link then return false end
    local function box()
        if type(ChatEdit_GetActiveWindow) ~= "function" then return nil end
        local ok, eb = pcall(ChatEdit_GetActiveWindow)
        if ok and eb then return eb end
        return nil
    end
    local function verified()
        local eb = box()
        if not (eb and eb.GetText) then return false end
        local ok, txt = pcall(eb.GetText, eb)
        return ok and type(txt) == "string" and txt:find("Hspell:", 1, true) ~= nil
    end
    pcall(function()
        if type(ChatFrame_OpenChat) == "function" then pcall(ChatFrame_OpenChat, "") end
        if type(ChatEdit_InsertLink) == "function" then pcall(ChatEdit_InsertLink, link) end
        if verified() then return end
        local eb = box()
        if eb and eb.Insert then pcall(eb.Insert, eb, link) end
        if verified() then return end
        if type(ChatFrame_OpenChat) == "function" then pcall(ChatFrame_OpenChat, link) end
    end)
    if verified() then return true end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if verified() then return end
            if type(ChatFrame_OpenChat) == "function" then pcall(ChatFrame_OpenChat, "") end
            if type(ChatEdit_InsertLink) == "function" then pcall(ChatEdit_InsertLink, link) end
            if verified() then return end
            local eb = box()
            if eb and eb.Insert then pcall(eb.Insert, eb, link) end
        end)
    end
    return false
end

function PD.JoinTop(list, n, sep)
    local u = PD.UniqList(list)
    if #u == 0 then return "" end
    if #u <= n then return table.concat(u, sep) end
    local head = {}
    for i = 1, n do head[i] = u[i] end
    return table.concat(head, sep) .. format(L[" 等 %d 项"], #u - n)
end

function PD.RecipeColors(orange, yellow, green, grey)
    if orange or yellow or green or grey then return { orange, yellow, green, grey } end
end

local ENCH_SLOT_LABELS = {
    chest = L["胸甲"], bracer = L["护腕"], cloak = L["披风"],
    boots = L["靴子"], gloves = L["手套"], weapon = L["武器"],
    twohand = L["双手武器"], shield = L["盾牌"], offhand = L["副手"],
    ring = L["戒指"], wand = L["魔杖"], rod = L["附魔棒"],
    neck = L["项链"], ["weapon_1h"] = L["单手武器"], ["weapon_2h"] = L["双手武器"],
    other = L["其他"],
}

local function formatEnchantStats(stats)
    if type(stats) ~= "table" then return "" end
    local out = {}
    if type(stats.stat) == "string" and stats.stat ~= "" then
        local val = stats.value or stats.base_points
        out[#out + 1] = val and (tostring(stats.stat) .. "+" .. tostring(val)) or tostring(stats.stat)
    elseif type(stats.base_points) == "number" and stats.base_points ~= 0 then
        out[#out + 1] = "+" .. tostring(stats.base_points)
    end
    for i = 1, #stats do
        local s = stats[i]
        if type(s) == "table" and s.stat then
            out[#out + 1] = tostring(s.stat) .. (s.value and ("+" .. tostring(s.value)) or "")
        elseif type(s) == "string" and s ~= "" then
            out[#out + 1] = s
        end
    end
    return table.concat(out, " · ")
end

function PD.EnchantSpec(en)
    local isV2 = isV2Recipe(en)
    local spell = isV2 and en.spellID or en[14]
    local resolved = PD.RecipeData(en, "enchants")
    local mats = resolved.mats or (isV2 and reagentsToMats(en.reagents) or en[9]) or {}
    local ra = getRA()
    local ds = getDS()
    local orange = resolved.orange or resolved.learn
    local colors = PD.RecipeColors(orange, resolved.yellow, resolved.green, resolved.grey)
    local clientPending = resolved.clientPending
    local matCol, _, _, matSg = PD.MatCol(mats, PD.MAT_FS, PD.MAT_W)
    local costStr, total, unpriced, ah
    if mats and #mats > 0 and ra and ra.MatListCost then
        total, unpriced = ra.MatListCost(mats)
        if total <= 0 or unpriced >= #mats then
            costStr = "—"
        else
            costStr = (unpriced > 0 and "≈" or "") .. ra.MoneyStr(total, "copper")
        end
    end
    local outItem = resolved.item or (isV2 and en.outputItemID) or (not isV2 and en[15])
    local ahStr = "—"
    if outItem and ra and ra.AHPriceOf then
        ah = ra.AHPriceOf(outItem)
        ahStr = ah and ra.MoneyStr(ah, "copper") or "—"
    end
    local slotKey = isV2 and ((type(en.enchantSlot) == "string" and en.enchantSlot ~= "") and en.enchantSlot or "other") or nil
    local slotRaw = slotKey and ds and ds.RawText and ds.RawText("category", slotKey)
    local slotLabel = (slotKey and ((type(slotRaw) == "string" and slotRaw ~= "" and slotRaw) or ENCH_SLOT_LABELS[slotKey] or slotKey))
        or tostring((not isV2 and en[3]) or "")
    local spellEffectRaw = isV2 and spell and ds and type(ds.SpellEffect) == "function" and ds.SpellEffect(spell) or nil
    local effectTx = (type(spellEffectRaw) == "string" and spellEffectRaw ~= "" and spellEffectRaw)
        or (isV2 and formatEnchantStats(en.stats))
        or tostring((not isV2 and en[4]) or "")
    local effectShort = ""
    if effectTx ~= "" then
        local cand = effectTx
        if PD.TextW(effectTx, PD.REC_SUB_FS) > PD.REC_EFFECT_MAXW then
            cand = effectTx:match("使其获得(.+)的效果") or ""
        end
        if cand ~= "" then cand = cand:gsub("%s*%+%s*", "+") end
        if cand ~= ""
           and PD.TextW(cand, PD.REC_SUB_FS) <= PD.REC_EFFECT_MAXW
           and PD.TextW(table.concat(PD.UniqList({ slotLabel, cand }), " · "),
                        PD.REC_SUB_FS) <= PD.REC_SUB_MAXW then
            effectShort = cand
        end
    end
    local learningCard = PD.RecipeLearningCard(resolved, false)
    local src = learningCard and learningCard.source
    local vsEn = (src and PD.VendorListOf(src)) or {}
    local hasVendor = #vsEn > 0
    local drEn = (src and src.drops) or {}
    local acqEn = hasVendor and L["商人售卖"] or L["世界掉落"]
    local base = src and (L["图纸"] .. " · " .. acqEn) or L["训练师"]
    if learningCard then
        base = learningCard.text
    end
    local learningItem = (learningCard and learningCard.fid) or (not isV2 and type(en[15]) == "number" and en[15]) or nil
    local dpre, dval, dact, vlines, dname, dcost
    if hasVendor then
        dpre, dval, dname, dcost = PD.VendorSrcLine(src, learningItem)
        dact = PD.VendorAct(src)
        vlines = (learningCard and learningCard.lines) or PD.VendorLines(src, learningItem, learningCard and learningCard.routeConds)
    elseif learningCard and learningCard.kind == "drop" then
        dpre, dval, dname = PD.DropSrcLine(src)
        dact = PD.DropAct(src)
        vlines = learningCard.lines or PD.DropLines(src)
    elseif #drEn > 0 then
        dpre, dval, dname = PD.DropSrcLine(src)
        dact = PD.DropAct(src)
        vlines = PD.DropLines(src)
    elseif learningCard and learningCard.kind == "quest" then
        local qtxt = PD.QuestShortText(learningCard.quests)
        if qtxt then
            dpre, dval, dname = (learningItem and (L["图纸·任务"] .. ":") or (L["任务"] .. ":")), qtxt, qtxt
        end
        vlines = learningCard.lines
    elseif learningCard and learningCard.kind == "extra" then
        local epre, eval = PD.ExtraSrcShortText(learningCard.extraSources)
        if epre and eval then
            dpre, dval, dname = epre, eval, eval
        end
        vlines = learningCard.lines
    elseif learningCard and (learningCard.kind == "crafted" or learningCard.kind == "auto") then
        vlines = learningCard.lines
    end
    local enchStation = isV2 and PD.StationLabel(en.stationKey, en.profession or PD.cur, true) or nil
    local titleName = (isV2 and (SpellName(spell) or ("#" .. tostring(spell)))) or en[2] or en[1] or "?"
    local lines = PD.RecipeSourceLines({ { titleName } }, resolved)
    if effectTx ~= "" then lines[#lines + 1] = { effectTx } end
    if not dval then
        if learningCard then
            for _, line in ipairs(learningCard.lines) do lines[#lines + 1] = line end
        elseif vlines then
            for _, ln in ipairs(vlines) do lines[#lines + 1] = ln end
        end
    end
    return {
        kind = "row", is_new = isV2 and en.isNew or en[11], _mats = mats, spell = tonumber(spell),
        it = outItem and { outItem } or nil,
        disp = PD.SpellTitle(spell),
        icon = (not outItem) and SpellIcon(spell) or nil,
        qItem = learningItem or outItem,
        text = titleName,
        sub = table.concat(PD.UniqList({ slotLabel, effectShort, enchStation }), " · "),
        mats = clientPending and L["客户端数据待读取"] or matCol,
        matSegs = matSg,
        right = not colors and format(L["学 %s"], tostring(resolved.learn or "—")) or nil,
        right2 = clientPending and L["客户端数据待读取"] or (resolved.clientUnavailable and L["未实装"]) or ((not dval) and base or nil),
        right2Fs = PD.SRC_FS,
        src = src,
        dpre = dpre,
        dval = dval,
        dname = dname,
        dcost = dcost,
        dact = dact,
        vlines = vlines,
        costStr = costStr,
        ahStr = ahStr,
        pct = PD.AhPct(ah, total),
        ahVal = ah,
        costVal = total,
        diffVal = tonumber(resolved.learn),
        gapVal = (ah and total) and (ah - total) or nil,
        sbdiff = colors,
        tipExtra = function()
            local tipLines = PD.PriceTipLines(outItem, mats, { recipe = true, matDetail = PD.MatPriceOn() })
            tipLines = PD.RecipeSourceLines(tipLines, resolved)
            local favIsOn = PD.RecipeFavOn and PD.RecipeFavOn({ qItem = outItem, spell = tonumber(spell) })
            if favIsOn then
                tipLines[#tipLines + 1] = { L["已收藏 · 按住 ALT 点击移出收藏"], 1, 0.82, 0 }
            else
                tipLines[#tipLines + 1] = { L["按住 ALT 点击加入收藏"], 0.65, 0.75, 0.85 }
            end
            return tipLines
        end,
        lines = lines,
        act = dact,
    }
end

function PD.SearchReserve()
    if PD.tab == "recipe" and not PD.setOpen then return PD.SEARCH_RESERVED end
    return 0
end

function PD.SearchHit(s, qOverride)
    local q = (qOverride ~= nil) and qOverride or PD.searchQ
    if not q or q == "" then return true end
    q = string.lower(tostring(q))
    local name = tostring(s.text or "")
    if name ~= "" and string.find(string.lower(name), q, 1, true) then return true end
    local disp = s.disp or (s.spell and PD.SpellTitle(s.spell))
    if disp and disp ~= "" and string.find(string.lower(disp), q, 1, true) then return true end
    local sub = tostring(s.sub or "")
    if sub ~= "" and string.find(string.lower(sub), q, 1, true) then return true end
    for _, m in ipairs(s._mats or {}) do
        local nm = tostring(PD.ItemName(m[1]) or "")
        if nm ~= "" and string.find(string.lower(nm), q, 1, true) then return true end
    end
    return false
end

function PD.SearchFilter(list)
    local q = PD.searchQ
    if not q or q == "" then return list end
    local f = {}
    for _, s in ipairs(list) do
        if PD.SearchHit(s) then f[#f + 1] = s end
    end
    return f
end

function PD.FinishSpecMats(s)
    if s and s._mats then
        s._matsPending = nil
        local sg
        s.mats, _, _, sg = PD.MatCol(s._mats, PD.MAT_FS, PD.MAT_W)
        s.matSegs = sg
    end
    return s
end

function PD.PrepareRecipeCols()
    PD.RECIPE_NAME_W = PD.REC_NAME_W
    PD.MAT_X = 172
    PD.MAT_W = PD.MAT_ROW_W - (6 + PD.DiffBarW() + PD.REC_GAP_W + PD.REC_AH_W + PD.REC_COST_W) - PD.MAT_X - 8
    PD.SyncRows()
end

function PD.FitOneRecipeSpec(s)
    if type(s) ~= "table" then return s end
    s.recipeCols = true
    if s.text and s.text ~= "" then
        s._fullText = s._fullText or s.text
        s.tipTitle = s.tipTitle or s._fullText
        s.text = PD.Fit(s._fullText, PD.REC_FS,
            math.max(1, PD.MAT_X - 8 - PD.RECIPE_PADL))
    end
    PD.RecipeRowLayout(s)
    PD.SrcLineFit(s)
    return s
end

function PD.FitRecipeCols(list, maxW)
    PD.PrepareRecipeCols()
    for _, s in ipairs(list) do
        if not s._lazyKind then
            PD.FitOneRecipeSpec(s)
        end
    end
end

function PD.MaterializeRecipeSpec(spec)
    if type(spec) ~= "table" or not spec._lazyKind then return spec end
    local kind = spec._lazyKind
    local raw = spec._lazyRaw
    local slug = spec._lazySlug
    local recMap = spec._lazyRecipes
    spec._lazyKind = nil
    spec._lazyRaw = nil
    spec._lazySlug = nil
    spec._lazyRecipes = nil
    local prevCur = PD.cur
    if slug then PD.cur = slug end
    local full
    if kind == "recipe" then
        full = PD.RecipeSpec(raw)
    elseif kind == "enchant" then
        full = PD.EnchantSpec(raw)
    elseif kind == "favor" then
        full = PD.FavorSpec(raw, recMap)
    elseif kind == "scroll" then
        full = PD.ScrollSpec(raw)
    end
    PD.cur = prevCur
    if type(full) ~= "table" then return spec end
    PD.FitOneRecipeSpec(full)
    local keepGX, keepGW, keepGTop, keepGH = spec.__gx, spec.__gw, spec.__gtop, spec.__gh
    local keepFixed, keepZ, keepCol, keepSec, keepLast = spec.__fixed, spec.z, spec.col, spec.sec, spec._lastInSec
    for k, v in pairs(full) do
        spec[k] = v
    end
    spec.__gx, spec.__gw, spec.__gtop, spec.__gh = keepGX, keepGW, keepGTop, keepGH
    spec.__fixed, spec.z, spec.col, spec.sec, spec._lastInSec = keepFixed, keepZ, keepCol, keepSec, keepLast
    return spec
end

function PD.BoundRecipeColumns(r,spec,padL)
    local nameWidth=math.max(1,PD.MAT_X-8-padL)
    r.a:SetWidth(nameWidth)
    local subX=padL
    local point,relative,relativePoint,x=r.b:GetPoint(1)
    if relative==r and type(x)=="number" then subX=x end
    r.b:SetWidth(math.max(1,PD.MAT_X-8-subX))
    if subX>=PD.MAT_X-8 then r.b:SetText("") end
    r.e:SetWidth(math.max(1,PD.REC_COST_W-8));r.e:SetJustifyH("RIGHT")
    r.c2:SetWidth(math.max(1,PD.REC_AH_W-8))
    local sourceWidth=math.max(1,PD.DiffBarW()+PD.REC_COST_W+(spec.recipe and PD.REC_AH_W or 0)-8)
    if spec.dval then
        local prefix=math.min(FSW(r.d),math.floor(sourceWidth*0.45))
        local nameW=math.min(FSW(r.dv),math.max(1,sourceWidth-prefix))
        r.d:SetWidth(math.max(1,prefix));r.dv:SetWidth(math.max(1,nameW))
    else r.d:SetWidth(sourceWidth) end
end

local function DiffSegW()
    return (PD.TextW and PD.TextW("000", PD.SB_FS) or 24) + 3
end
function PD.DiffBarW()
    return DiffSegW() * 4 + 6
end

function PD.PaintDiffBar(r, vals)
    if not vals then
        if r.__dbBg then
            for k = 1, 4 do r.__dbBg[k]:Hide() r.__dbTx[k]:Hide() end
        end
        return
    end
    r.__dbBg = r.__dbBg or {}
    r.__dbTx = r.__dbTx or {}
    local seg = DiffSegW()
    local col = PD.SB_COL or { { 1, .5, .2 }, { 1, .9, .2 }, { .4, 1, .3 }, { .55, .55, .55 } }
    local ink = PD.SB_INK or { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 1, 1, 1 } }
    local right = 6
    for k = 4, 1, -1 do
        local bg = r.__dbBg[k]
        if not bg then
            bg = r:CreateTexture(nil, "ARTWORK")
            bg:SetColorTexture(1, 1, 1, 1)
            bg:Hide()
            r.__dbBg[k] = bg
            local tx = MakeFS(r, PD.SB_FS, C_WHITE, "CENTER")
            tx:SetText("")
            tx:SetWordWrap(false)
            tx:Hide()
            r.__dbTx[k] = tx
        end
        bg:ClearAllPoints()
        bg:SetPoint("TOPRIGHT", r, "TOPRIGHT", -right, -4)
        bg:SetSize(seg, PD.SB_H)
        bg:SetColorTexture(col[k][1], col[k][2], col[k][3], 0.95)
        bg:Show()
        local tx = r.__dbTx[k]
        tx:ClearAllPoints()
        tx:SetPoint("CENTER", bg, "CENTER", 0, 0)
        tx:SetTextColor(ink[k][1], ink[k][2], ink[k][3])
        tx:SetText(tostring(vals[k] or "—"))
        tx:Show()
        right = right + seg
    end
end

local TIP_RED = { 1, 0.3, 0.25 }
PD.VENDOR_SHOW_MAX = 2

function PD.VendorSideText(side)
    if side == "A" or side == "a" then return L["联盟"] end
    if side == "H" or side == "h" then return L["部落"] end
    return L["中立"]
end

function PD.MyVendorSide()
    local f = UnitFactionGroup and UnitFactionGroup("player")
    if f == "Alliance" then return "a" end
    if f == "Horde" then return "h" end
    return nil
end

function PD.VendorSideOf(o)
    if type(o) ~= "table" then return "n" end
    local s = o.side or o.faction
    if type(s) ~= "string" then return "n" end
    s = string.lower(s)
    if s == "a" or s == "h" then return s end
    return "n"
end

function PD.CurrencyOf(curID)
    if type(curID) ~= "number" or curID <= 0 then return nil end
    local cache = PD.__curCache
    if not cache then cache = {} PD.__curCache = cache end
    local hit = cache[curID]
    if hit then
        if hit == false then return nil end
        return hit[1], hit[2]
    end
    local ds = getDS()
    local dnm = ds and ds.RawText and ds.RawText("currency", curID)
    local dcur = ds and ds.Currency and ds.Currency(curID)
    local dic = dcur and dcur.icon
    local r = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(curID)
    local nm = (type(dnm) == "string" and dnm ~= "" and dnm) or (type(r) == "table" and r.name) or nil
    if type(nm) ~= "string" or nm == "" then
        cache[curID] = false
        return nil
    end
    local icon = (type(r) == "table" and type(r.iconFileID) == "number" and r.iconFileID > 0 and r.iconFileID)
        or PD.NormTexIcon(dic)
    cache[curID] = { nm, icon }
    return nm, icon
end

function PD.VendorItemName(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return nil end
    local ds = getDS()
    local raw = ds and ds.RawText and ds.RawText("item", itemID)
    if type(raw) == "string" and raw ~= "" then return raw end
    if C_Item and C_Item.GetItemNameByID then
        local ok, v = pcall(C_Item.GetItemNameByID, itemID)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    if C_Item and C_Item.GetItemInfo then
        local ok, v = pcall(C_Item.GetItemInfo, itemID)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    return nil
end

local function teachingItemForCrafted(itemID)
    local ds = getDS()
    local spells = ds and ds.CraftIndex and ds.CraftIndex(itemID)
    if type(spells) == "table" and ds.LearningRoutes then
        for _, sid in ipairs(spells) do
            local lr = ds.LearningRoutes(sid)
            local routes = (type(lr) == "table" and lr.routes) or lr
            for _, rt in ipairs(routes or {}) do
                if type(rt) == "table" and rt.kind == "item" and type(rt.teachingItemID) == "number" then
                    return rt.teachingItemID
                end
            end
        end
    end
    return nil
end

function PD.VendorOffersOf(itemID)
    if type(itemID) ~= "number" then return nil end
    local supply = getSupply()
    if supply and supply.DisplayList then
        local list = supply.DisplayList(itemID)
        if list and #list > 0 then return list end
        local fid = teachingItemForCrafted(itemID)
        if fid then
            local flist = supply.DisplayList(fid)
            if flist and #flist > 0 then return flist end
        end
    end
    local ds = getDS()
    local vo = ds and ds.VendorOffers and ds.VendorOffers(itemID)
    local offers = (type(vo) == "table" and vo.offers) or vo
    if (not offers or #offers == 0) then
        local fid = teachingItemForCrafted(itemID)
        if fid and ds and ds.VendorOffers then
            vo = ds.VendorOffers(fid)
            offers = (type(vo) == "table" and vo.offers) or vo
        end
    end
    if type(offers) == "table" and #offers > 0 then
        local out = {}
        for _, offer in ipairs(offers) do
            if type(offer) == "table" then
                out[#out + 1] = {
                    npcID = offer.npcID,
                    name = (offer.npcID and ds.RawText and ds.RawText("npc", offer.npcID)) or offer.name,
                    area = offer.areaID,
                    side = offer.faction or offer.side,
                    price = offer.price,
                    pack = offer.quantity or offer.bundleSize,
                    cur = offer.currencyID and offer.currencyID > 0 and offer.currencyID or nil,
                    amt = offer.currencyAmount,
                    unlimited = offer.unlimited,
                    limited = offer.limited,
                    maxStock = offer.maxStock,
                    stockUnknown = offer.stockUnknown,
                    conditions = offer.conditions,
                    currencies = offer.currencies,
                    costItems = offer.costItems,
                    paymentOption = offer.paymentOption,
                    priceVerified = offer.priceVerified,
                }
            end
        end
        if #out > 0 then return out end
    end
    return nil
end

ns.ProfSourceAccessUIDataSchema=1
ns.ProfSourcePurchaseUIDataSchema=1
if type(gns) == "table" and gns ~= ns then
    gns.ProfSourceAccessUIDataSchema = 1
    gns.ProfSourcePurchaseUIDataSchema = 1
end
function PD.PurchaseConditionLines(lines, npc, itemID, offer, extraConds)
    local variants = (type(offer) == "table" and offer.options) or { offer or {} }
    local ds = getDS()
    local npcObj = npc and ds and ds.Npc and ds.Npc(npc)
    local accessConds = npcObj and npcObj.accessConditions
    local seen = {}
    for _, variant in ipairs(variants) do
        local prefix = #variants > 1 and (PD.FormulaCostText(variant) .. " · ") or ""
        local function add(text, r, g, b)
            if type(text) == "string" and text ~= "" and not seen[prefix .. text] then
                lines[#lines + 1] = { "  " .. prefix .. text, r or 0.78, g or 0.82, b or 0.88 }
                seen[prefix .. text] = true
            end
        end
        local merged = {}
        for _, srcList in ipairs({ variant.conditions, accessConds, extraConds }) do
            if type(srcList) == "table" then
                for _, c in ipairs(srcList) do merged[#merged + 1] = c end
            end
        end
        for _, cl in ipairs(PD.ConditionSummaryLines(merged)) do
            add(cl[1], cl[2], cl[3], cl[4])
        end
        add(PD.SourceQuestText("vendor", npc, itemID, merged))
        add(PD.SourceAccessText("vendor", npc, itemID, merged))
        for _, text in ipairs(variant.purchaseRequirementTexts or {}) do add(text) end
    end
end

function PD.SourceAccessText(kind, npc, itemID, conditions)
    local items = {}
    for _, condition in ipairs(conditions or {}) do
        if condition.kind == "sourceItem" and condition.value then
            items[condition.value] = true
        end
    end
    local ids, names = {}, {}
    for id in pairs(items) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        names[#names + 1] = PD.ItemName(id)
    end
    if #names > 0 then return format(L["交谈所需物品：%s"], table.concat(names, ", ")) end
end

function PD.SourceQuestText(kind, npc, itemID, conditions)
    local cond = getCond()
    local ds = getDS()
    local hasQuest = false
    local qNames, qSeen = {}, {}
    for _, c in ipairs(conditions or {}) do
        if c.kind == "questGroup" or c.kind == "quest" then
            hasQuest = true
            for _, grp in ipairs(c.groups or {}) do
                if type(grp) == "table" then
                    for _, qid in ipairs(grp) do
                        if type(qid) == "number" and qid > 0 and not qSeen[qid] then
                            qSeen[qid] = true
                            local qn = ds and ds.RawText and ds.RawText("quest", qid)
                            if type(qn) == "string" and qn ~= "" then qNames[#qNames + 1] = qn end
                        end
                    end
                end
            end
            if type(c.questID) == "number" and c.questID > 0 and not qSeen[c.questID] then
                qSeen[c.questID] = true
                local qn = ds and ds.RawText and ds.RawText("quest", c.questID)
                if type(qn) == "string" and qn ~= "" then qNames[#qNames + 1] = qn end
            end
        end
    end
    if not hasQuest then return end
    local suffix = #qNames > 0 and ("（" .. table.concat(qNames, " / ") .. "）") or ""
    if cond and cond.Evaluate then
        local ok = cond.Evaluate(conditions)
        if ok == true then return L["任务解锁：已完成"] .. suffix end
        if ok == false then return L["任务解锁：未完成"] .. suffix end
    end
    return L["任务解锁：状态未知"] .. suffix
end

function PD.VendorBlockLines(lines, itemID)
    local tt = getTT()
    if tt and tt.VendorBlockLines then return tt.VendorBlockLines(lines, itemID) end
end

function PD.DropPctText(pct)
    if type(pct) ~= "number" or pct <= 0 then return nil end
    local q = pct <= 1 and pct * 100 or pct
    local ip = math.floor(q + 0.5)
    if ip >= 1 then return format(L["%d%%"], ip) end
    return L["<1%"]
end

function PD.DropNPCText(e)
    local ds = getDS()
    local nid = e.npcID or e.id
    local nm = type(nid) == "number" and ds and ds.RawText and ds.RawText("npc", nid) or nil
    if type(nm) ~= "string" or nm == "" then nm = e.npc end
    if type(nm) ~= "string" or nm == "" then nm = L["未知怪物"] end
    return nm
end

function PD.DropRowsOf(itemID)
    local ds = getDS()
    local d = ds and ds.Drops and ds.Drops(itemID)
    if type(d) ~= "table" or #d == 0 then
        local fid = teachingItemForCrafted(itemID)
        d = fid and ds and ds.Drops and ds.Drops(fid) or nil
    end
    if type(d) ~= "table" or #d == 0 then return nil end
    local out, seen = {}, {}
    for i = 1, #d do
        local dd = d[i]
        if type(dd) == "table" and (dd.npcID or dd.npc or dd.areaID or dd.zoneID or dd.area) then
            local nm = PD.DropNPCText(dd)
            local area = dd.areaID or dd.zoneID or dd.area
            local key = nm .. "|" .. tostring(area or "")
            if not seen[key] then
                seen[key] = true
                out[#out + 1] = { name = nm, area = area, pct = dd.dropRatePct or dd.ratePct or dd.pct }
            end
        end
    end
    if #out == 0 then return nil end
    table.sort(out, function(a, b) return (a.pct or 0) > (b.pct or 0) end)
    return out
end

function PD.DropBlockLines(lines, itemID)
    local tt = getTT()
    if tt and tt.DropBlockLines then return tt.DropBlockLines(lines, itemID) end
end

function PD.MatPriceOn()
    local ex = getEX()
    if ex and type(ex.MatPriceOn) == "function" then return ex.MatPriceOn() end
    return true
end

function PD.PatternIndex()
    local ex = getEX()
    return ex and ex.PatternIndex and ex.PatternIndex() or {}
end

function PD.WritTurnInOf(id)
    local ex = getEX()
    if ex and ex.WritTurnInOf then return ex.WritTurnInOf(id) end
    return nil
end

function PD.WritZoneOf(targetId)
    local ex = getEX()
    if ex and ex.WritZoneOf then return ex.WritZoneOf(targetId) end
    return nil
end

function PD.ZoneNameOf(zone)
    local ex = getEX()
    if ex and ex.ZoneNameOf then return ex.ZoneNameOf(zone) end
    return nil
end

function PD.WritNeedOf(id, title)
    local ex = getEX()
    if ex and ex.WritNeedOf then return ex.WritNeedOf(id, title) end
    return nil
end

function PD.WritNeedLines(id, title)
    local tt = getTT()
    return tt and tt.WritNeedLines and tt.WritNeedLines(id, title) or nil
end

function PD.CrateNeedOf(id, title)
    local ex = getEX()
    if ex and ex.CrateNeedOf then return ex.CrateNeedOf(id, title) end
    return nil
end

function PD.CrateNeedLines(id, title)
    local tt = getTT()
    return tt and tt.CrateNeedLines and tt.CrateNeedLines(id, title) or nil
end

function PD.MatsCostText(mats)
    local tt = getTT()
    return tt and tt.MatsCostText and tt.MatsCostText(mats) or "—"
end

function PD.MatsCostTextC(mats)
    local tt = getTT()
    return tt and tt.MatsCostTextC and tt.MatsCostTextC(mats) or "—"
end

function PD.PatternTipLines(id, title)
    local tt = getTT()
    return tt and tt.PatternTipLines and tt.PatternTipLines(id, title) or nil
end

function PD.ProductIndex()
    local ex = getEX()
    return ex and ex.ProductIndex and ex.ProductIndex() or {}
end

function PD.ProductCraftTitle(id)
    local ex = getEX()
    return ex and ex.ProductCraftTitle and ex.ProductCraftTitle(id) or nil
end

function PD.ProfKnows(id)
    local ex = getEX()
    return ex and ex.ProfKnows and ex.ProfKnows(id) or false
end

function PD.ProductTipLines(id, title)
    local tt = getTT()
    return tt and tt.ProductTipLines and tt.ProductTipLines(id, title) or nil
end

function PD.MatPriceLines(mats, costTxt, productID)
    local tt = getTT()
    return tt and tt.MatPriceLines and tt.MatPriceLines(mats, costTxt, productID) or {}
end

function PD.PatternVendorCost(resolved)
    if type(resolved) ~= "table" then return nil end
    local card = PD.RecipeLearningCard(resolved, false)
    if not (card and card.source and card.fid) then return nil end
    local _, _, _, cost = PD.VendorSrcLine(card.source, card.fid)
    if type(cost) ~= "string" or cost == "" then return nil end
    return cost
end

function PD.PriceTipLines(itemID, mats, opts)
    local tt = getTT()
    return tt and tt.PriceTipLines and tt.PriceTipLines(itemID, mats, opts) or {}
end

local AH_PCT_RED = { 1, 0.32, 0.28 }
local AH_PCT_GREEN = { 0.36, 0.85, 0.55 }
function PD.AhPct(ah, cost)
    if not ah or not cost or cost <= 0 then return nil end
    local v = math.floor((ah - cost) / cost * 100 + 0.5)
    if v == 0 then return { text = "0%", color = { 0.75, 0.75, 0.75 } } end
    if v > 0 then return { text = "+" .. v .. "%", color = AH_PCT_RED } end
    return { text = tostring(v) .. "%", color = AH_PCT_GREEN }
end

local function stationLabel(stationKey, slug, withTier)
    return PD.StationLabel(stationKey, slug, withTier)
end

local function recipeSpecLabel(r)
    local req = type(r) == "table" and tonumber(r.requiredAbilityID) or 0
    if not req or req <= 0 then return nil end
    local G = getGates()
    local lbl = (G and G.AbilityLabel and G.AbilityLabel(req)) or SpellName(req)
    if type(lbl) == "string" and lbl ~= "" then return lbl end
    return nil
end

local function recipeSubText(r, station)
    local spec = recipeSpecLabel(r)
    if station and station ~= "" and spec then
        return station .. " · " .. spec
    end
    return (station and station ~= "" and station) or spec or ""
end

function PD.RecipeSpec(r)
    local isV2 = isV2Recipe(r)
    local spell = isV2 and r.spellID or r[1]
    local resolved = PD.RecipeData(r, "rows")
    local mats = resolved.mats or (isV2 and reagentsToMats(r.reagents) or r[12]) or {}
    local outItem = resolved.item or (isV2 and r.outputItemID) or (not isV2 and r[2])
    local orange = resolved.orange or resolved.learn
    local colors = PD.RecipeColors(orange, resolved.yellow, resolved.green, resolved.grey)
    local clientPending = resolved.clientPending
    local station = isV2 and stationLabel(r.stationKey, r.profession or PD.cur, true) or nil
    local specLabel = isV2 and recipeSpecLabel(r) or nil
    local subText = isV2 and recipeSubText(r, station) or (station or "")
    local ra = getRA()
    local learningCard = PD.RecipeLearningCard(resolved, false)
    local src = learningCard and learningCard.source
    local fid = learningCard and learningCard.fid
    local vs = (src and PD.VendorListOf(src)) or {}
    local hasVendor = #vs > 0
    local acq = hasVendor and L["商人售卖"] or (resolved.legacyPoisonGuide and L["来源未知"] or L["世界掉落"])
    local base
    if clientPending then
        base = L["客户端数据待读取"]
    elseif resolved.clientUnavailable then
        base = L["未实装"]
    elseif fid then
        base = L["图纸"] .. " · " .. acq
    else
        base = resolved.legacyPoisonGuide and L["来源未知"] or L["训练师"]
    end
    if learningCard then
        base = learningCard.text
    end
    if learningCard and learningCard.kind == "drop" and not hasVendor then
        local price = fid and ra and ra.AHPriceOf and ra.AHPriceOf(fid)
        if type(price) == "number" and price > 0 then
            base = base .. " · " .. format(L["拍卖行：%s"], ra.MoneyStr(price, "copper"))
        end
    end
    local dpre, dval, dname, dcost, dlines, dact, dtip
    if hasVendor then
        dpre, dval, dname, dcost = PD.VendorSrcLine(src, fid)
        dact = PD.VendorAct(src)
        dlines = (learningCard and learningCard.lines) or PD.VendorLines(src, fid, learningCard and learningCard.routeConds)
        dtip = dlines
    elseif learningCard and learningCard.kind == "drop" then
        dpre, dval, dname = PD.DropSrcLine(src)
        dact = PD.DropAct(src)
        dlines = learningCard.lines or PD.DropLines(src)
        dtip = dlines
    elseif learningCard and learningCard.kind == "quest" then
        local qtxt = PD.QuestShortText(learningCard.quests)
        if qtxt then
            dpre, dval, dname = (fid and (L["图纸·任务"] .. ":") or (L["任务"] .. ":")), qtxt, qtxt
        end
        dlines = learningCard.lines
        dtip = dlines
    elseif learningCard and learningCard.kind == "extra" then
        local epre, eval = PD.ExtraSrcShortText(learningCard.extraSources)
        if epre and eval then
            dpre, dval, dname = epre, eval, eval
        end
        dlines = learningCard.lines
        dtip = dlines
    elseif learningCard and (learningCard.kind == "crafted" or learningCard.kind == "auto") then
        dlines = learningCard.lines
        dtip = dlines
    elseif (not fid) and base == L["训练师"] then
        local tval = PD.TeachVal(spell)
        if tval then
            dpre, dval = L["训练师"] .. ":", tval
            dlines = function() return PD.TeachLines(spell) end
            dact = PD.TeachAct(spell)
            dtip = function() return PD.TeachLines(spell, true) end
        end
    end
    local costStr, total, unpriced, ah
    if mats and #mats > 0 and ra and ra.MatListCost then
        total, unpriced = ra.MatListCost(mats)
        if total <= 0 or unpriced >= #mats then
            costStr = "—"
        else
            costStr = (unpriced > 0 and "≈" or "") .. ra.MoneyStr(total, "copper")
        end
    end
    local ahStr
    if outItem and ra and ra.AHPriceOf then
        ah = ra.AHPriceOf(outItem)
        ahStr = ah and ra.MoneyStr(ah, "copper") or "—"
    end
    local gapStr, gapColor
    if ah and total and total > 0 and ra and ra.MoneyStr then
        local diff = ah - total
        gapStr = ((unpriced and unpriced > 0) and "≈" or "") .. (diff < 0 and "-" or "+") .. ra.MoneyStr(math.abs(diff), "copper")
        if diff > 0 then gapColor = AH_PCT_RED elseif diff < 0 then gapColor = AH_PCT_GREEN else gapColor = { 0.75, 0.75, 0.75 } end
    end
    local rowName = outItem and PD.ItemName(outItem) or SpellName(spell)
    local wlCanQuick = PD.WatchlistSupported(PD.cur)
        and (not isV2 or r.availability == nil or r.availability == "live")
        and type(outItem) == "number" and outItem > 0
        and tonumber(spell) and tonumber(spell) > 0
        and not PD.IsRecoveryItemBound(outItem)
    local wlSlug, wlSpell, wlLabel = PD.cur, tonumber(spell), rowName
    return {
        kind = "row", is_new = isV2 and r.isNew or r[11], it = outItem and { outItem } or nil,
        qItem = outItem, row = r, _mats = mats,
        spell = tonumber(spell),
        icon = (not outItem) and SpellIcon(spell) or nil,
        text = rowName,
        tipExtra = function()
            local lines = PD.PriceTipLines(outItem, mats,
                { recipe = true, matDetail = PD.MatPriceOn() })
            lines = PD.RecipeSourceLines(lines, resolved)
            if specLabel then lines[#lines + 1] = { format(L["需要专精：%s"], specLabel), 0.88, 0.78, 0.50 } end
            if not dval and dtip then
                local dt = type(dtip) == "function" and dtip() or dtip
                for i = 1, #(dt or {}) do lines[#lines + 1] = dt[i] end
            end
            if wlCanQuick then
                local recMod = getRec()
                local inCustom = recMod and recMod.IsCustomRecipe and recMod.IsCustomRecipe(wlSlug, wlSpell)
                if inCustom then
                    lines[#lines + 1] = { L["已在自定义易卖清单 · 右键移出"], 0.45, 0.80, 1.0 }
                else
                    lines[#lines + 1] = { L["右键加入自定义易卖清单"], 0.65, 0.75, 0.85 }
                end
            end
            local favIsOn = PD.RecipeFavOn and PD.RecipeFavOn({ qItem = outItem, spell = tonumber(spell) })
            if favIsOn then
                lines[#lines + 1] = { L["已收藏 · 按住 ALT 点击移出收藏"], 1, 0.82, 0 }
            else
                lines[#lines + 1] = { L["按住 ALT 点击加入收藏"], 0.65, 0.75, 0.85 }
            end
            return lines
        end,
        sub = subText,
        mats = clientPending and L["客户端数据待读取"] or nil,
        right = not colors and format(L["学 %s"], tostring(resolved.learn or "—")) or nil,
        right2 = (not dval) and base or nil,
        right2Fs = PD.SRC_FS,
        src = src,
        vlines = dlines,
        dact = dact,
        dpre = dpre,
        dval = dval,
        dname = dname,
        dcost = dcost,
        costStr = costStr,
        ahStr = ahStr,
        pct = PD.AhPct(ah, total),
        ahVal = ah,
        costVal = total,
        diffVal = tonumber(resolved.learn),
        gapVal = (ah and total) and (ah - total) or nil,
        gapStr = gapStr,
        gapColor = gapColor,
        sbdiff = colors,
        mkLines = function()
            local lines = {}
            local mt = PD.MatText(mats)
            lines[#lines + 1] = { format(L["材料：%s"], mt ~= "" and mt or L["无"]) }
            lines[#lines + 1] = { format(L["技能：学 %s · %s"], tostring(resolved.learn or "—"),
                                         PD.TierText(resolved.yellow, resolved.green, resolved.grey)) }
            if hasVendor then
                for _, ln in ipairs(PD.VendorLines(src, fid)) do lines[#lines + 1] = ln end
                local ahLine = PD.FormulaAuctionLine(fid)
                if ahLine then lines[#lines + 1] = ahLine end
            end
            return lines
        end,
        act = hasVendor and PD.VendorAct(src) or nil,
        rightAct = wlCanQuick and function()
            PD.ToggleCustomWatchlistQuick(wlSlug, wlSpell, wlLabel)
        end or nil,
    }
end

function PD.CraftedSpec(c)
    return PD.RecipeSpec(c)
end

function PD.FavorSpec(f, recipes)
    local itemID = f.itemID or f[1]
    local outID = f.outputItemID or f[5] or itemID
    local reqSkill = f.reqSkill or f[2] or "—"
    local costAmt = f.currencyAmount or f[3] or "—"
    local outNm = outID and PD.ItemName(outID)
    local reward = (outNm and outNm ~= "" and outNm) or f[4] or ""
    local mats = nil
    if type(recipes) == "table" then
        for _, rec in pairs(recipes) do
            if type(rec) == "table" and rec.outputItemID == outID and rec.reagents and #rec.reagents > 0 then
                mats = reagentsToMats(rec.reagents)
                break
            end
        end
    end
    local ra = getRA()
    local costStr
    if mats and ra and ra.MatListCost then
        local total, unpriced = ra.MatListCost(mats)
        if total <= 0 or unpriced >= #mats then
            costStr = "—"
        else
            costStr = (unpriced > 0 and "≈" or "") .. ra.MoneyStr(total, "copper")
        end
    end
    local ahStr
    if ra and ra.AHPriceOf and outID then
        local ah = ra.AHPriceOf(outID)
        ahStr = ah and ra.MoneyStr(ah, "copper") or "—"
    end
    return {
        kind = "row", is_new = f.isNew, it = { itemID }, qItem = itemID, _mats = mats,
        text = PD.ItemName(itemID),
        right = format(L["技能 %s"], tostring(reqSkill)),
        right2 = format(L["商人青睐 %s"], tostring(costAmt)),
        costStr = costStr,
        ahStr = ahStr,
        tipExtra = function() return PD.PriceTipLines(itemID, mats, { recipe = true, matDetail = PD.MatPriceOn() }) end,
        lines = {
            { format(L["交出：%s"], PD.ItemName(itemID)) },
            { format(L["换得：%s"], reward ~= "" and reward or tostring(outID)), 1, 0.82, 0 },
            { format(L["所需：技能 %s · 商人青睐 %s"], tostring(reqSkill), tostring(costAmt)), 0.7, 0.7, 0.7 },
        },
    }
end

function PD.ScrollSpec(ce)
    local itemID = ce.itemID
    local ds = getDS()
    local req = ce.reqSkill
    local grey = ce.greySkill
        local tierName = ce.categoryKey and ds and ds.RawText and ds.RawText("comprehension_tier", ce.categoryKey)
        if not tierName or tierName == "" then
            local lv = type(ce.categoryKey) == "string" and ce.categoryKey:match("^tier_(%d+)$")
            tierName = lv and format(L["%s 级理解"], lv) or (ce.categoryKey or "")
        end
    return {
        kind = "row", isScroll = true, entryKey = ce.entryKey, is_new = ce.isNew,
        it = itemID and { itemID } or nil, qItem = itemID,
        text = itemID and PD.ItemName(itemID) or (ce.entryKey or "?"),
        sub = tierName,
        right = format("%s %s · %s %s", L["可破译于"], tostring(req or "—"), L["变灰于"], tostring(grey or "—")),
        diffVal = tonumber(req),
        lines = {
            { itemID and PD.ItemName(itemID) or (ce.entryKey or "?") },
            { format("%s %s · %s %s", L["可破译于"], tostring(req or "—"), L["变灰于"], tostring(grey or "—")), 0.7, 0.7, 0.7 },
        },
    }
end

PD.FAVOR_CURID = 3402
PD.COST_ITEM_PREFIX = "__item:"
PD.NO_SELL_KEY = "__none"
PD.DD_TYPE = "__ddtype"
PD.DD_MONEY = "__ddmoney"
PD.DD_SPEC = "__ddspec"
PD.DD_QUALITY = "__ddquality"
PD.DD_FAV = "__ddfav"
PD.SPEC_NONE_KEY = "__nospec"
PD.SPEC_ANY_KEY = "__anyspec"
PD.DD_WRIT_ZONE = "__ddwritzone"

function PD.RecipeFavBucket()
    local prof = ProfDB()
    if type(prof) ~= "table" then return nil end
    if type(prof.recipeFav) ~= "table" then prof.recipeFav = {} end
    local slug = PD.cur
    if type(slug) ~= "string" or slug == "" or slug == "__index" then return nil end
    local bucket = prof.recipeFav[slug]
    if type(bucket) ~= "table" then bucket = {}; prof.recipeFav[slug] = bucket end
    return bucket
end

function PD.FavKeyOfSpec(spec)
    if type(spec) ~= "table" then return nil end
    local id = spec.qItem
    if type(id) ~= "number" or id <= 0 then
        id = spec.it and spec.it[1]
    end
    if type(id) == "number" and id > 0 then return "i" .. id end
    if type(spec.spell) == "number" and spec.spell > 0 then return "s" .. spec.spell end
    if spec.entryKey ~= nil and spec.entryKey ~= "" then return "e" .. tostring(spec.entryKey) end
    return nil
end

function PD.RecipeFavGet(key)
    if type(key) ~= "string" then return nil end
    local bucket = PD.RecipeFavBucket()
    return (bucket and bucket[key]) and true or nil
end

function PD.RecipeFavOn(spec)
    local key = PD.FavKeyOfSpec(spec)
    if not key then return nil end
    return PD.RecipeFavGet(key)
end

function PD.RecipeFavFlip(spec)
    local key = PD.FavKeyOfSpec(spec)
    if not key then return nil, false end
    local bucket = PD.RecipeFavBucket()
    if not bucket then return nil, false end
    local nowOn
    if bucket[key] then
        bucket[key] = nil
        nowOn = nil
    else
        bucket[key] = true
        nowOn = true
    end
    playSoundSafe(1)
    PD.RequestRender(true)
    return nowOn, true
end

PD.__curOfFid = {}

function PD.CurKeysOfFid(fid)
    if type(fid) ~= "number" then return nil end
    local m = PD.__curOfFid
    local hit = m[fid]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    local ds = getDS()
    local vo = ds and ds.VendorOffers and ds.VendorOffers(fid)
    local offers = (type(vo) == "table" and vo.offers) or vo
    local ks = {}
    if type(offers) == "table" then
        for i = 1, #offers do
            local offer = offers[i]
            if type(offer) == "table" then
                local curList = type(offer.currencies) == "table" and offer.currencies or nil
                local hasCur = false
                if curList and #curList > 0 then
                    for j = 1, #curList do
                        local cost = curList[j]
                        local cid = type(cost) == "table" and (cost.currencyID or cost.id) or nil
                        if type(cid) == "number" and cid > 0 then ks[cid] = true; hasCur = true end
                    end
                elseif type(offer.currencyID) == "number" and offer.currencyID > 0 then
                    ks[offer.currencyID] = true
                    hasCur = true
                end
                local ciList = type(offer.costItems) == "table" and offer.costItems or nil
                local hasCi = false
                if ciList and #ciList > 0 then
                    for j = 1, #ciList do
                        local ci = ciList[j]
                        local ciid = type(ci) == "table" and (ci.itemID or ci.id) or nil
                        if type(ciid) == "number" and ciid > 0 then ks[PD.COST_ITEM_PREFIX .. ciid] = true; hasCi = true end
                    end
                end
                local hasExt = hasCur or hasCi or offer.hasExtendedCost == true
                if not hasExt and offer.priceVerified == true then
                    ks[0] = true
                end
            end
        end
    end
    m[fid] = next(ks) and ks or false
    return next(ks) and ks or nil
end

PD.SRC_TRAINER_KEY = "__srctrainer"
PD.SRC_DROP_KEY = "__srcdrop"
PD.SRC_NIP_KEY = "__srcnip"
PD.SRC_UNKNOWN_KEY = "__srcunk"
PD.SRC_VENDOR_KEY = "__srcvendor"
PD.SRC_QUEST_UNLOCK_KEY = "__srcquestunlock"
PD.SRC_INSTANCE_VENDOR_KEY = "__srcinstvendor"
PD.SRC_INSTANCE_TRAINER_KEY = "__srcinsttrainer"

local function v2SrcInfo(rec)
    local ds = getDS()
    local spell = rec.spellID
    local lr = spell and ds and ds.LearningRoutes and ds.LearningRoutes(spell)
    local routes = (type(lr) == "table" and lr.routes) or lr
    local fids, hasTrainer, hasAuto, hasQuest = {}, false, false, false
    for _, rt in ipairs(routes or {}) do
        if type(rt) == "table" then
            if rt.kind == "item" and type(rt.teachingItemID) == "number" then
                fids[#fids + 1] = rt.teachingItemID
                if type(rt.questIDs) == "table" and #rt.questIDs > 0 then hasQuest = true end
            elseif rt.kind == "trainer" then
                hasTrainer = true
            elseif rt.kind == "autoGrant" then
                hasAuto = true
            elseif rt.kind == "quest" then
                hasQuest = true
            end
        end
    end
    if #fids == 0 then
        if hasAuto or hasTrainer then return "trainer", nil end
        if hasQuest then return "quest", nil end
        return nil, nil
    end
    local SM = getMerge()
    for _, candFid in ipairs(fids) do
        local view = SM and SM.SourceOf and SM.SourceOf(candFid)
        local kind = SM and SM.Primary and SM.Primary(view)
        if not kind then
            local vo = ds.VendorOffers and ds.VendorOffers(candFid)
            local offers = (type(vo) == "table" and vo.offers) or vo
            if type(offers) == "table" and #offers > 0 then kind = "vendor"
            elseif ds.Drops and #(ds.Drops(candFid) or {}) > 0 then kind = "drop"
            elseif ds.CraftIndex and #(ds.CraftIndex(candFid) or {}) > 0 then kind = "crafted" end
        end
        if kind then return kind, candFid end
    end
    if hasAuto or hasTrainer then return "trainer", fids[1] end
    if hasQuest then return "quest", fids[1] end
    return nil, fids[1]
end

function PD.SrcKindOf(r)
    if isV2Recipe(r) then return v2SrcInfo(r) end
    local f = r and r[13]
    local fid = (type(f) == "table") and f[1] or nil
    if type(fid) ~= "number" then return "trainer", nil end
    local SM = getMerge()
    local view = (SM and SM.SourceOf and SM.SourceOf(fid)) or r[14]
    return (SM and SM.Primary and SM.Primary(view)) or nil, fid
end

function PD.SrcBucketOf(r)
    if not r then return nil end
    if (isV2Recipe(r) and r.availability ~= "live") or r.nip then return PD.SRC_NIP_KEY end
    local kind = PD.SrcKindOf(r)
    if kind == "trainer" then return PD.SRC_TRAINER_KEY end
    if kind == nil then return PD.SRC_UNKNOWN_KEY end
    if kind == "drop" then return PD.SRC_DROP_KEY end
    if kind == "vendor" and isV2Recipe(r) then return PD.SRC_VENDOR_KEY end
    return nil
end

function PD.EnchBucketOf(e)
    return PD.SrcBucketOf(e)
end

function PD.EnchCurHit(e, mk)
    return PD.RowCurHit(e, mk)
end

function PD.RowCurHit(r, mk)
    mk = mk or PD.moneyKey
    if mk == nil then return true end
    if mk == PD.SRC_QUEST_UNLOCK_KEY then return PD.RecipeHasQuestUnlock(r) end
    if mk == PD.SRC_INSTANCE_VENDOR_KEY then return PD.RecipeHasInstanceVendor(r) end
    if mk == PD.SRC_INSTANCE_TRAINER_KEY then return PD.RecipeHasInstanceTrainer(r) end
    if mk == PD.SRC_TRAINER_KEY or mk == PD.SRC_DROP_KEY
        or mk == PD.SRC_NIP_KEY or mk == PD.SRC_UNKNOWN_KEY
        or mk == PD.SRC_VENDOR_KEY then
        return PD.SrcBucketOf(r) == mk
    end
    local _, fid = PD.SrcKindOf(r)
    local ks = PD.CurKeysOfFid(fid)
    if mk == PD.NO_SELL_KEY then return ks == nil end
    return (ks and ks[mk]) and true or false
end

PD.__curCntMemo = {}

function PD.CurCounts(d)
    local m = PD.__curCntMemo
    local c = m[d]
    if c then return c end
    c = {}
    local ds = getDS()
    for _, r in pairs(d.recipes or {}) do
        if type(r) == "table" and r.availability == "live" then
            local kind, fid = v2SrcInfo(r)
            local ks = PD.CurKeysOfFid(fid)
            if ks then
                for k in pairs(ks) do c[k] = (c[k] or 0) + 1 end
            end
            local sk
            if kind == "trainer" then sk = PD.SRC_TRAINER_KEY
            elseif kind == nil then sk = PD.SRC_UNKNOWN_KEY
            elseif kind == "drop" then sk = PD.SRC_DROP_KEY
            elseif kind == "vendor" then sk = PD.SRC_VENDOR_KEY end
            if sk then c[sk] = (c[sk] or 0) + 1 end
            local lr = r.spellID and ds and ds.LearningRoutes and ds.LearningRoutes(r.spellID)
            local routes = (type(lr) == "table" and lr.routes) or lr
            if type(routes) == "table" then
                local hasQuest, hasInstVendor, hasInstTrainer = false, false, false
                for i = 1, #routes do
                    local rt = routes[i]
                    if type(rt) == "table" then
                        if not hasQuest then
                            if rt.kind == "quest" or (type(rt.questIDs) == "table" and #rt.questIDs > 0) or PD.ConditionsHaveQuestGate(rt.conditions) then
                                hasQuest = true
                            end
                        end
                        if rt.kind == "trainer" then
                            for _, tr in ipairs(rt.trainers or {}) do
                                local nid = type(tr) == "table" and tr.npcID or tr
                                if not hasQuest then
                                    if type(tr) == "table" and PD.ConditionsHaveQuestGate(tr.conditions) then hasQuest = true end
                                    local npc = type(nid) == "number" and ds.Npc and ds.Npc(nid) or nil
                                    if npc and PD.ConditionsHaveQuestGate(npc.accessConditions) then hasQuest = true end
                                end
                                if not hasInstTrainer and PD.IsInstanceNpc(nid) then hasInstTrainer = true end
                            end
                            if not hasInstTrainer then
                                for _, nid in ipairs(rt.trainerIDs or rt.npcIDs or {}) do
                                    if PD.IsInstanceNpc(nid) then hasInstTrainer = true; break end
                                end
                            end
                        elseif rt.kind == "item" and type(rt.teachingItemID) == "number" then
                            local vo = ds.VendorOffers and ds.VendorOffers(rt.teachingItemID)
                            local offers = (type(vo) == "table" and vo.offers) or vo
                            for _, o in ipairs(type(offers) == "table" and offers or {}) do
                                if type(o) == "table" then
                                    if not hasQuest then
                                        if PD.ConditionsHaveQuestGate(o.conditions) then hasQuest = true end
                                        local npc = type(o.npcID) == "number" and ds.Npc and ds.Npc(o.npcID) or nil
                                        if npc and PD.ConditionsHaveQuestGate(npc.accessConditions) then hasQuest = true end
                                    end
                                    if not hasInstVendor and PD.IsInstanceNpc(o.npcID) then hasInstVendor = true end
                                end
                            end
                        end
                    end
                end
                if hasQuest then c[PD.SRC_QUEST_UNLOCK_KEY] = (c[PD.SRC_QUEST_UNLOCK_KEY] or 0) + 1 end
                if hasInstVendor then c[PD.SRC_INSTANCE_VENDOR_KEY] = (c[PD.SRC_INSTANCE_VENDOR_KEY] or 0) + 1 end
                if hasInstTrainer then c[PD.SRC_INSTANCE_TRAINER_KEY] = (c[PD.SRC_INSTANCE_TRAINER_KEY] or 0) + 1 end
            end
        end
    end
    for _, ce in pairs(d.catalogEntries or {}) do
        if type(ce) == "table" and ce.availability == "live" and ce.entryKind == "favor_exchange" then
            c[PD.FAVOR_CURID] = (c[PD.FAVOR_CURID] or 0) + 1
        end
    end
    m[d] = c
    return c
end

PD.__curName = {}
PD.__curCache = nil

function PD.CurName(id)
    local m = PD.__curName
    local hit = m[id]
    if hit and hit[3] then return hit[1], hit[2] end
    if type(id) == "string" and id:sub(1, #PD.COST_ITEM_PREFIX) == PD.COST_ITEM_PREFIX then
        local itemID = tonumber(id:sub(#PD.COST_ITEM_PREFIX + 1))
        if itemID then
            local nm = PD.VendorItemName(itemID)
            if nm and nm ~= "" then
                m[id] = { nm, nil, true }
                return nm, nil
            end
            local fb = (hit and hit[1]) or format("#%d", itemID)
            m[id] = { fb, nil }
            return fb, nil
        end
    end
    local nm, ic = PD.CurrencyOf(id)
    if not nm and id ~= PD.FAVOR_CURID then nm = PD.VendorItemName(id) end
    if nm and nm ~= "" then
        m[id] = { nm, ic, true }
        return nm, ic
    end
    local fb
    if hit then fb = hit[1] end
    if not fb then
        if id == PD.FAVOR_CURID then fb = L["商人青睐"] end
        if not fb then fb = format(L["通货 #%d"], id) end
    end
    m[id] = { fb, ic }
    return fb, ic
end

PD.__sortedRecMemo = setmetatable({}, { __mode = "k" })
local function sortedRecipesOf(d)
    if type(d) ~= "table" then return {}, {} end
    local memo = PD.__sortedRecMemo
    local hit = memo[d]
    if hit then return hit[1], hit[2] end
    local items, enchants = {}, {}
    for sid, r in pairs(d.recipes or {}) do
        if type(sid) == "number" and type(r) == "table" and r.availability == "live" then
            if r.outputKind == "enchant" then
                enchants[#enchants + 1] = r
            else
                items[#items + 1] = r
            end
        end
    end
    local function cmp(a, b)
        local la, lb = a.learnedAt or 0, b.learnedAt or 0
        if la ~= lb then return la < lb end
        return (a.spellID or 0) < (b.spellID or 0)
    end
    table.sort(items, cmp)
    table.sort(enchants, cmp)
    memo[d] = { items, enchants }
    return items, enchants
end

PD.__sortedCatMemo = setmetatable({}, { __mode = "k" })
local function sortedCatalogOf(d, kind)
    if type(d) ~= "table" then return {} end
    local memo = PD.__sortedCatMemo
    local byKind = memo[d]
    if byKind and byKind[kind] then return byKind[kind] end
    local out = {}
    for _, ce in pairs(d.catalogEntries or {}) do
        if type(ce) == "table" and ce.availability == "live" and ce.entryKind == kind then
            out[#out + 1] = ce
        end
    end
    table.sort(out, function(a, b)
        local la, lb = a.reqSkill or 0, b.reqSkill or 0
        if la ~= lb then return la < lb end
        return tostring(a.entryKey or "") < tostring(b.entryKey or "")
    end)
    if not byKind then byKind = {}; memo[d] = byKind end
    byKind[kind] = out
    return out
end

PD.__writTargets = nil

function PD.WritTargetMap()
    if PD.__writTargets == nil then
        local m = {}
        local ds = getDS()
        for _, w in pairs((ds and ds.Writs and ds.Writs()) or {}) do
            if type(w) == "table" and type(w.targetItemID) == "number" then
                m[w.targetItemID] = true
            end
        end
        PD.__writTargets = m
    end
    return PD.__writTargets
end

function PD.RowKeyOK(r, fk)
    if not fk then return true end
    if type(fk) == "string" and fk:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX then
        return r.stationKey == fk:sub(#STATION_KEY_PREFIX + 1)
    end
    if fk == "__writ" then
        local t = PD.WritTargetMap()
        return r.outputItemID and t[r.outputItemID] and true or false
    end
    local cat = r.categoryKey or ""
    if cat == "" then cat = "__other" end
    return cat == fk
end

function PD.RecipeTypeItems(d)
    local items = {}
    if not d then return items end
    local ds = getDS()
    local rows, enchants = sortedRecipesOf(d)
    local scrolls = sortedCatalogOf(d, "scroll")
    local rowGroups, enchGroups, scrollGroups, scrollMinSkill = {}, {}, {}, {}
    for _, r in ipairs(rows) do
        local gk = (type(r.categoryKey) == "string" and r.categoryKey ~= "") and r.categoryKey or "__other"
        rowGroups[gk] = (rowGroups[gk] or 0) + 1
    end
    for _, e in ipairs(enchants) do
        local ek = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
        enchGroups[ek] = (enchGroups[ek] or 0) + 1
    end
    for _, sc in ipairs(scrolls) do
        local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
        scrollGroups[tk] = (scrollGroups[tk] or 0) + 1
        local lv = tonumber(sc.reqSkill) or 9999
        if not scrollMinSkill[tk] or lv < scrollMinSkill[tk] then
            scrollMinSkill[tk] = lv
        end
    end
    local total = #rows + #enchants + #scrolls
    if total > 0 then
        items[#items + 1] = { v = "all", text = format(L["全部 %d"], total) }
    end
    local emitted = {}
    if #rows > 0 then
        local meta = ds and ds.Profession and ds.Profession(PD.cur)
        local seen = {}
        for _, cat in ipairs((meta and meta.categories) or {}) do
            local cnt = (rowGroups[cat.key] or 0) + (enchGroups[cat.key] or 0)
            if cnt > 0 then
                seen[cat.key] = true
                local label = (ds.CategoryName and ds.CategoryName(cat.key)) or cat.key
                items[#items + 1] = { v = cat.key, text = format("%s %d", label, cnt) }
                emitted[cat.key] = #items
            end
        end
        local extraKeys, extraSeen = {}, {}
        for gk in pairs(rowGroups) do
            if not seen[gk] and gk ~= "__other" and not extraSeen[gk] then extraSeen[gk] = true; extraKeys[#extraKeys + 1] = gk end
        end
        for gk in pairs(enchGroups) do
            if not seen[gk] and gk ~= "__other" and not extraSeen[gk] then extraSeen[gk] = true; extraKeys[#extraKeys + 1] = gk end
        end
        table.sort(extraKeys)
        for _, gk in ipairs(extraKeys) do
            local label = (ds and ds.CategoryName and ds.CategoryName(gk)) or gk
            items[#items + 1] = { v = gk, text = format("%s %d", label, (rowGroups[gk] or 0) + (enchGroups[gk] or 0)) }
            emitted[gk] = #items
        end
        local hasOtherRowGroup = false
        for gk in pairs(rowGroups) do
            if gk ~= "__other" then hasOtherRowGroup = true; break end
        end
        if not hasOtherRowGroup then
            for gk in pairs(enchGroups) do
                if gk ~= "__other" then hasOtherRowGroup = true; break end
            end
        end
        local otherCntAll = (rowGroups.__other or 0) + (enchGroups.__other or 0)
        if otherCntAll > 0 and (hasOtherRowGroup or #enchants > 0 or #scrolls > 0) then
            local otherCnt = otherCntAll + (scrollGroups.__other or 0)
            items[#items + 1] = { v = "__other", text = format("%s %d", L["其他"], otherCnt) }
            emitted.__other = #items
        end
    end
    if #enchants > 0 and #rows == 0 then
        local order = {}
        for ek in pairs(enchGroups) do order[#order + 1] = ek end
        table.sort(order)
        for _, ek in ipairs(order) do
            local label = (ek ~= "__other" and ds and ds.CategoryName and ds.CategoryName(ek)) or L["其他"]
            items[#items + 1] = { v = ek, text = format("%s %d", tostring(label), enchGroups[ek]) }
        end
    end
    if #scrolls > 0 then
        local order = {}
        for tk in pairs(scrollGroups) do order[#order + 1] = tk end
        table.sort(order, function(a, b)
            local la, lb = scrollMinSkill[a] or 9999, scrollMinSkill[b] or 9999
            if la ~= lb then return la < lb end
            return a < b
        end)
        for _, tk in ipairs(order) do
            if not emitted[tk] then
                local label = (tk == "__other" and L["其他"])
                    or (ds and ds.RawText and ds.RawText("comprehension_tier", tk))
                    or tk
                items[#items + 1] = { v = tk, text = format("%s %d", label, scrollGroups[tk]) }
            elseif tk ~= "__other" then
                local idx = emitted[tk]
                local label = (ds and ds.CategoryName and ds.CategoryName(tk)) or tk
                items[idx] = { v = tk, text = format("%s %d", label, (rowGroups[tk] or 0) + scrollGroups[tk]) }
            end
        end
    end
    if #rows > 0 then
        local wt = PD.WritTargetMap()
        local wn = 0
        for _, r in ipairs(rows) do
            if r.outputItemID and wt[r.outputItemID] then wn = wn + 1 end
        end
        if wn > 0 then items[#items + 1] = { v = "__writ", text = format(L["工匠文书 %d"], wn) } end
    end
    if #items > PD.TOOL_MAX then
        local keep = PD.TOOL_MAX - 1
        local rest = #items - keep
        for i = #items, keep + 1, -1 do table.remove(items, i) end
        items[#items + 1] = { v = "__rest", text = format(L["其他 %d"], rest) }
    end
    local campStations = (ds and ds.CampStationsByProfession and ds.CampStationsByProfession(PD.cur)) or {}
    if #campStations > 0 then
        local stCounts = {}
        for _, r in ipairs(rows) do
            if type(r.stationKey) == "string" and r.stationKey ~= "" then
                stCounts[r.stationKey] = (stCounts[r.stationKey] or 0) + 1
            end
        end
        for _, e in ipairs(enchants) do
            if type(e.stationKey) == "string" and e.stationKey ~= "" then
                stCounts[e.stationKey] = (stCounts[e.stationKey] or 0) + 1
            end
        end
        for _, camp in ipairs(campStations) do
            local sk = camp.stationKey
            local cnt = (type(sk) == "string" and not CAMP_STATION_EXCLUDED[sk]) and (stCounts[sk] or 0) or 0
            if cnt > 0 then
                local lbl = PD.StationLabel(sk, PD.cur, false) or sk
                items[#items + 1] = { v = STATION_KEY_PREFIX .. sk, text = format(L["营地·%s %d"], lbl, cnt) }
            end
        end
    end
    return items
end

function PD.RecipeCurItems(d)
    local items = {}
    if not d then return items end
    local c = PD.CurCounts(d)
    items[#items + 1] = { v = nil, text = L["不限"] }
    local ids = {}
    for k in pairs(c) do ids[#ids + 1] = k end
    table.sort(ids, function(a, b)
        if c[a] ~= c[b] then return c[a] > c[b] end
        if type(a) ~= type(b) then return type(a) == "number" end
        return a < b
    end)
    for _, id in ipairs(ids) do
        local nm
        if id == 0 then
            nm = L["金币"]
        elseif id == PD.NO_SELL_KEY then
            nm = L["无售卖资料"]
        elseif id == PD.SRC_TRAINER_KEY then
            nm = L["训练师"]
        elseif id == PD.SRC_DROP_KEY then
            nm = L["世界掉落"]
        elseif id == PD.SRC_NIP_KEY then
            nm = L["未实装"]
        elseif id == PD.SRC_UNKNOWN_KEY then
            nm = L["来源未知"]
        elseif id == PD.SRC_VENDOR_KEY then
            nm = L["商人售卖"]
        elseif id == PD.SRC_QUEST_UNLOCK_KEY then
            nm = L["任务解锁"]
        elseif id == PD.SRC_INSTANCE_VENDOR_KEY then
            nm = L["副本商人"]
        elseif id == PD.SRC_INSTANCE_TRAINER_KEY then
            nm = L["副本训练师"]
        else
            nm = PD.CurName(id)
        end
        items[#items + 1] = { v = id, text = format("%s %d", tostring(nm), c[id]) }
    end
    local function tail(v)
        for i = #items, 1, -1 do
            if items[i].v == v then return table.remove(items, i) end
        end
        return nil
    end
    local unk, nipItem = tail(PD.SRC_UNKNOWN_KEY), tail(PD.SRC_NIP_KEY)
    if unk then items[#items + 1] = unk end
    if nipItem then items[#items + 1] = nipItem end
    return items
end

function PD.RecipeChipText(txt, dflt, maxW)
    if type(txt) ~= "string" or txt == "" then txt = dflt end
    if type(txt) ~= "string" then txt = "" end
    local room = (type(maxW) == "number" and maxW or PD.TOOL_MAX_W) - PD.TOOL_PADX - PD.DD_ARR_RESERVE
    if room < 12 then room = 12 end
    if PD.TextW(txt, 14) <= room then return txt end
    local short = string.gsub(txt, "%s+%d+$", "")
    if short ~= txt and short ~= "" and PD.TextW(short, 14) <= room then
        return short
    end
    if short == "" then short = txt end
    if PD.TextW(short, 14) > room then short = PD.Fit(short, 14, room) end
    return short
end

function PD.RecipeItemText(items, v)
    for i = 1, #(items or {}) do
        if items[i].v == v then return items[i].text end
    end
    return nil
end

function PD.RecipeChip(k)
    for i = 1, PD.TOOL_MAX do
        local bt = PD.toolBtns and PD.toolBtns[i]
        if bt and bt.__key == k and bt:IsShown() then return bt end
    end
    return nil
end

function PD.RecipeMenu(items, owner, cur, pick)
    if type(items) ~= "table" or #items == 0 then return end
    local hui = getHui()
    if not (hui and hui.ShowMenu) then return end
    local list = {}
    for i = 1, #items do
        local it = items[i]
        local sel = (it.v == cur) and true or false
        local row = { text = it.text,
                      func = function() pick(it.v) end }
        if sel then
            row.checked = true
            row.color = { 1, 0.82, 0 }
        elseif it.swatch then
            row.swatch = it.swatch
            if it.color then row.color = it.color end
        else
            row.checked = false
            if it.color then row.color = it.color end
        end
        list[#list + 1] = row
    end
    hui.ShowMenu(list, { owner = owner, anchor = owner })
end

do
PD.__itemQual = {}
PD.__qualWant = {}

local QUAL_FALLBACK_KEYS = {
    [0] = "粗糙",
    [1] = "普通",
    [2] = "优秀",
    [3] = "精良",
    [4] = "史诗",
    [5] = "传说",
}

function PD.ItemQual(id)
    id = tonumber(id)
    if not id or id <= 0 then return nil end
    local m = PD.__itemQual[id]
    if m ~= nil then return m or nil end
    local q = nil
    local ds = getDS()
    if ds and type(ds.Item) == "function" then
        local it = ds.Item(id)
        if type(it) == "table" and type(it.quality) == "number" then
            q = it.quality
        end
    end
    if not q and C_Item and C_Item.GetItemInfo then
        local ok, _, _, qual = pcall(C_Item.GetItemInfo, id)
        if ok and type(qual) == "number" then q = qual end
    end
    if not q and type(GetItemInfo) == "function" then
        local ok, _, _, qual = pcall(GetItemInfo, id)
        if ok and type(qual) == "number" then q = qual end
    end
    if not q then
        PD.EnsureTipNameRefresh()
        if C_Item and C_Item.RequestLoadItemDataByID then
            pcall(C_Item.RequestLoadItemDataByID, id)
        end
        PD.__qualWant[id] = true
    end
    PD.__itemQual[id] = q or false
    return q
end

function PD.QualName(q)
    local d = _G["ITEM_QUALITY" .. tostring(q) .. "_DESC"]
    if type(d) == "string" and d ~= "" then return d end
    local k = QUAL_FALLBACK_KEYS[q]
    if k then return L[k] end
    return format("#%d", tonumber(q) or 0)
end

function PD.QualColor(q)
    local c = type(ITEM_QUALITY_COLORS) == "table" and ITEM_QUALITY_COLORS[q]
    if type(c) == "table" then
        if type(c.color) == "table" then return { c.color.r, c.color.g, c.color.b } end
        if type(c.r) == "number" then return { c.r, c.g, c.b } end
    end
    local hui = getHui()
    if hui and type(hui.QColor) == "function" then
        local r, g, b = hui.QColor(q)
        if type(r) == "number" and type(g) == "number" and type(b) == "number" then
            return { r, g, b }
        end
    end
    local hb = getHostBridge()
    if hb and type(hb.QColor) == "function" then
        local r, g, b = hb.QColor(q)
        if type(r) == "number" and type(g) == "number" and type(b) == "number" then
            return { r, g, b }
        end
    end
    return { 1, 1, 1 }
end

function PD.QualityHit(id)
    if PD.qualityKey == nil then return true end
    return PD.ItemQual(id) == PD.qualityKey
end

function PD.RecipeQualItems(d)
    local items = {}
    if not d then return items end
    local rows = sortedRecipesOf(d)
    local cnt = {}
    if #rows > 0 then
        for _, r in ipairs(rows) do
            local q = PD.ItemQual(r.outputItemID)
            if q ~= nil then cnt[q] = (cnt[q] or 0) + 1 end
        end
    else
        local scrolls = sortedCatalogOf(d, "scroll")
        for _, sc in ipairs(scrolls) do
            local q = PD.ItemQual(sc.itemID)
            if q ~= nil then cnt[q] = (cnt[q] or 0) + 1 end
        end
    end
    local ids = {}
    for k in pairs(cnt) do ids[#ids + 1] = k end
    if #ids == 0 then return items end
    table.sort(ids)
    items[#items + 1] = { v = nil, text = L["不限"] }
    for _, q in ipairs(ids) do
        items[#items + 1] = {
            v = q,
            text = format("%s %d", PD.QualName(q), cnt[q]),
            swatch = PD.QualColor(q),
        }
    end
    return items
end
end

function PD.RowSpecHit(r, sk)
    if sk == nil then sk = PD.specKey end
    if sk == nil then return true end
    local req = type(r) == "table" and tonumber(r.requiredAbilityID) or 0
    if not req or req <= 0 then req = 0 end
    if sk == PD.SPEC_NONE_KEY then return req == 0 end
    if sk == PD.SPEC_ANY_KEY then return req > 0 end
    return req == sk
end

function PD.RecipeSpecItems(d)
    local items = {}
    if not d then return items end
    local rows, enchants = sortedRecipesOf(d)
    local counts, noSpecCnt, anySpecCnt = {}, 0, 0
    local function tally(list)
        for _, r in ipairs(list) do
            local req = tonumber(r.requiredAbilityID) or 0
            if req > 0 then
                counts[req] = (counts[req] or 0) + 1
                anySpecCnt = anySpecCnt + 1
            else
                noSpecCnt = noSpecCnt + 1
            end
        end
    end
    tally(rows)
    tally(enchants)
    if anySpecCnt == 0 then return items end
    items[#items + 1] = { v = nil, text = L["不限"] }
    if noSpecCnt > 0 then
        items[#items + 1] = { v = PD.SPEC_NONE_KEY, text = format("%s %d", L["无专精要求"], noSpecCnt) }
    end
    items[#items + 1] = { v = PD.SPEC_ANY_KEY, text = format("%s %d", L["仅专精配方"], anySpecCnt) }
    local G = getGates()
    local specs = (G and type(G.SpecsForProfession) == "function" and G.SpecsForProfession(PD.cur)) or {}
    if PD.cur == "blacksmithing" and #specs > 1 then
        local reordered, ws = {}, nil
        for _, sp in ipairs(specs) do
            if sp.specKey == "weaponsmith" then
                ws = sp
            elseif sp.specKey == "armorsmith" then
                table.insert(reordered, 1, sp)
            else
                if ws then
                    reordered[#reordered + 1] = ws
                    ws = nil
                end
                reordered[#reordered + 1] = sp
            end
        end
        if ws then reordered[#reordered + 1] = ws end
        specs = reordered
    end
    local seen = {}
    for _, sp in ipairs(specs) do
        local aid = sp.abilitySpellID
        local cnt = aid and counts[aid] or 0
        if cnt > 0 then
            seen[aid] = true
            local lbl = (G and G.AbilityLabel and G.AbilityLabel(aid)) or SpellName(aid) or tostring(aid)
            items[#items + 1] = { v = aid, text = format("%s %d", tostring(lbl), cnt) }
        end
    end
    local extra = {}
    for aid in pairs(counts) do
        if not seen[aid] then extra[#extra + 1] = aid end
    end
    table.sort(extra)
    for _, aid in ipairs(extra) do
        local lbl = (G and G.AbilityLabel and G.AbilityLabel(aid)) or SpellName(aid) or tostring(aid)
        items[#items + 1] = { v = aid, text = format("%s %d", tostring(lbl), counts[aid]) }
    end
    return items
end

function PD.RecipeTool(d)
    if not d then return {}, nil end
    local tItems = PD.RecipeTypeItems(d)
    local cItems = PD.RecipeCurItems(d)
    local sItems = PD.RecipeSpecItems(d)
    local qItems = PD.RecipeQualItems(d)
    local showType = (#tItems > 2) or (
        #tItems == 2
        and type(tItems[2].v) == "string"
        and tItems[2].v:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX
    )
    if PD.moneyKey ~= nil then
        PD.toolKey = "all"
    elseif PD.toolKey == nil then
        PD.toolKey = "all"
    elseif PD.toolKey ~= "all" then
        local ok = false
        for i = 1, #tItems do
            if tItems[i].v == PD.toolKey then ok = true end
        end
        if not ok then PD.toolKey = "all" end
    end
    if not showType then PD.toolKey = "all" end
    if #sItems <= 1 then
        PD.specKey = nil
    elseif PD.specKey ~= nil then
        local ok = false
        for i = 1, #sItems do
            if sItems[i].v == PD.specKey then ok = true end
        end
        if not ok then PD.specKey = nil end
    end
    if #qItems <= 2 then
        PD.qualityKey = nil
    elseif PD.qualityKey ~= nil then
        local okq = false
        for i = 1, #qItems do
            if qItems[i].v == PD.qualityKey then okq = true break end
        end
        if not okq then PD.qualityKey = nil end
    end
    local rows, enchants = sortedRecipesOf(d)
    local scrolls = sortedCatalogOf(d, "scroll")
    local total = #rows + #enchants + #scrolls
    local tool = {}
    local allOn = (PD.moneyKey == nil and PD.toolKey == "all" and PD.specKey == nil and PD.qualityKey == nil and PD.favOnly == nil) or false
    tool[#tool + 1] = { key = "all", text = format(L["全部 %d"], total), on = allOn }
    if showType then
        local txt = L["类型"]
        if PD.toolKey ~= "all" then
            local cur = PD.RecipeItemText(tItems, PD.toolKey)
            if cur then txt = cur end
        end
        local tOn = (PD.moneyKey == nil and PD.toolKey ~= "all") or false
        local def = { key = PD.DD_TYPE, text = PD.RecipeChipText(txt, L["类型"]), on = tOn, dd = true }
        tool[#tool + 1] = def
    end
    if #cItems > 1 then
        local txt = L["货币"]
        if PD.moneyKey ~= nil then
            local cur = PD.RecipeItemText(cItems, PD.moneyKey)
            if cur then txt = cur end
        end
        local mOn = (PD.moneyKey ~= nil)
        local def = { key = PD.DD_MONEY, text = PD.RecipeChipText(txt, L["货币"]), on = mOn, dd = true }
        tool[#tool + 1] = def
    end
    if #sItems > 1 then
        local txt = L["专精"]
        if PD.specKey ~= nil then
            local cur = PD.RecipeItemText(sItems, PD.specKey)
            if cur then txt = cur end
        end
        local sOn = (PD.specKey ~= nil)
        local def = { key = PD.DD_SPEC, text = PD.RecipeChipText(txt, L["专精"]), on = sOn, dd = true }
        tool[#tool + 1] = def
    end
    if #qItems > 2 then
        local txt = L["品质"]
        if PD.qualityKey ~= nil then
            local cur = PD.RecipeItemText(qItems, PD.qualityKey)
            if cur then txt = cur end
        end
        local qOn = (PD.qualityKey ~= nil)
        local def = { key = PD.DD_QUALITY, text = PD.RecipeChipText(txt, L["品质"]), on = qOn, dd = true }
        tool[#tool + 1] = def
    end
    tool[#tool + 1] = { key = PD.DD_FAV, text = L["收藏"], on = (PD.favOnly and true or nil),
                        w = math.ceil(PD.TextW(L["收藏"], 14)) + PD.TOOL_PADX }
    return tool, function(k)
        if k == PD.DD_TYPE then
            PD.RecipeMenu(tItems, PD.RecipeChip(PD.DD_TYPE), PD.toolKey or "all", function(v)
                PD.toolKey = v
                PD.moneyKey = nil
                if PD.scroll then PD.scroll:SetVerticalScroll(0) end
                playSoundSafe(1)
                PD.RequestRender(true)
            end)
            return
        end
        if k == PD.DD_MONEY then
            PD.RecipeMenu(cItems, PD.RecipeChip(PD.DD_MONEY), PD.moneyKey, function(v)
                PD.moneyKey = v
                PD.toolKey = "all"
                if PD.scroll then PD.scroll:SetVerticalScroll(0) end
                playSoundSafe(1)
                PD.RequestRender(true)
            end)
            return
        end
        if k == PD.DD_SPEC then
            PD.RecipeMenu(sItems, PD.RecipeChip(PD.DD_SPEC), PD.specKey, function(v)
                PD.specKey = v
                if PD.scroll then PD.scroll:SetVerticalScroll(0) end
                playSoundSafe(1)
                PD.RequestRender(true)
            end)
            return
        end
        if k == PD.DD_QUALITY then
            PD.RecipeMenu(qItems, PD.RecipeChip(PD.DD_QUALITY), PD.qualityKey, function(v)
                PD.qualityKey = v
                if PD.scroll then PD.scroll:SetVerticalScroll(0) end
                playSoundSafe(1)
                PD.RequestRender(true)
            end)
            return
        end
        if k == PD.DD_FAV then
            PD.favOnly = (not PD.favOnly) and true or nil
            if PD.scroll then PD.scroll:SetVerticalScroll(0) end
            playSoundSafe(1)
            PD.RequestRender(true)
            return
        end
        PD.toolKey = k
        PD.moneyKey = nil
        PD.specKey = nil
        PD.qualityKey = nil
        if k == "all" then PD.favOnly = nil end
        if PD.scroll then PD.scroll:SetVerticalScroll(0) end
        PD.RequestRender(true)
    end
end

function PD.RecipeList(limit, q)
    local ds = getDS()
    local d = ds and ds.Recipes and ds.Recipes(PD.cur)
    local out = {}
    if not d then return out end
    local key = PD.toolKey
    local cap = limit or PD.ROW_CAP
    if cap < 1 then return out end
    local rows, enchants = sortedRecipesOf(d)
    local scrolls = sortedCatalogOf(d, "scroll")
    local favors = sortedCatalogOf(d, "favor_exchange")
    local allowNoSpecCatalog = (PD.specKey == nil or PD.specKey == PD.SPEC_NONE_KEY)
    local allowEnch = (PD.qualityKey == nil)
    if PD.moneyKey ~= nil then
        for _, r in ipairs(rows) do
            if PD.RowCurHit(r) and PD.RawHit(r, q) then
                out[#out + 1] = PD.RecipeSpec(r)
                if #out >= cap then return out end
            end
        end
        if allowEnch then
            for _, e in ipairs(enchants) do
                if PD.EnchCurHit(e, PD.moneyKey) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    local sp = PD.EnchantSpec(e)
                    if PD.SearchHit(sp, q) then out[#out + 1] = sp end
                    if #out >= cap then return out end
                end
            end
        end
        if PD.moneyKey == PD.FAVOR_CURID and allowNoSpecCatalog then
            for _, f in ipairs(favors) do
                if #out < cap then
                    local sp = PD.FavorSpec(f, d.recipes)
                    if PD.QualityHit(f.outputItemID or f.itemID) and PD.LvStartHit(f.reqSkill) and PD.SearchHit(sp, q) then out[#out + 1] = sp end
                end
            end
        end
        return out
    end
    if type(key) == "string" and key:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX then
        local wantSt = key:sub(#STATION_KEY_PREFIX + 1)
        for _, r in ipairs(rows) do
            if r.stationKey == wantSt and PD.RawHit(r, q) then
                out[#out + 1] = PD.RecipeSpec(r)
                if #out >= cap then return out end
            end
        end
        if allowEnch then
            for _, e in ipairs(enchants) do
                if e.stationKey == wantSt and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    local sp = PD.EnchantSpec(e)
                    if (not q) or PD.SearchHit(sp, q) then
                        out[#out + 1] = sp
                        if #out >= cap then return out end
                    end
                end
            end
        end
        return out
    end
    if key == "__enchant" then
        if allowEnch then
            for _, e in ipairs(enchants) do
                if PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    local sp = PD.EnchantSpec(e)
                    if PD.SearchHit(sp, q) then
                        out[#out + 1] = sp
                        if #out >= cap then break end
                    end
                end
            end
        end
        return out
    end
    if #enchants > 0 and #rows == 0 and key ~= "__rest" then
        local want = (key and key ~= "all") and tostring(key) or nil
        local hasSlot, hasScroll = false, false
        if want then
            for _, e in ipairs(enchants) do
                local g = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
                if g == want then hasSlot = true; break end
            end
            for _, sc in ipairs(scrolls) do
                local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
                if tk == want then hasScroll = true; break end
            end
            if not hasSlot and not hasScroll then want = nil end
        end
        if allowEnch and ((not want) or hasSlot) then
            for _, e in ipairs(enchants) do
                local g = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
                if ((not want) or g == want) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    local sp = PD.EnchantSpec(e)
                    if PD.SearchHit(sp, q) then
                        out[#out + 1] = sp
                        if #out >= cap then return out end
                    end
                end
            end
        end
        if #scrolls == 0 then return out end
    end
    local fk = PD.EffKeyFilter(d, rows, scrolls, enchants)
    local __ri = 0
    local __tGate = debugprofilestop and debugprofilestop() or 0
    for _, r in ipairs(rows) do
        __ri = __ri + 1
        if PD.RowKeyOK(r, fk) and PD.RawHit(r, q) then
            out[#out + 1] = PD.RecipeSpec(r)
            if #out >= cap then return out end
        end
        if coroutine.running and coroutine.running()
           and debugprofilestop and (debugprofilestop() - __tGate) >= 3 then
            __tGate = debugprofilestop()
            coroutine.yield()
        end
    end
    if allowEnch and #enchants > 0 and #out < cap then
        for _, e in ipairs(enchants) do
            local ek = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
            if ((not fk) or ek == fk) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                local sp = PD.EnchantSpec(e)
                if (not q) or PD.SearchHit(sp, q) then
                    out[#out + 1] = sp
                    if #out >= cap then break end
                end
            end
        end
    end
    if #scrolls > 0 and allowNoSpecCatalog and #out < cap then
        local want = (fk and fk ~= "all" and fk ~= "__rest") and tostring(fk) or nil
        for _, sc in ipairs(scrolls) do
            local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
            if ((not want) or tk == want) and PD.QualityHit(sc.itemID) and PD.LvStartHit(sc.reqSkill) then
                local sp = PD.ScrollSpec(sc)
                if PD.SearchHit(sp, q) then
                    out[#out + 1] = sp
                    if #out >= cap then break end
                end
            end
        end
    end
    return out
end

function PD.LvRangeOn()
    return (PD.lvLo ~= nil) or (PD.lvHi ~= nil)
end

function PD.LvStartHit(lv)
    if not PD.LvRangeOn() then return true end
    lv = tonumber(lv)
    if not lv then return false end
    if PD.lvLo and lv < PD.lvLo then return false end
    if PD.lvHi and lv > PD.lvHi then return false end
    return true
end

function PD.LvRowHit(r)
    if not PD.LvRangeOn() then return true end
    return PD.LvStartHit(r.learnedAt or r.orange or r.green)
end

function PD.RawHit(r, q)
    if not PD.RecipeVisible(r.spellID) then return false end
    if not PD.RowSpecHit(r) then return false end
    if not PD.QualityHit(r.outputItemID) then return false end
    if not PD.LvRowHit(r) then return false end
    if not q or q == "" then return true end
    local nm = r.outputItemID and PD.ItemName(r.outputItemID) or SpellName(r.spellID)
    if nm and nm ~= "" and string.find(string.lower(tostring(nm)), q, 1, true) then
        return true
    end
    local title = PD.SpellTitle(r.spellID)
    if title and title ~= "" and string.find(string.lower(title), q, 1, true) then return true end
    local st = stationLabel(r.stationKey, r.profession or PD.cur, true) or ""
    if st ~= "" and string.find(string.lower(st), q, 1, true) then return true end
    local stBase = stationLabel(r.stationKey, r.profession or PD.cur, false) or ""
    if stBase ~= "" and stBase ~= st and string.find(string.lower(stBase), q, 1, true) then return true end
    local spLbl = recipeSpecLabel(r) or ""
    if spLbl ~= "" and string.find(string.lower(spLbl), q, 1, true) then return true end
    for _, m in ipairs(r.reagents or {}) do
        local iid = m.itemID or m[1]
        local mn = iid and PD.ItemName(iid)
        if mn and mn ~= "" and string.find(string.lower(tostring(mn)), q, 1, true) then
            return true
        end
    end
    return false
end

function PD.EffKeyFilter(d, rows, scrolls, enchants)
    local key = PD.toolKey
    if not key or key == "all" or key == "__rest" then return nil end
    if not rows then rows = sortedRecipesOf(d) end
    if not scrolls then scrolls = sortedCatalogOf(d, "scroll") end
    if type(key) == "string" and key:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX then
        local wantSt = key:sub(#STATION_KEY_PREFIX + 1)
        for _, r in ipairs(rows) do
            if r.stationKey == wantSt then return key end
        end
        for _, e in ipairs(enchants or {}) do
            if e.stationKey == wantSt then return key end
        end
        return nil
    end
    if key == "__writ" then
        local t = PD.WritTargetMap()
        for _, r in ipairs(rows) do
            if r.outputItemID and t[r.outputItemID] then return key end
        end
        return nil
    end
    for _, r in ipairs(rows) do
        local cat = (type(r.categoryKey) == "string" and r.categoryKey ~= "") and r.categoryKey or "__other"
        if cat == key then return key end
    end
    for _, sc in ipairs(scrolls) do
        local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
        if tk == key then return key end
    end
    if enchants then
        for _, e in ipairs(enchants) do
            local sk = (type(e.enchantSlot) == "string" and e.enchantSlot ~= "") and e.enchantSlot or "other"
            if sk == key then return key end
            local ek = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or nil
            if ek == key then return key end
        end
    end
    return nil
end

function PD.ScanRecipe()
    local ds = getDS()
    local d = ds and ds.Recipes and ds.Recipes(PD.cur)
    if not d then return 0, 0 end
    local key = PD.toolKey
    if key == "__enchant" then
        return nil
    end
    local rows, enchants = sortedRecipesOf(d)
    local scrolls = sortedCatalogOf(d, "scroll")
    local favors = sortedCatalogOf(d, "favor_exchange")
    if #rows == 0 and #enchants == 0 and #scrolls == 0 then return nil end
    if #rows == 0 and #scrolls == 0 and not (type(key) == "string" and key:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX) then
        return nil
    end
    local q = (PD.searchQ and PD.searchQ ~= "") and PD.searchQ or nil
    local allowNoSpecCatalog = (PD.specKey == nil or PD.specKey == PD.SPEC_NONE_KEY)
    local allowEnch = (PD.qualityKey == nil)
    if PD.moneyKey ~= nil then
        local cn = 0
        for _, r in ipairs(rows) do
            if PD.RowCurHit(r) and PD.RawHit(r, q) then cn = cn + 1 end
        end
        if allowEnch then
            for _, e in ipairs(enchants) do
                if PD.EnchCurHit(e, PD.moneyKey) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    if not q or PD.SearchHit(PD.EnchantSpec(e), q) then cn = cn + 1 end
                end
            end
        end
        if PD.moneyKey == PD.FAVOR_CURID and allowNoSpecCatalog then
            for _, f in ipairs(favors) do
                if PD.QualityHit(f.outputItemID or f.itemID) and PD.LvStartHit(f.reqSkill) and PD.SearchHit(PD.FavorSpec(f, d.recipes), q) then cn = cn + 1 end
            end
        end
        return cn, nil
    end
    if type(key) == "string" and key:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX then
        local wantSt = key:sub(#STATION_KEY_PREFIX + 1)
        local n, maxW = 0, 0
        local cap = PD.capNow or PD.ROW_CAP
        for _, r in ipairs(rows) do
            if r.stationKey == wantSt and PD.RawHit(r, q) then
                n = n + 1
                if n <= cap then
                    local nm = r.outputItemID and PD.ItemName(r.outputItemID) or SpellName(r.spellID)
                    local w = (nm and nm ~= "" and PD.TextW(nm, 13)) or 0
                    local st = recipeSubText(r, stationLabel(r.stationKey, r.profession or PD.cur, true))
                    local sw = (st ~= "" and PD.TextW(st, 11) or 0) + (r.isNew and PD.RECIPE_BADGE_W or 0)
                    if sw > w then w = sw end
                    if w > maxW then maxW = w end
                end
            end
        end
        if allowEnch then
            for _, e in ipairs(enchants) do
                if e.stationKey == wantSt and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    local sp = PD.EnchantSpec(e)
                    if (not q) or PD.SearchHit(sp, q) then
                        n = n + 1
                        if n <= cap then
                            local w = (sp.text and sp.text ~= "" and PD.TextW(sp.text, 13)) or 0
                            local sw = (sp.sub and sp.sub ~= "" and PD.TextW(sp.sub, 11) or 0) + (e.isNew and PD.RECIPE_BADGE_W or 0)
                            if sw > w then w = sw end
                            if w > maxW then maxW = w end
                        end
                    end
                end
            end
        end
        return n, maxW
    end
    if #enchants > 0 and #rows == 0 and key ~= "__rest" then
        return nil
    end
    local fk = PD.EffKeyFilter(d, rows, scrolls, enchants)
    if allowEnch and #enchants > 0 and not fk then
        return nil
    end
    local n, maxW = 0, 0
    local cap = PD.capNow or PD.ROW_CAP
    for _, r in ipairs(rows) do
        if PD.RowKeyOK(r, fk) and PD.RawHit(r, q) then
            n = n + 1
            if n <= cap then
                local nm = r.outputItemID and PD.ItemName(r.outputItemID) or SpellName(r.spellID)
                local w = (nm and nm ~= "" and PD.TextW(nm, 13)) or 0
                local st = recipeSubText(r, stationLabel(r.stationKey, r.profession or PD.cur, true))
                local sw = (st ~= "" and PD.TextW(st, 11) or 0) + (r.isNew and PD.RECIPE_BADGE_W or 0)
                if sw > w then w = sw end
                if w > maxW then maxW = w end
            end
        end
    end
    if #scrolls > 0 and allowNoSpecCatalog then
        local want = (fk and fk ~= "all" and fk ~= "__rest") and tostring(fk) or nil
        for _, sc in ipairs(scrolls) do
            local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
            if ((not want) or tk == want) and PD.QualityHit(sc.itemID) and PD.LvStartHit(sc.reqSkill) then
                local sp = PD.ScrollSpec(sc)
                if not q or PD.SearchHit(sp, q) then
                    n = n + 1
                    if n <= cap then
                        local w = (sp.text and sp.text ~= "" and PD.TextW(sp.text, 13)) or 0
                        local sw = (sp.sub and sp.sub ~= "" and PD.TextW(sp.sub, 11) or 0) + (sc.isNew and PD.RECIPE_BADGE_W or 0)
                        if sw > w then w = sw end
                        if w > maxW then maxW = w end
                    end
                end
            end
        end
    end
    return n, maxW
end

function PD._MakeLazyRecipeStub(kind, raw, slug, recMap)
    local outItem, spell
    if kind == "recipe" or kind == "enchant" then
        spell = raw.spellID
        outItem = raw.outputItemID
    elseif kind == "favor" then
        outItem = raw.itemID or raw[1]
    elseif kind == "scroll" then
        outItem = raw.itemID
    end
    return {
        kind = "row",
        recipe = true,
        recipeCols = true,
        h = PD.REC_ROW_H,
        spell = tonumber(spell),
        it = outItem and { outItem } or nil,
        qItem = outItem,
        row = (kind == "recipe") and raw or nil,
        _lazyKind = kind,
        _lazyRaw = raw,
        _lazySlug = slug,
        _lazyRecipes = (kind == "favor") and recMap or nil,
    }
end

function PD._ComputeLazySortKey(s, sortKind, ra)
    if not s._lazyKind then
        local kf = ({ ah = "ahVal", cost = "costVal", diff = "diffVal", gap = "gapVal" })[sortKind]
        return kf and s[kf] or nil
    end
    local raw = s._lazyRaw
    local kind = s._lazyKind
    if sortKind == "diff" then
        if kind == "scroll" then return tonumber(raw.reqSkill) end
        return tonumber(raw.learnedAt)
    end
    if not ra then return nil end
    local outItem = raw.outputItemID
    if kind == "favor" then outItem = raw.outputItemID or raw[5] or raw.itemID or raw[1] end
    if kind == "scroll" then return nil end
    local ah
    if (sortKind == "ah" or sortKind == "gap") and outItem and ra.AHPriceOf then
        ah = ra.AHPriceOf(outItem)
        if sortKind == "ah" then return ah end
    end
    if sortKind == "cost" or sortKind == "gap" then
        local regs = raw.reagents
        if kind == "favor" and type(s._lazyRecipes) == "table" and outItem then
            for _, rec in pairs(s._lazyRecipes) do
                if type(rec) == "table" and rec.outputItemID == outItem and rec.reagents and #rec.reagents > 0 then
                    regs = rec.reagents
                    break
                end
            end
        end
        local total
        if type(regs) == "table" and #regs > 0 and ra.MatPriceOf then
            total = 0
            for i = 1, #regs do
                local m = regs[i]
                local iid = type(m) == "table" and (m.itemID or m[1]) or nil
                local cnt = type(m) == "table" and (m.count or m[2] or 1) or 1
                local p = iid and ra.MatPriceOf(iid) or nil
                if p and cnt >= 0 then total = total + p * cnt end
            end
        end
        if sortKind == "cost" then return total end
        return (ah and total) and (ah - total) or nil
    end
    return nil
end

function PD._BuildLazyRecipeList(d, cap, q)
    local out = {}
    local realN = 0
    if not d or cap < 1 then return out, 0 end
    local key = PD.toolKey
    local slug = PD.cur
    local hasQ = (type(q) == "string" and q ~= "")
    local rows, enchants = sortedRecipesOf(d)
    local scrolls = sortedCatalogOf(d, "scroll")
    local favors = sortedCatalogOf(d, "favor_exchange")
    local allowNoSpecCatalog = (PD.specKey == nil or PD.specKey == PD.SPEC_NONE_KEY)
    local allowEnch = (PD.qualityKey == nil)

    local function pushStub(kind, raw, recMap)
        local stub = PD._MakeLazyRecipeStub(kind, raw, slug, recMap)
        if PD.favOnly and not PD.RecipeFavOn(stub) then return end
        realN = realN + 1
        if #out < cap then
            out[#out + 1] = stub
        end
    end

    local function pushSpec(sp)
        if PD.favOnly and not PD.RecipeFavOn(sp) then return end
        realN = realN + 1
        if #out < cap then
            out[#out + 1] = sp
        end
    end

    if PD.moneyKey ~= nil then
        for _, r in ipairs(rows) do
            if PD.RowCurHit(r) and PD.RawHit(r, q) then
                pushStub("recipe", r)
            end
        end
        if allowEnch then
            for _, e in ipairs(enchants) do
                if PD.EnchCurHit(e, PD.moneyKey) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    if not hasQ then
                        pushStub("enchant", e)
                    else
                        local sp = PD.EnchantSpec(e)
                        if PD.SearchHit(sp, q) then pushSpec(sp) end
                    end
                end
            end
        end
        if PD.moneyKey == PD.FAVOR_CURID and allowNoSpecCatalog then
            for _, f in ipairs(favors) do
                if PD.QualityHit(f.outputItemID or f.itemID) and PD.LvStartHit(f.reqSkill) then
                    if not hasQ then
                        pushStub("favor", f, d.recipes)
                    else
                        local sp = PD.FavorSpec(f, d.recipes)
                        if PD.SearchHit(sp, q) then pushSpec(sp) end
                    end
                end
            end
        end
        return out, realN
    end

    if type(key) == "string" and key:sub(1, #STATION_KEY_PREFIX) == STATION_KEY_PREFIX then
        local wantSt = key:sub(#STATION_KEY_PREFIX + 1)
        for _, r in ipairs(rows) do
            if r.stationKey == wantSt and PD.RawHit(r, q) then
                pushStub("recipe", r)
            end
        end
        if allowEnch then
            for _, e in ipairs(enchants) do
                if e.stationKey == wantSt and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    if not hasQ then
                        pushStub("enchant", e)
                    else
                        local sp = PD.EnchantSpec(e)
                        if PD.SearchHit(sp, q) then pushSpec(sp) end
                    end
                end
            end
        end
        return out, realN
    end

    if key == "__enchant" then
        if allowEnch then
            for _, e in ipairs(enchants) do
                if PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    if not hasQ then
                        pushStub("enchant", e)
                    else
                        local sp = PD.EnchantSpec(e)
                        if PD.SearchHit(sp, q) then pushSpec(sp) end
                    end
                end
            end
        end
        return out, realN
    end

    if #enchants > 0 and #rows == 0 and key ~= "__rest" then
        local want = (key and key ~= "all") and tostring(key) or nil
        local hasSlot, hasScroll = false, false
        if want then
            for _, e in ipairs(enchants) do
                local g = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
                if g == want then hasSlot = true; break end
            end
            for _, sc in ipairs(scrolls) do
                local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
                if tk == want then hasScroll = true; break end
            end
            if not hasSlot and not hasScroll then want = nil end
        end
        if allowEnch and ((not want) or hasSlot) then
            for _, e in ipairs(enchants) do
                local g = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
                if ((not want) or g == want) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                    if not hasQ then
                        pushStub("enchant", e)
                    else
                        local sp = PD.EnchantSpec(e)
                        if PD.SearchHit(sp, q) then pushSpec(sp) end
                    end
                end
            end
        end
        if #scrolls == 0 then return out, realN end
    end

    local fk = PD.EffKeyFilter(d, rows, scrolls, enchants)
    for _, r in ipairs(rows) do
        if PD.RowKeyOK(r, fk) and PD.RawHit(r, q) then
            pushStub("recipe", r)
        end
    end
    if allowEnch and #enchants > 0 then
        for _, e in ipairs(enchants) do
            local ek = (type(e.categoryKey) == "string" and e.categoryKey ~= "") and e.categoryKey or "__other"
            if ((not fk) or ek == fk) and PD.RowSpecHit(e) and PD.RecipeVisible(e.spellID) and PD.LvStartHit(e.learnedAt) then
                if not hasQ then
                    pushStub("enchant", e)
                else
                    local sp = PD.EnchantSpec(e)
                    if PD.SearchHit(sp, q) then pushSpec(sp) end
                end
            end
        end
    end
    if #scrolls > 0 and allowNoSpecCatalog then
        local want = (fk and fk ~= "all" and fk ~= "__rest") and tostring(fk) or nil
        for _, sc in ipairs(scrolls) do
            local tk = (type(sc.categoryKey) == "string" and sc.categoryKey ~= "") and sc.categoryKey or "__other"
            if ((not want) or tk == want) and PD.QualityHit(sc.itemID) and PD.LvStartHit(sc.reqSkill) then
                if not hasQ then
                    pushStub("scroll", sc)
                else
                    local sp = PD.ScrollSpec(sc)
                    if PD.SearchHit(sp, q) then pushSpec(sp) end
                end
            end
        end
    end
    return out, realN
end

function PD.RowsRecipe(rows)
    local ds = getDS()
    local d = ds and ds.Recipes and ds.Recipes(PD.cur)
    local ra = getRA()
    local hasRecipes = d and ((d.recipes and next(d.recipes) ~= nil) or (d.catalogEntries and next(d.catalogEntries) ~= nil))
    if not hasRecipes and PD.cur == "first-aid" then
        PushText(rows, L["固定攻略参考；逐配方资料待补全。"], 12, C_GOLD)
        local plan = ra and ra.FixedPlan and ra.FixedPlan("first-aid")
        local steps = plan and plan.steps or {}
        local seen, finish, query = {}, {}, string.lower(PD.searchQ or "")
        for _, step in ipairs(steps) do
            local sid = step.spell or step[3]
            local hi = step.to or step[2]
            if sid and hi then finish[sid] = hi end
        end
        local eco = getEco()
        for _, step in ipairs(steps) do
            local spell = step.spell or step[3]
            local lo = step.from or step[1]
            if spell and not seen[spell] then
                seen[spell] = true
                local name = SpellName(spell)
                if query == "" or string.lower(name .. " " .. spell):find(query, 1, true) then
                    rows[#rows + 1] = {
                        kind = "row", h = PD.ROW_H, spell = spell, icon = SpellIcon(spell), text = name,
                        right = format(L["攻略区间 %d–%d"], lo or 0, finish[spell] or 0),
                        right2 = (eco and eco.Known and eco.Known(spell)) and L["已学会"] or L["配方资料待补全"],
                        lines = { { name .. " (#" .. spell .. ")" }, { L["固定攻略参考；逐配方资料待补全。"] } },
                    }
                end
            end
        end
        return
    end
    if not hasRecipes then return end
    local cap = PD.capNow or PD.ROW_CAP
    PD.PrepareRecipeCols()
    local list, realN = PD._BuildLazyRecipeList(d, cap, PD.searchQ)
    if PD.recipeSort then
        local sortKind = PD.recipeSort
        if sortKind == "ah" or sortKind == "cost" or sortKind == "diff" or sortKind == "gap" then
            local sortVals = {}
            for i = 1, #list do
                sortVals[list[i]] = PD._ComputeLazySortKey(list[i], sortKind, ra)
            end
            local desc = PD.recipeSortDesc
            table.sort(list, function(a, b)
                local ka, kb = sortVals[a], sortVals[b]
                if ka and kb then
                    if desc then return ka > kb end
                    return ka < kb
                end
                if ka or kb then return ka ~= nil end
                return false
            end)
        end
    end
    PD.FitRecipeCols(list)
    if realN == 0 and (not PD.searchQ or PD.searchQ == "") and PD.favOnly then
        PushGap(rows)
        PushText(rows, L["还没有收藏的配方 —— 在配方上按住 ALT 点击即可收藏。"], 12, C_GOLD)
        return
    end
    if realN == 0 and PD.searchQ and PD.searchQ ~= "" then
        PushGap(rows)
        PushText(rows, format(L["没有名称或材料匹配「%s」的配方 —— 换个关键词再试试。"],
                              PD.searchQ), 12, C_GOLD)
        return
    end
    if realN == 0 and (not PD.searchQ or PD.searchQ == "") and PD.LvRangeOn() then
        PushGap(rows)
        PushText(rows, L["技能等级区间内没有配方 —— 改一下等级范围，或清空输入框。"], 12, C_GOLD)
        return
    end
    if realN == 0 and (not PD.searchQ or PD.searchQ == "")
       and (PD.toolKey ~= "all" or PD.moneyKey ~= nil or PD.specKey ~= nil or PD.qualityKey ~= nil) then
        PushGap(rows)
        PushText(rows, L["当前筛选没有配方 —— 换一个类型、货币、专精或品质，或点「全部」。"], 12, C_GOLD)
        return
    end
    local trunc = 0
    if realN > cap then trunc = realN - cap end
    if realN > 0 and PD.favOnly then
        PushText(rows, L["这里是收藏的配方 · 按住 ALT 点击任意配方即可加入或移出收藏。"], 12, C_GOLD)
    end
    if realN > 0 then
        rows[#rows + 1] = { kind = "rechead", h = 26, col = 1, noTip = true, noHover = true }
    end
    for i = 1, #list do rows[#rows + 1] = list[i] end
    if trunc > 0 then
        PushGap(rows)
        PushText(rows, format(
            L["列表只画前 %d 条，还有 %d 条没显示 —— 用上方分类缩小范围。"],
            cap, trunc), 12, C_GOLD)
    end
end

function PD.ZoneText(list, maxN)
    if not list or #list == 0 then return L["无数据"] end
    local hb = getHostBridge()
    local t = {}
    for i, z in ipairs(list) do
        if maxN and i > maxN then t[#t + 1] = "…"; break end
        local zn = (hb and hb.ZoneName and hb.ZoneName(z[1])) or zoneNameFn(z[1])
        t[#t + 1] = format("%s(%d)", tostring(zn or ""), z[2] or 0)
    end
    return table.concat(t, "  ")
end

PD.FISH_FIELD_LABEL = {
    L["所需技能"], L["技能加成"], L["持续（分钟）"], L["等级"],
    L["学会后解锁"], L["标注新增"], L["可作为钓具"], L["需求"],
}
PD.FISH_GROUPS = {
    { key = "spells", text = L["钓鱼法术"] },
    { key = "lures",  text = L["鱼饵"] },
    { key = "food",   text = L["钓鱼食物"] },
    { key = "items",  text = L["钓鱼物品"] },
    { key = "titles", text = L["钓鱼称号"] },
}
do
    local hb = getHostBridge()
    if hb and type(hb.PublishDGContract) == "function" then
        hb.PublishDGContract("FISH_FIELD_LABEL", PD.FISH_FIELD_LABEL)
        hb.PublishDGContract("FISH_GROUPS", PD.FISH_GROUPS)
    end
end

local function areaMapIDOf(area)
    if not area then return nil end
    if area.uiMapID or area.mapID then return area.uiMapID or area.mapID end
    local zid = area.areaID or area.zoneID
    local ds = getDS()
    local z = zid and ds and ds.Zone and ds.Zone(zid)
    return z and z.uiMapID or nil
end

function PD.RowsFishing(rows)
    local ds = getDS()
    local fg = ds and ds.FishingGuide and ds.FishingGuide()
    local steps = fg and fg.fishingSteps or {}
    if #steps > 0 then
        PushHead(rows, format(L["可钓区域（%d 档）"], #steps))
        for _, st in ipairs(steps) do
            local znames = {}
            for _, ar in ipairs(st.areas or {}) do
                if ar.areaID then znames[#znames + 1] = PD.FishingAreaName(ar) end
            end
            rows[#rows + 1] = {
                kind = "row", h = PD.ROW_H1,
                text = #znames > 0 and table.concat(PD.UniqList(znames), "、") or format(L["%d – %d"], st.from or 0, st.to or 0),
                right = format(L["技能 %s"], tostring(st.from or 0)),
            }
        end
        PushGap(rows)
    end
    local ranks = ds and ds.Ranks and ds.Ranks("fishing") or {}
    if #ranks > 0 then
        PushHead(rows, L["技能等级（怎么把上限提上去）"])
        for _, rk in ipairs(ranks) do
            local rkName = (ds.RawText and ds.RawText("rank", rk.rankKey)) or TR_RANK_DEFAULT[rk.rankKey] or rk.rankKey or "?"
            local book = rk.teachingItemID
            local note = rk.reqSkill and format(L["进阶 %d · 上限 %d"], rk.reqSkill, rk.skillCap or 0)
                or format(L["上限 %d"], rk.skillCap or 0)
            rows[#rows + 1] = {
                kind = "row", h = PD.ROW_H1,
                it = book and { book } or nil,
                text = rkName, right = format(L["技能 %s"], tostring(rk.reqSkill or 0)),
                lines = { { rkName }, { note } },
            }
        end
        PushGap(rows)
    end
    local fishMap = fg and fg.fish
    if type(fishMap) == "table" and next(fishMap) ~= nil then
        PD.fishDetailOpen = PD.fishDetailOpen or {}
        local fishItems = {}
        for fid, info in pairs(fishMap) do
            if type(fid) == "number" and type(info) == "table" then
                local rawAreas = info.areas or {}
                local cleanAreas = {}
                for _, ar in ipairs(rawAreas) do
                    if type(ar) == "table" and ar.areaID then
                        if ar.minSkill ~= nil or ar.dropRatePct == nil or ar.dropRatePct >= 0.5 then
                            cleanAreas[#cleanAreas + 1] = ar
                        end
                    end
                end
                if #cleanAreas == 0 then
                    for _, ar in ipairs(rawAreas) do
                        if type(ar) == "table" and ar.areaID then
                            cleanAreas[#cleanAreas + 1] = ar
                        end
                    end
                end
                table.sort(cleanAreas, function(a, b)
                    local sa, sb = a.minSkill or 999, b.minSkill or 999
                    if sa ~= sb then return sa < sb end
                    local da, db = a.dropRatePct or 0, b.dropRatePct or 0
                    if da ~= db then return da > db end
                    return (a.areaID or 0) < (b.areaID or 0)
                end)
                local minSk, noGet
                for _, ar in ipairs(cleanAreas) do
                    if type(ar.minSkill) == "number" and (not minSk or ar.minSkill < minSk) then
                        minSk = ar.minSkill
                        noGet = ar.noGetaway or ar.avoidGetaway
                    elseif type(ar.minSkill) == "number" and ar.minSkill == minSk and not noGet then
                        noGet = ar.noGetaway or ar.avoidGetaway
                    end
                end
                fishItems[#fishItems + 1] = {
                    fid = fid,
                    info = info,
                    areas = cleanAreas,
                    minSk = minSk,
                    noGet = noGet,
                }
            end
        end
        table.sort(fishItems, function(a, b)
            local sa, sb = a.minSk or 999, b.minSk or 999
            if sa ~= sb then return sa < sb end
            return a.fid < b.fid
        end)
        if #fishItems > 0 then
            PushHead(rows, format(L["可钓鱼类（%d 种）"], #fishItems))
            for _, item in ipairs(fishItems) do
                local fid = item.fid
                local info = item.info
                local areas = item.areas
                local notes = {}
                if info.pool then notes[#notes + 1] = L["鱼点"] end
                if info.season then notes[#notes + 1] = L["季节限定"] end
                if info.night then notes[#notes + 1] = L["夜间"] end
                if type(info.note) == "string" and info.note ~= "" then notes[#notes + 1] = L[info.note] or info.note end
                local nm = PD.ItemName(fid)
                local titleText = #notes > 0 and (nm .. " · " .. table.concat(notes, " · ")) or nm
                local skillText
                if item.minSk and item.noGet then
                    skillText = format(L["钓鱼 %d（不脱钩 %d）"], item.minSk, item.noGet)
                elseif item.minSk then
                    skillText = format(L["钓鱼 %d"], item.minSk)
                else
                    skillText = L["钓鱼等级未知"]
                end
                local isOpen = (#areas > 1) and (PD.fishDetailOpen[fid] == true) or false
                local preview = {}
                for i = 1, math.min(#areas, 4) do
                    local ar = areas[i]
                    local zn = PD.FishingAreaName(ar)
                    preview[#preview + 1] = ar.minSkill and format("%s(%d)", zn, ar.minSkill) or zn
                end
                local subText
                if #areas == 0 then
                    subText = L["暂无可钓地点"]
                else
                    subText = table.concat(preview, "、")
                    if isOpen then
                        subText = subText .. " · " .. L["收起地点"]
                    elseif #areas > 4 then
                        subText = subText .. format(L[" 等 %d 处（点击展开）"], #areas)
                    elseif #areas > 1 then
                        subText = subText .. " · " .. L["点击展开地点"]
                    end
                end
                local tipLines = { { nm, 1, 0.82, 0 } }
                if #notes > 0 then tipLines[#tipLines + 1] = { table.concat(notes, " · "), 0.75, 0.85, 1 } end
                tipLines[#tipLines + 1] = { skillText, 0.95, 0.85, 0.45 }
                for _, ar in ipairs(areas) do
                    local det = PD.FishingAreaDetail(ar)
                    if type(ar.dropRatePct) == "number" then
                        local pct = format(L["钓率 %.1f%%"], ar.dropRatePct)
                        det = det ~= "" and (det .. " · " .. pct) or pct
                    end
                    local line = det ~= "" and (PD.FishingAreaName(ar) .. " — " .. det) or PD.FishingAreaName(ar)
                    tipLines[#tipLines + 1] = { line, 0.8, 0.9, 0.95 }
                end
                local actFn
                if #areas == 1 then
                    local soleArea = areas[1]
                    if areaMapIDOf(soleArea) then
                        actFn = function() PD.ShowFishingArea(soleArea) end
                    end
                elseif #areas > 1 then
                    local toggleFid = fid
                    actFn = function()
                        if PD.fishDetailOpen[toggleFid] then
                            PD.fishDetailOpen[toggleFid] = nil
                        else
                            PD.fishDetailOpen[toggleFid] = true
                        end
                        PD.RequestRender()
                    end
                end
                rows[#rows + 1] = {
                    kind = "row", h = PD.ROW_H, it = { fid },
                    text = titleText,
                    sub = subText,
                    right = skillText,
                    lines = tipLines,
                    linesFirst = true,
                    act = actFn,
                }
                if isOpen then
                    for _, ar in ipairs(areas) do
                        local selected = ar
                        local mapID = areaMapIDOf(selected)
                        local det = PD.FishingAreaDetail(selected)
                        if type(selected.dropRatePct) == "number" then
                            local pct = format(L["钓率 %.1f%%"], selected.dropRatePct)
                            det = det ~= "" and (det .. " · " .. pct) or pct
                        end
                        rows[#rows + 1] = {
                            kind = "row",
                            h = det ~= "" and PD.ROW_H or PD.ROW_H1,
                            text = "    " .. PD.FishingAreaName(selected),
                            nameColor = { 0.42, 0.84, 0.95 },
                            sub = det,
                            right = mapID and L["点击地图"] or nil,
                            lines = {
                                { PD.FishingAreaName(selected) },
                                { det ~= "" and det or L["钓鱼等级未知"], 0.7, 0.7, 0.7 },
                                { L["钓鱼加成包含鱼竿、鱼饵和装备；达到不脱钩技能更稳定。"], 0.7, 0.7, 0.7 },
                            },
                            act = mapID and function() PD.ShowFishingArea(selected) end or nil,
                        }
                    end
                end
            end
            PushGap(rows)
        end
    end
end

function PD.RowsGather(rows)
    if PD.cur == "fishing" then
        PD.RowsFishing(rows)
        return
    end
end

function PD.FishingAreaName(area)
    if not area then return L["无数据"] end
    local ds = getDS()
    local zid = area.areaID or area.zoneID
    local name = area.name
    if (not name or name == "") and zid and ds and ds.RawText then name = ds.RawText("zone", zid) end
    if (not name or name == "") and zid then
        local hb = getHostBridge()
        if hb and hb.ZoneName then name = hb.ZoneName(zid) end
    end
    name = name and (L[name] or name) or L["无数据"]
    return name
end

function PD.FishingAreaDetail(area, extra)
    local parts = {}
    if area.minSkill then parts[#parts + 1] = format(L["最低钓鱼技能 %d"], area.minSkill) end
    local safe = area.noGetaway or area.avoidGetaway
    if safe then parts[#parts + 1] = format(L["不脱钩技能 %d（含加成）"], safe) end
    if area.note then parts[#parts + 1] = L[area.note] or area.note end
    if extra and extra ~= "" then parts[#parts + 1] = L[extra] or extra end
    return table.concat(parts, " · ")
end

function PD.ShowFishingArea(area)
    local mapID = areaMapIDOf(area)
    if not mapID then return end
    if type(area.x) == "number" and type(area.y) == "number" then
        PD.MarkMapPoint(mapID, area.x, area.y)
    else
        PD.OpenMapID(mapID)
    end
end

function PD.RowsFishAreas(rows, fish, areas, col, tkey)
    local names, combined, seen, notes, ids = {}, {}, {}, {}, {}
    local function addArea(area, note)
        if type(area) ~= "table" then return end
        local zid = area.areaID or area.zoneID
        local key = tostring(zid or area.uiMapID or area.mapID or area.name) .. ":" .. tostring(area.name or "")
        if note and zid and not notes[zid] then notes[zid] = note end
        if not seen[key] then seen[key] = true; combined[#combined + 1] = area end
    end
    for _, entry in ipairs(fish or {}) do
        local id = entry.itemID or entry.id or entry[1]
        if id then
            ids[#ids + 1] = tostring(id)
            local nm = PD.ItemName(id)
            names[#names + 1] = format("%s ×%s", nm, tostring(entry.count or entry.need or entry[2] or 0))
        end
        for _, area in ipairs(entry.areas or {}) do addArea(area, entry.note) end
    end
    for _, area in ipairs(areas or {}) do addArea(area) end
    local akey = tkey or ("fishareas:" .. table.concat(ids, ","))
    local open
    if #ids > 0 then open = PD.fishAreaOpen[akey] == true else open = true end
    if #names > 0 then
        local canFold = #combined > 0
        rows[#rows + 1] = {
            kind = "row", h = PD.ROW_H1, fs = 14, col = col,
            text = format(L["自行钓取：%s"], PD.JoinTop(names, PD.REC_LIST_TOP, "、")),
            nameColor = {0.42, 0.84, 0.95},
            lines = { { table.concat(PD.UniqList(names), "、"), 0.7, 0.7, 0.7 } },
            right = canFold and (open and L["收起钓鱼区"] or L["展开钓鱼区"]) or nil,
            rightColor = canFold and C_GREY or nil,
            act = canFold and function()
                if PD.fishAreaOpen[akey] then PD.fishAreaOpen[akey] = nil else PD.fishAreaOpen[akey] = true end
                PD.RequestRender()
            end or nil,
        }
    end
    if open then
        for _, area in ipairs(combined) do
            local selected = area
            local mapID = areaMapIDOf(selected)
            local zid = selected.areaID or selected.zoneID
            local detail = PD.FishingAreaDetail(selected, zid and notes[zid] or nil)
            rows[#rows + 1] = {
                kind = "row", h = detail ~= "" and PD.ROW_H or PD.ROW_H1, fs = 14, col = col,
                text = format(L["钓鱼区域：%s"], PD.FishingAreaName(selected)), sub = detail,
                right = mapID and L["点击地图"] or nil,
                lines = {{PD.FishingAreaName(selected)}, {detail, 0.7, 0.7, 0.7},
                    {L["钓鱼加成包含鱼竿、鱼饵和装备；达到不脱钩技能更稳定。"], 0.7, 0.7, 0.7}},
                act = mapID and function() PD.ShowFishingArea(selected) end or nil,
            }
        end
    end
end

function PD.OnItemData()
    if not (PD.built and pageVisible(PD.page)) then return end
    if not PD.__itemNamePending then return end
    if PD.__nameRepaint then return end
    PD.__nameRepaint = true
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.25, function()
            PD.__nameRepaint = nil
            if PD.__itemNamePending and pageVisible(PD.page) then
                PD.__itemNamePending = nil
                PD.RequestRender()
            end
        end)
    end
end

function PD.RowsFishingLevelRoute(rows, curLv)
    local ds = getDS()
    local guide = ds and ds.FishingGuide and ds.FishingGuide()
    local steps = guide and guide.fishingSteps
    if not steps or #steps == 0 then return false end
    PushHead(rows, L["钓鱼升级路线（优先推荐水域）"])
    PushText(rows, L["成功钓获鱼类可提升技能；技能越高，通常需要更多次成功钓获。"], 11, C_GREY)
    PushText(rows, L["推荐按鱼类与技能选择水域；可留在低级水域练满，无需到点强制换区。"], 11, C_GREY)
    PushText(rows, L["钓鱼加成包含鱼竿、鱼饵和装备；达到不脱钩技能更稳定。"], 11, C_GREY)
    PushGap(rows)
    for index, step in ipairs(steps) do
        local lo, hi = step.from or step[1], step.to or step[2]
        local active = curLv and curLv >= lo and (curLv < hi or (index == #steps and curLv == hi))
        local fish = {}
        for _, id in ipairs(step.fishIDs or {}) do
            fish[#fish + 1] = PD.ItemName(id)
        end
        rows[#rows + 1] = {
            kind = "row", h = PD.ROW_H, text = format(L["%d – %d"], lo, hi),
            sub = #fish > 0 and PD.JoinTop(fish, PD.REC_LIST_TOP, "、") or nil,
            nameColor = active and {0.4, 0.9, 0.45} or nil,
            right = active and L["◆ 推荐当前就练这一档"] or nil,
            lines = #fish > 0 and { { table.concat(PD.UniqList(fish), "、"), 0.7, 0.7, 0.7 } } or nil,
        }
        if step.note then PushText(rows, L[step.note] or step.note, 11, C_GREY) end
        PD.RowsFishAreas(rows, nil, step.areas)
        PushGap(rows, 4)
    end
    return true
end

function PD.RowsGatherRoute(rows)
    local slug = PD.cur
    local _learned = PD.ProfLearned()
    local curLv = _learned and _learned[slug] and _learned[slug].cur or nil
    if PD.GatherMode(slug) == "smelt" then
        PD.RowsLeveling(rows)
        return
    end
    if slug == "fishing" then
        PD.RowsFishingLevelRoute(rows, curLv)
        return
    end
end

local GC_SKIN_SKILL = { [1] = { 1, 9 }, [11] = { 10, 100 }, [21] = { 105, 150 }, [31] = { 155, 200 }, [41] = { 205, 250 }, [51] = { 255, 300 } }

local function GCPlaceList(zones)
    local ds = getDS()
    local out = {}
    for _, z in ipairs(zones or {}) do
        local aid = z.areaID or z[1]
        local zm = aid and ds and ds.Zone and ds.Zone(aid)
        local lv = (zm and zm.minLevel and zm.maxLevel) and format("%d-%d", zm.minLevel, zm.maxLevel) or nil
        out[#out + 1] = {
            zone = aid,
            name = (aid and ds and ds.ZoneName and ds.ZoneName(aid)) or format("#%s", tostring(aid)),
            lv = lv,
        }
    end
    return out
end

local function GCItemName(id)
    if not id then return format(L["物品 #%d"], 0) end
    local nm = PD.ItemName(id)
    if type(nm) ~= "string" or nm == "" then nm = format(L["物品 #%d"], id) end
    return nm
end

function PD.GatherCards(rows)
    local slug = PD.cur
    local ds = getDS()
    local g = ds and ds.GatheringGuide and ds.GatheringGuide(slug)
    local bands = g and g.bands
    if not bands or #bands == 0 then return {} end
    local out = {}
    for i, b in ipairs(bands) do
        local ids = b.itemIDs or {}
        local zones = b.zones or {}
        local lvText
        if slug == "skinning" and (b.mobLevelMin or b.mobLevelMax) then
            lvText = format(L["等级 %s - %s"], tostring(b.mobLevelMin or 1), tostring(b.mobLevelMax or "?"))
        else
            lvText = format(L["等级 %d"], b.minSkill or 0)
        end
        local subs = {}
        if ids[2] then subs[1] = ids[2] end
        if ids[3] then subs[2] = ids[3] end
        out[#out + 1] = {
            key = "g" .. i,
            main = ids[1],
            subs = subs,
            name = GCItemName(ids[1]),
            lvText = lvText,
            places = GCPlaceList(zones),
            fold = (slug == "herbalism") and true or nil,
        }
    end
    return out
end

function PD.GatherRouteCards(rows)
    local slug = PD.cur
    if PD.GatherMode(slug) == "smelt" or slug == "fishing" then return false end
    local ds = getDS()
    local g = ds and ds.GatheringGuide and ds.GatheringGuide(slug)
    local bands = g and g.bands
    if not bands or #bands == 0 then return false end
    local _learned = PD.ProfLearned()
    local curLv = _learned and _learned[slug] and _learned[slug].cur or nil
    local idSkill = {}
    if slug ~= "skinning" then
        for _, b in ipairs(bands) do
            for _, id in ipairs(b.itemIDs or {}) do
                local s = b.minSkill
                if s and (not idSkill[id] or s < idSkill[id]) then idSkill[id] = s end
            end
        end
    end
    local routeBands = bands
    if slug == "herbalism" or slug == "mining" then
        local GC_HERB_GRP = { { 1, 50 }, { 50, 100 }, { 100, 150 }, { 150, 205 }, { 205, 230 }, { 230, 270 }, { 270, 300 } }
        local GC_MINE_GRP = { { 1, 65 }, { 65, 125 }, { 125, 175 }, { 175, 245 }, { 245, 300 } }
        local grp = (slug == "herbalism") and GC_HERB_GRP or GC_MINE_GRP
        local function grpOf(s)
            local cur = grp[1]
            for _, rg in ipairs(grp) do
                if rg[1] <= s then cur = rg else break end
            end
            return cur
        end
        local merged = {}
        for _, b in ipairs(bands) do
            local rg = grpOf(b.minSkill or 1)
            local last = merged[#merged]
            if last and last._grp == rg then
                local seenId = {}
                for _, id in ipairs(last.itemIDs) do seenId[id] = true end
                for _, id in ipairs(b.itemIDs or {}) do
                    if not seenId[id] then
                        seenId[id] = true
                        last.itemIDs[#last.itemIDs + 1] = id
                    end
                end
                local zcnt = {}
                for _, z in ipairs(last.zones) do
                    local aid = z.areaID or z[1]
                    if aid then zcnt[aid] = math.max(zcnt[aid] or 0, z.count or z[2] or 0) end
                end
                for _, z in ipairs(b.zones or {}) do
                    local aid = z.areaID or z[1]
                    if aid then zcnt[aid] = math.max(zcnt[aid] or 0, z.count or z[2] or 0) end
                end
                local zl = {}
                for aid, cnt in pairs(zcnt) do zl[#zl + 1] = { areaID = aid, count = cnt } end
                table.sort(zl, function(a, b2)
                    if a.count ~= b2.count then return a.count > b2.count end
                    return a.areaID < b2.areaID
                end)
                for k = #zl, 7, -1 do zl[k] = nil end
                last.zones = zl
            else
                local ids = {}
                for k, id in ipairs(b.itemIDs or {}) do ids[k] = id end
                local zs = {}
                for k, z in ipairs(b.zones or {}) do zs[k] = z end
                merged[#merged + 1] = {
                    minSkill = rg[1],
                    maxSkill = rg[2],
                    itemIDs = ids,
                    zones = zs,
                    _grp = rg,
                }
            end
        end
        routeBands = merged
    end
    local out = {}
    for bi, b in ipairs(routeBands) do
        local lo, hi
        if slug == "skinning" then
            local rng = GC_SKIN_SKILL[b.mobLevelMin or 1]
            lo = b.minSkill or (rng and rng[1]) or 1
            hi = b.maxSkill or (rng and rng[2]) or 300
        else
            lo = b.minSkill or 1
            hi = b.maxSkill
            if not hi then
                local nxt = routeBands[bi + 1] and routeBands[bi + 1].minSkill
                hi = nxt and (nxt - 1) or 300
                if hi < lo then hi = lo end
            end
        end
        local ids = b.itemIDs or {}
        local active = curLv and curLv >= lo and curLv <= hi
        local icons, dims = {}, {}
        for k = 1, math.min(#ids, 4) do
            local id = ids[k]
            icons[k] = id
            local need = idSkill[id]
            if curLv and need and curLv < need then dims[k] = true end
        end
        out[#out + 1] = {
            kind = "route",
            key = "r" .. bi,
            name = (hi > lo) and format(L["%d - %d"], lo, hi) or tostring(lo),
            icons = icons,
            dims = dims,
            places = GCPlaceList(b.zones),
            active = active or nil,
        }
    end
    return out
end

local function ClipFixedSteps(steps, target)
    if not target or target >= 300 then
        return steps, false
    end
    local out, clipped = {}, false
    for _, st in ipairs(steps or {}) do
        local a, b = st[1], st[2]
        if a > target then break end
        local nb, nq = math.min(b, target), st[4] or 0
        local isClip = b > target
        if isClip then
            nq = math.max(1, math.ceil(nq * (target - a) / (b - a) - 1e-9))
            clipped = true
        end
        local cp = {}
        for k, v in pairs(st) do cp[k] = v end
        cp[2], cp[4], cp._clip = nb, st.checkpoint and 0 or nq, isClip or nil
        out[#out + 1] = cp
    end
    return out, clipped
end

function PD.FixedActivityList(slug, target)
    return {}
end

function PD.FixedActivitySummary(summary, slug, target, current)
    return summary
end

function PD.PushFixedActivitiesThrough(rows, activities, nextIndex, beforeSkill, current)
    return nextIndex or 1
end

local function FixedShopData(target)
    local ra = getRA()
    if ra and ra.FixedPlan then
        local learned = PD.ProfLearned and PD.ProfLearned() or {}
        local opts = PD.BuildLvOpts(PD.cur, learned[PD.cur] and learned[PD.cur].cur)
        opts.target = target
        local summary = ra.FixedPlan(PD.cur, opts)
        if summary then return summary end
    end
    return { mode = "fixed", target = target, mats = {}, steps = {}, priced = false }
end

local function CountUnpriced(sum)
    local n = 0
    for _, e in ipairs(sum.mats or {}) do if e.unpriced then n = n + 1 end end
    return n
end

function PD.MaterialKindCount(entries)
    local seen,count={},0
    for _,entry in ipairs(entries or {}) do
        local id=entry.id or entry[1]
        if id and not seen[id] then seen[id]=true;count=count+1 end
    end
    return count
end

function PD.MarketLineText(sec, days)
    local src = PD.AHSourceName() or AH_NATIVE
    if days then
        if (tonumber(days) or 0) <= 0 then return format(L["行情 %s · 今天"], src) end
        return format(L["行情 %s · %d 天前"], src, days)
    end
    if not sec then return format(L["行情 %s"], src) end
    if sec < 60 then return format(L["行情 %s · 刚刚"], src) end
    if sec < 90 * 60 then
        return format(L["行情 %s · %d 分钟前"], src, math.max(1, math.floor(sec / 60 + 0.5)))
    end
    if sec < 48 * 3600 then
        return format(L["行情 %s · %d 小时前"], src, math.max(1, math.floor(sec / 3600 + 0.5)))
    end
    return format(L["行情 %s · %d 天前"], src, math.floor(sec / 86400 + 0.5))
end

function PD.PlanStatusParts(plan)
    if not plan then return L["尚未计算升级路线，点击「开始计算」生成。"] end
    if plan.manualActivityPending then return L["先完成指南中的手动步骤，再按当前技能重新查看路线。"] end
    if plan.bagInventoryUnknown then return L["背包材料读取失败，请稍后重新计算。"] end
    local hasProgress=PD.PlanHasSteps(plan) or (tonumber(plan.plannedTo) or 0)>(tonumber(plan.start) or 1)
    if plan.referenceOnly then return L["固定攻略参考；逐配方资料待补全。"] end
    if plan.diagnosticPolicyChanged then return L["路线规则已更新，请重新计算。"] end
    if plan.learningBlockReason=="learningPolicyChanged" then return L["学习资料已更新，请重新计算；执行记录与进度已保留。"] end
    if PD.PlanLearningBlocked(plan) then
        if hasProgress then return format(L["%d后续资料缺失，暂时无路线"],plan.plannedTo or plan.start or 1) end
        return L["学习资料不足，当前无法到达目标。"]
    end
    if plan.feasible==false or plan.partial and not plan.targetReached then
        local blockers=plan.blockingDiagnostics
        local diagnostics=blockers or plan.diagnostics or {}
        for _,diagnostic in ipairs(diagnostics) do
            if diagnostic.code=="auctionSupplyLimited" and not plan.targetReached then
                local message=format(L["当前拍卖行材料不足以升到%d级。"],plan.target or PD.LV_DEF)
                if hasProgress then return format(L["已计算至%d"],plan.plannedTo or plan.start or 1),message end
                return message
            end
        end
        local eco = getEco()
        for _,diagnostic in ipairs(diagnostics) do
            if (diagnostic.code=="auctionSupplyLimited" or diagnostic.code=="materialUnavailable")
                and eco and eco.DiagnosticText then
                return eco.DiagnosticText(diagnostic)
            end
        end
    end
    if plan.status=="recalculate_required" then
        local eco = getEco()
        for _,diagnostic in ipairs(plan.diagnostics or {}) do
            if diagnostic.code=="historyUnreadable" then
                local xp=getExec()
                return xp and xp.GetActive and xp.GetActive(plan.slug or PD.cur) and L["执行计划缺失或无法读取；请结束追踪后重新计算。"]
                    or L["已保存路线无法读取，请重新计算。"]
            end
            local scanText=PD.ReplicateScanMessage(diagnostic.code)
            if scanText then return scanText end
            if (diagnostic.code=="learningPolicyChanged" or diagnostic.code=="secondaryDisabled") and eco and eco.DiagnosticText then
                return eco.DiagnosticText(diagnostic)
            end
        end
    end
    local search = plan.searchState
    if search and search.running then return L["后台优化中"] end
    if plan.bagInventoryChanged then return L["背包材料已变化，重新计算可更新路线。"] end
    if plan.staleReason=="procurement-policy" then return L["采购规则已更新，请重新计算路线。"] end
    if plan.staleReason=="supply" then return PD.PlanCacheText(plan) end
    if plan.stale then return L["已保存路线；数据或设置已变化，点击重新计算更新。"] end
    if PD.PlanNoUpgradeNeeded(plan) then
        return format(L["已达到目标等级 %d，无需继续升级。"],plan.target or PD.LV_DEF)
    end
    if plan.scheme == "fishing" and not plan.partial and plan.status == "complete" then return L["纯钓鱼路线已生成"] end
    if plan.inputModelOptimal and plan.catalogueCoverageComplete == false then return L["已知输入模型内最优；配方覆盖未确认"] end
    if plan.optimal and plan.supplyComplete ~= false then return L["已按当前价格找到最优路线"] end
    if plan.partial then
        return format(L["已计算至%d"], plan.plannedTo or plan.start or 1), L["后续路线待补全"]
    end
    if plan.pricePending and PD.PlanHasSteps(plan) then return L["路线已生成；请打开拍卖行完成一次完整扫描后更新材料价格。"] end
    if plan.feasible == false and PD.PlanHasSteps(plan) then
        return L["可先完成已计算步骤；后续路线待补全"]
    end
    if plan.targetReached and plan.learningComplete == false then
        return L["路线已生成；部分配方学习条件待核实。"]
    end
    if plan.status=="complete" and plan.targetReached and not plan.optimal then
        if (plan.expanded or 0)==0 then return L["路线已生成，尚未进行降本搜索。"] end
        return L["路线已生成，成本尚未证明最优。"]
    end
    if plan.restoring and plan.status == "searching" then
        return L["正在恢复已保存路线…"]
    end
    local status = {
        searching = L["后台优化中"], paused = L["优化已停止"],
        stopped = L["优化已停止"], infeasible = L["当前限制下没有可行路线"],
        incomplete = L["资料或价格不完整"], complete = L["当前找到的最低支出"],
        error = L["计算发生错误，请重新计算。"], interrupted = L["优化已中断；执行计划已保存，可重新计算。"],
        selection_required = L["请选择搭配的主专业"],
        recalculate_required = L["搭配专业已更改，点击重新计算应用。"],
        not_calculated = L["尚未计算升级路线，点击「开始计算」生成。"],
    }
    return status[plan.status] or L["尚未计算升级路线，点击「开始计算」生成。"]
end

function PD.PlanStatusText(plan)
    local a, b = PD.PlanStatusParts(plan)
    if b then return a .. " " .. b end
    return a
end

function PD.PlanProgressText(plan)
    plan = plan and (plan.searchState or plan)
    if plan and not plan.running and plan.status ~= "searching" then return nil end
    if plan and plan.restoring then return L["正在恢复已保存路线…"] end
    return L["正在计算升级路线…"]
end

function PD.PlanCacheText(plan)
    if plan and plan.bagInventoryUnknown then return L["背包材料读取失败，请稍后重新计算。"] end
    if plan and plan.bagInventoryChanged then return L["背包材料已变化，重新计算可更新路线。"] end
    if plan and plan.diagnosticPolicyChanged then return L["路线规则已更新，请重新计算。"] end
    if plan and plan.staleReason=="procurement-policy" then return L["采购规则已更新，请重新计算路线。"] end
    if plan and plan.staleReason=="supply" then
        if not PD.RouteSupplyNeedsRescan(plan) then return L["拍卖行库存已更新，点击重新计算即可使用。"] end
        local bridge=getBridge()
        if bridge and bridge.FullScanSnapshotStatus then
            local warning=PD.ReplicateScanWarning()
            if warning then return warning end
            return L["部分物品库存未知"]
        end
        return L["请打开拍卖行完成一次完整扫描，再重新计算路线。"]
    end
    if plan and plan.staleReason=="prices" then return L["拍卖行行情已更新，点击重新计算即可使用。"] end
    if plan and plan.stale then return L["路线输入已更新，点击重新计算。"] end
end

function PD.AuctionSupplyUnverified(entry)
    local count=tonumber(entry.availableCount)
    local source=entry.supplySource
    return count==nil or count~=count or count<0 or count==math.huge or count~=math.floor(count)
        or entry.supplyObserved==false or entry.supplyComplete==false
        or entry.supplyStatus~=nil and entry.supplyStatus~="verified"
        or source=="auctionator-update" or source=="auctionator-history" or source=="auctionator-daily-maximum"
end

function PD.PlanSupplyParts(plan)
    if plan and plan.considerAuctionSupply==false then return end
    if plan and plan.staleReason=="supply" then return PD.PlanCacheText(plan) end
    local shortages=plan and plan.auctionSupplyShortages
    if shortages and #shortages>0 then
        local d=shortages[1]
        local eco = getEco()
        local detail=eco and eco.DiagnosticText and eco.DiagnosticText(d)
        return format(L["有 %d 种物品在扫描记录中数量不够；请打开拍卖行完成一次完整扫描后重新计算，并检查购物清单。"],#shortages),detail
    end
    local names, seen, count = {}, {}, 0
    for _, list in ipairs({plan and plan.mats or {}, plan and plan.formulas or {}}) do
        for _, entry in ipairs(list) do
            local id = tonumber(entry.id or entry[1])
            local source=PD.PurchaseSourceKind(entry)
            local auction = source == "ah" or source == "auction"
            if auction and not entry.known and id and not seen[id]
                and PD.AuctionSupplyUnverified(entry) then
                seen[id] = true; count = count + 1
                if #names < 3 then
                    local name, loaded = PD.ItemName(id)
                    if not name or name == "" or loaded == false then name = "#" .. tostring(id) end
                    names[#names + 1] = name
                end
            end
        end
    end
    local unknown=math.max(plan and tonumber(plan.auctionSupplyUnknown) or 0,count)
    if unknown<=0 then return nil end
    local head = format(L["有 %d 种物品需要更新在售数量；请打开拍卖行完成一次完整扫描，再重新计算路线。"], unknown)
    local detail
    if count > #names then
        detail = format(L["需要更新：%s，另有 %d 种（详见购物清单）。"], table.concat(names, " / "), count - #names)
    elseif #names > 0 then
        detail = format(L["需要更新：%s。"], table.concat(names, " / "))
    end
    return head, detail
end

function PD.PlanSupplyText(plan)
    local head, detail = PD.PlanSupplyParts(plan)
    if not head then return nil end
    if detail then return head .. " " .. detail end
    return head
end

function PD.AuctionSupplyText(entry)
    if entry.considerAuctionSupply==false then return end
    local source = PD.PurchaseSourceKind(entry)
    if source ~= "ah" and source ~= "auction" then return end
    if PD.AuctionSupplyUnverified(entry) then
        return L["请打开拍卖行完成一次完整扫描，再重新计算路线。"]
    end
    local available = tonumber(entry.availableCount)
    if available then
        local need = entry.supplyRequired or entry.count or entry.need or entry[2] or 0
        if available < need then
            return format(L["扫描记录有 %d 件，需要 %d 件；请打开拍卖行完成一次完整扫描后重新计算。"], available, need)
        end
        return format(L["拍卖行数量快照：%d 件；本路线购买 %d 件。"], available, need)
    end
    if entry.supplyObserved ~= true or not available then
        return L["请打开拍卖行完成一次完整扫描，再重新计算路线。"]
    end
end

function PD.AuctionObservationText(observedAt)
    local stamp = tonumber(observedAt)
    if not stamp or stamp ~= stamp or stamp < 1000000000 or stamp == math.huge then
        return L["请扫描拍卖行"]
    end
    if type(date) == "function" then
        local ok, value = pcall(date, "%Y-%m-%d %H:%M", stamp)
        if ok and type(value) == "string" then return value end
    end
    return tostring(math.floor(stamp))
end

function PD.AuctionSupplyLines(entry)
    if entry.considerAuctionSupply==false then return {} end
    local source = PD.PurchaseSourceKind(entry)
    local auction = source == "ah" or source == "auction"
    local lines,seen = {},{}
    local function add(text, warn)
        if seen[text] then return end
        seen[text]=true
        lines[#lines + 1] = {text, warn and 0.95 or 0.7, warn and 0.75 or 0.7, warn and 0.4 or 0.7}
    end
    if auction then
        local text = PD.AuctionSupplyText(entry)
        if text then add(text) end
        if tonumber(entry.availableCount) then
            add(format(L["数量观测：%s"], PD.AuctionObservationText(entry.supplyObservedAt)))
            if entry.supplyMethod=="native-replicate-scan" and entry.supplyOwnerExcluded==true then
                add(L["数量来源：自建拍卖行完整扫描（已排除本人拍卖）"])
            elseif entry.supplySource == "client-auction-results" then
                add(L["数量来源：自建拍卖行完整扫描"])
            else
                add(L["请打开拍卖行点击「扫描行情」，再重新计算路线。"])
            end
            if entry.supplyComplete == true then
                add(L["扫描范围：完整结果"])
            elseif entry.supplyComplete == false then
                add(L["扫描范围：部分结果，仅代表已读取数量"])
            else
                add(L["请打开拍卖行点击「扫描行情」，再重新计算路线。"])
            end
            if entry.supplyOwnerExcluded==true then add(L["已排除本人拍卖"]) end
            local stamp = tonumber(entry.supplyObservedAt)
            local now = type(time) == "function" and time() or nil
            if stamp and now and now - stamp > PD.SNAP_STALE_SEC then
                add(L["请打开拍卖行完成一次完整扫描，再重新计算路线。"], true)
            end
            add(L["最近观测数量不保证当前仍在售，也不保证全部可按最低价格购买。"])
            if type(entry.supplyObservedPrice) == "number" then
                local ra = raMod()
                add(format(L["数量观测时加权平均单价：%s"], ra and ra.MoneyStr and ra.MoneyStr(entry.supplyObservedPrice, "copper") or tostring(entry.supplyObservedPrice)))
            end
        elseif entry.supplyObserved ~= true or tonumber(entry.availableCount)==nil then
            add(L["请打开拍卖行完成一次完整扫描，再重新计算路线。"], true)
        end
        local history = tonumber(entry.supplyHistoryQuantity)
        if history and history >= 0 then
            add(format(L["当日最高数量：%d（仅供参考，不限制路线）"], history))
            add(format(L["历史数量日期：%s"], PD.AuctionObservationText(entry.supplyHistoryObservedAt)))
        end
    end
    if auction or type(entry.ahPrice) == "number" then
        add(format(L["拍卖行价格观测：%s"], PD.AuctionObservationText(entry.priceObservedAt)))
    end
    return lines
end

function PD.PlanHasSteps(plan)
    return plan and type(plan.steps) == "table" and #plan.steps > 0 or false
end

function PD.PlanNoUpgradeNeeded(plan)
    return plan and plan.status=="complete" and plan.targetReached==true and not PD.PlanHasSteps(plan)
        and (plan.alreadyAtTarget or type(plan.start)=="number" and type(plan.target)=="number" and plan.start>=plan.target)
        or false
end

function PD.CopyRecoverySummary(src)
    local s = PD.lvSummary
    if not s or not src then return end
    s.recoveryTotal = src.recoveryTotal
    s.netTotal = src.netTotal
    s.recoveryMissing = src.recoveryMissing
    s.recoveryOptimized = src.recoveryOptimized
    s.recoveryAssumesAllSold = src.recoveryAssumesAllSold
    s.recoveryEstimated = src.recoveryEstimated
    s.recoveryFeePercent = src.recoverySnapshot and src.recoverySnapshot.feePercent or nil
    s.saleOutputs = src.saleOutputs
    s.purchaseTotal = src.purchaseTotal or src.total
end

function PD.RecoverySummaryText(src)
    if not src then return nil end
    local rec = src.recoveryTotal
    if type(rec) ~= "number" then return nil end
    local fee = src.recoverySnapshot and src.recoverySnapshot.feePercent
    local net = src.netTotal or ((src.purchaseTotal or src.total or 0) - rec)
    local text = format(L["预计回血 %s · 净成本 %s"], PD.RecoveryMoney(rec), PD.RecoveryMoney(net))
    if fee then text = text .. format(L["（已扣 %d%% 手续费）"], fee) end
    return text
end

function PD.StepRecoveryText(st)
    if type(st) ~= "table" then return nil end
    local rec = st.recoveryTotal
    if type(rec) ~= "number" or rec <= 0 then return nil end
    local net = st.netTotal or ((st.attributedCost or 0) - rec)
    return format(L["本步回血 %s · 净 %s"], PD.RecoveryMoney(rec), PD.RecoveryMoney(net))
end

function PD.StepCostLines(st, showRecovery)
    if type(st) ~= "table" then return nil end
    local lines = {}
    if type(st.productionCost) == "number" then
        lines[#lines + 1] = { format(L["实际制作成本：%s"], PD.RecoveryMoney(st.productionCost)), 0.75, 0.75, 0.75 }
    end
    if (st.transferredCost or 0) > 0 then
        lines[#lines + 1] = { format(L["转入下游成本：%s"], PD.RecoveryMoney(st.transferredCost)), 0.75, 0.75, 0.75 }
    end
    if type(st.attributedCost) == "number" then
        lines[#lines + 1] = { format(L["最终归属成本：%s"], PD.RecoveryMoney(st.attributedCost)), 0.85, 0.85, 0.85 }
    end
    if showRecovery then
        if (st.recoveryTotal or 0) > 0 then
            lines[#lines + 1] = { format(L["自身剩余产物预计回血：%s"], PD.RecoveryMoney(st.recoveryTotal)), 0.55, 0.85, 0.6 }
        end
        if (st.transferredCost or 0) > 0 then
            lines[#lines + 1] = { L["已投入下游的中间产物不重复计算销售收入。"], 0.7, 0.7, 0.7 }
        end
        if type(st.saleCount) == "number" and st.saleCount > 0 then
            lines[#lines + 1] = { format(L["最终可出售 %d 件：制材自然余量 %d；额外升级产物 %d。"],
                st.saleCount, st.naturalRemainder or 0, st.levelingRemainder or 0), 0.75, 0.75, 0.75 }
        end
        local outs = st.recoveryOutputs
        if type(outs) == "table" then
            for _, o in ipairs(outs) do
                local n = tonumber(o.count) or 0
                if n > 0 then
                    local channel = o.missing and L["售价缺失，未计回血"]
                        or (o.source == "ah" and L["推荐拍卖（扣手续费）"] or L["推荐卖给 NPC"])
                    lines[#lines + 1] = { format(L["%s ×%d · %s · 净单价 %s · 预计回血 %s"],
                        tostring(PD.ItemName(o.id) or ("#" .. tostring(o.id))), n, channel,
                        o.missing and L["请核对价格"] or PD.RecoveryMoney(o.unit or 0),
                        o.missing and L["请核对价格"] or PD.RecoveryMoney(o.revenue or 0)), 0.7, 0.7, 0.7 }
                end
            end
        end
    end
    if #lines == 0 then return nil end
    return lines
end

function PD.PlanCostText(plan)
    local ra = raMod()
    if plan.referenceOnly then
        if not plan.referenceShopping then return L["配方资料待补全"] end
        if not plan.referenceQuoted then return L["请扫描拍卖行"] end
        return L["材料参考价"].." "..(plan.referenceCostComplete and "" or "≥")..(ra and ra.MoneyStr and ra.MoneyStr(plan.matTotal or 0,"copper") or tostring(plan.matTotal or 0))
    end
    if PD.PlanLearningBlocked(plan) and (plan.total or 0)==0 then return L["路线尚未完整，费用待确认"] end
    if plan.completeCost==false and (plan.total or 0)==0 then return L["请扫描拍卖行"] end
    local floor = (plan.completeCost==false) or ((plan.np or 0) > 0)
    return (floor and "≥" or "")..(ra and ra.MoneyStr and ra.MoneyStr(plan.total or 0,"copper") or tostring(plan.total or 0))
end

function PD.CopyPlanSummary(plan)
    if not plan or (plan.planVersion ~= 2 and not plan.referenceOnly and not plan.manualActivityPending)
        or (plan.slug and plan.slug ~= PD.cur) then return end
    local s = PD.lvSummary or {}
    for _, key in ipairs({"planVersion", "status", "optimal", "feasible", "completeCost", "costComplete", "learningComplete",
                           "revision", "partial", "plannedTo", "targetReached", "alreadyAtTarget", "start", "target",
                           "expanded", "improvements", "initialTotal", "savings", "searchComplete", "budgetLimited",
                           "inputModelOptimal", "catalogueCoverageComplete", "quoteComplete", "searchTermination", "searchState",
                           "costSearchPerformed", "costSearchStatus", "routeRiskMode", "reserveMode", "safeTotal", "safeNetTotal", "safePrepTotal", "auctionRecoveryEnabled", "priorityTotal", "useBagMaterials", "bagInventoryChanged", "bagInventoryUnknown",
                           "recoveryBudgetCopper", "recoveryBudgetStatus", "recoveryBudgetFallback", "recoveryBudgetMinCopper", "recoveryBudgetShortfallCopper", "recoveryBudgetUnconstrainedGrossCopper", "recoveryBudgetUnconstrainedNetCopper",
                           "bagInventory", "bagInventoryStamp", "bagInventoryFingerprint", "bagInventoryVersion", "bagMaterialQuotes", "seedInventory", "seedAllocations",
                           "stale", "staleReason", "cached", "restoring", "settingsChanged", "referencePrices", "pricePending", "referenceRoute",
                           "considerAuctionSupply", "allowBindOnPickupFormulas", "allowCurrencyFormulas", "auctionSupplyUnknown", "auctionSupplyObserved", "supplyComplete", "auctionSupplyShortages", "purchaseVerified", "auctionDepthRevision", "auctionDepthComplete", "auctionDepthInputs", "auctionDepthFallbackItems", "vendorDiscountSig", "pricingPolicyStale",
                           "formulasTotal", "formulaTotal", "formulaComplete", "formulaBlocked", "procurementPolicyVersion",
                           "learningGaps","learningCoverageComplete","learningBlocked","learningBlockReason",
                           "blockingLearningGaps","blockingDiagnostics","diagnostics",
                           "failureDiagnosticVersion","diagnosticPolicyChanged",
                           "referenceOnly","referenceShopping","referenceQuoted","referenceCostComplete","matTotal",
                           "manualActivityPending","manualActivities"}) do s[key] = plan[key] end
    s.ahOK = true
    s.priced = plan.referenceOnly and plan.referenceQuoted or plan.total ~= nil and plan.feasible ~= false
    PD.lvSummary = s
end

function PD.StepRecipe(st)
    if st.recipe then
        local live = {}
        for key, value in pairs(st.recipe) do live[key] = value end
        live.makes = live.item
        return live
    end
    local slug = st.profession or PD.cur
    local ds = getDS()
    local rec = st[3] and ds and ds.Recipe and ds.Recipe(st[3])
    if rec then
        local resolved = PD.RecipeData(rec, rec.outputKind == "enchant" and "enchants" or "rows", slug)
        resolved.makes = resolved.item
        return resolved
    end
end
function PD.StepIsMaterial(st)
    local tags = st.tags or {}
    local leveling = tags.leveling or st.role == "level" or st.role == "both"
    local material = tags.material or st.role == "material" or st.role == "both"
    if not leveling and not material then material = st.reason == "material" end
    return material and true or false
end
function PD.StepRole(st)
    if st.kind == "essence_conversion" or st.kind == "conversion" then return L["精华转换"] end
    if st.kind == "specialization_quest" then return L["专精任务"] end
    if st.checkpoint or st[3] == 0 then return L["实地采矿"] end
    local tags = st.tags or {}
    local leveling = tags.leveling or st.role == "level" or st.role == "both"
    local material = PD.StepIsMaterial(st)
    if not leveling and not material then leveling = true end
    if leveling and material then return L["升级&中间产物"] end
    return material and L["中间产物"] or L["升级"]
end

function PD.StepRange(st)
    if not st then return "" end
    if st.displaySkill ~= nil then
        return tostring(math.floor(tonumber(st.displaySkill) + 0.5))
    end
    local current = tonumber(st[1])
    local target = tonumber(st.goalSkill) or tonumber(st[2])
    if current == nil or target == nil then
        return format(L["%s – %s"], tostring(st[1]), tostring(st[2]))
    end
    if current == target then return tostring(math.floor(current + 0.5)) end
    return format(L["%d – %d"], math.floor(current + 0.5), math.floor(target + 0.5))
end

function PD.PurchaseSource(entry)
    local source=PD.PurchaseSourceKind(entry)
    if source=="acquire" then return entry.acquisitionKind=="currency" and L["通货兑换"] or L["获取图纸"] end
    if source == "vendor" or source == "npc" then return L["NPC购买"] end
    if source == "ah" or source == "auction" then return L["拍卖行"] end
    if source == "mixed" then return L["商人"].." / "..L["拍卖行"] end
    return L["尚无购买来源"]
end
function PD.PurchasePriceHint(entry)
    if entry.reference then return L["参考报价（实际报价可能因声望而异；客户端实测优先）"] end
end
function PD.StepName(st)
    if st.kind == "essence_conversion" or st.kind == "conversion" then
        local c=st.conversion or {}
        return format(L["转换：%s → %s"], PD.ItemName(c.inputItemID or st.sourceItem) or "?", PD.ItemName(c.outputItemID or st.targetItem or st.item) or "?")
    end
    if st.kind == "specialization_quest" then return L["专精任务"] end
    if st.navigationOnly and st.name then return st.name end
    return (st.checkpoint or st[3] == 0) and L["实地采矿"] or SpellName(st[3])
end

function PD.PolicyMode(profession, spell)
    local E = getEco()
    local policies = E and E.GetPolicies and E.GetPolicies(PD.cur, true) or {}
    local pro = policies[profession]
    return type(pro) == "table" and (pro[spell] or pro[tostring(spell)]) or policies[profession .. ":" .. spell]
end

function PD.ChangeRecipePolicy(profession, spell, forceBan, apply)
    local E = getEco()
    if not (E and E.SetPolicy) then return end
    local mode = PD.PolicyMode(profession, spell)
    local nextMode
    if forceBan or mode == nil then nextMode = "ban"
    elseif mode == "ban" then nextMode = nil end
    E.SetPolicy(PD.cur, profession, spell, nextMode, true)
    PD.policyDirty = PD.policyDirty or {}
    PD.policyDirty[PD.cur] = true
    PD.MarkRouteStale(PD.cur, "settings")
end

function PD.FlushPolicies()
    if PD.policyDirty and PD.policyDirty[PD.cur] then
        PD.MarkRouteStale(PD.cur, "settings")
    end
end

function PD.CountBans()
    local E = getEco()
    local n = 0
    if E and E.GetPolicies then
        for key, mode in pairs(E.GetPolicies(PD.cur, true)) do
            local profession,spell
            if type(key)=="string" then profession,spell=key:match("^([^:]+):(%d+)$")
            elseif type(key)=="number" then profession,spell=PD.cur,key end
            if mode == "ban" and profession and spell
                and PD.RecipeExclusionEligible(profession, tonumber(spell)) then n = n + 1 end
        end
    end
    local mdb = ProfDB().matBan
    local m = 0
    if mdb then
        for _ in pairs(mdb[PD.cur] or {}) do m = m + 1 end
    end
    return n, m
end

function PD.RecipeExclusionEligible(profession, spell)
    local E = getEco()
    if not (E and E.FindRecipe and E.SelectLearningRoute) then return true end
    local recipe = E.FindRecipe(profession, spell)
    if not recipe or recipe.clientUnavailable then return false end
    if type(E.StationAllowed) == "function" then
        local okSt, stAllowed = pcall(E.StationAllowed, recipe, nil, profession)
        if okSt and stAllowed == false then return false end
    end
    local view = PD.RecipeLearningView(recipe, false)
    return view and view.allowed == true and view.status ~= "unknown" or false
end

function PD.ExclusionEntries()
    local E = getEco()
    local recipe, material, seen, meta = {}, {}, {}, {}
    local steps = PD.autoSnapshotSlug == PD.cur and PD.autoSnapshot and PD.autoSnapshot.steps or {}
    for _, st in ipairs(steps) do
        if st[3] and st[3] ~= 0 then
            local key = (st.profession or PD.cur) .. ":" .. st[3]
            if PD.StepRole(st) == L["中间产物"] then
                meta[key] = meta[key] or { material = true }
            elseif not meta[key] then
                meta[key] = { reason = st.reason }
            end
        end
    end
    local function add(profession, spell)
        if not spell or spell == 0 then return end
        if not PD.RecipeExclusionEligible(profession,spell) then return end
        local key = profession .. ":" .. spell
        if seen[key] then return end
        seen[key] = true
        local m = meta[key]
        local bucket = (m and m.material) and material or recipe
        bucket[#bucket + 1] = { profession, spell, m and m.reason or nil }
    end
    for _, st in ipairs(steps) do add(st.profession or PD.cur, st[3]) end
    for profession, policies in pairs(E and E.GetPolicies and E.GetPolicies(PD.cur, true) or {}) do
        if type(policies) == "table" then for spell in pairs(policies) do add(profession, tonumber(spell)) end
        elseif type(profession) == "string" then
            local pro, spell = profession:match("^([^:]+):(%d+)$")
            if pro then add(pro, tonumber(spell)) end
        end
    end
    local function sortAll(t)
        table.sort(t, function(a, b) return a[1] == b[1] and a[2] < b[2] or a[1] < b[1] end)
    end
    sortAll(recipe)
    sortAll(material)
    local reg = PD.exReg
    if not reg or reg.slug ~= PD.cur then reg = { slug = PD.cur, map = {} }; PD.exReg = reg end
    for _, e in ipairs(recipe) do
        local key = e[1] .. ":" .. e[2]
        local old = reg.map[key]
        if old then old[3] = e[3] else reg.map[key] = { e[1], e[2], e[3] } end
    end
    local stable = {}
    for _, e in pairs(reg.map) do
        if PD.RecipeExclusionEligible(e[1],e[2]) then stable[#stable + 1] = e end
    end
    return stable, material
end

local function MatBanMap()
    local db = ProfDB()
    db.matBan = db.matBan or {}
    db.matBan[PD.cur] = db.matBan[PD.cur] or {}
    return db.matBan[PD.cur]
end

local function MatRecipesUsing(itemId)
    local out = {}
    local ds = getDS()
    local rr = ds and ds.Recipes and ds.Recipes(PD.cur)
    for spellID, r in pairs((rr and rr.recipes) or {}) do
        if type(r) == "table" and r.availability == "live" then
            for _, m in ipairs(r.reagents or {}) do
                if type(m) == "table" and (m.itemID == itemId or m[1] == itemId) then
                    out[#out + 1] = spellID
                    break
                end
            end
        end
    end
    return out
end

local function SetMatBan(itemId, ban)
    local E = getEco()
    if not (E and E.SetPolicy) then return end
    local map = MatBanMap()
    local spells = MatRecipesUsing(itemId)
    if ban then
        map[itemId] = spells
        for _, spell in ipairs(spells) do E.SetPolicy(PD.cur, PD.cur, spell, "ban", true) end
    else
        map[itemId] = nil
        for _, spell in ipairs(spells) do
            if PD.PolicyMode(PD.cur, spell) == "ban" then
                local still = false
                for _, mspells in pairs(map) do
                    if type(mspells) == "table" then
                        for _, s2 in ipairs(mspells) do
                            if s2 == spell then still = true break end
                        end
                    end
                    if still then break end
                end
                if not still then E.SetPolicy(PD.cur, PD.cur, spell, nil, true) end
            end
        end
    end
    PD.policyDirty = PD.policyDirty or {}
    PD.policyDirty[PD.cur] = true
    PD.MarkRouteStale(PD.cur, "settings")
end

function PD.RowsExclusions(rows)
    local EX_OK = { 0.56, 0.80, 0.42 }
    local EX_WARN = { 0.90, 0.74, 0.36 }
    local EX_BAD = { 0.90, 0.50, 0.50 }
    PD.exSub = PD.exSub or "recipe"
    local isMaterial = PD.exSub == "material"
    PushHead(rows, isMaterial and L["管理排除 · 材料"] or L["管理排除 · 图样"])
    rows[#rows].right = L["左键切换允许或禁止；右键直接禁止"]
    rows[#rows].h = 26
    rows[#rows].noHover = true
    rows[#rows].wpad = 14
    local recipeList, materialList = PD.ExclusionEntries()
    local splan = PD.autoSnapshotSlug == PD.cur and PD.autoSnapshot or nil
    local matCount = (splan and splan.mats) and #splan.mats or #materialList
    local segs = {
        { text = format(L["图样 %d"], #recipeList), on = PD.exSub ~= "material", key = "ex_sub_recipe" },
        { text = format(L["材料 %d"], matCount), on = PD.exSub == "material", key = "ex_sub_material" },
        { text = L["全部恢复"], key = "restore_all" },
    }
    if splan and splan.status == "searching" then
        segs[#segs + 1] = { text = L["停止优化"], key = "stop_search" }
    end
    rows[#rows].segs = segs
    local wait = {}
    local function want(id)
        if not id then return end
        local gi = C_Item and C_Item.GetItemInfo
        if gi and gi(id) then return end
        if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
        wait[#wait + 1] = id
    end
    local cards = {}
    if isMaterial then
        local plan = PD.autoSnapshotSlug == PD.cur and PD.autoSnapshot or nil
        local mats = plan and plan.mats or nil
        if mats then
            for _, e in ipairs(mats) do
                local id, n = e.id or e[1], e.count or e[2] or 0
                want(id)
                local src = PD.PurchaseSource(e)
                local banned = MatBanMap()[id] and true or false
                local tips = { { PD.ItemName(id), 1, 0.82, 0.4 },
                               { format(L["需要：%d"], e.need or n) } }
                if e.unpriced then
                    tips[#tips + 1] = { PD.UnpriceWhy(e, id), 0.95, 0.75, 0.4 }
                else
                    local ra = raMod()
                    tips[#tips + 1] = { format(L["约 %s"], ra and ra.MoneyStr and ra.MoneyStr(e.cost, "copper") or tostring(e.cost or 0)), 1, 0.82, 0 }
                end
                tips[#tips + 1] = { src, 0.7, 0.7, 0.7 }
                tips[#tips + 1] = { L["禁止使用：不用任何需要该材料的配方。"], 0.7, 0.7, 0.7 }
                cards[#cards + 1] = {
                    name = PD.ItemName(id),
                    it = id,
                    src = src .. " · " .. format("×%d", n),
                    modeText = banned and L["禁止"] or L["允许"],
                    color = banned and EX_BAD or EX_OK,
                    tips = tips,
                    act = function(_, button)
                        if button == "RightButton" then
                            if not banned then SetMatBan(id, true) end
                        else
                            SetMatBan(id, not banned)
                        end
                    end,
                }
            end
            if #cards == 0 then
                PushText(rows, L["没有需要准备的材料。"], 14, C_GREY)
            end
        else
            PushText(rows, L["先计算一条路线，再点击路线配方设置排除。"], 14, C_GREY)
        end
        PD.notReady = (#wait > 0) and wait or nil
        if PD.notReady and not PD.sweeping then PD.ScheduleSweep() end
        if #cards > 0 then
            local ch, gap, cols = 44, 6, 3
            local gridRows = math.ceil(#cards / cols)
            rows[#rows + 1] = {
                kind = "exgrid", span = true, noHover = true,
                h = gridRows * ch + (gridRows - 1) * gap,
                cards = cards,
            }
        end
        return
    end
    if #recipeList == 0 then
        PushText(rows, L["先计算一条路线，再点击路线配方设置排除。"], 14, C_GREY)
        return
    end
    local ds = getDS()
    local function recipeInfo(profession, spell)
        if ds and ds.Recipe then
            local rec = ds.Recipe(spell)
            if rec then return rec end
        end
        if ds and ds.Recipes then
            local b = ds.Recipes(profession)
            return b and b.recipes and b.recipes[spell] or nil
        end
        return nil
    end
    local function spellItem(rec)
        if not rec then return nil end
        return rec.outputItemID or rec[2] or rec.makes or rec.item
    end
    local infos = {}
    for _, entry in ipairs(recipeList) do
        local profession, spell = entry[1], entry[2]
        if PD.RecipeExclusionEligible(profession, spell) then
            local rec = recipeInfo(profession, spell)
            local learn = rec and (rec.learnedAt or rec.learn or rec[7]) or nil
            infos[#infos + 1] = { profession = profession, spell = spell, reason = entry[3],
                                  rec = rec, learn = tonumber(learn) }
        end
    end
    table.sort(infos, function(a, b)
        local la, lb = a.learn or 9999, b.learn or 9999
        if la ~= lb then return la < lb end
        return a.profession == b.profession and a.spell < b.spell or a.profession < b.profession
    end)
    for _, info in ipairs(infos) do
        local profession, spell = info.profession, info.spell
        local mode = PD.PolicyMode(profession, spell)
        local rec = info.rec
        local item = spellItem(rec)
        want(item)
        local src, srcDetail
        if profession ~= PD.cur then
            local pro = profEntryOf(profession)
            src = (pro and pro.name or profession) .. " · "
                  .. (info.reason == "secondary" and L["联合升级"] or L["制作材料"])
        elseif rec then
            src, srcDetail = PD.LevelSrc(v2ToCompatRow(rec), profession, rec)
        end
        if rec and rec.clientPending then src, srcDetail = L["客户端数据待读取"], nil end
        local cardTips = { { SpellName(spell), 1, 0.82, 0.4 },
                     { L["完全禁止制作：可用购买或其他配方替代产物。"] },
                     { L["左键切换允许或禁止；右键直接禁止。"], 0.7, 0.7, 0.7 } }
        if srcDetail then cardTips[#cardTips + 1] = { srcDetail, 0.72, 0.72, 0.72 } end
        cards[#cards + 1] = {
            name = SpellName(spell),
            it = item,
            src = src,
            modeText = mode == "ban" and L["禁止"] or L["允许"],
            color = (mode == "ban" and EX_BAD) or EX_OK,
            tips = cardTips,
            act = function(_, button)
                PD.ChangeRecipePolicy(profession, spell, button == "RightButton", false)
            end,
        }
    end
    PD.notReady = (#wait > 0) and wait or nil
    if PD.notReady and not PD.sweeping then PD.ScheduleSweep() end
    local ch, gap, cols = 44, 6, 3
    local gridRows = math.ceil(#cards / cols)
    rows[#rows + 1] = {
        kind = "exgrid", span = true, noHover = true,
        h = gridRows * ch + (gridRows - 1) * gap,
        cards = cards,
    }
end

function PD.RoutePairContext(slug)
    slug=slug or PD.cur
    local E = getEco()
    if not (E and E.RouteContext) then return nil end
    local learned = PD.ProfLearned and PD.ProfLearned() or {}
    local current = learned[slug] and learned[slug].cur
    local opts = {
        start = current,
        allowSecondaryLeveling = PD.Setting("autoSecondaryLeveling",slug),
        secondaryProfession = E.GetRoutePartner and E.GetRoutePartner(slug) or nil,
    }
    return E.RouteContext(slug, opts, E.Professions and E.Professions() or nil)
end

function PD.SpecQuestGoals(slug)
    local G = getGates()
    if not (G and G.SpecializationContext) then return {}, nil end
    local slot = slug or PD.cur
    if not (G.HasSpecializations and G.HasSpecializations(slot)) then return {}, nil end
    local target = (PD.LvTarget and PD.LvTarget()) or 0
    local ok, ctx = pcall(G.SpecializationContext, { profession = slot, target = target })
    if not ok or type(ctx) ~= "table" then return {}, nil end
    local goals = {}
    for _, goal in ipairs(ctx.goals or {}) do
        if type(goal) == "table" then
            if goal.level == nil and type(ctx.level) == "number" then goal.level = ctx.level end
            if ctx.abilities and goal.abilityID and ctx.abilities[goal.abilityID] == true then
                goal.abilityKnown = true
            end
            goals[#goals + 1] = goal
        end
    end
    return goals, ctx
end

function PD.SpecQuestGoal(slug)
    local goals, ctx = PD.SpecQuestGoals(slug)
    return goals[1], ctx
end

function PD.SpecQuestBranch(goal)
    local G = getGates()
    if type(goal) == "table" then
        local aid = tonumber(goal.abilityID or goal.abilitySpellID)
        if aid and aid > 0 and G and type(G.AbilityLabel) == "function" then
            local lbl = G.AbilityLabel(aid)
            if type(lbl) == "string" and lbl ~= "" then return lbl end
        end
        if type(goal.choice) == "string" and goal.choice ~= "" and goal.choice ~= "none" then
            return PD.SpecChoiceLabel(goal.choice, goal.exclusiveGroup or goal.profession)
        end
    end
    return L["专精"]
end

function PD.SpecQuestWhere(goal)
    local nm = tostring(goal.npcName or "?")
    local map = (goal.mapID and PD.MapName(goal.mapID, nil)) or ""
    local sub = tostring(goal.zone or "")
    local place = map
    if sub ~= "" then place = (map ~= "" and (map .. "-" .. sub)) or sub end
    local coords = ""
    if type(goal.x) == "number" and type(goal.y) == "number" then
        coords = format(" %.1f, %.1f", goal.x, goal.y)
    end
    if place ~= "" then return format("%s(%s%s)", nm, place, coords) end
    return nm .. coords
end

function PD.SpecQuestState(goal)
    local p = (goal and goal.questProgress) or {}
    if goal and goal.abilityKnown and not p.completed then return L["已学会"], 0.45, 0.92, 0.55 end
    if p.completed then return L["任务已完成"], 0.62, 0.62, 0.62 end
    if p.readyForTurnIn then return L["任务可交付"], 0.45, 0.92, 0.55 end
    if p.inLog then return L["任务已接取"], 0.98, 0.82, 0.42 end
    return L["任务未接取"], 0.74, 0.74, 0.74
end

function PD.SpecQuestLines(goal)
    local out = {}
    out[#out + 1] = { format(L["%s入门任务"], PD.SpecQuestBranch(goal)), 1, 0.82, 0.35 }
    if goal.questName and goal.questName ~= "" then
        out[#out + 1] = { format(L["任务名：%s"], "《" .. tostring(goal.questName) .. "》"), 0.82, 0.82, 0.82 }
    end
    out[#out + 1] = { format(L["接取地点：%s"], PD.SpecQuestWhere(goal)), 0.75, 0.75, 0.75 }
    local mats = {}
    for _, input in ipairs(goal.inputs or {}) do
        local nm = PD.ItemName(input[1]) or ("#" .. tostring(input[1]))
        mats[#mats + 1] = format("%s ×%d", nm, input[2] or 1)
    end
    if #mats > 0 then
        out[#out + 1] = { format(L["需要材料：%s"], table.concat(mats, "、")), 0.75, 0.75, 0.75 }
    end
    local G = getGates()
    local prerequisites=(G and G.PrerequisiteText and G.PrerequisiteText(goal)) or ""
    if prerequisites~="" then
        out[#out + 1]={format(L["先完成前置任务并与导师对话：%s"],prerequisites),0.7,0.7,0.7}
    end
    local state, r, g, b = PD.SpecQuestState(goal)
    out[#out + 1] = { state, r, g, b }
    if goal.blockedReason == "specializationLevelRequired" then
        out[#out + 1] = { format(L["角色等级达到 %d 后才能接取（当前 %d）。"],
            goal.minLevel or 0, goal.level or 0), 0.98, 0.62, 0.4 }
    elseif goal.blockedReason == "specializationQuestAlreadyCompleted" then
        out[#out + 1] = { L["本分支入门任务已完成，但专精能力尚未学会。"], 0.98, 0.62, 0.4 }
    elseif goal.blockedReason == "specializationQuestDisabled" then
        out[#out + 1] = { L["该任务当前不可用。"], 0.98, 0.62, 0.4 }
    elseif not (goal.abilityKnown or (goal.questProgress and (goal.questProgress.completed or goal.questProgress.inLog))) then
        out[#out + 1] = { L["先在对应导师处完成前置任务，再接取本任务。"], 0.7, 0.7, 0.7 }
    end
    return out
end

function PD.RowsSpecQuest(rows)
    local goals = PD.SpecQuestGoals(PD.cur)
    if type(goals) ~= "table" or #goals == 0 then return end
    for _, goal in ipairs(goals) do
        local branch = PD.SpecQuestBranch(goal)
        local state, r, g, b = PD.SpecQuestState(goal)
        local qn = (type(goal.questName) == "string" and goal.questName ~= "") and goal.questName or nil
        local primary
        if qn and qn ~= branch then
            primary = branch .. " · 《" .. qn .. "》"
        elseif qn then
            primary = "《" .. qn .. "》"
        else
            primary = branch
        end
        rows[#rows + 1] = {
            kind = "row", h = PD.ROW_H, col = 1,
            text = format(L["专精入门任务：%s"], primary),
            sub = PD.SpecQuestWhere(goal),
            lines = PD.SpecQuestLines(goal),
            right = state,
            rightColor = { r, g, b },
            act = function() PD.MarkMapPoint(goal.mapID, goal.x, goal.y) end,
        }
    end
    PushGap(rows, 4)
end

function PD.RowsRoutePartner(rows, context)
    if not context then return end
    local first = #rows + 1
    local function spanRows()
        for index = first, #rows do rows[index].span = true end
    end
    if not context.requiresPartner then spanRows(); return end
    local E, target = getEco(), PD.cur
    local learned = PD.ProfLearned and PD.ProfLearned() or {}
    local function skillText(slug)
        local actual = learned[slug]
        if actual then
            return format(L["已学 · 技能 %d/%d"], actual.cur or 1, actual.max or actual.cur or 1)
        end
        return L["未学 · 从 1 开始"]
    end
    local selected = context.partnerValid and context.partner or nil
    local pro = selected and profEntryOf(selected)
    rows[#rows + 1] = {
        kind = "row", h = PD.ROW_H, col = 1,
        text = selected and format(L["搭配专业：%s"], pro and pro.name or selected)
                        or L["请选择搭配的主专业"],
        icon = pro and pro.icon,
        sub = selected and skillText(selected) or L["未学专业开启联合升级时，请先选择另一个主专业。"],
        right = selected and L["点击更改"] or nil,
        act = function()
            if PD.partnerPicker == target then PD.partnerPicker = nil
            else PD.partnerPicker = target end
            PD.exclusionsOpen = false
    if PD.autoPage == "exclusions" then PD.autoPage = "route" end
            PD.FlushPolicies()
            PD.RequestRender()
        end,
    }
    if not selected or PD.partnerPicker == target then
        PushText(rows, L["仅使用目标专业和所选专业计算；选择后点击「重新计算」。"], 14, C_GREY)
        for _, slug in ipairs(E and E.PartnerCandidates and E.PartnerCandidates(target) or {}) do
            local candidate, partner = profEntryOf(slug), slug
            rows[#rows + 1] = {
                kind = "row", h = PD.ROW_H, col = 1,
                text = candidate and candidate.name or partner,
                icon = candidate and candidate.icon,
                sub = skillText(partner),
                right = selected == partner and L["已选择"] or L["选择"],
                act = function()
                    if E and E.SetRoutePartner then E.SetRoutePartner(target, partner) end
                    PD.partnerUIRevision = (PD.partnerUIRevision or 0) + 1
                    PD.partnerPicker = nil
                    PD.exclusionsOpen = false
    if PD.autoPage == "exclusions" then PD.autoPage = "route" end
                    PD.solverSig = nil
                    PD.MarkRouteStale(target, "settings")
                end,
            }
        end
    end
    PushGap(rows, 4)
    spanRows()
end

function PD.PlanDiagnostics(emit, plan)
    local groups, order, seen = {}, {}, {}
    local hasSteps = PD.PlanHasSteps(plan)
    local branchOnly = {excluded=true, notLearned=true, cooldown=true,
        cooldownUnknown=true, availabilityUnknown=true, clientUnavailable=true,
        professionMissing=true, skillRequired=true, materialUnavailable=true,
        formulaUnavailable=true, auctionSupplyLimited=true,
        levelGap=true, clientDataPending=true, outputConflict=true,
        characterLevelRequired=true, characterRaceRequired=true, characterClassRequired=true, poisonRogueRequired=true,
        reputationRequired=true,questRequired=true,learningDataMissing=true,recoveryBudgetTooLow=true}
    local function add(diagnostic, blocking)
        local key = type(diagnostic) == "table" and diagnostic.code or tostring(diagnostic)
        if not key then return end
        if hasSteps and not blocking and branchOnly[key] then return end
        if not hasSteps and plan.feasible and (key == "excluded"
           or key == "notLearned" or key == "cooldown" or key == "availabilityUnknown") then return end
        local identity = key
        if type(diagnostic) == "table" then
            for _, field in ipairs({"recipe", "spell", "item", "profession", "detail"}) do
                identity = identity .. ":" .. tostring(diagnostic[field] or "")
            end
        end
        if seen[identity] then return end
        seen[identity] = true
        local group = groups[key]
        if group then group.count = group.count + 1
        else groups[key] = {diagnostic = diagnostic, count = 1}; order[#order + 1] = key end
    end
    local blockers = plan.blockingDiagnostics or {}
    if hasSteps or #blockers == 0 then
        for _, diagnostic in ipairs(plan.diagnostics or {}) do add(diagnostic) end
    end
    for _, diagnostic in ipairs(blockers) do add(diagnostic, true) end
    local priority = {solverError=1, characterLevelRequired=2, professionMissing=3,
        vendorPriceUnknown=4, materialPriceUnknown=4, vendorEstimate=4, vendorQuoteChanged=4, learningPriceUnknown=4, materialUnavailable=5, levelGap=6, clientDataPending=7, outputConflict=8,
        learningDataMissing=2,learningRequirementsUnknown=2,learningPolicyChanged=1,
        characterRaceRequired=2,characterClassRequired=2,poisonRogueRequired=2,reputationRequired=2,questRequired=2,
        excluded=8, notLearned=9}
    table.sort(order, function(a,b)
        local pa, pb = priority[a] or 20, priority[b] or 20
        return pa == pb and a < b or pa < pb
    end)
    local shown = 0
    for _, key in ipairs(order) do
        if shown >= 5 then break end
        local group = groups[key]
        local diagnostic = group.diagnostic
        local E = getEco()
        local message = E and E.DiagnosticText and E.DiagnosticText(diagnostic)
                     or (type(diagnostic) == "string" and diagnostic or (type(diagnostic) == "table" and diagnostic.message))
        if message then
            if group.count > 1 then message = format(L["%s（同类 %d 项）"], message, group.count) end
            if emit then emit(message, 0.95, 0.75, 0.4) end
            shown = shown + 1
        end
    end
    if #order > shown and emit then
        emit(format(L["另有 %d 类限制；调整设置后重新计算。"], #order - shown), 0.72, 0.72, 0.72)
    end
    if emit and not plan.targetReached then
        local gaps=PD.BlockingLearningGaps(plan)
        for i=1,math.min(8,#gaps) do emit(PD.LearningGapText(gaps[i]),0.95,0.75,0.4) end
        if #gaps>8 then emit(format(L["另有 %d 项学习资料缺口；可在配方目录查看具体原因。"],#gaps-8),0.72,0.72,0.72) end
    end
end

function PD.SolverText()
    local SR = getSolverRun()
    if PD.tab ~= "leveling" or PD.setOpen or not SR or not SR.Running or not SR.Running(PD.cur) then
        PD.solverFrac = nil
        return nil
    end
    local st = SR.State(PD.cur)
    PD.solverFrac = st.fraction or 0
    if st.restoring then
        return L["正在恢复已保存路线…"]
    end
    if st.phase == "seed" then
        return format(L["正在推演 %d/%d"], st.seedSkill or 1, st.target or PD.LV_DEF)
    elseif st.phase == "search" then
        local pct = math.min(100, math.floor((st.cpuUsed or 0) * 100 / math.max(1, st.cpuLimitMs or 8000) + 0.5))
        return format(L["正在优化 %d%%"], pct)
    elseif st.phase == "finalizing" then
        return format(L["正在整理计算结果 %d%%"],math.max(0,math.min(99,math.floor((st.finalizeProgress or 0)*100))))
    end
    return L["正在准备数据"]
end

function PD.WindowShown()
    local hb = getHostBridge()
    local mf = hb and hb.MainFrame and hb.MainFrame() or nil
    return (mf and mf.IsShown and mf:IsShown()) and true or false
end

function PD.StopSolverRoute(slug)
    local SR = getSolverRun()
    local aborting = (SR and SR.Running and SR.Running(slug) and not PD.solverDone) and true or false
    if aborting then PD.autoExact = nil end
    if SR and SR.Stop then SR.Stop(slug) end
    PD.solverRunSerial = (PD.solverRunSerial or 0) + 1
    PD.solverSlug = nil
    PD.solverKey = nil
    PD.solverFrac = nil
    PD.solverSig = nil
    PD.solverRetry = nil
    PD.solverDone = false
    PD.solverPaintRes = nil
    PD.solverPaintKey = nil
end

function PD.SolverFallbackReason(job)
    local res = job and job.result or nil
    if res and (res.budgetLimited or res.searchTermination == "cpu_limit") then return "timeout" end
    local hitMaterial = false
    for _, v in pairs((job and job.failures) or {}) do
        local code = v and v.code
        if code == "materialUnavailable" then hitMaterial = true end
    end
    if hitMaterial then return "material" end
    return "other"
end

function PD.SolverFallbackText()
    local why = PD.solverFallbackWhy
    if why == "material" then
        return L["精确方案已退回快速方案：缺价材料导致无可行解，下面按快速方案显示。补齐拍卖行价格后请重新计算。"]
    elseif why == "timeout" then
        return L["精确方案已退回快速方案：搜索超时，下面按快速方案显示。可稍后重新计算。"]
    end
    return L["精确方案已退回快速方案，下面按快速方案显示。"]
end

function PD.StartSolverRoute(opts, key)
    local SR = getSolverRun()
    if not SR or not opts then return end
    if opts.cpuLimitMs == nil then opts.cpuLimitMs = 8000 end
    local slug = PD.cur
    local requestKey = key
    PD.solverRunSerial = (PD.solverRunSerial or 0) + 1
    local runSerial = PD.solverRunSerial
    PD.solverSlug = slug
    PD.solverKey = requestKey
    PD.solverSig = requestKey
    PD.solverDone = false
    PD.solverFallback = nil
    PD.solverFallbackWhy = nil
    PD.solverFrac = 0
    local function isCurrent(j)
        return PD.solverRunSerial == runSerial and PD.cur == slug
            and PD.solverSlug == slug and PD.solverKey == requestKey
            and (not j or not j.slug or j.slug == slug)
    end
    SR.Start(slug, opts, {
        onProgress = function(j, st)
            if not isCurrent(j) then return end
            PD.solverFrac = st and st.fraction or nil
            if not PD.WindowShown() then
                if not PD.__solverStopPend then
                    PD.__solverStopPend = true
                    C_Timer.After(0, function()
                        PD.__solverStopPend = nil
                        if not PD.WindowShown() then PD.StopSolverRoute() end
                    end)
                end
                return
            end
            if not (PD.built and PD.page and PD.page:IsShown()) then return end
            PD.PaintToolProgress(PD.SolverText(), PD.solverFrac)
            if j and j.result then
                local paintKey = tostring(j.result)
                if paintKey ~= PD.solverPaintKey then
                    PD.solverPaintKey = paintKey
                    PD.solverPaintRes = nil
                    if not PD.__solverPend then
                        PD.__solverPend = true
                        C_Timer.After(0.25, function()
                            PD.__solverPend = nil
                            if PD.built and PD.page and PD.page:IsShown() then PD.RequestRender() end
                        end)
                    end
                end
            end
        end,
        onDone = function(j)
            if not isCurrent(j) then return end
            PD.solverDone = true
            PD.solverFrac = nil
            local res = j and (j.result or j.best) or nil
            local usable = res and (not res.slug or res.slug == slug)
                and res.planVersion == 2 and #(res.steps or {}) > 0
            if usable then
                res.exact = true
                PD.autoSnapshot = res
                PD.autoSnapshotSlug = slug
                PD.autoKey = requestKey
                PD.autoExact = true
                if PD.exactFailed then PD.exactFailed[requestKey or ""] = nil end
                PD.solverFallback = nil
                PD.solverFallbackWhy = nil
            else
                PD.exactFailed = PD.exactFailed or {}
                PD.exactFailed[requestKey or ""] = true
                PD.autoExact = false
                PD.solverFallbackWhy = PD.SolverFallbackReason(j)
                local ra = raMod()
                if ra and ra.Get and PD.WindowShown() then
                    local r2 = ra.Get(slug, opts)
                    if r2 and (not r2.slug or r2.slug == slug) then
                        PD.autoSnapshot = r2
                        PD.autoSnapshotSlug = slug
                        PD.autoKey = requestKey
                        PD.solverFallback = true
                    end
                end
            end
            if PD.built and PD.page and PD.page:IsShown() then PD.RequestRender() end
        end,
    })
end

function PD.PlanRes(slug, opts)
    local R2 = raMod()
    if R2 and R2.Peek then
        local hit = R2.Peek(slug, opts)
        if hit then
            PD.__planShown = hit
            PD.__planPending = nil
            return hit
        end
    end
    local key = tostring(slug) .. "|" .. tostring(opts and opts.start) .. "|" .. tostring(opts and opts.target)
    if PD.__planPending ~= key and R2 and R2.GetAsync then
        PD.__planPending = key
        R2.GetAsync(slug, opts, function(res)
            if PD.__planPending ~= key then return end
            PD.__planPending = nil
            if res then PD.__planShown = res end
            if PD.built and PD.RequestRender then PD.RequestRender() end
        end)
    end
    return PD.__planShown
end

function PD.AutoRouteEnabled(slug)
    slug = slug or PD.cur
    if not slug or PD.FixedOnly(slug) then return false end
    if slug == "mining" then return PD.GatherMode("mining") == "smelt" end
    if PD.IsGatherRoute(slug) then return false end
    if PD.CookingFishingMode(slug) or PD.Setting("autoRoute",slug) then return true end
    local context = PD.RoutePairContext(slug)
    return context and context.requiresPartner or false
end

function PD.BuildLvOpts(slug, current)
    local ra = raMod()
    if ra and ra.OptionsFor then return ra.OptionsFor(slug, current) end
    local fish = PD.CookingFishingMode(slug)
    local pair = (not fish) and PD.RoutePairContext(slug) or nil
    local lv = tonumber(current)
    return {
        start = PD.AutoStartSkillOf(slug, lv),
        onlyAH = PD.Setting("autoOnlyAH",slug),
        useBagMaterials = PD.BagMaterialsAvailable(slug) and PD.Setting("autoUseBagMaterials",slug),
        considerAuctionSupply = PD.Setting("autoConsiderAuctionSupply",slug),
        allowLimitedFormulas = PD.Setting("autoBuyLimitedFormulas",slug),
        allowDropFormulas = PD.Setting("autoAllowDropFormulas",slug),
        allowCurrencyFormulas = PD.Setting("autoAllowCurrencyFormulas",slug),
        excludeQuestRecipes = PD.Setting("autoExcludeQuestRecipes",slug),
        excludeQuestTrainers = PD.Setting("autoExcludeQuestTrainers",slug),
        excludeQuestVendors = PD.Setting("autoExcludeQuestVendors",slug),
        excludeInstanceVendors = PD.Setting("autoExcludeInstanceVendors",slug),
        excludeInstanceTrainers = PD.Setting("autoExcludeInstanceTrainers",slug),
        excludeT2CampStations = PD.Setting("autoExcludeT2CampStations",slug),
        excludeT3CampStations = PD.Setting("autoExcludeT3CampStations",slug),
        target = PD.LvTarget(slug),
        scheme = PD.FixedOnly(slug) and "fixed" or fish and "fishing" or PD.SettingRaw("autoScheme",slug),
        allowSecondaryLeveling = PD.Setting("autoSecondaryLeveling",slug),
        secondaryProfession = pair and pair.partner or nil,
        executionInventory = (function()
            local xp = getExec()
            return xp and xp.GetContinuation and xp.GetContinuation(slug) or nil
        end)(),
    }
end

function PD.PlanKeyOf(slug, opts)
    slug = slug or PD.cur
    local ra = raMod()
    if not (ra and ra.PlanSig) then return nil end
    return tostring(slug) .. "@" .. ra.PlanSig(slug, opts or {})
end

function PD.HasPlanPrev(slug)
    local ra = raMod()
    return ra and ra.HasPlanPrev and ra.HasPlanPrev(slug or PD.cur) or false
end

function PD.RevertPlan()
    local slug = PD.cur
    local learned = PD.ProfLearned and PD.ProfLearned(true) or {}
    local opts = PD.BuildLvOpts(slug, learned[slug] and learned[slug].cur)
    local ra = raMod()
    local e = ra and ra.RevertPlan and ra.RevertPlan(slug, opts)
    if not e then return false end
    PD.solverPaintRes, PD.solverFrac = nil, nil
    PD.autoSnapshot, PD.autoSnapshotSlug = e, slug
    PD.autoExact = true
    PD.autoKey = PD.PlanKeyOf(slug, opts)
    PD.exactFailed = {}
    return true
end

function PD.ClearPlanCache(slug)
    PD.StopSolverRoute(slug)
    PD.autoSnapshot, PD.autoSnapshotSlug = nil, nil
    PD.autoKey, PD.autoExact = nil, nil
    if PD.exactFailed then
        local n = 0
        for _ in pairs(PD.exactFailed) do n = n + 1 end
        if n > 8 then PD.exactFailed = {} end
    end
    PD.solverPaintRes, PD.solverFrac = nil, nil
end

function PD.HasExistingRoute(slug)
    slug = slug or PD.cur
    if not slug or slug == "__index" then return false end
    local wantAuto = PD.AutoRouteEnabled(slug)
    local function usablePlan(p)
        if type(p) ~= "table" then return false end
        if wantAuto and p.mode == "fixed" then return false end
        if p.status == "recalculate_required" or p.status == "selection_required"
           or p.status == "searching" or p.status == "infeasible" then
            return false
        end
        return PD.PlanHasSteps(p) or PD.PlanNoUpgradeNeeded(p)
    end
    local xp = getExec()
    if xp and xp.GetPlan then
        local ok, frozen = pcall(xp.GetPlan, slug)
        if ok and usablePlan(frozen) then return true end
    end
    local ra = raMod()
    if ra and ra.Peek and usablePlan(ra.Peek(slug)) then return true end
    if PD.autoSnapshotSlug == slug and usablePlan(PD.autoSnapshot) then return true end
    return false
end

function PD.RecalcNeeded()
    local slug = PD.cur
    if not slug or slug == "__index" or PD.FixedOnly(slug) then return false end
    if PD.IsGatherRoute(slug) then return false end
    if not PD.AutoRouteEnabled(slug) then return false end
    local SR = getSolverRun()
    if SR and SR.Running and SR.Running(slug) then return false end
    local ra = raMod()
    if ra and ra.HasWork and ra.HasWork(slug) then return false end
    if not PD.HasExistingRoute(slug) then return true end
    if PD.policyDirty and PD.policyDirty[slug] then return true end
    local learned = PD.ProfLearned and PD.ProfLearned(true) or {}
    local key = PD.PlanKeyOf(slug, PD.BuildLvOpts(slug, learned[slug] and learned[slug].cur))
    if not key then return false end
    if PD.autoSnapshotSlug ~= slug or not PD.autoSnapshot then return true end
    if PD.autoKey and PD.autoKey ~= key then return true end
    return PD.autoSnapshot.stale == true or PD.autoSnapshot.settingsChanged == true
end

local GLOW_PERIOD = 2.2
local GLOW_STEPS = 30
local GLOW_BORDER_MAX = 0.9
local GLOW_BG_LO = 0.52
local GLOW_BG_HI = 0.86

local function GlowCapPaint(bt, k)
    local cap = bt.__huiCap
    if not cap or not cap[1] then return end
    local layer = getHui() and getHui().layer
    local base = (layer and layer.L2) or { 0x16 / 255, 0x1A / 255, 0x22 / 255 }
    local acc = (layer and layer.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    local cr = base[1] + (acc[1] - base[1]) * k
    local cg = base[2] + (acc[2] - base[2]) * k
    local cb = base[3] + (acc[3] - base[3]) * k
    local tr = math.min(1, cr * 1.17)
    local tg = math.min(1, cg * 1.17)
    local tb = math.min(1, cb * 1.17)
    local br = math.min(1, cr * 0.86)
    local bg = math.min(1, cg * 0.86)
    local bb = math.min(1, cb * 0.86)
    local f = cap.__huiFrame
    local cs = cap.__huiCorner or 6
    local h = (f and f.GetHeight and f:GetHeight()) or 0
    local kk = (h > cs * 2) and (cs / h) or 0.25
    for i = 1, 7 do
        local tex = cap[i]
        if tex then
            local y0, y1
            if i == 3 or i == 4 or i == 6 then
                y0, y1 = 1 - kk, 1
            elseif i == 7 then
                y0, y1 = kk, 1 - kk
            else
                y0, y1 = 0, kk
            end
            local r0 = tr + (br - tr) * y0
            local g0 = tg + (bg - tg) * y0
            local b0 = tb + (bb - tb) * y0
            local r1 = tr + (br - tr) * y1
            local g1 = tg + (bg - tg) * y1
            local b1 = tb + (bb - tb) * y1
            if type(CreateColor) == "function" then
                tex:SetGradient("VERTICAL", CreateColor(r1, g1, b1), CreateColor(r0, g0, b0))
            end
            tex:SetAlpha(1)
        end
    end
end

function PD.GlowBorder(bt, on)
    if not bt then return end
    local hui = getHui()
    local acc = (hui and hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    local dr = acc[1]
    local dg = acc[2]
    local db = acc[3]
    local function paint(mix)
        local r = dr + (1 - dr) * mix
        local g = dg + (1 - dg) * mix
        local b = db + (1 - db) * mix
        local ring = bt.__ring
        if ring then
            for i = 1, #ring do ring[i]:SetVertexColor(r, g, b) end
        end
        local cov = bt.__ringCover
        if cov then
            for i = 1, #cov do cov[i]:SetVertexColor(r, g, b) end
        end
    end
    local fs = bt:GetFontString()
    if fs then
        if on == false then
            fs:SetShadowOffset(0, 0)
            fs:SetShadowColor(0, 0, 0, 0)
        else
            fs:SetShadowOffset(1, -1)
            fs:SetShadowColor(0, 0, 0, 0.85)
        end
    end
    if on == false then
        bt.__glowOn = nil
        bt.__glowQ = nil
        if bt.__huiSelected then paint(0) end
        if bt.__huiCap and bt.__huiCap.__huiRepaint then bt.__huiCap.__huiRepaint() end
        return
    end
    bt.__glowOn = true
    bt.__glowQ = nil
    if bt.__glowHook then return end
    bt.__glowHook = true
    bt.__glowT = 0
    bt:HookScript("OnUpdate", function(self, el)
        if not self.__glowOn then return end
        local t = (self.__glowT or 0) + el
        if t > GLOW_PERIOD then t = t - GLOW_PERIOD end
        self.__glowT = t
        local p = 0.5 - 0.5 * math.cos(t * 2 * math.pi / GLOW_PERIOD)
        local q = math.floor(GLOW_STEPS * p + 0.5)
        if q == self.__glowQ then return end
        self.__glowQ = q
        local f = q / GLOW_STEPS
        paint(GLOW_BORDER_MAX * f)
        if not self.__huiHover and not self.__huiPress then
            GlowCapPaint(self, GLOW_BG_LO + (GLOW_BG_HI - GLOW_BG_LO) * f)
        end
    end)
end

function PD.LvRecalc()
    if not PD.cur or PD.cur == "__index" then return end
    if PD.IsGatherRoute() then return end
    local ra = raMod()
    if not PD.AutoRouteEnabled() then
        PD.ClearPlanCache()
        if ra and ra.ResetPrices then ra.ResetPrices() end
        if ra and ra.Invalidate then ra.Invalidate("prices") end
        if PD.RequestRender then PD.RequestRender() end
        return
    end
    PD.MarkRouteStale(PD.cur, "settings")
end

function PD.UnpriceHours(age)
    local h = tonumber(age) or 0
    if h <= 0 then return 0 end
    return math.floor(h + 0.5)
end

function PD.UnpriceShort(entry)
    local code = entry and (entry.unpricedReason or entry.reason)
    local mats = entry and entry.unpricedMats
    if code == "stale" then
        return L["请扫描拍卖行"]
    elseif code == "noquote" or code == "noscan" then
        return L["请扫描拍卖行"]
    elseif code == "novendor" then
        return L["请向商人核价"]
    elseif code == "noapi" then
        return PD.AHEnableHint(true)
    elseif mats and #mats > 0 then
        return format(L["请更新 %d 项报价"], #mats)
    end
    return L["请核对价格"]
end

function PD.UnpriceMatsText(entry)
    local mats = entry and entry.unpricedMats
    if not mats or #mats == 0 then return nil end
    local sep = L["、"] or "、"
    local hb = getHostBridge()
    local names, shown = {}, 0
    for i = 1, #mats do
        if shown >= 3 then break end
        local id = mats[i]
        local nm, ok = hb and hb.ItemName and hb.ItemName(id)
        if not ok then
            if hb and hb.RequestItem then hb.RequestItem(id) end
            nm = format(L["物品 %d"], id)
        end
        names[#names + 1] = nm
        shown = shown + 1
    end
    local text = table.concat(names, sep)
    if #mats > shown then text = text .. format(L[" 等 %d 项"], #mats) end
    return text
end

function PD.UnpriceWhy(entry, itemID)
    local matsText = PD.UnpriceMatsText(entry)
    if matsText then
        return format(L["请先打开拍卖行完成一次完整扫描，再核对 %s 的报价。"], matsText)
    end
    local code = entry and (entry.unpricedReason or entry.reason)
    local id = itemID or (entry and (entry.id or entry.unpricedMat))
    local who = (id and PD.ItemName(id)) or "?"
    if code == "stale" then
        return format(L["%s 的报价已过期；请打开拍卖行完成一次完整扫描，再重新计算路线。"], tostring(who))
    elseif code == "noquote" then
        return format(L["请先打开拍卖行完成一次完整扫描，再核对 %s 的报价。"], tostring(who))
    elseif code == "noscan" then
        return format(L["请先打开拍卖行完成一次完整扫描，再核对 %s 的报价。"], tostring(who))
    elseif code == "novendor" then
        return format(L["%s：请向售卖该物品的商人核对价格。"], tostring(who))
    elseif code == "noapi" then
        return PD.AuctionatorStatusText()
    end
    return L["请打开拍卖行完成一次完整扫描，再重新计算路线。"]
end

function PD.UnpriceWhyShort(entry)
    local code = entry and (entry.unpricedReason or entry.reason)
    if code == "stale" then
        return L["请扫描拍卖行"]
    elseif code == "noquote" then
        return L["请扫描拍卖行"]
    elseif code == "noscan" then
        return L["请扫描拍卖行"]
    elseif code == "novendor" then
        return L["请向商人核价"]
    elseif code == "noapi" then
        return PD.AHEnableHint(true)
    elseif entry and entry.unpricedMats and #entry.unpricedMats > 0 then
        return format(L["请更新 %d 项报价"], #entry.unpricedMats)
    end
    return nil
end

local function TrackRunOf(slug)
    if slug=="poisons" then return nil end
    local T = getExec()
    if not T then return nil end
    local run = T.GetRun(slug)
    if run and run.status == "active" then return run, T.GetPlan(slug) end
    return nil
end

function PD.CurrentSegRow()
    local rows = PD.curRows or {}
    for i, row in ipairs(rows) do
        if row.lvstep and row.trackCur then return i end
    end
    local learned = PD.ProfLearned and PD.ProfLearned()
    local cur = learned and learned[PD.cur] and learned[PD.cur].cur
    if not cur then return nil end
    for i, row in ipairs(rows) do
        if row.lvstep and row.sbLo and row.sbHi then
            if row.sbLo == row.sbHi then
                if cur == row.sbLo then return i end
            elseif cur >= row.sbLo and cur < row.sbHi then
                return i
            end
        end
    end
end

function PD.SegRowTop(idx)
    local row = PD.curRows and idx and PD.curRows[idx]
    if row then return row.__gtop, row.__gh or PD.RowHeight(row) end
end

function PD.SegRowVisible(idx)
    local top, h = PD.SegRowTop(idx)
    local sc = PD.scroll
    if not (top and sc and sc.GetVerticalScroll and sc.GetHeight) then return true end
    local offset, height = sc:GetVerticalScroll() or 0, sc:GetHeight() or 0
    return height <= 0 or top >= offset and top + h <= offset + height
end

function PD.UpdateJumpButton()
    local button = PD.jumpBtn
    if not button then return false end
    local idx
    if PD.tab == "leveling" and not PD.setOpen and not PD.IsGatherRoute()
       and (PD.autoPage == nil or PD.autoPage == "route")
       and PD.hudBtn and PD.hudBtn:IsShown() then
        idx = PD.CurrentSegRow()
    end
    local shown = idx ~= nil and not PD.SegRowVisible(idx)
    local changed = button:IsShown() ~= shown
    button:SetShown(shown)
    return changed
end

function PD.JumpToSeg(idx)
    local top = PD.SegRowTop(idx or PD.CurrentSegRow())
    local sc = PD.scroll
    if not (top and sc and sc.SetVerticalScroll and sc.GetHeight) then return end
    local height = PD.child and PD.child.GetHeight and PD.child:GetHeight() or 0
    local maxScroll = math.max(0, height - (sc:GetHeight() or 0))
    local offset = math.min(maxScroll, math.max(0, top - 4))
    PD.__scrollV = offset
    sc:SetVerticalScroll(offset)
    PD.RequestRender()
end

local function TrackStepsFor(slug, steps)
    local T = getExec()
    if not T then return nil end
    local run, plan = TrackRunOf(slug)
    local mine = plan and plan.steps
    if type(mine) ~= "table" or type(steps) ~= "table" or #steps == 0 or #mine ~= #steps then return nil end
    if mine == steps then return run, T.GetProgressAll(slug) end
    for i = 1, #steps do
        local a, b = steps[i], mine[i]
        if a[3] ~= b[3] or (a.profession or slug) ~= (b.profession or slug)
            or (a.segmentID and a.segmentID ~= b.segmentID) then
            return nil
        end
    end
    return run, T.GetProgressAll(slug)
end

function PD.CraftLogCost(slug)
    local T = getExec()
    slug = slug or PD.cur
    local run = T and (T.GetRun(slug) or T.GetHistory(slug)[1])
    if not run then return 0, 0, 0 end
    local plan = T.GetPlan(slug,run.planID)
    if not plan then return nil, 0, 0 end
    local steps = plan.steps
    local unknown = false
    local total, casts, planned = 0, 0, 0
    for i = 1, #steps do
        local st = steps[i]
        local p = (run.progress or {})[st.segmentID]
        local made = p and (tonumber(p.casts) or 0) or 0
        local want = tonumber(st[4]) or 0
        local cost = tonumber(st.cost)
        if made > 0 and (cost == nil or st.unpriced or want <= 0) then unknown = true end
        cost = cost or 0
        if want > 0 and made > 0 and cost > 0 then total = total + cost * made / want end
        casts = casts + made
        planned = planned + want
    end
    if unknown then return nil, casts, planned end
    return math.floor(total + 0.5), casts, planned
end

function PD.RowsCraftLog(rows)
    local T = getExec()
    PushHead(rows, L["制作记录"])
    local headIdx = #rows
    PushGap(rows, 4)
    if not T or not T.GetSummary then
        PushText(rows, L["未启用制作追踪。"], 14, C_GREY)
        return
    end
    local sum, reason = T.GetSummary(PD.cur)
    if not sum then
        if reason == "historyUnreadable" then
            PushText(rows, L["这份制作记录的执行计划无法读取；记录已保留。"], 14, C_GREY)
            return
        end
        PushText(rows, L["本角色还没有任何制作记录。"], 14, C_TEXT)
        PushGap(rows, 4)
        PushText(rows, L["在「路线」页点「开始追踪」或打开升级 HUD 后，这里会记录每一步实际做了几次、产出多少。"], 14, C_GREY)
        return
    end
    local stText, stColor
    if sum.stale then
        if sum.staleReason == "specialization" then
            stText, stColor = L["专精计划已变化，需重新开始追踪"], { 0.95, 0.55, 0.45 }
        else
            stText, stColor = L["技能值变动，需重新开始追踪"], { 0.95, 0.55, 0.45 }
        end
    elseif sum.finished or sum.status == "done" then
        stText, stColor = L["已完成"], { 0.49, 0.82, 0.63 }
    elseif sum.status == "archived" then
        stText, stColor = L["已归档"], C_GREY
    else
        stText, stColor = L["追踪中"], C_GOLD
    end
    local total = sum.total or 0
    local idx = math.min(sum.current or 1, total)
    if rows[headIdx] then
        rows[headIdx].right = format(L["%s · 第 %d/%d 步 · 技能 %s→%s · 已做 %d/%d 次"], stText, idx, total,
                                     tostring(sum.startSkill or "—"), tostring(sum.target or "—"),
                                     sum.casts or 0, sum.planned or 0)
        rows[headIdx].rightColor = stColor
        rows[headIdx].subFs = 12
    end
    PushGap(rows, 8)
    local list = {}
    for _,entry in ipairs(T.GetRecipeTotals(PD.cur,sum.planID)) do
        if (entry.casts or 0)>0 then list[#list+1]=entry end
    end
    if #list == 0 then
        PushText(rows, L["还没有可统计的制作。"], 14, C_GREY)
    else
        PushHead(rows, L["按配方汇总"], 1)
        local all = PD.craftAll and PD.craftAll[PD.cur]
        local shown = all and #list or math.min(#list, 9)
        local cards = {}
        for i = 1, shown do
            local e = list[i]
            local item,quantity=nil,0
            for id,n in pairs(e.confirmedOutputs) do item=item or id;quantity=quantity+n end
            local name = PD.StepName({ 0, 0, e.spell })
            if (type(name) ~= "string" or name == "") and item then name = PD.ItemName(item) end
            name = name or tostring(e.spell or "")
            cards[#cards + 1] = {
                name = name, it = item,
                modeText = format(L["%d 次"], e.casts),
                color = { 0.54, 0.80, 0.42 },
                src = format(L["%d 件"], quantity),
                tips = { { name, 1, 0.82, 0.4 },
                         { format(L["制作 %d 次 · 产出 %d 件"], e.casts, quantity) } },
            }
        end
        if shown < #list then
            local slug = PD.cur
            cards[#cards + 1] = {
                name = format(L["还有 %d 个配方"], #list - shown),
                src = L["点击展开"], color = C_GREY,
                act = function()
                    PD.craftAll = PD.craftAll or {}
                    PD.craftAll[slug] = true
                    PD.RequestRender()
                end,
            }
        end
        local count = math.ceil(#cards / 3)
        rows[#rows + 1] = { kind = "exgrid", span = true, noHover = true,
                            h = count * 44 + (count - 1) * 6, cards = cards }
    end
    local hist = T.GetHistory(PD.cur)
    local past = {}
    for _, run in ipairs(hist) do
        if run.status ~= "active" then past[#past + 1] = run end
        if #past >= 5 then break end
    end
    if #past > 0 then
        PushGap(rows, 8)
        PushHead(rows, L["历史记录"], 1)
        local cards = {}
        for _, run in ipairs(past) do
            local planID, slug = run.planID, PD.cur
            local removable = T.CanRemove(slug, planID)
            local summary = T.GetSummary(PD.cur,run.planID) or {}
            local tag, tagCol
            if summary.finished or run.status == "done" then
                tag, tagCol = L["已完成"], { 0.49, 0.82, 0.63 }
            elseif summary.stale or run.status == "stale" then
                tag, tagCol = L["技能值变动"], { 0.90, 0.74, 0.36 }
            else
                tag, tagCol = L["已归档"], { 0.90, 0.50, 0.50 }
            end
            cards[#cards + 1] = {
                name = format(L["%d 步 · %s→%s"], summary.total or 0, tostring(summary.startSkill or "—"),
                              tostring(summary.target or "—")),
                modeText = tag, color = tagCol,
                src = format(L["%d 次制作"], summary.casts or 0),
                tips = { { removable and L["右键删除这条记录"]
                    or L["此记录仍被执行或续算引用，暂不能删除"], 0.72, 0.72, 0.72 } },
                act = function(_, button)
                    if button == "RightButton" and T.Remove(slug, planID) then PD.RequestRender() end
                end,
            }
        end
        local count = math.ceil(#cards / 3)
        rows[#rows + 1] = { kind = "exgrid", span = true, noHover = true,
                            h = count * 44 + (count - 1) * 6, cards = cards }
    end
end

function PD.RowsRankReminder(rows, target)
end

function PD.RankReminderTip()
    local tt = getTT()
    return tt and tt.RankReminderTip and tt.RankReminderTip(PD.cur, PD.LvTarget()) or nil
end

PD.HISTORY_MAX = 5
PD.HIST_W, PD.HIST_PAD, PD.HIST_TOP, PD.HIST_ROW_H = 420, 12, 60, 24
PD.HIST_TIME_W, PD.HIST_LV_GAP, PD.HIST_COST_W = 96, 10, 130
PD.HIST_HEAD_Y = 38

function PD.RouteHistoryList(slug)
    slug = slug or PD.cur
    local prof = ProfDB()
    prof.routeHistory = prof.routeHistory or {}
    local bucket = slug and prof.routeHistory[slug]
    if type(bucket) ~= "table" then return {} end
    return bucket
end

function PD.RouteHistorySig(plan)
    local steps = PD.PlanHasSteps(plan) and #plan.steps or 0
    local total = tonumber(plan.total)
    return table.concat({ tostring(steps), tostring(total and math.floor(total + 0.5) or -1),
        tostring(plan.completeCost ~= false), tostring(plan.scheme or ""),
        tostring(plan.start or 0), tostring(plan.target or 0), tostring(plan.useBagMaterials==true),
        tostring(plan.bagInventoryFingerprint or ""), tostring(plan.routeRiskMode or "expected"), tostring(plan.auctionRecoveryEnabled == true), tostring(plan.recoveryBudgetCopper or 0) }, "|")
end

function PD.RecordRouteHistory(plan, slug)
    if type(plan) ~= "table" then return end
    slug = slug or plan.slug or PD.cur
    if not slug or slug ~= PD.cur then return end
    if plan.status == "searching" or plan.finalizing then return end
    local steps = PD.PlanHasSteps(plan) and #plan.steps or 0
    if steps <= 0 then return end
    local total = tonumber(plan.total)
    if total == nil and not plan.referenceOnly then return end
    local prof = ProfDB()
    prof.routeHistory = prof.routeHistory or {}
    local bucket = prof.routeHistory[slug]
    if type(bucket) ~= "table" then bucket = {}; prof.routeHistory[slug] = bucket end
    local sig = PD.RouteHistorySig(plan)
    local ra = raMod()
    if bucket[1] and bucket[1].sig == sig then
        if bucket[1].start == nil then bucket[1].start = tonumber(plan.start) end
        if bucket[1].target == nil then bucket[1].target = tonumber(plan.target) end
        PD.KeepHistoryPlan(slug, sig, plan)
        if bucket[1].skel == nil and ra and ra.SkeletonOf then
            bucket[1].skel = ra.SkeletonOf(plan)
        end
        return
    end
    for i = #bucket, 1, -1 do
        if bucket[i].sig == sig then table.remove(bucket, i) end
    end
    table.insert(bucket, 1, {
        stamp = tonumber(plan.stamp) or (time and time() or 0),
        steps = steps,
        total = total and math.floor(total + 0.5) or 0,
        complete = plan.completeCost ~= false,
        start = tonumber(plan.start),
        target = tonumber(plan.target),
        sig = sig,
        skel = ra and ra.SkeletonOf and ra.SkeletonOf(plan) or nil,
    })
    while #bucket > PD.HISTORY_MAX do table.remove(bucket) end
    PD.KeepHistoryPlan(slug, sig, plan)
    if PD.histPopup and PD.histPopup:IsShown() then PD.FillRouteHistory() end
end

function PD.KeepHistoryPlan(slug, sig, plan)
    if not slug or not sig then return end
    PD.histPlans = PD.histPlans or {}
    local box = PD.histPlans[slug]
    if type(box) == "table" and box[sig] then return end
    local ra = raMod()
    if not (ra and ra.SnapshotPlan) then return end
    local snap = ra.SnapshotPlan(plan)
    if not snap then return end
    if type(box) ~= "table" then box = {}; PD.histPlans[slug] = box end
    box[sig] = snap
    local bucket = PD.RouteHistoryList(slug)
    local alive = {}
    for i = 1, #bucket do alive[tostring(bucket[i].sig)] = true end
    for k in pairs(box) do
        if not alive[tostring(k)] then box[k] = nil end
    end
end

function PD.HistoryPlanOf(slug, entry)
    local box = PD.histPlans and PD.histPlans[slug]
    if type(box) ~= "table" or type(entry) ~= "table" then return nil end
    return box[entry.sig]
end

function PD.RestoreHistoryPlan(entry)
    local slug = PD.histOpenSlug or PD.cur
    if not slug then return nil end
    local ra = raMod()
    local snap = PD.HistoryPlanOf(slug, entry)
    if not snap then
        local skel = type(entry) == "table" and entry.skel or nil
        if type(skel) == "table" and ra and ra.RebuildFromSkel then
            local ok, res = pcall(ra.RebuildFromSkel, slug, skel)
            if ok and res then return res, "pending" end
        end
        return nil, "expired"
    end
    if not (ra and ra.RestorePlan) then return nil, "unsupported" end
    local res = ra.RestorePlan(slug, snap)
    if not res then return nil, "failed" end
    PD.solverPaintRes, PD.solverFrac = nil, nil
    PD.autoSnapshot, PD.autoSnapshotSlug = res, slug
    PD.autoExact = true
    local learned = PD.ProfLearned and PD.ProfLearned(true) or {}
    PD.autoKey = PD.PlanKeyOf(slug, PD.BuildLvOpts(slug, learned[slug] and learned[slug].cur))
    PD.exactFailed = {}
    PD.__planShown, PD.__planPending = nil, nil
    return res
end

function PD.RouteHistoryTime(stamp)
    stamp = tonumber(stamp)
    if not stamp or stamp <= 0 then return "--" end
    local ok, out = pcall(date, "%m-%d %H:%M", stamp)
    if ok and type(out) == "string" then return out end
    return "--"
end

function PD.RouteHistoryCost(entry)
    local ra = raMod()
    local val = tonumber(entry.total) or 0
    local text = (ra and ra.MoneyStr and ra.MoneyStr(val, "copper")) or tostring(val)
    if entry.complete == false then text = "≥" .. text end
    return text
end

function PD.RouteHistoryLevels(entry)
    if type(entry) ~= "table" then return "--" end
    local from, to = tonumber(entry.start), tonumber(entry.target)
    if not from or not to then
        local a, b = tostring(entry.sig or ""):match("|(%-?%d+)|(%-?%d+)$")
        from, to = tonumber(a), tonumber(b)
    end
    if not from or not to or from <= 0 or to <= 0 then return "--" end
    return format(L["%d-%d"], math.floor(from + 0.5), math.floor(to + 0.5))
end

function PD.FillRouteHistory()
    local f = PD.histPopup
    if not f then return end
    local list = PD.RouteHistoryList(PD.histOpenSlug or PD.cur)
    if #list == 0 then f.empty:Show() else f.empty:Hide() end
    for i = 1, PD.HISTORY_MAX do
        local bt, entry = f.rows[i], list[i]
        if entry then
            bt.__entry = entry
            bt.__time:SetText(PD.RouteHistoryTime(entry.stamp))
            bt.__lv:SetText(PD.RouteHistoryLevels(entry))
            bt.__steps:SetText(format(L["%d 步"], tonumber(entry.steps) or 0))
            bt.__cost:SetText(PD.RouteHistoryCost(entry))
            bt:Show()
        else
            bt.__entry = nil
            bt:Hide()
        end
    end
    if #list == 0 then
        f:SetHeight(PD.HIST_TOP + 56 + 12)
    else
        f:SetHeight(PD.HIST_TOP + #list * PD.HIST_ROW_H + 12)
    end
end

function PD.BuildRouteHistoryPopup()
    if PD.histPopup then return PD.histPopup end
    local f = CreateFrame("Frame", "DungeonsForeverRouteHistory", UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetSize(PD.HIST_W, PD.HIST_TOP + PD.HISTORY_MAX * PD.HIST_ROW_H + 12)
    local title = MakeFS(f, 16, C_GOLD, "LEFT")
    title:SetPoint("TOPLEFT", f, "TOPLEFT", PD.HIST_PAD, -12)
    title:SetText(L["历史路线"])
    local note = MakeFS(f, 14, C_GREY, "RIGHT")
    note:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PD.HIST_PAD, -13)
    note:SetText(format(L["最近 %d 次"], PD.HISTORY_MAX))
    local heads = {
        { L["时间"], "LEFT", PD.HIST_PAD },
        { L["起始-目标"], "LEFT", PD.HIST_PAD + PD.HIST_TIME_W + PD.HIST_LV_GAP },
        { L["步数"], "RIGHT", -(PD.HIST_PAD + PD.HIST_COST_W + 12) },
        { L["总花费"], "RIGHT", -PD.HIST_PAD },
    }
    for _, h in ipairs(heads) do
        local fs = MakeFS(f, 14, C_GREY, h[2])
        local side = h[2] == "LEFT" and "TOPLEFT" or "TOPRIGHT"
        fs:SetPoint(side, f, side, h[3], -PD.HIST_HEAD_Y)
        fs:SetText(h[1])
    end
    local HOVER = getHui() and getHui().layer and getHui().layer.L5 or { 0.22, 0.25, 0.31 }
    f.rows = {}
    for i = 1, PD.HISTORY_MAX do
        local bt = CreateFrame("Button", nil, f)
        bt:SetSize(PD.HIST_W - PD.HIST_PAD * 2, PD.HIST_ROW_H)
        bt:SetPoint("TOPLEFT", f, "TOPLEFT", PD.HIST_PAD, -(PD.HIST_TOP + (i - 1) * PD.HIST_ROW_H))
        local hl = bt:CreateTexture(nil, "BACKGROUND")
        hl:SetAllPoints()
        hl:SetColorTexture(0, 0, 0, 0)
        bt.__hl = hl
        local t = MakeFS(bt, 14, C_TEXT, "LEFT")
        t:SetPoint("LEFT", bt, "LEFT", 0, 0)
        t:SetWidth(PD.HIST_TIME_W)
        t:SetWordWrap(false)
        bt.__time = t
        local lv = MakeFS(bt, 14, C_GOLD, "LEFT")
        lv:SetPoint("LEFT", bt, "LEFT", PD.HIST_TIME_W + PD.HIST_LV_GAP, 0)
        lv:SetWordWrap(false)
        bt.__lv = lv
        local s = MakeFS(bt, 14, C_GREY, "RIGHT")
        s:SetPoint("RIGHT", bt, "RIGHT", -(PD.HIST_COST_W + 12), 0)
        s:SetWordWrap(false)
        bt.__steps = s
        local c = MakeFS(bt, 14, C_WHITE, "RIGHT")
        c:SetPoint("RIGHT", bt, "RIGHT", 0, 0)
        c:SetWordWrap(false)
        bt.__cost = c
        bt:SetScript("OnEnter", function(self)
            self.__hl:SetColorTexture(HOVER[1], HOVER[2], HOVER[3], 1)
        end)
        bt:SetScript("OnLeave", function(self) self.__hl:SetColorTexture(0, 0, 0, 0) end)
        bt:SetScript("OnClick", function(self)
            local entry = self.__entry
            if not entry then return end
            local slug = PD.histOpenSlug or PD.cur
            PD.HideRouteHistory()
            local res, why = PD.RestoreHistoryPlan(entry)
            local head = "|cff33ff99无限副本手册:|r "
            if DEFAULT_CHAT_FRAME then
                if res and why == "pending" then
                    DEFAULT_CHAT_FRAME:AddMessage(head .. format(L["正在按 %s 那版重算，完成后自动切回。"],
                        PD.RouteHistoryTime(entry.stamp)), 1, 1, 1)
                elseif res then
                    DEFAULT_CHAT_FRAME:AddMessage(head .. format(L["已切回 %s · %d 步 · 总花费 %s"],
                        PD.RouteHistoryTime(entry.stamp), tonumber(entry.steps) or 0,
                        PD.RouteHistoryCost(entry)), 1, 1, 1)
                else
                    local msg = why == "expired" and L["这条记录没有存下路线内容，只能查看；之后的每次计算都会连路线一起保留。"]
                        or L["这条记录已无法切回，请重新计算。"]
                    DEFAULT_CHAT_FRAME:AddMessage(head .. msg, 1, 1, 1)
                end
            end
            if slug == PD.cur then PD.RequestRender() end
        end)
        f.rows[i] = bt
    end
    local empty = MakeFS(f, 14, C_GREY)
    empty:SetPoint("TOPLEFT", f, "TOPLEFT", PD.HIST_PAD, -(PD.HIST_TOP + 6))
    empty:SetWidth(PD.HIST_W - PD.HIST_PAD * 2)
    empty:SetWordWrap(true)
    empty:SetText(L["还没有历史记录；点「重新计算」后会自动保存最近 5 次的时间、起始与目标等级、步数与总花费。"])
    empty:Hide()
    f.empty = empty
    local hui = getHui()
    if hui and hui.SkinPopup and hui.layer then
        hui.SkinPopup(f, 8, "both", hui.layer.L0)
    end
    f:SetScript("OnHide", function()
        if PD.histClick then PD.histClick:UnregisterEvent("GLOBAL_MOUSE_DOWN") end
        if PD.histOpenSlug then
            PD.histOpenSlug = nil
            local function refresh()
                if not PD.histOpenSlug and PD.RequestRender then PD.RequestRender() end
            end
            if C_Timer and C_Timer.After then C_Timer.After(0, refresh) else refresh() end
        end
    end)
    f:SetScript("OnUpdate", function(self, elapsed)
        local now = GetTime and GetTime() or 0
        if PD.histOpenAt and (now - PD.histOpenAt) < 0.6 then return end
        if not PD.histOpenSlug or PD.histOpenSlug ~= PD.cur then
            PD.HistTrace("slug")
            PD.HideRouteHistory()
            return
        end
        if PD.page and PD.page:IsVisible() then
            self.__gone = 0
        else
            self.__gone = (self.__gone or 0) + (elapsed or 0.1)
            if self.__gone > 0.4 then PD.HistTrace("page-gone") PD.HideRouteHistory() end
        end
    end)
    if UISpecialFrames then
        local listed = false
        for i = 1, #UISpecialFrames do
            if UISpecialFrames[i] == "DungeonsForeverRouteHistory" then listed = true break end
        end
        if not listed then table.insert(UISpecialFrames, "DungeonsForeverRouteHistory") end
    end
    PD.histPopup = f
    return f
end

function PD.HistTrace(msg)
    PD.histTrace = PD.histTrace or {}
    local t = PD.histTrace
    t[#t + 1] = (GetTime and string.format("%.1f ", GetTime()) or "") .. tostring(msg)
    while #t > 14 do table.remove(t, 1) end
end

function PD.HideRouteHistory()
    PD.HistTrace("hide")
    if PD.histPopup then PD.histPopup:Hide() end
end

function PD.ToggleRouteHistory()
    PD.HistTrace(PD.histPopup and PD.histPopup:IsShown() and "click-close" or "click-open")
    if PD.histPopup and PD.histPopup:IsShown() then PD.HideRouteHistory() return end
    local owner
    for i = 1, #(PD.toolBtns or {}) do
        local bt = PD.toolBtns[i]
        if bt.__key == "route_history" and bt:IsShown() then owner = bt break end
    end
    if not owner then PD.HistTrace("no-owner") return end
    if not PD.histClick then
        local cf = CreateFrame("Frame")
        cf:SetScript("OnEvent", function(self)
            if not (PD.histPopup and PD.histPopup:IsShown()) then
                self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
                return
            end
            if GetTime and PD.histOpenAt and (GetTime() - PD.histOpenAt) < 0.25 then return end
            if PD.histPopup:IsMouseOver() then return end
            if PD.histOwner and PD.histOwner.IsMouseOver and PD.histOwner:IsMouseOver() then return end
            PD.HistTrace("outside")
            PD.HideRouteHistory()
        end)
        PD.histClick = cf
    end
    local f = PD.BuildRouteHistoryPopup()
    PD.histOwner, PD.histOpenSlug = owner, PD.cur
    PD.histOpenAt = GetTime and GetTime() or 0
    PD.FillRouteHistory()
    f.__gone = 0
    f:ClearAllPoints()
    f:SetPoint("TOPRIGHT", owner, "BOTTOMRIGHT", 0, -4)
    f:Show()
    PD.histClick:RegisterEvent("GLOBAL_MOUSE_DOWN")
    PD.RequestRender()
end

function PD.RowsLeveling(rows)
    PD.warnNotes = nil
    local activeRun, activePlan = TrackRunOf(PD.cur)
    local unreadable = activeRun and not activePlan
    if unreadable then
        PD.lvSummary = {slug=PD.cur,planVersion=2,status="recalculate_required",feasible=false,
            diagnostics={{code="historyUnreadable"}}}
        PD.lvRouteHead = nil
        PD.autoSnapshot, PD.autoSnapshotSlug = nil, nil
    end
    if PD.autoPage == "log" then
        if not unreadable then PD.lvSummary, PD.lvRouteHead = nil, nil end
        PD.RowsCraftLog(rows)
        return
    end
    if PD.autoPage == "recovery" and not PD.RecoveryModeActive(PD.cur) then
        PD.autoPage = "route"
    end
    if unreadable then
        PushText(rows, L["执行计划缺失或无法读取；请结束追踪后重新计算。"], 14, C_GREY)
        return
    end
    local p = profEntryOf(PD.cur)
    if not p then PD.lvSummary = nil; PD.lvRouteHead = nil; PD.warnNotes = nil return end
    PD.lvRouteHead = nil
    local notes = {slug = PD.cur, warnings = {}}
    local warningSeen = {}
    local function note(text, r, g, b)
        if text and text ~= "" then
            notes[#notes + 1] = { text, r or 0.72, g or 0.72, b or 0.72 }
        end
    end
    local function warning(text, r, g, b)
        if text and text ~= "" and not warningSeen[text] then
            warningSeen[text] = true
            notes.warnings[#notes.warnings + 1] = { text, r or 0.95, g or 0.75, b or 0.4 }
        end
    end
    PD.warnNotes = notes
    local scanWarning,_,scanFix=PD.ReplicateScanWarning()
    local scanAdvice=PD.ScanModeAdvice()
    if scanWarning and PD.autoPage ~= "exclusions" then
        warningSeen[scanWarning]=true
        PushText(rows,PD.ScanHeadline() or scanWarning,14,{0.98,0.6,0.46},1)
        if scanFix then
            for i=1,math.min(#scanFix,2) do
                PushText(rows,scanFix[i],14,{0.9,0.74,0.5},1)
            end
        end
        if PD.ScanForceOffer() then
            rows[#rows+1]={kind="row",col=1,h=40,fs=14,act=PD.UseExpiredScan,
                scanAct={text=L["用过期数据算一次"],act=PD.UseExpiredScan,
                    color={0.58,0.86,1},right=L["只影响这一次计算"]},
                lines={{L["用这份过期数据重新计算一次路线。"],1,1,1},
                    {L["只对本次重新计算生效，过期数据可能已经不准。"],0.85,0.85,0.85}}}
            PushGap(rows,2,1)
        end
        local scanCheck=PD.ScanSelfCheck()
        if scanCheck then
            local bad=0
            for i=2,#scanCheck do
                if scanCheck[i][3]=="bad" then bad=bad+1 end
            end
            rows[#rows+1]={kind="head",col=1,h=PD.ROW_H1,fs=14,
                text=L["为什么无法重新计算"],foldKey="scan_diag",
                right=bad>0 and format(L["%d 项异常"],bad) or L["全部正常"],
                rightColor=bad>0 and {0.98,0.5,0.42} or {0.55,0.85,0.6}}
            if not PD.FoldOn("scan_diag") then
                for i=2,#scanCheck do
                    local text=scanCheck[i][1] or ""
                    local cut=text:find("：",1,true)
                    local label,value=text,""
                    if cut then label,value=text:sub(1,cut-1),text:sub(cut+3) end
                    rows[#rows+1]={kind="row",col=1,h=PD.ROW_H1,fs=14,
                        text=label,color={0.7,0.74,0.82},
                        right=value,rightColor=scanCheck[i][2]}
                end
            end
        end
        PushGap(rows,6,1)
    else
        local scanNotice=PD.ScanSnapshotText()
        local scanForced=PD.ScanForcedText()
        if scanForced then
            PushText(rows,scanForced,14,{0.95,0.72,0.42},1)
            PushGap(rows,4,1)
        else
            if scanNotice and scanAdvice then
                PushText(rows,scanNotice.."   |cffa1a1a1"..scanAdvice.."|r",14,{0.55,0.85,0.6},1)
                PushGap(rows,4,1)
            elseif scanNotice then
                PushText(rows,scanNotice,14,{0.55,0.85,0.6},1)
                PushGap(rows,4,1)
            elseif scanAdvice then
                PushText(rows,scanAdvice,14,C_DIM,1)
                PushGap(rows,4,1)
            end
        end
    end

    local _learned = PD.ProfLearned()
    local curLv = _learned and _learned[PD.cur] and _learned[PD.cur].cur or nil
    local greyOn = PD.Setting("greyPassed")

    local fishRoute = PD.CookingFishingMode and PD.CookingFishingMode() or false
    local scheme = fishRoute and "fishing" or PD.SettingRaw("autoScheme")
    local pairContext = (not fishRoute) and PD.RoutePairContext() or nil
    local needPartner = (pairContext and pairContext.requiresPartner) and true or false
    local ra = raMod()
    local autoOn = PD.AutoRouteEnabled() and (needPartner or PD.WindowShown()) and ra and true or false
    local target = PD.LvTarget()
    if PD.autoPage == nil or PD.autoPage == "route" then
        PD.RowsRankReminder(rows, target)
    end
    if fishRoute then
        note(L["鱼类自行钓取；其他材料比较 NPC 与拍卖行的实际采购费用。"])
        note(L["鱼类不计金币成本；图纸仍按实际采购来源计费。"])
        note(L["鱼类为待钓数量；未达区域门槛时，先提升钓鱼技能或使用加成。"])
        note(L["钓鱼区域和概率为经典服指南参考；Forever 客户端能读取的配方字段优先。"])
        if target > 225 then note(L["225 以上须先解锁大师级烹饪；蚌肉大餐任务另需非鱼材料，不属于本路线的制作材料。"]) end
    end
    local res
    local planKey
    PD.lvOpts = nil
    if autoOn then
        local opts = PD.BuildLvOpts(PD.cur, curLv)
        opts.target = target
        PD.lvOpts = opts
        planKey = PD.PlanKeyOf(PD.cur, opts)
        res = ra.Get and ra.Get(PD.cur, opts) or nil
        if res and res.slug and res.slug~=PD.cur then res=nil end
        if res and res.planVersion==2 then res.exact=true end
        if res and res.planVersion ~= 2 and not res.priced then res = nil end
    end
    local auto = (autoOn and res) and true or false
    if res then
        PD.autoSnapshot, PD.autoSnapshotSlug = res, PD.cur
        PD.autoKey = planKey
        PD.autoExact = res.exact == true
    elseif autoOn and PD.autoSnapshotSlug == PD.cur then
        PD.autoSnapshot, PD.autoSnapshotSlug, PD.autoKey = nil, nil, nil
    end
    PD.RowsRoutePartner(rows, pairContext)
    PD.RowsSpecQuest(rows)
    if pairContext and pairContext.requiresPartner and not pairContext.partnerValid then
        PD.lvSummary = {target = target, auto = true, autoSetting = true, scheme = scheme, ahOK = true}
        PD.CopyPlanSummary(res)
        return
    end
    if PD.autoPage == "exclusions" and (not autoOn or fishRoute or PD.FixedOnly()) then
        PD.autoPage = "route"
    end
    if PD.autoPage == "exclusions" and autoOn and not fishRoute then
        PD.lvSummary = {target = target, auto = autoOn, autoSetting = fishRoute or PD.Setting("autoRoute"), total = res and res.total,
                        scheme = auto and res.scheme or nil,
                        priced = auto or false,
                        snapshotAge = auto and res.snapshotAge or nil,
                        snapshotDays = auto and res.snapshotDays or nil,
                        np = auto and CountUnpriced(res) or 0}
        PD.CopyPlanSummary(res)
        PD.RowsExclusions(rows)
        return
    end
    if res and (res.status == "selection_required" or res.status == "recalculate_required") then
        PD.lvSummary = {target = target, auto = true, autoSetting = true, scheme = scheme, ahOK = true}
        PD.CopyPlanSummary(res)
        if PD.autoPage == "recovery" and PD.RecoveryModeActive(PD.cur) then
            PD.RowsRecoveryDetail(rows, res)
            return
        end
        local statusText = PD.PlanStatusText(res)
        if statusText ~= scanWarning then
            PushText(rows, statusText, 14, {0.95, 0.75, 0.4})
        end
        if res.status == "recalculate_required" and not scanWarning then
            PushText(rows, L["点击右上角「开始计算」按钮，按当前设置与拍卖行行情生成升级路线。"], 14, C_GREY)
        end
        return
    end
    if autoOn and not PD.PlanHasSteps(res) then
        local notCalc = (res == nil) and not (ra and ra.HasWork and ra.HasWork(PD.cur))
        PD.lvSummary = {target = target, auto = true, autoSetting = true, scheme = scheme, ahOK = true,
                        total = res and res.total, priced = res and res.total ~= nil,
                        notCalculated = notCalc or nil}
        PD.CopyPlanSummary(res)
        if PD.autoPage == "recovery" and PD.RecoveryModeActive(PD.cur) then
            PD.RowsRecoveryDetail(rows, res)
            return
        end
        if notCalc then
            PushHead(rows, L["尚未计算升级路线"])
            PushText(rows, L["点击右上角「开始计算」按钮，按当前设置与拍卖行行情生成升级路线。"], 14, C_GREY)
        else
            PushHead(rows, res and PD.PlanStatusText(res) or L["正在计算升级路线…"])
            if PD.PlanNoUpgradeNeeded(res) then
                PushText(rows,L["如需查看全程路线，可在设置中关闭「从当前技能开始」。"],14,C_GREY)
            end
            local progress = PD.PlanProgressText(res)
            if progress then PushText(rows, progress, 14, C_GREY) end
            local busyText = (res and res.restoring) and L["正在恢复已保存路线…"] or L["正在计算升级路线…"]
            PD.lvRouteHead = { progress = (ra and ra.HasWork and ra.HasWork(PD.cur)) and busyText or nil }
            if res then PD.PlanDiagnostics(note, res) end
        end
        return
    end

    if PD.autoPage == "shop" then
        local data = auto and res or FixedShopData(target)
        if not auto and data.manualActivityPending then
            PD.autoSnapshot, PD.autoSnapshotSlug = data, PD.cur
            PD.PushFixedActivitiesThrough(rows, PD.FixedActivityList(PD.cur, target), 1, nil, curLv)
        end
        PD.lvSummary = {
            target = target, auto = auto,
            scheme = auto and res.scheme or nil,
            autoSetting = fishRoute or PD.Setting("autoRoute"),
            ahOK = fishRoute or ((ra and ra.Available and ra.Available()) and true or false),
            priced = (data.priced and true) or false,
            total = data.total, snapshotAge = data.snapshotAge,
            snapshotDays = data.snapshotDays,
            recipes = #(data.steps or {}),
            crafts = data.crafts or 0,
            vendorTotal = data.vendorTotal,
            matsN = PD.MaterialKindCount(data.mats), np = CountUnpriced(data),
        }
        if PD.RecoveryModeActive(PD.cur, data) then
            PD.CopyRecoverySummary(data)
        end
        PD.CopyPlanSummary(data)
        PD.lvShopData = data
        PD.RowsAutoShop(rows, data)
        return
    end

    local ds = getDS()
    local rr = ds and ds.Recipes and ds.Recipes(PD.cur)
    local recOf = {}
    for spell, r in pairs((rr and rr.recipes) or {}) do
        if type(r) == "table" and r.availability == "live" then
            recOf[spell] = v2ToCompatRow(r)
        end
    end
    local function RawRow()
        return nil
    end

    local steps, clipped
    local fixedSum
    if auto then
        steps = res.steps
    else
        fixedSum = FixedShopData(target)
        steps = fixedSum and fixedSum.steps or {}
    end
    if fixedSum then
        steps = fixedSum.steps or steps
        fixedSum.mode = "fixed"
        fixedSum.target = target
        fixedSum.start = steps[1] and steps[1][1] or 1
        PD.autoSnapshot, PD.autoSnapshotSlug = fixedSum, PD.cur
        if fixedSum.feasible == false and not scanWarning then
            warning(PD.FixedOnly() and L["固定路线中有配方资料或学习条件未确认，请在游戏中核对。"]
                or L["固定攻略包含不可执行步骤，请切换自动规划或先满足学习条件。"], 0.95, 0.75, 0.4)
        end
    end
    PD.RecordRouteHistory(auto and res or fixedSum, PD.cur)
    local trackRun, trackAll = TrackStepsFor(PD.cur, steps)

    PD.lvSummary = {
        target = target, auto = auto,
        scheme = auto and res.scheme or nil,
        autoSetting = fishRoute or PD.Setting("autoRoute"),
        ahOK = fishRoute or ((ra and ra.Available and ra.Available()) and true or false),
        priced = auto or ((fixedSum and fixedSum.priced) and true or false),
        total = auto and res.total or (fixedSum and fixedSum.total),
        snapshotAge = auto and res.snapshotAge or (fixedSum and fixedSum.snapshotAge),
        snapshotDays = auto and res.snapshotDays or (fixedSum and fixedSum.snapshotDays),
        recipes = auto and #res.steps or (fixedSum and #(fixedSum.steps or {})) or nil,
        crafts = auto and (res.crafts or 0) or (fixedSum and (fixedSum.crafts or 0)) or nil,
        vendorTotal = auto and res.vendorTotal or (fixedSum and fixedSum.vendorTotal),
        referencePrices = auto and res.referencePrices or (fixedSum and fixedSum.referencePrices),
        matsN = (not auto) and fixedSum and PD.MaterialKindCount(fixedSum.mats) or nil,
        np = auto and CountUnpriced(res) or (fixedSum and CountUnpriced(fixedSum)) or 0,
    }
    local recMode = PD.RecoveryModeActive(PD.cur, auto and res or nil)
    if recMode then
        PD.CopyRecoverySummary(auto and res or fixedSum)
    end
    PD.CopyPlanSummary(auto and res or fixedSum)
    if PD.autoPage == "recovery" and PD.RecoveryModeActive(PD.cur) then
        PD.RowsRecoveryDetail(rows, auto and res or fixedSum)
        return
    end
    local shownSum = auto and res or fixedSum
    notes.plan = shownSum
    if shownSum and (shownSum.specBlocked or 0) > 0 and not (shownSum.blockedSteps and #shownSum.blockedSteps > 0) then
        note(format(L["已按本角色专精过滤 %d 个无法学习的配方"], shownSum.specBlocked), 0.72, 0.72, 0.72)
    end
    if shownSum and not shownSum.referenceOnly and shownSum.blockedSteps and #shownSum.blockedSteps > 0 then
        local names, seen = {}, {}
        for _, b in ipairs(shownSum.blockedSteps) do
            local label = tostring(b.reason or "")
            if label ~= "" and not seen[label] then
                seen[label] = true
                names[#names + 1] = label
            end
        end
        if #names > 0 then
            local ranges = {}
            for i, b in ipairs(shownSum.blockedSteps) do
                if i > 3 then break end
                ranges[#ranges + 1] = format("%d–%d", b.from or 0, b.to or 0)
            end
            warning(format(L["有 %d 个步骤受专精限制（%s）：%s；请在配方页核对专精要求后重新计算。"], #shownSum.blockedSteps,
                table.concat(names, " / "), table.concat(ranges, "、")), 0.95, 0.75, 0.4)
        end
    end
    do
        local G = getGates()
        local goals = (G and type(G.SpecGoals) == "function" and G.SpecGoals(PD.cur, target)) or {}
        if #goals > 0 and #(PD.SpecQuestGoals(PD.cur) or {}) == 0 then
            local goal = goals[1]
            local prof = profEntryOf(PD.cur)
            local pname = (prof and prof.name) or PD.cur
            warning(format(L["%s %d 级起需先完成%s专精任务：%s（%s）"],
                tostring(pname), tonumber(goal.minSkill) or 200, PD.SpecQuestBranch(goal),
                tostring(goal.questName or ""), tostring(goal.zone or "")), 0.95, 0.75, 0.4)
        end
    end
    local cntOf, cntSubOf, costOf, cardOf, whyOf, whyLong, chipOf, roleChipOf, stationChipOf, costBasisOf = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    local rngW = PD.TextW(L["等级范围"], PD.LV_FS)
    local cntW = PD.TextW(L["制作次数"], PD.LV_FS)
    local costW = PD.TextW(L["成本"], PD.LV_FS)
    local stepW = PD.TextW(L["步骤"], PD.LV_FS)
    local cardNeed = 0
    for index, st in ipairs(steps or {}) do
        local rec = PD.StepRecipe(st) or recOf[st[3]]
        local riM
        if rec and (rec.mats or rec.learn) then riM = rec; rec = nil end
        local yellow = (rec and tonumber(rec[8])) or (riM and tonumber(riM.yellow))
        local certain = yellow and st[2] <= yellow
        local count = certain and format(L["%d 次制作"], st[4] or 0)
                              or format(L["~%s 次制作"], tostring(st[4] or 0))
        local cost = ""
        if auto or fixedSum then
            if fixedSum and fixedSum.referenceOnly and not rec and not riM then
                cost,whyOf[st]=L["配方资料待补全"],L["配方资料待补全"]
                whyLong[st]=L["固定攻略参考；逐配方资料待补全。"]
            elseif st.unpricedFallback then
                if st.cost and st.cost > 0 then
                    cost = "≥" .. (ra and ra.MoneyStr and ra.MoneyStr(st.cost) or tostring(st.cost))
                else
                    cost = L["请扫描拍卖行"]
                end
                whyOf[st] = PD.UnpriceWhyShort(st)
                whyLong[st] = PD.UnpriceWhy(st)
            elseif st.unpriced or st.cost == nil then
                if st.cost and st.cost > 0 then
                    cost = "≥" .. (ra and ra.MoneyStr and ra.MoneyStr(st.cost) or tostring(st.cost))
                else
                    cost = L["请核对价格"]
                end
                whyOf[st] = PD.UnpriceWhyShort(st)
                whyLong[st] = PD.UnpriceWhy(st)
            else
                local spend = tonumber(st.cost) or 0
                local production = tonumber(st.productionCost)
                local shown, consumeOnly = production or spend, false
                if production then
                    costBasisOf[st] = L["本步显示所耗材料和学习费用的预算，包含上游自制成本。路线总预算按采购计划汇总，中间产物不重复计费。"]
                    whyLong[st] = format(L["分配到本步的采购预算：%s"], ra and ra.MoneyStr and ra.MoneyStr(spend) or tostring(spend))
                elseif not (res and res.useBagMaterials) and ra and ra.StepConsumeCost then
                    local cc = ra.StepConsumeCost(st)
                    if cc and cc > 0 then shown, consumeOnly = cc, true end
                end
                cost = (st.est and "≈" or "") .. (ra and ra.MoneyStr and ra.MoneyStr(shown) or tostring(shown))
                if consumeOnly then
                    whyLong[st] = spend > 0
                        and format(L["本步显示消耗材料的价值；本步实际新增采购支出 %s。"], ra and ra.MoneyStr and ra.MoneyStr(spend) or tostring(spend))
                        or L["本步显示消耗材料的价值；采购已在前面步骤一次性完成，本步没有新增支出。"]
                end
            end
        end
        local sub
        if clipped and st._clip then
            sub = (format(L[" · 按目标 %d 折算"], target)):gsub("^%s*·%s*", "", 1)
        end
        if st.kind == "specialization_quest" then count, cost, sub = L["专精任务"], "", nil
        elseif st.kind == "essence_conversion" or st.kind == "conversion" then
            local nConv = tonumber(st[4]) or 0
            count = nConv > 0 and format(L["%d 次转换"], nConv) or L["手动转换"]
            cost, sub = "", nil
        elseif st.checkpoint or st[3] == 0 then count, cost, sub = L["实地采矿"], "", nil end
        local tp = trackAll and trackAll.steps[index]
        if tp and tp.casts > 0 and not (st.checkpoint or st[3] == 0 or st.kind == "specialization_quest") then
            count, sub = format("%d/%d", tp.casts, st[4] or 0), nil
        end
        cntOf[st], costOf[st], cntSubOf[st] = count, cost, sub
        rngW = math.max(rngW, PD.TextW(PD.StepRange(st), PD.LV_FS))
        cntW = math.max(cntW, PD.TextW(count, PD.LV_FS),
                        sub and PD.TextW(sub, PD.LV_CNT_SUB_FS) or 0)
        costW = math.max(costW, PD.TextW(cost, PD.LV_FS))
        stepW = math.max(stepW, PD.TextW(tostring(st.stepIndex or st.index or index), PD.LV_FS))
        local cd
        if st.kind == "essence_conversion" or st.kind == "conversion" then
            local c = st.conversion or {}
            local srcName = PD.ItemName(c.inputItemID or st.sourceItem) or "?"
            local dstName = PD.ItemName(c.outputItemID or st.targetItem or st.item) or "?"
            local srcCnt = tonumber(st.sourceCount) or (tonumber(c.inputCount) or 1) * math.max(1, tonumber(st[4]) or 1)
            local dstCnt = tonumber(st.targetCount) or (tonumber(c.outputCount) or 1) * math.max(1, tonumber(st[4]) or 1)
            cd = {
                kind = "auto",
                text = L["精华转换"],
                lines = {
                    { L["右键背包中的精华即可直接转换，无需学习配方。"], 0.78, 0.92, 0.82 },
                    { format("%s ×%d → %s ×%d", srcName, srcCnt, dstName, dstCnt), 0.95, 0.88, 0.62 },
                },
            }
        else
            cd = PD.CardOf(RawRow(st.profession or PD.cur, st[3]) or rec,
                           riM,st.recipe,st.profession or PD.cur)
            if cd then
                local lines = {}
                for k = 1, #cd.lines do lines[k] = cd.lines[k] end
                cd = { kind = cd.kind, text = cd.text, fid = cd.fid, lines = lines, act = cd.act }
            end
        end
        cardOf[st] = cd
        if cd then
            cardNeed = math.max(cardNeed, PD.TextW(cd.text, 11) + 2 * PD.CARD_PAD)
        end
        if PD.StepIsMaterial(st) then
            roleChipOf[st] = { text = L["中间产物"], bg = hostConst("Q_BADGE_MID_BG") }
            if cd then
                cd.lines[#cd.lines + 1] = { PD.StepRole(st), 0.62, 0.80, 0.95 }
            end
        end
        if st.tool and st.toolItem then
            local owned = PD.ToolOwned(st.toolItem)
            chipOf[st] = owned and { text = L["已拥有"], bg = hostConst("Q_BADGE_SHARE_BG") }
                or st.toolBop and { text = L["BoP 制作"], bg = hostConst("Q_BADGE_PRE_BG") }
            if cd then
                cd.lines[#cd.lines + 1] = {
                    owned and L["工具：已在背包中，无需再次制作。"]
                    or st.toolBop and L["工具：拾取绑定，无法购买，须自行制作。"]
                    or L["工具：可购买或制作，制成后保留使用，不会消耗。"],
                    0.58, 0.86, 1 }
            end
        end
        local varRec = riM or rec
        local vLo, vHi = varRec and tonumber(varRec.outputMin), varRec and tonumber(varRec.outputMax)
        if varRec and varRec.variableOutput and vLo and vHi and vLo > 0 and vHi > vLo and cd then
            cd.lines[#cd.lines + 1] = { format(L["每次产量：%d–%d"], vLo, vHi), 0.78, 0.88, 0.96 }
        end
        if not (st.checkpoint or st[3] == 0 or st.kind == "specialization_quest"
            or st.kind == "essence_conversion" or st.kind == "conversion") then
            local stKey = PD.StepStationKey(st, rec, riM)
            local stChip = stKey and PD.StepStationChip(stKey, st.profession or PD.cur) or nil
            if stChip then
                stationChipOf[st] = stChip
                if cd then
                    cd.lines[#cd.lines + 1] = { stChip.tipLine, stChip.tipColor[1], stChip.tipColor[2], stChip.tipColor[3] }
                end
            end
        end
        if cd and st.kind == "specialization_quest" then
            cd.lines[#cd.lines+1] = {L["专精任务：找训练师开启该专精后继续。"]}
        elseif cd and not (st.kind == "essence_conversion" or st.kind == "conversion") and (st.checkpoint or st[3] == 0) then
            cd.lines[#cd.lines+1] = {L["达到目标技能后重新计算"]}
        end
    end
    local rowW = PD.GRID_W
    PD.LV_ROW_W = rowW
    PD.LV_STEP_W = math.ceil(stepW)
    PD.LV_RNG_X = PD.LV_STEP_X + PD.LV_STEP_W + PD.LV_COL_GAP
    PD.LV_CARD_FIXW = math.ceil(math.max(cardNeed, PD.CardFixW()))
    PD.LV_ICON_X = PD.LV_RNG_X + math.ceil(math.max(rngW, PD.LV_CARD_FIXW)) + PD.TBL_RNG_GAP
    PD.LV_NAME_X = PD.LV_ICON_X + PD.TBL_ICON + PD.TBL_NAME_GAP
    PD.LV_CNT_W, PD.LV_COST_W = math.ceil(cntW), math.ceil(costW)
    PD.LV_COST_R = PD.TBL_MAT_RPAD
    PD.LV_COUNT_R = PD.LV_COST_R + PD.LV_COST_W + PD.LV_COL_GAP
    local nameEnd = rowW - PD.LV_COUNT_R - PD.LV_CNT_W - PD.LV_COL_GAP
    local matFloor = PD.TBL_ICON + PD.TBL_MARK_W + PD.TBL_BLK_GAP
    local cap = math.max(PD.TBL_NAME_MIN, nameEnd - PD.LV_NAME_X - PD.TBL_NAME_GAP - matFloor)
    PD.LV_NAME_W = math.min(PD.LV_NAME_FIXW, cap)
    PD.LV_MAT_X = PD.LV_NAME_X + PD.LV_NAME_W + PD.TBL_NAME_GAP
    PD.LV_MAT_W = math.max(0, nameEnd - PD.LV_MAT_X)
    PD.LV_MAT_RIGHT = nameEnd

    local function FitName(s)
        return PD.Fit(s, PD.LV_FS, PD.LV_NAME_W)
    end
    local function FitR(s) return PD.Fit(s, 13, PD.COL_RW - 66) end

    local _wlDs = getDS()
    local _wlRec = getRec()
    local _wlMkt = _wlRec and _wlRec.ResolveMarketCode and _wlRec.ResolveMarketCode(nil, nil) or nil
    local _wlWeekly = (_wlDs and _wlMkt and _wlDs.MarketWatchlist and _wlDs.MarketWatchlist(_wlMkt)) or {}
    local _wlCustom = (_wlRec and _wlRec.GetCustomRecipes and _wlRec.GetCustomRecipes(PD.cur)) or {}
    local _wlExcl = (_wlRec and _wlRec.GetExcludedItems and _wlRec.GetExcludedItems(PD.cur)) or {}
    local function watchHit(itemId, spell)
        if itemId ~= nil then
            local num = tonumber(itemId)
            local hit = (num and _wlWeekly[num]) or _wlWeekly[itemId]
                or (num and _wlWeekly[tostring(num)]) or _wlWeekly[tostring(itemId)]
            if hit then
                local ex = (num and _wlExcl[num]) or _wlExcl[itemId]
                    or (num and _wlExcl[tostring(num)]) or _wlExcl[tostring(itemId)]
                if not ex then return true end
            end
        end
        if spell ~= nil and (_wlCustom[spell] or _wlCustom[tostring(spell)]) then return true end
        return false
    end

    if autoOn and not auto then
        PushHead(rows, L["自动路线不可用"])
        rows[#rows].suffix = PD.AuctionatorStatusText()
        PushGap(rows, 4)
    end

    local guideActivities = not auto and PD.FixedActivityList(PD.cur, target) or {}
    local nextActivity = 1
    if steps and #steps > 0 then
        if auto then
            local warn = {}
            for _, st in ipairs(res.steps or {}) do
                if st.est and not st.unpricedFallback then
                    warn[#warn + 1] = { format(L["技能 %d–%d 的材料需要更新报价；请打开拍卖行完成一次完整扫描后重新计算。"],
                                          st[1], st[2]), 0.95, 0.75, 0.4 }
                end
            end
            for _, g in ipairs(res.gaps or {}) do
                warn[#warn + 1] = { format(L["缺口：%d–%d 无符合筛选的配方（可放宽设置重算）"], g[1], g[2]),
                                    0.95, 0.55, 0.45 }
            end
            local np = CountUnpriced(res)
            if np > 0 and not res.fallbackSteps and not res.looseMats then
                warn[#warn + 1] = { format(L["%d 种材料需要更新报价；请打开拍卖行完成一次完整扫描后重新计算。"], np), 0.95, 0.75, 0.4 }
            end
            for _, w in ipairs(warn) do
                warning(w[1], w[2], w[3], w[4])
            end
            local progress
            if res.planVersion == 2 and ra and ra.HasWork and ra.HasWork(PD.cur) then
                progress = PD.SolverText() or PD.PlanProgressText(res) or L["正在计算升级路线…"]
            end
            PD.lvRouteHead = progress and { progress = progress } or nil
            if PD.solverFallback and not (res and res.exact) then
                PushText(rows, PD.SolverFallbackText(), 14, { 0.95, 0.75, 0.4 })
                PushGap(rows, 2)
            end
            if res.fallbackSteps and res.fallbackSteps > 0 then
                PushText(rows, format(L["%d 步无有价配方，已按缺价兜底：这些步骤的费用为下限"], res.fallbackSteps),
                         14, { 0.95, 0.75, 0.4 })
                PushGap(rows, 2)
            end
            if res.looseMats then
                PushText(rows, format(L["%d 种材料需要更新报价；请打开拍卖行完成一次完整扫描后重新计算。"], np),
                         14, { 0.95, 0.75, 0.4 })
                PushGap(rows, 2)
            end
            if recMode and res and res.recoveryBudgetFallback and (tonumber(res.recoveryBudgetCopper) or 0) > 0 and type(res.recoveryBudgetMinCopper) == "number" then
                local bVal = tonumber(res.recoveryBudgetCopper) or 0
                local minVal = res.recoveryBudgetMinCopper
                local shortVal = tonumber(res.recoveryBudgetShortfallCopper) or math.max(0, minVal - bVal)
                PushText(rows, format(
                    L["预算不足：当前预算 %s 低于全程最低启动资金 %s（还差 %s），已自动展示最低花费路线；可点击顶部「资金预算」调高预算或降低目标等级。"],
                    PD.RecoveryMoney(bVal), PD.RecoveryMoney(minVal), PD.RecoveryMoney(shortVal)
                ), 14, { 0.98, 0.52, 0.38 })
                PushGap(rows, 2)
            end
            PushGap(rows, 4)
        else
            local warn = {}
            if fixedSum and not fixedSum.priced and not fixedSum.referenceOnly then
                warn[#warn + 1] = { L["请打开拍卖行完成一次完整扫描，再重新计算路线。"], 0.95, 0.75, 0.4, warning = true }
            elseif fixedSum then
                local np = CountUnpriced(fixedSum)
                if np > 0 then
                    warn[#warn + 1] = { format(L["%d 种材料需要更新报价；请打开拍卖行完成一次完整扫描后重新计算。"], np), 0.95, 0.75, 0.4, warning = true }
                end
            end
            if clipped then
                warn[#warn + 1] = { format(L["目标 %d 之后的段落已省略，跨目标段的制作数量按比例折算。"], target),
                                    0.7, 0.7, 0.7 }
            end
            for _, w in ipairs(warn) do
                if w.warning then warning(w[1], w[2], w[3], w[4])
                else note(w[1], w[2], w[3], w[4]) end
            end
            PushGap(rows, 4)
        end
        rows[#rows + 1] = { kind = "lvhead", h = 18, col = 1, noTip = true }
        local producedBefore = {}
        for index, st in ipairs(steps) do
            if not auto then
                nextActivity = PD.PushFixedActivitiesThrough(rows, guideActivities, nextActivity, tonumber(st[1]), curLv)
            end
            local rec = PD.StepRecipe(st) or recOf[st[3]]
            local ri = nil
            if rec and (rec.mats or rec.learn) then
                ri = rec
                rec = nil
            end
            local mats = (rec and rec[12]) or (ri and ri.mats) or {}
            local blocks, _, cut = PD.PackMats(mats, PD.LV_MAT_W)
            for _, b in ipairs(blocks or {}) do
                if b.id then
                    if producedBefore[b.id] then
                        b.tag = L["产物"]
                    else
                        local bagMode = res and res.useBagMaterials
                        local have = 0
                        if bagMode then
                            local seed = res and res.seedInventory or {}
                            local XPe = getExec()
                            local live = XPe and XPe.BagCount and XPe.BagCount(b.id) or nil
                            have = live or tonumber(seed[b.id]) or 0
                        end
                        if have > 0 then b.tag = L["库存"] end
                    end
                end
            end
            local nm = PD.StepName(st)
            local src
            if rec or st.recipe then
                src = PD.LevelSrc(rec, st.profession or PD.cur, st.recipe, true)
            end
            if st.profession and st.profession ~= PD.cur then
                local pro = profEntryOf(st.profession)
                src = (pro and pro.name or st.profession) .. " · " .. (st.reason == "secondary" and L["联合升级"] or L["制作材料"])
            elseif st.reason == "material" then src = L["制作材料"] end
            if st.kind == "specialization_quest" then src = L["专精任务"]
            elseif st.kind == "essence_conversion" or st.kind == "conversion" then src = L["手动完成后继续"]
            elseif st.checkpoint or st[3] == 0 then src = L["不预先计入尚未采到的矿石"] end
            if (rec and rec.clientPending) or (ri and ri.clientPending) then src = L["客户端数据待读取"] end
            if shownSum and shownSum.referenceOnly and not rec and not ri then src=L["配方资料待补全"] end
            local segLo = tonumber(st.displaySkill) or tonumber(st[1])
            local segHi = tonumber(st.displaySkill) or tonumber(st.goalSkill) or tonumber(st[2])
            local stepLv = _learned and _learned[st.profession or PD.cur]
            local actualLv = stepLv and stepLv.cur or curLv
            local over = (actualLv ~= nil and segHi ~= nil and segHi < actualLv) or nil
            local passed = (greyOn and over) or nil
            local pout = (rec and rec[2]) or (ri and ri.makes) or st.item
            if pout then producedBefore[pout] = true end
            local stChip = stationChipOf[st]
            local chipReserve = 0
            local bGap = hostConst("Q_BADGE_GAP", 4)
            local bPad = PD.CARD_PAD or hostConst("Q_BADGE_PAD", 4)
            local function addChipReserve(ch)
                if type(ch) == "table" and type(ch.text) == "string" and ch.text ~= "" then
                    chipReserve = chipReserve + math.ceil(PD.TextW(ch.text, 11) + bPad * 2) + bGap
                end
            end
            addChipReserve(chipOf[st])
            addChipReserve(roleChipOf[st])
            addChipReserve(stChip)
            local nameW = chipReserve > 0 and math.max(66, PD.LV_NAME_W - chipReserve) or PD.LV_NAME_W
            rows[#rows + 1] = {
                kind = "row", h = PD.TBL_H, col = 1, lvstep = true, fs = PD.LV_FS,
                passed = passed, over = over,
                trackCur = (trackAll and trackAll.current == index) and true or nil,
                it = (st.kind == "essence_conversion" or st.kind == "conversion") and st.item and {st.item}
                     or (rec and rec[2]) and { rec[2] }
                     or ((ri and ri.makes) and { ri.makes } or nil),
                icon = ((not rec) and ri and not ri.makes or shownSum and shownSum.referenceOnly and not rec and not ri) and SpellIcon(st[3]) or nil,
                tipExtra = (rec and rec[2])
                           and function() return PD.PriceTipLines(rec[2], rec[12], { skipSources = true, leveling = true }) end
                           or ((ri and ri.makes and ri.mats)
                               and function() return PD.PriceTipLines(ri.makes, ri.mats, { skipSources = true, leveling = true }) end
                               or nil),
                noTip = true,
                stepIndex = st.stepIndex or st.index or index,
                rng = PD.StepRange(st),
                text = PD.Fit(nm, PD.LV_FS, nameW),
                nameW = nameW,
                src = src,
                cnt = cntOf[st] or format(L["~%s 次制作"], tostring(st[4])),
                cntSub = cntSubOf[st],
                cost = costOf[st] or "",
                costBasis = costBasisOf[st],
                costWhy = whyLong[st] or (((tonumber(st.cost) or 0) <= 0 and (st[4] or 0) > 0)
                    and L["本步材料来自背包库存或前面步骤自制的中间产物，因此没有新增采购支出。"] or nil),
                costWhyShort = whyOf[st],
                role = PD.StepRole(st),
                toolChip = chipOf[st],
                roleChip = roleChipOf[st],
                stationChip = stChip,
                stationKey = stChip and stChip.stationKey or nil,
                watchSell = watchHit(pout, st[3]),
                _mats = mats,
                blocks = blocks, matCut = cut,
                sbVals = rec and PD.RecipeColors(rec.orange or rec.learn or rec[7],
                                                 rec.yellow or rec[8], rec.green or rec[9], rec.grey or rec[10])
                         or ri and PD.RecipeColors(ri.orange or ri.learn, ri.yellow, ri.green, ri.grey),
                sbLo = segLo, sbHi = segHi,
                card = cardOf[st],
                act = auto and st[3] ~= 0 and function(_, button)
                    local profession = st.profession or PD.cur
                    if button == "RightButton" then PD.ChangeRecipePolicy(profession, st[3], true)
                    else PD.autoPage = "exclusions"; PD.RequestRender() end
                end or nil,
            }
            if stChip then
                local baseTip = rows[#rows].tipExtra
                local stTipLine, stTipCol = stChip.tipLine, stChip.tipColor
                rows[#rows].tipExtra = function()
                    local lines = {}
                    if baseTip then
                        local extra = baseTip()
                        for _, line in ipairs(extra or {}) do lines[#lines + 1] = line end
                    end
                    lines[#lines + 1] = { stTipLine, stTipCol[1], stTipCol[2], stTipCol[3] }
                    return lines
                end
            end
            local recText = recMode and PD.StepRecoveryText(st) or nil
            if recText then
                local baseTip = rows[#rows].tipExtra
                rows[#rows].tipExtra = function()
                    local lines = {}
                    if baseTip then
                        local extra = baseTip()
                        for _, line in ipairs(extra or {}) do lines[#lines + 1] = line end
                    end
                    lines[#lines + 1] = { recText, 0.55, 0.85, 0.6 }
                    return lines
                end
            end
            if fishRoute then
                PD.RowsFishAreas(rows, st.fishing or st.fishMaterials, st.fishingAreas, 1)
            end
        end
    end
    if not auto then PD.PushFixedActivitiesThrough(rows, guideActivities, nextActivity, nil, curLv) end
    if trackAll then
        for _, spec in ipairs(rows) do
            if spec.trackCur then spec.cur = true; break end
        end
    elseif PD.Setting("hlCurrent") and curLv ~= nil then
        for _, spec in ipairs(rows) do
            if spec.lvstep and spec.over == nil then
                spec.cur = true
                break
            end
        end
    end
    local diagnosticPlan=res or fixedSum
    if diagnosticPlan then
        local count = #notes.warnings
        PD.PlanDiagnostics(warning, diagnosticPlan)
        if #notes.warnings > count then
            warning(L["请在配方页核对上述限制，更新资料或调整设置后重新计算。"])
        end
    end
end

function PD.FormulaStockText(entry)
    if entry.unlimited and entry.limited then return L["商人库存：固定售卖及限量刷新"] end
    if entry.unlimited then return L["商人库存：固定售卖（不限量）"] end
    if entry.limited then return L["商人库存：限量刷新"] end
    if entry.stockUnknown or #(entry.vendorOffers or {}) > 0
       or (entry.sources and #(entry.sources.vendors or {}) > 0) then
        return L["请向商人确认现货"]
    end
end

function PD.ToolOwned(itemID)
    local G = getGates()
    return (G and G.ToolOwned and G.ToolOwned(itemID)) or false
end

function PD.FormulaStockChip(entry)
    if entry.unlimited and entry.limited then
        return { text = L["不限量+限量"], color = { 0.98, 0.82, 0.45 } }
    end
    if entry.unlimited then
        return { text = L["不限量"], color = { 0.55, 0.90, 0.62 } }
    end
    if entry.limited then
        return { text = L["限量刷新"], color = { 0.98, 0.82, 0.45 } }
    end
    if entry.stockUnknown or #(entry.vendorOffers or {}) > 0
       or (entry.sources and #(entry.sources.vendors or {}) > 0) then
        return { text = L["请向商人确认现货"], color = { 0.68, 0.72, 0.78 } }
    end
end

function PD.FormulaBlockedText(entry)
    if not (entry.blocked or entry.usable==false) then return end
    local reason=entry.reason
    if reason == "formulaAuctionSupplyUnknown" then
        local warning=PD.ReplicateScanWarning()
        if warning then return warning end
        local AB = getBridge()
        if AB and AB.FullScanSnapshotStatus then
            return L["本次完整扫描未能核实此图纸的库存，请重新扫描或核对购买来源。"]
        end
        local enabled = AB
            and AB.ReplicateScanEnabled
            and AB.ReplicateScanEnabled()

        if enabled == false then
            return PD.AHReplicateFix()
        elseif enabled == nil then
            return PD.AHReplicateFix()
        end
    end
    if reason=="learningDataMissing" or reason=="learningRequirementsUnknown" then
        return L["资料待补"].."："..PD.LearningGapText({spell=entry.spell,item=entry.id,missingReasons=entry.missingReasons})
    elseif reason=="formulaLimited" or reason=="limitedFormulaDisabled" then
        return L["限量商人图纸未开启；可在设置中开启「允许限量商人图纸」，或使用拍卖行图纸。"]
    end
    local E=getEco()
    local text=E and E.DiagnosticText and E.DiagnosticText(reason)
    return text and text~=reason and text or L["此图纸尚未取得且没有可靠购买来源；固定路线仅供参考。"]
end

function PD.RowsFormulaShop(rows, data, foldKey, represented)
    local formulas = data.formulas or {}
    local hasTraining,count=false,0
    for _,entry in ipairs(formulas) do
        if not (represented and represented[entry.id]) then
            count=count+1
            if entry.source=="trainer" then hasTraining=true end
        end
    end
    if count>0 or #formulas==0 then
        PushHead(rows, format(hasTraining and L["学习费用（%d 项）"] or L["图纸（%d 种）"], count), 1)
        if foldKey then
            rows[#rows].foldKey = foldKey
            if PD.FoldOn(foldKey) then return end
        end
    end
    if #formulas == 0 then
        PushText(rows, L["没有需要购买的图纸。"], 14, C_GREY, 1)
        return
    end
    local ra = raMod()
    local function money(value)
        return type(value) == "number" and (ra and ra.MoneyStr and ra.MoneyStr(value, "copper") or tostring(value)) or L["请核对价格"]
    end
    for _, entry in ipairs(formulas) do
        local parent=rows
        local rows={}
        local function sourceRow(text, lines, act)
            rows[#rows + 1] = {kind = "row", h = PD.ROW_H1, col = 1, fs = 11,
                text = text, lines = lines, act = act}
        end
        if entry.source=="trainer" then
            local spell=entry.spell or entry.recipe and entry.recipe.spell or 0
            local name=C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spell)
                or GetSpellInfo and GetSpellInfo(spell) or format(L["技能 #%d"],spell)
            local tlines=PD.TeachLines(spell)
            local tcnt=PD.TeachInfo(spell)
            local lines={{L["训练师"]},{L["此步骤采用已确认的训练师学习路径，无需购买教材。"],0.7,0.7,0.7}}
            local links
            if tlines then
                for _,line in ipairs(tlines) do lines[#lines+1]=line end
                links={{text=format(L["训练师 %d 位"],tcnt or 1),lines=tlines,
                    color={0.58,0.86,1},act=PD.TeachAct(spell)}}
            end
            rows[#rows+1]={kind="row",h=PD.ROW_H,col=1,text=name,links=links,
                tag={text=L["训练师"],color=PD.TAG_INK.vendor},right2=money(entry.cost),
                lines=lines}
            if entry.costComplete==false then PushText(rows,L["请打开训练师页面核对学习费用。"],11,C_GREY,1) end
        else
        local id, count = entry.id, entry.count or 1
        local sm = getMerge()
    if entry.recipe and sm and sm.Fill then sm.Fill(entry.recipe) end
        local src = {}
        for key,value in pairs(entry.sources or (entry.recipe and entry.recipe.source) or {}) do src[key]=value end
        if #(src.vendors or {})==0 and #(entry.vendorOffers or {})>0 then
            local seen={};src.vendors={}
            for _,offer in ipairs(entry.vendorOffers) do
                if offer.npcID and not seen[offer.npcID] then
                    seen[offer.npcID]=true
                    local faction=offer.faction
                    src.vendors[#src.vendors+1]={id=offer.npcID,name=offer.name or offer.npcName,
                        side=faction=="A" and "a" or faction=="H" and "h" or nil}
                end
            end
        end
        local drops = src.drops or {}
        local dropEnts = PD.DropEntries(src)
        local hasLoc = #dropEnts > 0
        local chipText = src.skill and format(L["技能 %s"], tostring(src.skill)) or nil
        local links = {}
        local vendors = PD.VendorListOf(src)
        if #vendors > 0 then
            local vEnts = PD.VendorEntries(src)
            local vtext = format(L["商人 %d 处"], #vendors)
            if #vEnts == 0 then vtext = vtext .. " · " .. L["暂无坐标"] end
            local vlines = PD.VendorLines(src, entry.id)
            links[#links + 1] = {
                text = vtext,
                lines = vlines,
                color = (#vEnts > 0) and { 0.58, 0.86, 1 } or { 0.62, 0.62, 0.62 },
                act = (#vEnts > 0) and PD.VendorAct(src) or function() end,
            }
        elseif #drops > 0 then
            local stext = format(L["掉落 %d 处"], #drops)
            if not hasLoc then stext = stext .. " · " .. L["暂无坐标"] end
            links[#links + 1] = {
                text = stext,
                lines = PD.DropLines(src),
                color = hasLoc and { 0.98, 0.82, 0.35 } or { 0.62, 0.62, 0.62 },
                act = hasLoc and PD.DropAct(src) or function() end,
            }
        else
            links[#links + 1] = { text = L["掉落未知"], color = { 0.62, 0.62, 0.62 },
                                  act = function() end }
        end
        local stockChip = PD.FormulaStockChip(entry)
        local stockInline = stockChip ~= nil and #vendors > 0
        if stockInline then
            links[#links + 1] = { text = stockChip.text, chip = true, color = stockChip.color }
        end
        local priceLine = format(L["拍卖行：%s · NPC：%s"], money(entry.ahPrice), money(entry.vendorPrice))
        local stock = PD.FormulaStockText(entry)
        local lines = {{priceLine}}
        if #vendors>0 and #drops>0 then
            for _,line in ipairs(PD.DropLines(src)) do lines[#lines+1]=line end
        end
        for _, line in ipairs(PD.AuctionSupplyLines(entry)) do lines[#lines + 1] = line end
        if stock and not stockInline and entry.limited then lines[#lines + 1] = {stock, 0.95, 0.75, 0.4} end
        local blockedText=PD.FormulaBlockedText(entry)
        if blockedText then lines[#lines + 1] = {blockedText, 1, 0.5, 0.4} end
        if entry.source=="acquire" then
            for _,offer in ipairs(entry.acquisitionOffers or {}) do
                lines[#lines+1]={PD.FormulaCostText(offer),0.95,0.75,0.4}
            end
        end
        if #vendors == 0 then
            for _, offer in ipairs(entry.vendorOffers or {}) do
                local quantity = offer.quantity or offer.bundleSize or 1
                local unit = offer.unit or (type(offer.price) == "number" and offer.price / quantity)
                local name = offer.name or offer.npcName
                name = name or (offer.npcID and format(L["商人 NPC #%d"], offer.npcID)) or L["商人"]
                local stockUnknown=offer.stockUnknown==true or offer.stockStatus=="unknown"
                local limited=not stockUnknown and (offer.limited or offer.unlimited==false or offer.stockStatus=="limited"
                    or type(offer.stock)=="number" and offer.stock>=0)
                local stockText = offer.unlimited and L["不限量"]
                    or (limited and L["限量刷新"] or L["请向商人确认现货"])
                local exchange=(offer.currencyID or 0)>0 or offer.hasExtendedCost
                    or #(offer.currencies or {})>0 or #(offer.costItems or {})>0
                local priceText = exchange and PD.FormulaCostText(offer) or money(unit)
                lines[#lines + 1] = {format(L["%s：%s · %s"], name, priceText, stockText), 0.82, 0.85, 0.90}
            end
        end
        local selected = PD.PurchaseSourceKind(entry)
        local tagKind = (selected == "vendor" or selected == "npc") and "vendor"
            or ((selected == "ah" or selected == "auction") and "ah" or "none")
        local tag = tagKind == "vendor" and L["NPC购买"]
            or (tagKind == "ah" and L["拍卖行"] or L["尚无购买来源"])
        if selected=="acquire" then tag=PD.PurchaseSource(entry) end
        if tagKind=="none" and blockedText then
            if entry.reason=="limitedFormulaDisabled" or entry.reason=="formulaLimited"
                or entry.reason=="bindOnPickupFormulaDisabled" or entry.reason=="dropFormulaDisabled"
                or entry.reason=="currencyFormulaDisabled"
                or entry.reason=="questRecipeExcluded" or entry.reason=="questTrainerExcluded"
                or entry.reason=="questVendorExcluded"
                or entry.reason=="instanceVendorExcluded" or entry.reason=="instanceTrainerExcluded" then
                tag=L["采购受设置限制"]
            elseif entry.reason=="learningDataMissing" or entry.reason=="learningRequirementsUnknown" then
                tag=L["资料待补"]
            elseif entry.learningStatus=="blocked" then tag=L["条件未满足"] end
        end
        local priced = not (entry.unpriced or type(entry.cost) ~= "number")
        local acquisitionCost=selected=="acquire" and
            ((type(entry.cost)=="number" and entry.cost>0 and (money(entry.cost).." · ") or "")
                ..L["获取或兑换总成本未确认"])
        rows[#rows + 1] = {kind = "row", h = PD.ROW_H, col = 1, it = id and {id} or nil,
            text = PD.Fit(id and PD.ItemName(id) or L["未知图纸"], 13, (PD.splitLW or PD.COL_LW) - 130),
            chip = chipText and {text = chipText} or nil,
            links = links,
            tag = {text = tag, color = PD.TAG_INK[tagKind]}, right = format("×%d", count),
            right2 = acquisitionCost or priced and money(entry.cost) or priceLine,
            lines = lines, tipExtra = function() return lines end}
        if stock and not stockInline then PushText(rows, stock, 11, C_GREY, 1) end
        if entry.limited then PushText(rows, L["限量商人报价仅作参考，不能保证到访时有货。"], 11, C_GREY, 1) end
        if entry.questOnly then sourceRow(L["仅任务来源"], {{L["仅任务来源"]}}) end
        for _,quest in ipairs(src.quests or {}) do
            local title=quest.name or (quest.id and ("#"..quest.id)) or L["任务"]
            local drop={drops={{id=quest.npcID,npc=quest.npc or title,zone=quest.zone}}}
            local entries=PD.DropEntries(drop)
            local act=quest.loc and function() PD.MarkVendorLoc(quest.loc) end
                or (#entries>0 and PD.DropAct(drop) or nil)
            sourceRow(format(L["任务：%s"],title).." · "..(act and L["点击定位"] or L["暂无坐标"]),
                {{title}},act)
        end
        if blockedText then PushText(rows, blockedText, 11, {1, 0.5, 0.4}, 1) end
        end
        local targets=represented and represented[entry.id]
        if targets then
            for _,target in ipairs(targets) do
                for _,detail in ipairs(rows) do
                    if detail.it and detail.it[1]==entry.id then
                        target.links,target.chip=detail.links,detail.chip
                    elseif detail.act then
                        target.links=target.links or {}
                        target.links[#target.links+1]={text=detail.text,lines=detail.lines,act=detail.act}
                    elseif detail.text then target.lines[#target.lines+1]={detail.text,.95,.75,.4} end
                    for _,line in ipairs(detail.lines or {}) do target.lines[#target.lines+1]=line end
                end
            end
        else
            for _,row in ipairs(rows) do parent[#parent+1]=row end
        end
    end
end

function PD.TripGroups(data)
    local seen, order, ah, other = {}, {}, {}, {}
    local unassigned = { items = {}, total = 0 }
    if type(data) ~= "table" then return order, ah, other, unassigned end
    for _, e in ipairs(data.mats or {}) do
        local id = e.id or e[1]
        local n = e.count or e[2] or 0
        local source=PD.PurchaseSourceKind(e)
        if source=="vendor" or source=="npc" then
            local npc = e.npcID
            if type(npc) ~= "number" or npc <= 0 or npc % 1 ~= 0 then npc = nil end
            local g = unassigned
            if npc and id then
                g = seen[npc]
                if not g then
                    g = { npcID = npc, items = {}, total = 0 }
                    seen[npc] = g
                    order[#order + 1] = g
                end
            end
            local unit = e.unit
            local cost = e.cost
            local item={}
            for key,value in pairs(e) do item[key]=value end
            item.id,item.n,item.count,item.unit,item.cost=id,n,n,unit,cost
            item.npcID = npc
            g.items[#g.items + 1] = item
            g.unpriced = g.unpriced or e.unpriced or type(cost) ~= "number"
            if not e.unpriced and type(cost) == "number" then g.total = g.total + cost end
        elseif source=="ah" or source=="auction" then
            ah[#ah + 1] = e
        else
            other[#other+1]=e
        end
    end
    table.sort(order, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return (a.npcID or 0) < (b.npcID or 0)
    end)
    return order, ah, other, unassigned
end

local function TripMapName(loc)
    if type(loc) ~= "table" then return "" end
    local mid = loc[2]
    if mid and C_Map and C_Map.GetMapInfo then
        local ok, mi = pcall(C_Map.GetMapInfo, mid)
        if ok and type(mi) == "table" and mi.name and mi.name ~= "" then return mi.name end
    end
    local ds = getDS()
    local zn = loc[1] and ds and ds.RawText and ds.RawText("zone", loc[1])
    if type(zn) == "string" and zn ~= "" then return zn end
    return PD.CampZoneName(loc[1], "")
end

function PD.PushTripGroups(rows, data)
    local groups, ah, other, unassigned = PD.TripGroups(data)
    local ra = raMod()
    local money, unpriced = unassigned.total, unassigned.unpriced
    for _, g in ipairs(groups) do
        money = money + (g.total or 0)
        unpriced = unpriced or g.unpriced
    end
    PushHead(rows, format(L["材料（%d 种）· 按商人采购"], PD.MaterialKindCount(type(data) == "table" and data.mats or {})), 1)
    local totalText = unpriced and L["请核对价格"] or (ra and ra.MoneyStr and ra.MoneyStr(money, "copper") or tostring(money or 0))
    rows[#rows].right = #unassigned.items > 0
        and format(L["NPC采购合计：%s"], totalText)
        or format(L["%d 位商人 · %s"], #groups, totalText)
    PushText(rows, L["按本路线选定的货源分组；点击商人条目在地图上定位。"], 11, C_GREY, 1)
    local ds = getDS()
    for _, g in ipairs(groups) do
        local npc = g.npcID and ds and ds.Npc and ds.Npc(g.npcID)
        local name = (g.npcID and ds and ds.RawText and ds.RawText("npc", g.npcID))
            or (npc and npc.name)
            or (g.npcID and format(L["商人 NPC #%d"], g.npcID))
            or L["位置未收录的商人"]
        local sp = npc and npc.spawns and npc.spawns[1]
        local aid = sp and (sp.areaID or sp.zoneID) or nil
        local loc = sp and (sp.uiMapID or aid) and { aid, sp.uiMapID, sp.x, sp.y } or nil
        local hasLoc = type(loc) == "table"
        PushHead(rows, name, 1)
        rows[#rows].right = hasLoc and format("%s %.1f, %.1f", TripMapName(loc), loc[3] or 0, loc[4] or 0)
                               or L["位置未收录"]
        rows[#rows].suffix = format(L["%d 种 · %s"], PD.MaterialKindCount(g.items),
            g.unpriced and L["请核对价格"] or (ra and ra.MoneyStr and ra.MoneyStr(g.total or 0, "copper") or tostring(g.total or 0)))
        if hasLoc then
            local locH = loc
            rows[#rows].act = function() PD.MarkVendorLoc(locH) end
        end
        for _, it in ipairs(g.items) do
            local extra = {}
            if it.bundleSize and it.bundleSize > 1 then
                extra[1] = { format(L["每组 %d 件"], it.bundleSize), 0.7, 0.7, 0.7 }
            end
            PD.ShopMatRow(rows, it, data, true, extra, true)
        end
    end
    if #unassigned.items > 0 then
        PushHead(rows, L["NPC采购（未指定商人）"], 1)
        rows[#rows].right = format(L["%d 种 · %s"], PD.MaterialKindCount(unassigned.items),
            unassigned.unpriced and L["请核对价格"] or (ra and ra.MoneyStr and ra.MoneyStr(unassigned.total, "copper") or tostring(unassigned.total or 0)))
        for _, entry in ipairs(unassigned.items) do PD.ShopMatRow(rows, entry, data, true) end
    end
    if #ah > 0 then
        local ahMoney, ahUnpriced = 0, false
        for _, e in ipairs(ah) do
            if e.unpriced or type(e.cost) ~= "number" then ahUnpriced = true
            else ahMoney = ahMoney + e.cost end
        end
        PushHead(rows, format(L["拍卖行（%d 种）"], PD.MaterialKindCount(ah)), 1)
        rows[#rows].right = ahUnpriced and L["请扫描拍卖行"] or (ra and ra.MoneyStr and ra.MoneyStr(ahMoney, "copper") or tostring(ahMoney or 0))
        for _, e in ipairs(ah) do
            local before = #rows
            PD.ShopMatRow(rows, e, data, true,
                { { L["本路线选择从拍卖行购买。"], 0.7, 0.7, 0.7 } })
            local row = rows[before + 1]
            if row then row.tag = { text = L["拍卖行"], color = PD.TAG_INK.ah } end
        end
    end
    if #other > 0 then
        PushHead(rows, L["来源待确认"], 1)
        for _,entry in ipairs(other) do PD.ShopMatRow(rows,entry,data,true) end
    end
    return nil
end

function PD.ShopMatSeg(data, id)
    local fa = (data.firstAt or {})[id]
    if not fa then return nil end
    for _, st in ipairs(data.steps or {}) do
        if st[1] <= fa and fa <= st[2] then return st end
    end
    return nil
end

function PD.ShopMatRow(rows, e, data, priced, extraTip, final)
    local lw = PD.splitLW or PD.COL_LW
    local id = e.id or e[1]
    local n = tonumber(e.count) or tonumber(e[2]) or 0
    local used = tonumber(e.have) or (not e.netDemand and tonumber(e.used)) or 0
    local need = tonumber(e.need) or (n + used)
    local cost = tonumber(e.cost) or 0
    local unpriced = e.unpriced or type(e.cost) ~= "number"
    local unit = tonumber(e.unit) or (n > 0 and cost / n or 0)
    local seg = PD.ShopMatSeg(data, id)
    local sub
    if seg then sub = format(L["首用于 %d–%d 段"], seg[1], seg[2]) end
    local ra = raMod()
    local right, right2
    if priced and not unpriced then
        right = format(L[e.averageQuote and "×%d · 均价 %s" or "×%d · %s"], n or 0, ra and ra.MoneyStr and ra.MoneyStr(unit, "copper") or tostring(unit or 0))
        right2 = ra and ra.MoneyStr and ra.MoneyStr(cost, "copper") or tostring(cost or 0)
    else
        right = format("×%d", n or 0)
        right2 = unpriced and PD.UnpriceShort(e) or nil
    end
    local tip = { { format(L["本行采购：%d 件"], n or 0) },
                  unpriced
                      and { PD.UnpriceWhy(e, id), 0.95, 0.75, 0.4 }
                      or { format(L["约 %s"], ra and ra.MoneyStr and ra.MoneyStr(cost, "copper") or tostring(cost or 0)), 1, 0.82, 0 },
                  { sub or "", 0.7, 0.7, 0.7 } }
    for _, line in ipairs(PD.AuctionSupplyLines(e)) do tip[#tip + 1] = line end
    if used and used > 0 then
        tip[#tip + 1] = { format(L["背包已有 %d 件，已从采购数量中扣除。"], used), 0.42, 0.94, 0.62 }
    end
    if extraTip then
        for _, line in ipairs(extraTip) do tip[#tip + 1] = line end
    end
    local source=PD.PurchaseSourceKind(e)
    if source=="vendor" or source=="npc" then
        tip[#tip + 1] = { L["本路线选择从商人购买这部分材料。"], 0.42, 0.94, 0.62 }
        local used=tonumber(e.usedCount or e.actualNeed)
        if not used and not e.have and type(e.need)=="number" and e.need<(n or 0) then
            local receipts=0
            for _,entry in ipairs(data.mats or {}) do
                if (entry.id or entry[1])==id then receipts=receipts+1 end
            end
            if receipts==1 then used=e.need end
        end
        if not e.unavailable and used and used>=0 and used<(n or 0) then
            tip[#tip+1]={format(L["本行用于路线：%d 件；整包余量：%d 件。"],used,n-used),0.7,0.7,0.7}
        end
        local stock=PD.FormulaStockText(e)
        if stock then tip[#tip+1]={stock,0.95,0.75,0.4} end
        if e.npcID then tip[#tip + 1] = { format(L["商人 NPC #%d"], e.npcID), 0.7, 0.7, 0.7 } end
        if e.bundleSize then tip[#tip + 1] = { format(L["每组 %d 件"], e.bundleSize), 0.7, 0.7, 0.7 } end
        local priceHint = PD.PurchasePriceHint(e)
        if priceHint then tip[#tip + 1] = { priceHint, 0.95, 0.75, 0.4 } end
    end
    local ds = getDS()
    local sp = (source == "vendor" or source == "npc")
        and e.npcID and ds and ds.Npc and ds.Npc(e.npcID)
    sp = sp and sp.spawns and sp.spawns[1] or nil
    local vAid = sp and (sp.areaID or sp.zoneID) or nil
    local vendorLoc = sp and (sp.uiMapID or vAid) and { vAid, sp.uiMapID, sp.x, sp.y } or nil
    rows[#rows + 1] = {
        kind = "row", h = PD.ROW_H2, col = 1, it = { id },
        fs = PD.ROW2_FS, bFs = PD.ROW2_SUB_FS, iconPx = PD.ROW2_ICON,
        text = PD.Fit(PD.ItemName(id), PD.ROW2_FS, lw - 130),
        sub = sub,
        tag = { text = e.tool and L["工具"] or e.spec and L["专精任务"] or PD.PurchaseSource(e),
                color = PD.TagInkOf(e) },
        right = right,
        right2 = right2,
        lines = tip,
        act = type(vendorLoc) == "table" and function() PD.MarkVendorLoc(vendorLoc) end or nil,
        purchaseSource = source, purchaseCount = n, purchaseCost = e.cost,
    }
    if e.spec then
        tip[#tip + 1] = { L["这是专精任务要交的材料，只在到达门槛时消耗一次。"], 0.95, 0.75, 0.4 }
    end
    if e.tool then
        tip[#tip + 1] = { L["这是路线所需的工具，购买或制成后保留使用，不会消耗。"], 0.58, 0.86, 1 }
    end
end

local function RecoveryPricePair(itemID, fee)
    local rec = getRec()
    local ra = raMod()
    local npc = rec and rec.NPCSellPriceOf and rec.NPCSellPriceOf(itemID) or nil
    local ahGross = ra and ra.AHPriceOf and ra.AHPriceOf(itemID) or nil
    local ahNet = (type(ahGross) == "number" and ahGross > 0)
        and math.floor(ahGross * (100 - (tonumber(fee) or 5)) / 100 + 1e-9)
        or nil
    return npc, ahGross, ahNet
end

local function RecoveryItemBound(itemID)
    return PD.IsRecoveryItemBound(itemID)
end

function PD.WatchColumns()
    local cols = {
        { key = "enabled", fs = "b2", value = "enabledText", text = L["是否启用"], w = 62, align = "CENTER" },
        { key = "grade",   fs = "c2", value = "gradeText",   text = L["评级"],     w = 38, align = "RIGHT", sortKey = "grade", arrow = 1, zone = "hsOwn" },
        { key = "avg",     fs = "c",  value = "avgText",     text = L["日均"],     w = 62, align = "RIGHT", sortKey = "avg",   arrow = 2, zone = "hsTot" },
        { key = "cost",    fs = "d",  value = "costText",    text = L["成本"],     w = 80, align = "RIGHT", sortKey = "cost",  arrow = 3, zone = "hsCraft" },
        { key = "npc",     fs = "e",  value = "npcText",     text = L["卖店"],     w = 80, align = "RIGHT", sortKey = "npc",   arrow = 4, zone = "hsGap" },
        { key = "npcmargin", fs = "h1", value = "npcGapText", text = L["卖店差价"], w = 80, align = "RIGHT", sortKey = "npcmargin", arrow = 6, zone = "wlz6", twoLine = true, pctFs = "h3", pctValue = "npcPctText" },
        { key = "ah",      fs = "f",  value = "ahText",      text = L["拍卖"],     w = 80, align = "RIGHT", sortKey = "ah",    arrow = 5, zone = "wlz" },
        { key = "ahmargin",  fs = "h2", value = "ahGapText",  text = L["拍卖差价"], w = 80, align = "RIGHT", sortKey = "ahmargin",  arrow = 7, zone = "wlz7", twoLine = true, pctFs = "h4", pctValue = "ahPctText" },
    }
    for i = 1, #cols do
        local c = cols[i]
        if c.sortKey then
            c.act = function()
                local key = c.sortKey
                if PD.wlSort ~= key then
                    PD.wlSort, PD.wlSortDesc = key, false
                elseif not PD.wlSortDesc then
                    PD.wlSortDesc = true
                else
                    PD.wlSort, PD.wlSortDesc = nil, false
                end
                PD.RequestRender(true)
            end
        end
    end
    local right = 6
    for i = #cols, 1, -1 do
        local c = cols[i]
        c.r = right
        right = right + c.w
    end
    cols.nameR = right + 8
    return cols
end

function PD.PaintWatchColumns(r, spec, h, padL)
    local head = (spec.kind == "colhead")
    local cols = spec.watchCols
    local fontPath = getFont() or "Fonts\\FRIZQT__.TTF"
    local flags = (getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE")) or "OUTLINE"
    local nameW = math.max(0, (r:GetWidth() or 0) - cols.nameR - (padL or 6))
    r.a:ClearAllPoints()
    r.a:SetPoint("LEFT", r, "LEFT", (padL or 6), 0)
    r.a:SetWidth(math.max(1, nameW))
    r.a:SetWordWrap(false)
    r.a:SetJustifyH("LEFT")
    if head then
        r.a:SetTextColor(Unpack(C_GREY))
        r.a:SetText(spec.text or "")
    else
        if spec.nameColor then r.a:SetTextColor(Unpack(spec.nameColor)) end
        r.a:SetText(PD.Fit(spec.text or "", 14, nameW))
    end
    r.b:SetText("")
    r.b:SetWidth(0)
    r.dv:SetText("")
    r.dv:Hide()
    for i = 1, #cols do
        local c = cols[i]
        local fs = r[c.fs]
        fs:SetFont(fontPath, 14, flags)
        fs:SetWordWrap(false)
        fs:SetJustifyH(c.align or "RIGHT")
        fs:ClearAllPoints()
        fs:SetPoint("RIGHT", r, "RIGHT", -c.r, 0)
        if head then
            if c.key == "enabled" then
                fs:ClearAllPoints()
                fs:SetPoint("CENTER", r, "RIGHT", -(c.r + c.w / 2), 0)
            end
            fs:SetWidth(PD.TextW(c.text, 14) + 2)
            fs:SetText(c.text)
            if c.sortKey and PD.wlSort == c.sortKey then
                local _nr, _ng, _nb = PD.NavAccent()
                fs:SetTextColor(_nr, _ng, _nb)
            else
                fs:SetTextColor(Unpack(C_GREY))
            end
            fs:Show()
            if c.zone and c.act and r[c.zone] then
                local z = r[c.zone]
                z:ClearAllPoints()
                z:SetPoint("RIGHT", r, "RIGHT", -c.r, 0)
                z:SetSize(math.max(1, c.w - 2), h)
                z.__act = c.act
                z:Show()
            end
        else
            if c.key == "enabled" and spec.tag then
                fs:SetText("")
                fs:Hide()
                local chip, cfs = r.tagChip, r.tagFs
                if chip and cfs and chip:IsShown() then
                    local hui = getHui()
                    local pad = (hui and hui.CHIP_S_PAD) or 5
                    local minw = (hui and hui.CHIP_S_MIN_W) or 24
                    local chH = (hui and hui.ChipH and hui.ChipH(13)) or 15
                    local chW = math.max(FSW(cfs) + pad * 2, minw)
                    if chW > c.w - 2 then chW = c.w - 2 end
                    chip:SetSize(chW, chH)
                    chip:ClearAllPoints()
                    chip:SetPoint("CENTER", r, "RIGHT", -(c.r + c.w / 2), (hui and hui.ChipDY and hui.ChipDY(11)) or 0)
                    chip:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
                end
            elseif c.twoLine then
                local pfs = r[c.pctFs]
                fs:SetWidth(math.max(1, c.w - 4))
                fs:SetText(spec[c.value] or "—")
                fs:SetTextColor(Unpack(spec[(c.value or "") .. "Color"] or C_GREY))
                fs:ClearAllPoints()
                fs:SetPoint("TOPRIGHT", r, "TOPRIGHT", -c.r, -4)
                fs:Show()
                if pfs then
                    pfs:SetFont(fontPath, 11, flags)
                    pfs:SetWordWrap(false)
                    pfs:SetJustifyH("RIGHT")
                    pfs:SetWidth(math.max(1, c.w - 4))
                    pfs:SetText(spec[c.pctValue] or "")
                    pfs:SetTextColor(Unpack(spec[(c.pctValue or "") .. "Color"] or C_GREY))
                    pfs:ClearAllPoints()
                    pfs:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -c.r, 3)
                    pfs:Show()
                end
            else
                fs:SetWidth(math.max(1, c.w - 4))
                fs:SetText(spec[c.value] or "")
                local ink = spec[(c.value or "") .. "Color"]
                if not ink then ink = C_GOLD end
                fs:SetTextColor(Unpack(ink))
                fs:Show()
            end
        end
    end
end

local function CollectWatchlistRecipes(slug)
    local ds = getDS()
    local rr = ds and ds.Recipes and ds.Recipes(slug)
    local profRecipes = {}
    local profItems = {}
    for spellID, r in pairs((rr and rr.recipes) or {}) do
        if type(r) == "table" and r.availability == "live" then
            local itemID = r.outputItemID or r.item or r[2]
            if type(itemID) == "number" and itemID > 0 and not RecoveryItemBound(itemID) then
                local learn = tonumber(r.learnedAt or r.orange or r.learn or r[7]) or 999
                local entry = {
                    spell = spellID,
                    item = itemID,
                    learn = learn,
                    recipeName = SpellName(spellID),
                    itemName = PD.ItemName(itemID),
                }
                profRecipes[#profRecipes + 1] = entry
                profItems[itemID] = profItems[itemID] or {}
                profItems[itemID][#profItems[itemID] + 1] = entry
            end
        end
    end
    return profRecipes, profItems, rr
end

function PD.WatchlistStats(slug)
    slug = slug or PD.cur
    local ds = getDS()
    local rec = getRec()
    local marketCode = rec and rec.ResolveMarketCode and rec.ResolveMarketCode(nil, nil) or nil
    local weeklyMap = (ds and marketCode and ds.MarketWatchlist and ds.MarketWatchlist(marketCode)) or {}
    local customMap = (rec and rec.GetCustomRecipes and rec.GetCustomRecipes(slug)) or {}
    local excludedMap = (rec and rec.GetExcludedItems and rec.GetExcludedItems(slug)) or {}
    local _, profItems = CollectWatchlistRecipes(slug)
    local weeklyN, customN, excludedN = 0, 0, 0
    for iid in pairs(weeklyMap) do
        local numId = tonumber(iid)
        if numId and profItems[numId] then
            weeklyN = weeklyN + 1
            if excludedMap[numId] then excludedN = excludedN + 1 end
        end
    end
    for _ in pairs(customMap) do customN = customN + 1 end
    return weeklyN, customN, excludedN, marketCode, weeklyMap, customMap, excludedMap
end

function PD.WatchlistTool()
    local slug = PD.cur
    local weeklyN, customN, excludedN, marketCode = PD.WatchlistStats(slug)
    local onCustom = PD.wlSub == "custom"
    local picking = onCustom and PD.wlPicking == true
    local list = {
        { key = "wl_sub_weekly", text = format(L["本周推荐 (%d)"], weeklyN), on = not onCustom },
        { key = "wl_sub_custom", text = format(L["自定义易卖 (%d)"], customN), on = onCustom },
    }
    local _ds = getDS()
    local _rec = getRec()
    local _updatedAt = _ds and _ds.MarketWatchlistUpdatedAt and _ds.MarketWatchlistUpdatedAt() or nil
    local _marketLabel = (_rec and _rec.MarketCodeLabel and _rec.MarketCodeLabel(marketCode)) or L["当前市场"]
    local _info = _updatedAt
        and format(L["当前市场：%s · 清单更新于 %s"], _marketLabel, _updatedAt)
        or format(L["当前市场：%s"], _marketLabel)
    list[#list + 1] = { plain = true, align = "right", text = _info, color = C_GREY }
    if not onCustom then
        if excludedN > 0 then
            list[#list + 1] = { key = "wl_reset_excluded", align = "right", text = L["恢复默认"],
                tip = { { L["恢复默认"], 1, 0.82, 0 },
                        { L["仅解除本周推荐中的已屏蔽项，不会清空你的自定义易卖清单。"], 0.85, 0.85, 0.85 } } }
        end
    elseif picking then
        list[#list + 1] = { key = "wl_pick_done", align = "right", primary = true, text = L["完成返回"] }
    else
        if customN > 0 then
            list[#list + 1] = { key = "wl_clear_custom", align = "right", text = L["清空自选"],
                tip = { { L["清空自选"], 1, 0.82, 0 },
                        { L["仅清空当前专业的自定义易卖项，不影响本周推荐的启用/屏蔽设置。"], 0.85, 0.85, 0.85 } } }
        end
        list[#list + 1] = { key = "wl_pick_open", align = "right", primary = true, text = L["+ 添加配方"],
            tip = { { L["+ 添加配方"], 1, 0.82, 0 },
                    { L["从当前专业可交易配方中搜索并勾选加入自定义易卖清单。"], 0.85, 0.85, 0.85 } } }
    end
    return list, function(k)
        if k == "wl_sub_weekly" then
            PD.wlSub = "weekly"
            PD.wlPicking = false
        elseif k == "wl_sub_custom" then
            PD.wlSub = "custom"
        elseif k == "wl_pick_open" then
            PD.wlSub = "custom"
            PD.wlPicking = true
        elseif k == "wl_pick_done" then
            PD.wlPicking = false
        elseif k == "wl_flt_all" then
            PD.wlFilter = "all"
        elseif k == "wl_flt_route" then
            PD.wlFilter = "route"
        elseif k == "wl_flt_profit" then
            PD.wlFilter = "profit"
        elseif k == "wl_reset_excluded" then
            local rec = getRec()
            if rec and rec.ResetExcludedItems then rec.ResetExcludedItems(PD.cur) end
            PD.MarkRecoveryDirty(PD.cur)
        elseif k == "wl_clear_custom" then
            local rec = getRec()
            if rec and rec.ClearCustomRecipes then rec.ClearCustomRecipes(PD.cur) end
            PD.MarkRecoveryDirty(PD.cur)
        end
        PD.RequestRender()
        playSoundSafe(1)
    end
end

function PD.RowsWatchlist(rows)
    local ds = getDS()
    local rec = getRec()
    local ra = raMod()
    local slug = PD.cur
    local lw = PD.GRID_W or PD.RIGHT_W
    local fee = tonumber(PD.SettingRaw("recoveryFeePercent", slug)) or 5
    local ahRecOn = PD.Setting("auctionRecoveryEnabled", slug)
    local updatedAt = ds and ds.MarketWatchlistUpdatedAt and ds.MarketWatchlistUpdatedAt() or nil
    local profRecipes, profItems, rr = CollectWatchlistRecipes(slug)
    local marketCode = rec and rec.ResolveMarketCode and rec.ResolveMarketCode(nil, nil) or nil
    local marketLabel = (rec and rec.MarketCodeLabel and rec.MarketCodeLabel(marketCode)) or L["当前市场"]
    local weeklyMap = (ds and marketCode and ds.MarketWatchlist and ds.MarketWatchlist(marketCode)) or {}
    local customMap = (rec and rec.GetCustomRecipes and rec.GetCustomRecipes(slug)) or {}
    local excludedMap = (rec and rec.GetExcludedItems and rec.GetExcludedItems(slug)) or {}
    local q = string.lower(tostring(PD.searchQ or ""))

    local function fmtM(v)
        if type(v) ~= "number" then return L["—"] end
        return (ra and ra.MoneyStr and ra.MoneyStr(v, "copper")) or tostring(v)
    end
    local function fmtBrief(v)
        if type(v) ~= "number" then return L["—"] end
        return PD.MoneyBrief(v)
    end
    local function fmtSigned(v)
        if type(v) ~= "number" then return L["—"] end
        return (v < 0 and "-" or "+") .. PD.MoneyBrief(math.abs(v))
    end
    local function gapInk(g)
        if type(g) ~= "number" then return C_GREY end
        if g > 0 then return { 1, 0.32, 0.28 } end
        if g < 0 then return { 0.36, 0.85, 0.55 } end
        return { 0.75, 0.75, 0.75 }
    end
    local function fmtPct(g, cost)
        if type(g) == "number" and type(cost) == "number" and cost > 0 then
            local p = math.floor(g / cost * 100 + 0.5)
            return (p > 0 and "+" or "") .. tostring(p) .. "%"
        end
        return ""
    end
    local costMemo = {}
    local function WatchItemCost(itemID)
        if costMemo[itemID] ~= nil then return costMemo[itemID] or nil end
        local best
        local entries = profItems[itemID]
        for _, e in ipairs(entries or {}) do
            local raw = rr and rr.recipes and rr.recipes[e.spell]
            if raw then
                local resolved = PD.RecipeData(raw, "rows")
                local mats = resolved and resolved.mats
                if type(mats) == "table" and #mats > 0 and ra and ra.MatListCost then
                    local total = ra.MatListCost(mats)
                    if type(total) == "number" and total > 0 and (not best or total < best) then best = total end
                end
            end
        end
        costMemo[itemID] = best or false
        return best
    end

    if PD.wlSub ~= "custom" then
        local gradeRank = { S = 1, A = 2, B = 3, C = 4, D = 5 }
        local weeklyList = {}
        for iid, meta in pairs(weeklyMap) do
            local numId = tonumber(iid)
            if numId and profItems[numId] then
                local nm = PD.ItemName(numId)
                local matchQ = (q == "") or string.find(string.lower(tostring(nm or "")), q, 1, true) ~= nil
                if matchQ then
                    local m = type(meta) == "table" and meta or { status = "recommended" }
                    local npc, _, ahNet = RecoveryPricePair(numId, fee)
                    local cost = WatchItemCost(numId)
                    local npcGap, ahGap
                    if type(cost) == "number" and cost > 0 then
                        if type(npc) == "number" then npcGap = npc - cost end
                        if type(ahNet) == "number" then ahGap = ahNet - cost end
                    end
                    weeklyList[#weeklyList + 1] = {
                        item = numId,
                        name = nm,
                        status = m.status or "recommended",
                        grade = m.grade,
                        avgDailySold = tonumber(m.avgDailySold),
                        npc = npc,
                        ahNet = ahNet,
                        cost = cost,
                        npcGap = npcGap,
                        ahGap = ahGap,
                    }
                end
            end
        end
        table.sort(weeklyList, function(a, b)
            local key = PD.wlSort
            if key then
                local va, vb
                if key == "grade" then
                    va, vb = gradeRank[a.grade or ""] or 9, gradeRank[b.grade or ""] or 9
                elseif key == "avg" then
                    va, vb = a.avgDailySold or -1, b.avgDailySold or -1
                elseif key == "cost" then
                    va, vb = a.cost or -1, b.cost or -1
                elseif key == "npc" then
                    va, vb = a.npc or -1, b.npc or -1
                elseif key == "ah" then
                    va, vb = a.ahNet or -1, b.ahNet or -1
                elseif key == "npcmargin" then
                    va, vb = a.npcGap or -1e18, b.npcGap or -1e18
                elseif key == "ahmargin" then
                    va, vb = a.ahGap or -1e18, b.ahGap or -1e18
                end
                if va ~= vb then
                    if PD.wlSortDesc then return va > vb end
                    return va < vb
                end
                return a.item < b.item
            end
            local ga = gradeRank[a.grade or ""] or 9
            local gb = gradeRank[b.grade or ""] or 9
            if ga ~= gb then return ga < gb end
            local sa = a.avgDailySold or -1
            local sb = b.avgDailySold or -1
            if sa ~= sb then return sa > sb end
            return a.item < b.item
        end)

        if not ahRecOn then
            PushText(rows, L["提示：在右上角「升级页设置」开启「拍卖行回血」并重新计算后，本清单将生效。"], 14, { 0.95, 0.78, 0.42 })
        end
        PushGap(rows, 4)

        if #weeklyList == 0 then
            if q ~= "" then
                PushText(rows, L["没有匹配的本周推荐物品，可清空搜索词重试。"], 14, C_GREY)
            elseif next(weeklyMap) == nil then
                PushText(rows, format(L["本周推荐易卖清单暂未生成数据。数据表生成后将按「%s」自动展示易卖产物；您可先切到「自定义易卖」自行添加。"], marketLabel), 14, C_GREY)
            else
                PushText(rows, format(L["本周「%s」推荐易卖清单中暂无当前专业产物，可切到「自定义易卖」自行添加。"], marketLabel), 14, C_GREY)
            end
            return
        end

        local wkCols = PD.WatchColumns()
        rows[#rows + 1] = { kind = "colhead", col = 1, h = 30, watchCols = wkCols, noHover = true, text = L["物品"] }
        local gradeInk = {
            S = { 1.00, 0.82, 0.00 }, A = { 0.42, 0.90, 0.58 }, B = { 0.45, 0.78, 1.00 },
            C = { 0.75, 0.75, 0.75 }, D = { 0.70, 0.55, 0.50 },
        }
        for _, w in ipairs(weeklyList) do
            local isExcluded = excludedMap[w.item] == true
            local itemID = w.item
            local tipLines = {
                { w.name, 1, 0.82, 0 },
                { format(L["所属市场：%s%s"], marketLabel, updatedAt and (" · 更新于 " .. updatedAt) or ""), 0.7, 0.7, 0.7 },
                { format(L["卖店价：%s · 拍卖行净价（扣 %d%%）：%s"], fmtM(w.npc), fee, fmtM(w.ahNet)), 0.8, 0.9, 0.8 },
                { isExcluded and L["当前已屏蔽：该物品改按卖商人算；点击恢复参与拍卖行回血。"]
                    or L["当前已启用：开启拍卖行回血后将按拍卖行净价估算；点击可单独屏蔽。"],
                  isExcluded and 0.95 or 0.7, isExcluded and 0.65 or 0.7, isExcluded and 0.55 or 0.7 },
            }
            rows[#rows + 1] = {
                kind = "row", h = 42, col = 1, watchCols = wkCols, iconPx = 32,
                it = { itemID }, qItem = itemID, fs = 14,
                text = w.name,
                gradeText = w.grade or "—",
                gradeTextColor = gradeInk[w.grade or ""] or C_GREY,
                avgText = (w.avgDailySold and w.avgDailySold > 0) and format("%d", math.floor(w.avgDailySold + 0.5)) or "—",
                avgTextColor = C_GOLD,
                costText = w.cost and fmtBrief(w.cost) or "—",
                costTextColor = C_GOLD,
                npcText = fmtBrief(w.npc),
                npcTextColor = C_GOLD,
                ahText = fmtBrief(w.ahNet),
                ahTextColor = C_GOLD,
                npcGapText = fmtSigned(w.npcGap),
                npcGapTextColor = gapInk(w.npcGap),
                npcPctText = fmtPct(w.npcGap, w.cost),
                npcPctTextColor = gapInk(w.npcGap),
                ahGapText = fmtSigned(w.ahGap),
                ahGapTextColor = gapInk(w.ahGap),
                ahPctText = fmtPct(w.ahGap, w.cost),
                ahPctTextColor = gapInk(w.ahGap),
                enabledText = isExcluded and L["已屏蔽"] or L["已启用"],
                tag = isExcluded
                    and { text = L["已屏蔽"], color = { 0.92, 0.48, 0.45 } }
                    or { text = L["已启用"], color = { 0.42, 0.90, 0.58 } },
                lines = tipLines,
                act = function()
                    if rec and rec.ToggleExcludedItem then
                        rec.ToggleExcludedItem(slug, itemID)
                        PD.MarkRecoveryDirty(slug)
                        playSoundSafe(1)
                    end
                end,
            }
        end
        return
    end

    if PD.wlPicking then
        local routeSpells = {}
        local plan = (ra and ra.Peek and ra.Peek(slug)) or (PD.autoSnapshotSlug == slug and PD.autoSnapshot) or nil
        for _, st in ipairs((plan and plan.steps) or {}) do
            if type(st[3]) == "number" and st[3] > 0 then routeSpells[st[3]] = true end
        end
        local flt = PD.wlFilter or "all"
        local filtered = {}
        for _, e in ipairs(profRecipes) do
            local npc, _, ahNet = RecoveryPricePair(e.item, fee)
            e.npc, e.ahNet = npc, ahNet
            local matchFlt = true
            if flt == "route" then
                matchFlt = routeSpells[e.spell] == true
            elseif flt == "profit" then
                matchFlt = (type(ahNet) == "number" and ahNet > (tonumber(npc) or 0))
            end
            local matchQ = (q == "")
                or string.find(string.lower(tostring(e.recipeName or "")), q, 1, true) ~= nil
                or string.find(string.lower(tostring(e.itemName or "")), q, 1, true) ~= nil
            if matchFlt and matchQ then
                filtered[#filtered + 1] = e
            end
        end
        table.sort(filtered, function(a, b)
            local ca = customMap[a.spell] and 1 or 0
            local cb = customMap[b.spell] and 1 or 0
            if ca ~= cb then return ca > cb end
            if a.learn ~= b.learn then return a.learn < b.learn end
            return a.spell < b.spell
        end)

        PushHead(rows, format(L["选择添加到自定义易卖（%d）"], #filtered))
        rows[#rows].noHover = true
        rows[#rows].segs = {
            { key = "wl_flt_all", text = L["全部"], on = flt == "all" },
            { key = "wl_flt_route", text = L["路线"], on = flt == "route" },
            { key = "wl_flt_profit", text = L["高于卖店"], on = flt == "profit" },
        }
        PushText(rows, L["点击任意配方即刻加入或移出自定义易卖清单，可连续多选；选完点右上角「完成返回」。"], 14, C_GREY)
        PushGap(rows, 4)

        if #filtered == 0 then
            PushText(rows, (q ~= "") and L["没有匹配的配方，可清空搜索词重试。"]
                or (flt == "route" and L["当前路线暂无可交易产物，可切到「全部」查看。"])
                or (flt == "profit" and L["暂无拍卖行净价高于卖店的配方，请先完整扫描拍卖行或查看「全部」。"])
                or L["当前专业没有可拍卖产物配方。"], 14, C_GREY)
            return
        end

        local cap = math.min(#filtered, 150)
        for i = 1, cap do
            local e = filtered[i]
            local isCustom = customMap[e.spell] == true
            local inWeekly = weeklyMap[e.item] ~= nil
            local priceSub = format(L["卖店 %s · 拍卖 %s"], fmtBrief(e.npc), fmtBrief(e.ahNet))
            if inWeekly then
                priceSub = priceSub .. " · " .. L["亦在本周推荐"]
            end
            local spellID = e.spell
            rows[#rows + 1] = {
                kind = "row", h = PD.ROW_H2, col = 1,
                it = { e.item },
                fs = PD.ROW2_FS, bFs = PD.ROW2_SUB_FS, iconPx = PD.ROW2_ICON,
                text = PD.Fit(e.recipeName, PD.ROW2_FS, lw - 130),
                sub = priceSub,
                tag = isCustom
                    and { text = L["已添加"], color = { 0.45, 0.78, 1.0 } }
                    or { text = L["添加"], color = C_GREY },
                lines = {
                    { e.recipeName, 1, 0.82, 0 },
                    { format(L["产物：%s"], tostring(e.itemName or ("#" .. tostring(e.item)))), 0.85, 0.85, 0.85 },
                    { format(L["卖店价：%s · 拍卖行净价（扣 %d%%）：%s"], fmtM(e.npc), fee, fmtM(e.ahNet)), 0.8, 0.9, 0.8 },
                    { isCustom and L["点击从自定义易卖清单中移出（需点「重新计算」生效）"]
                        or L["点击加入自定义易卖清单（需点「重新计算」生效）"], 0.7, 0.7, 0.7 },
                },
                act = function()
                    if rec and rec.ToggleCustomRecipe then
                        rec.ToggleCustomRecipe(slug, spellID)
                        PD.MarkRecoveryDirty(slug)
                        playSoundSafe(1)
                    end
                end,
            }
        end
        if #filtered > cap then
            PushText(rows, format(L["共 %d 条，仅展示前 %d 条；可在上方搜索框输入关键词筛选。"], #filtered, cap), 14, C_GREY)
        end
        return
    end

    local customList = {}
    for sid in pairs(customMap) do
        local r = rr and rr.recipes and rr.recipes[sid] or nil
        local iid = r and (r.outputItemID or r.item or r[2]) or nil
        local rName = SpellName(sid)
        local iName = iid and PD.ItemName(iid) or nil
        local matchQ = (q == "")
            or string.find(string.lower(tostring(rName or "")), q, 1, true) ~= nil
            or string.find(string.lower(tostring(iName or "")), q, 1, true) ~= nil
        if matchQ then
            local npc, ahNet
            if iid then
                npc, _, ahNet = RecoveryPricePair(iid, fee)
            end
            customList[#customList + 1] = {
                spell = sid,
                item = iid,
                name = rName,
                itemName = iName,
                npc = npc,
                ahNet = ahNet,
                inWeekly = iid and weeklyMap[iid] ~= nil or false,
            }
        end
    end
    table.sort(customList, function(a, b) return a.spell < b.spell end)

    PushHead(rows, format(L["我的自定义易卖清单（%d）"], #customList))
    rows[#rows].noHover = true
    PushText(rows, L["仅显示你自己添加的条目；可在右上角点「+ 添加配方」，或在「配方」「出售列表」中右键任意可交易产物一键加入。"], 14, C_GREY)
    if not ahRecOn then
        PushText(rows, L["提示：在右上角「升级页设置」开启「拍卖行回血」并重新计算后，本清单将生效。"], 12, { 0.95, 0.78, 0.42 })
    end
    PushGap(rows, 4)

    if #customList == 0 then
        if q ~= "" then
            PushText(rows, L["没有匹配的自定义易卖项，可清空搜索词重试。"], 14, C_GREY)
        else
            PushText(rows, L["当前专业还没有自定义易卖项。"], 14, C_GREY)
            PushGap(rows, 4)
            rows[#rows + 1] = {
                kind = "row", h = 34, col = 1, fs = 14,
                text = L["+ 添加配方到自定义易卖清单"],
                color = { 0.45, 0.80, 1.0 },
                right = L["点击选品"],
                rightColor = C_GREY,
                act = function()
                    PD.wlSub = "custom"
                    PD.wlPicking = true
                    PD.RequestRender()
                end,
            }
        end
        return
    end

    for _, c in ipairs(customList) do
        local sid = c.spell
        local subText = format(L["卖店 %s · 拍卖 %s"], fmtBrief(c.npc), fmtBrief(c.ahNet))
        if c.inWeekly then
            subText = subText .. " · " .. L["亦在本周推荐"]
        end
        rows[#rows + 1] = {
            kind = "row", h = PD.ROW_H2, col = 1,
            it = c.item and { c.item } or nil,
            fs = PD.ROW2_FS, bFs = PD.ROW2_SUB_FS, iconPx = PD.ROW2_ICON,
            text = PD.Fit(c.name, PD.ROW2_FS, lw - 130),
            sub = subText,
            tag = { text = L["移出"], color = { 0.92, 0.58, 0.45 } },
            lines = {
                { c.name, 1, 0.82, 0 },
                { format(L["卖店价：%s · 拍卖行净价（扣 %d%%）：%s"], fmtM(c.npc), fee, fmtM(c.ahNet)), 0.8, 0.9, 0.8 },
                { L["点击从自定义易卖清单中移出（需点「重新计算」生效）"], 0.7, 0.7, 0.7 },
            },
            act = function()
                if rec and rec.SetCustomRecipe then
                    rec.SetCustomRecipe(slug, sid, false)
                    PD.MarkRecoveryDirty(slug)
                    playSoundSafe(1)
                end
            end,
        }
    end
end

function PD.RowsRecoveryDetail(rows, src)
    local slug = PD.cur
    local lw = PD.GRID_W or PD.COL_LW
    local feeSetting = tonumber(PD.SettingRaw("recoveryFeePercent", slug)) or 5
    local ahRecSetting = PD.Setting("auctionRecoveryEnabled", slug)
    local wlSupported = PD.WatchlistSupported(slug)

    PushHead(rows, L["出售列表"])
    rows[#rows].noHover = true
    if wlSupported then
        rows[#rows].segs = {
            { key = "goto_watchlist", text = L["管理易卖清单"] },
        }
    end

    local planMatchesNet = (type(src) == "table" and src.scheme == "net" and PD.PlanHasSteps(src))
    if not planMatchesNet then
        PushText(rows, L["当前尚未按「回血净花费」方案生成路线；请点击右上角「重新计算」生成出售列表。"], 14, { 0.95, 0.78, 0.42 })
        if wlSupported then
            PushText(rows, L["可先点上方「管理易卖清单」配置本周推荐或自定义易卖项，或在右上角「升级页设置」调整拍卖行回血与手续费。"], 14, C_GREY)
        end
        return
    end

    local outs = (src and src.saleOutputs) or {}
    PD.recDetailSrc = src
    local rec = tonumber(src and src.recoveryTotal) or 0
    local fee = (src and src.recoverySnapshot and src.recoverySnapshot.feePercent) or feeSetting
    local net = src and (tonumber(src.netTotal) or ((src.purchaseTotal or src.total or 0) - rec)) or 0
    local planAhRec = src and src.auctionRecoveryEnabled == true
    local headLine = format(L["预计回血 %s · 净成本 %s"], PD.RecoveryMoney(rec), PD.RecoveryMoney(net))
    if src and src.recoveryBudgetStatus == "constrained" and (tonumber(src.recoveryBudgetCopper) or 0) > 0 then
        headLine = headLine .. " · " .. format(L["已按预算 %s 优化"], PD.RecoveryMoney(src.recoveryBudgetCopper))
    end
    PushText(rows, headLine, 16, C_GOLD, 1)
    if src and src.recoveryBudgetFallback and (tonumber(src.recoveryBudgetCopper) or 0) > 0 and type(src.recoveryBudgetMinCopper) == "number" then
        local bVal = tonumber(src.recoveryBudgetCopper) or 0
        local minVal = src.recoveryBudgetMinCopper
        local shortVal = tonumber(src.recoveryBudgetShortfallCopper) or math.max(0, minVal - bVal)
        PushText(rows, format(
            L["预算不足：当前预算 %s 低于全程最低启动资金 %s（还差 %s），已自动展示最低花费路线；可点击顶部「资金预算」调高预算或降低目标等级。"],
            PD.RecoveryMoney(bVal), PD.RecoveryMoney(minVal), PD.RecoveryMoney(shortVal)
        ), 12, { 0.98, 0.52, 0.38 }, 1)
    end
    if planAhRec then
        PushText(rows, format(L["按「本周推荐易卖清单 + 自定义易卖」估价（拍卖行扣 %d%% 手续费），其余产物按卖商人计。"], fee or 5), 12, C_GREY, 1)
    elseif ahRecSetting then
        PushText(rows, L["当前结果仍为纯卖店估价；已开启「拍卖行回血」，请点击「重新计算」应用易卖清单。"], 12, { 0.95, 0.78, 0.42 }, 1)
    else
        PushText(rows, L["本次路线按全部剩余产物卖给商人计算回血；如需按拍卖行估价，请在右上角「升级页设置」开启「拍卖行回血」后重算。"], 12, C_GREY, 1)
    end
    if src and src.recoveryEstimated then
        PushText(rows, L["回血暂按历史数据估算；请打开拍卖行完成一次完整扫描，再重新计算路线。"], 12, {0.95, 0.75, 0.4}, 1)
    end
    do
        local newest, nQuota = nil, 0
        for _, q in pairs(src and src.recoverySnapshot and src.recoverySnapshot.quotes or {}) do
            if q.supplyReliable and tonumber(q.quantity) then
                nQuota = nQuota + 1
                local t = tonumber(q.observedAt) or 0
                if t > (newest or 0) then newest = t end
            end
        end
        if newest and newest > 0 then
            PushText(rows, format(L["本次扫描数量观测于 %s（%d 种）"],
                PD.AuctionObservationText(newest), nQuota), 12, C_GREY, 1)
        end
    end
    if #outs == 0 then
        PushGap(rows, 6, 1)
        PushText(rows, L["当前路线没有可出售的剩余产物。"], 12, C_GREY, 1)
        return
    end

    local itemToSpell = {}
    if wlSupported then
        local ds = getDS()
        local rr = ds and ds.Recipes and ds.Recipes(slug)
        local rmap = rr and rr.recipes or {}
        for _, st in ipairs(src.steps or {}) do
            local sid = tonumber(st[3])
            local r = sid and rmap[sid]
            local iid = r and (r.outputItemID or r.item or r[2])
            if type(iid) == "number" and iid > 0 and not itemToSpell[iid] then
                itemToSpell[iid] = sid
            end
        end
        for sid, r in pairs(rmap) do
            if type(r) == "table" and r.availability == "live" then
                local iid = r.outputItemID or r.item or r[2]
                if type(iid) == "number" and iid > 0 and not itemToSpell[iid] then
                    itemToSpell[iid] = sid
                end
            end
        end
    end

    local sell, unknown = {}, {}
    for _, o in ipairs(outs) do
        local unit = tonumber(o.unit) or 0
        if o.missing or unit <= 0 then
            unknown[#unknown + 1] = o
        else
            sell[#sell + 1] = o
        end
    end
    table.sort(sell, function(a, b)
        local ra, rb = tonumber(a.revenue) or 0, tonumber(b.revenue) or 0
        if ra ~= rb then return ra > rb end
        return (tonumber(b.count) or 0) > (tonumber(a.count) or 0)
    end)
    local recMod = getRec()
    if #sell > 0 then
        PushGap(rows, 8, 1)
        PushHead(rows, format(L["可出售（%d 种）"], #sell), 1)
        rows[#rows].foldKey = "rec_sell"
        if not PD.FoldOn("rec_sell") then
            for _, o in ipairs(sell) do
                local unit = tonumber(o.unit) or 0
                local n = tonumber(o.count) or 0
                local revenue = tonumber(o.revenue) or 0
                local ah = o.source == "ah"
                local ra = raMod()
                local unitStr = ra and ra.MoneyStr and ra.MoneyStr(unit, "copper") or tostring(unit)
                local revStr = ra and ra.MoneyStr and ra.MoneyStr(revenue, "copper") or tostring(revenue)
                local tagText = ah and (o.eligibilitySource == "custom" and L["拍卖·自选"] or L["拍卖·推荐"]) or L["卖店"]
                local reasonLine
                if ah then
                    reasonLine = o.eligibilitySource == "custom"
                        and { L["来源：玩家自定义易卖清单（按拍卖行净价估算，已扣手续费）"], 0.45, 0.80, 1.0 }
                        or { L["来源：本周推荐易卖清单（按拍卖行净价估算，已扣手续费）"], 0.42, 0.94, 0.62 }
                elseif planAhRec then
                    reasonLine = { L["未在易卖/自选清单内（或拍卖净价不高于卖店），按卖商人价估算"], 0.7, 0.7, 0.7 }
                else
                    reasonLine = { L["未开启拍卖行回血，按卖商人价估算"], 0.7, 0.7, 0.7 }
                end
                local itemName = PD.ItemName(o.id)
                local quickSpell = wlSupported and not RecoveryItemBound(o.id) and itemToSpell[o.id] or nil
                local tipLines = {
                    { format(L["%d 件 · 单价 %s"], n, unitStr) },
                    reasonLine,
                    { format(L["收入 %s"], revStr), 1, 0.82, 0 },
                }
                if ah and tonumber(o.quantity) then
                    table.insert(tipLines, #tipLines,
                        { format(o.supplyEstimated and L["历史观测数量：%d（仅用于回血估算）"]
                            or L["本次扫描在售数量：%d（仅用于回血估算）"], tonumber(o.quantity)), 0.7, 0.7, 0.7 })
                end
                if quickSpell then
                    local inCustom = recMod and recMod.IsCustomRecipe and recMod.IsCustomRecipe(slug, quickSpell)
                    tipLines[#tipLines + 1] = inCustom
                        and { L["已在自定义易卖清单 · 右键移出"], 0.45, 0.80, 1.0 }
                        or { L["右键加入自定义易卖清单"], 0.65, 0.75, 0.85 }
                end
                rows[#rows + 1] = {
                    kind = "row", h = PD.ROW_H2, col = 1, it = { o.id },
                    fs = PD.ROW2_FS, bFs = PD.ROW2_SUB_FS, iconPx = PD.ROW2_ICON,
                    text = PD.Fit(itemName, PD.ROW2_FS, lw - 170),
                    sub = format(L["×%d · 单价 %s"], n, unitStr),
                    tag = { text = tagText,
                            color = ah and PD.TAG_INK.ah or PD.TAG_INK.shop },
                    right = revStr,
                    lines = tipLines,
                    rightAct = quickSpell and function()
                        PD.ToggleCustomWatchlistQuick(slug, quickSpell, itemName)
                    end or nil,
                }
            end
        end
    end
    if #unknown > 0 then
        PushGap(rows, 6, 1)
        PushHead(rows, format(L["待更新售价（%d 种）"], #unknown), 1)
        rows[#rows].foldKey = "rec_unknown"
        if not PD.FoldOn("rec_unknown") then
            for _, o in ipairs(unknown) do
                local n = tonumber(o.count) or 0
                rows[#rows + 1] = {
                    kind = "row", h = PD.ROW_H2, col = 1, it = { o.id },
                    fs = PD.ROW2_FS, bFs = PD.ROW2_SUB_FS, iconPx = PD.ROW2_ICON,
                    text = PD.Fit(PD.ItemName(o.id), PD.ROW2_FS, lw - 170),
                    sub = format(L["×%d"], n),
                    tag = { text = L["请扫描拍卖行"], color = PD.TAG_INK.unknown },
                    right = L["—"],
                    lines = {
                        { format(L["%d 件"], n) },
                        { L["这部分暂未计入回血；请打开拍卖行完成一次完整扫描，并在商人处核对卖价。"], 0.95, 0.75, 0.4 },
                    },
                }
            end
        end
    end
end

function PD.RowsFollowShopping(rows, data)
    local follow = getFollow()
    if not follow or not follow.ShoppingForPlan then return end
    local list = follow.ShoppingForPlan(PD.cur, data)
    PushHead(rows, L["当前采购（已扣背包）"], 1)
    if not PD.shopGroup then
        rows[#rows].foldKey = "shop_mats"
        if PD.FoldOn("shop_mats") then return end
    end
    local display,byID,prepared,auctionItems,represented={},{},{},{},{}
    for key,value in pairs(data) do display[key]=value end
    display.mats={}
    local function add(entry,purchase,count,cost)
        local item={}
        for key,value in pairs(purchase) do item[key]=value end
        item.id,item.count,item.cost=entry.id,count or 0,cost
        item.unit=count and count>0 and type(cost)=="number" and cost/count or nil
        item.source=PD.PurchaseSourceKind(purchase)
        if item.source=="auction" then item.source="ah" end
        item.unpriced=cost==nil or purchase.unpriced
        if item.source=="ah" or item.source=="auction" then
            item.availableCount,item.supplyObserved,item.supplyStatus=entry.availableCount,entry.supplyObserved,entry.supplyStatus
            item.supplyRequired=count
            item.considerAuctionSupply=entry.considerAuctionSupply
        end
        item.need,item.have,item.used,item.usedCount,item.actualNeed=nil,nil,nil,nil,nil
        item.netDemand=true
        local previous=item.source=="ah" and auctionItems[entry.id]
        if previous then
            previous.count=previous.count+item.count
            previous.averageQuote=true
            previous.unpriced=previous.unpriced or item.unpriced
            previous.unavailable=previous.unavailable or item.unavailable
            if item.costComplete==false then previous.costComplete=false end
            previous.cost=type(previous.cost)=="number" and type(item.cost)=="number" and previous.cost+item.cost or nil
            previous.unit=previous.cost and previous.count>0 and previous.cost/previous.count or nil
            previous.supplyRequired=previous.count
        else
            display.mats[#display.mats+1]=item
            if item.source=="ah" then auctionItems[entry.id]=item end
        end
        byID[entry.id]=entry
    end
    for _,entry in ipairs(list) do
        if data.useBagMaterials and not ProfDB().shopOnlyMiss and entry.haveKnown
            and (entry.need or 0)>0 and entry.purchaseCount==0 then prepared[#prepared+1]=entry end
        for _,purchase in ipairs(entry.purchases or {}) do
            add(entry,purchase,purchase.count,purchase.cost)
        end
        if entry.purchaseUnknown or entry.inventoryUnknown or (entry.purchaseUncovered or 0)>0 then
            add(entry,{source="unknown"},nil,nil)
        end
    end
    local first=#rows+1
    if PD.shopGroup then
        PD.PushTripGroups(rows,display)
    else
        for _,entry in ipairs(display.mats) do PD.ShopMatRow(rows,entry,display,true) end
    end
    for index=first,#rows do
        local row=rows[index]
        local entry=row.it and byID[row.it[1]]
        if entry then
            represented[entry.id]=represented[entry.id] or {}
            represented[entry.id][#represented[entry.id]+1]=row
            local have=entry.haveKnown and tostring(entry.have) or L["请检查背包"]
            local summary=format(L["需求 %d · 背包 %s"],entry.need,have)
            row.sub=row.sub or summary
            row.lines[#row.lines+1]={summary,.7,.7,.7}
            local detail=follow.ShoppingSourceText(entry)
            if detail then row.lines[#row.lines+1]={detail,.7,.7,.7} end
            if entry.purchaseUnknown or entry.inventoryUnknown
                or row.purchaseSource=="unknown" and (entry.purchaseUncovered or 0)>0 then
                row.right,row.right2=entry.inventoryUnknown and L["请检查背包"] or L["请扫描拍卖行"],L["请核对价格"]
                row.purchaseCount,row.purchaseCost=nil,nil
                if entry.requiresRecalculation then row.right,row.right2=L["重新计算"],nil end
                row.lines={{summary,.7,.7,.7},{detail or (entry.inventoryUnknown and L["请检查背包"] or L["请扫描拍卖行"]),.95,.75,.4}}
            end
        end
    end
    if #prepared>0 then
        PushHead(rows,L["已备齐"],1)
        for _,entry in ipairs(prepared) do
            local summary=format(L["需求 %d · 背包 %s"],entry.need,tostring(entry.have))
            rows[#rows+1]={kind="row",h=PD.ROW_H2,col=1,it={entry.id},
                fs=PD.ROW2_FS,bFs=PD.ROW2_SUB_FS,iconPx=PD.ROW2_ICON,
                text=PD.Fit(PD.ItemName(entry.id),PD.ROW2_FS,(PD.splitLW or PD.COL_LW)-130),
                sub=summary,right=L["已备齐"],tag={text=L["库存"],color=C_GREY},
                lines={{summary,.7,.7,.7},{L["已计入背包材料"],.55,.85,.6}}}
            represented[entry.id]=represented[entry.id] or {}
            represented[entry.id][#represented[entry.id]+1]=rows[#rows]
        end
    end
    return represented
end

function PD.RowsAutoShop(rows, data)
    local mode = data.mode or "auto"
    local mats = data.mats or {}
    local priced = (data.planVersion == 2 and data.total ~= nil) or data.referenceQuoted or (data.priced and true) or false
    local total = data.total
    local vendorTotal = data.vendorTotal or 0
    local ahTotal = data.ahTotal or 0
    local completeCost = data.completeCost
    local totalN = 0
    for _, e in ipairs(mats) do
        totalN = totalN + math.max(0, tonumber(e.count or e[2]) or 0)
    end

    local title
    if mode == "auto" then
        title = L["购物清单（自动路线）"]
    else
        title = format(L["购物清单（固定路线 1–%d）"], data.target or PD.LV_DEF)
    end
    PushHead(rows, title, 1)
    rows[#rows].noHover = true
    rows[#rows].segs = { { key = "shop_group", text = L["按商人采购"], on = PD.shopGroup },
                          { key = "import_list", text = L["一键导入购物清单"] } }
    if data.referenceOnly then
        PushText(rows,L["固定攻略参考；逐配方资料待补全。"],12,C_GOLD,1)
        if not data.referenceShopping then return end
    end
    if #mats == 0 and #(data.fishMaterials or {}) == 0 and #(data.formulas or {}) == 0
        and not (data.useBagMaterials and next(data.seedInventory or {})) then
        PushText(rows, L["没有需要准备的材料。"], 12, C_GREY, 1)
    end
    if #(data.fishMaterials or {}) > 0 then
        PushHead(rows, L["自行钓取（不计入采购）"], 1)
        rows[#rows].foldKey = "shop_fish"
        if not PD.FoldOn("shop_fish") then
            PushText(rows, L["鱼类不计金币成本；图纸仍按实际采购来源计费。"], 11, C_GREY, 1)
            for _, fish in ipairs(data.fishMaterials) do PD.RowsFishAreas(rows, {fish}, nil, 1) end
            PushGap(rows, 4, 1)
        end
    end
    local follow = getFollow()
    local sup = follow and follow.Following and follow.Following(PD.cur)
        and follow.SupplementNeeds and follow.SupplementNeeds(PD.cur)
    if sup then
        local parts = {}
        for i = 1, math.min(3, #sup.items) do
            local it = sup.items[i]
            local nm = PD.ItemName(it.id)
            parts[#parts + 1] = format("%s ×%d", nm or ("#" .. tostring(it.id)), it.lack)
        end
        PushText(rows, format(L["当前制作步骤背包还缺：%s"], table.concat(parts, "、")), 12, { 0.95, 0.75, 0.4 }, 1)
    end
    local represented
    if follow and follow.ShoppingForPlan and data.planVersion == 2 then
        represented = PD.RowsFollowShopping(rows, data)
    elseif PD.shopGroup then
        if #mats > 0 then PD.PushTripGroups(rows, data) end
    else
        PushHead(rows, format(L["材料（%d 种）"], PD.MaterialKindCount(mats)), 1)
        rows[#rows].foldKey = "shop_mats"
        if not PD.FoldOn("shop_mats") then
            for _,entry in ipairs(mats) do PD.ShopMatRow(rows,entry,data,priced) end
        end
    end
    if data.formulas then PD.RowsFormulaShop(rows, data, "shop_formulas",represented) end

    local snapSec, snapDays = PD.SnapshotAge(data)
    local tip = {}
    local function note(text, r, g, b)
        if text and text ~= "" then
            tip[#tip + 1] = { text, r or 0.72, g or 0.72, b or 0.72 }
        end
    end
    PushGap(rows, 8, 2)
    PushHead(rows, data.useBagMaterials and L["预计额外支出"] or L["总共需要"], 2)
    rows[#rows].warn = tip
    if priced then
        PushText(rows, PD.PlanCostText(data), 20, C_GOLD, 2)
    else
        PushText(rows, PD.AuctionatorStatusText(), 14, C_GREY, 2)
    end
    PushText(rows, format(L["共 %d 种材料 · 合计 %d 件"], PD.MaterialKindCount(mats), totalN), 14, C_GREY, 2)
    if #(data.fishMaterials or {}) > 0 then
        local totalFish = 0
        for _, fish in ipairs(data.fishMaterials) do totalFish = totalFish + (fish.count or fish.need or 0) end
        PushText(rows, format(L["另需自行钓取 %d 种鱼 · 合计 %d 条"], #data.fishMaterials, totalFish), 14, C_GREY, 2)
    end
    local ra = raMod()
    if #(data.formulas or {}) > 0 then
        local training=false
        for _,entry in ipairs(data.formulas) do if entry.source=="trainer" then training=true;break end end
        PushText(rows, format(training and L["另需 %d 项配方学习"] or L["另需 %d 种未学图纸"], #data.formulas), 14, C_GREY, 2)
        local formulaTotal = data.formulasTotal or data.formulaTotal
        if type(formulaTotal) == "number" then
            local fStr = ra and ra.MoneyStr and ra.MoneyStr(formulaTotal, "copper") or tostring(formulaTotal)
            local amount=data.formulaComplete==false and (formulaTotal==0 and L["请核对价格"] or ("≥"..fStr))
                or fStr
            PushText(rows, format(training and L["学习支出：%s"] or L["图纸支出：%s"], amount), 14, C_GREY, 2)
        end
        if data.formulaComplete == false or data.formulaBlocked then
            note(L["图纸获取尚未全部确认；当前总额只包含已知支出。"], 0.95, 0.75, 0.4)
        end
    end
    if data.useBagMaterials then note(L["已计入背包材料"]) end
    if data.referencePrices then note(L["含商人参考报价，实际报价可能因声望而异。"]) end
    local vendorOnly = #mats > 0 or #(data.formulas or {}) > 0
    for _, entry in ipairs(mats) do
        local source=PD.PurchaseSourceKind(entry)
        if source~="vendor" and source~="npc" then vendorOnly = false; break end
    end
    for _, entry in ipairs(data.formulas or {}) do
        local source=PD.PurchaseSourceKind(entry)
        if source ~= "vendor" and source ~= "npc" and source~="trainer" then vendorOnly = false; break end
    end
    local atxt
    if data.planVersion == 2 then
        atxt = PD.PlanStatusText(data)
    else
        atxt = PD.ScanSnapshotText() or L["请扫描拍卖行"]
    end
    if atxt then note(atxt) end
    if data.planVersion == 2 then note(PD.ScanSnapshotText()) end
    local progress = PD.PlanProgressText(data)
    if progress then note(progress) end
    local supply = PD.PlanSupplyText(data)
    if supply then note(supply) end
    local cached = PD.PlanCacheText(data)
    if cached then note(cached, 0.95, 0.75, 0.4) end
    if priced then
        rows[#rows + 1] = { kind = "row", h = PD.ROW_H1, col = 2, fs = 14,
                            text = L["拍卖行购入"],
                            right = ra and ra.MoneyStr and ra.MoneyStr(ahTotal, "copper") or tostring(ahTotal) }
        rows[#rows + 1] = { kind = "row", h = PD.ROW_H1, col = 2, fs = 14,
                            text = L["商人直售购入"],
                            right = ra and ra.MoneyStr and ra.MoneyStr(vendorTotal, "copper") or tostring(vendorTotal) }
        if completeCost == false then
            note(L["请打开拍卖行完成一次完整扫描，并在购物清单核对材料和图纸费用后开始追踪。"], 0.95, 0.75, 0.4)
        end
        local np = CountUnpriced(data)
        if np > 0 then
            note(format(L["含无价材料 %d 种：总花费为估算下限"], np), 0.95, 0.75, 0.4)
        end
    end
    PD.hasSecs = true
    local goldSec = 1
    for i = #rows, 1, -1 do
        local sp = rows[i]
        if sp.kind == "gap" and sp.col == 2 and sp.h <= 4 then
            sp.sec = goldSec
            sp.goldSec = true
        elseif sp.kind ~= "gap" and sp.col == 2 then
            sp.sec = goldSec
            sp.goldSec = true
        else
            break
        end
    end
    PD.secCount = goldSec

    if priced and PD.RecoveryModeActive(PD.cur, data) then
        local recTotal = tonumber(data.recoveryTotal)
        local useRealRec = recTotal ~= nil
        local shownRec = useRealRec and recTotal or (data.productAH or 0)
        local ahRecOn = data.auctionRecoveryEnabled == true
        PushGap(rows, PD.SEC_GAP + 2 * PD.SEC_PAD - 2, 2)
        PushHead(rows, L["产物回血"], 2)
        rows[#rows + 1] = { kind = "row", h = PD.ROW_H1, col = 2,
                            text = ahRecOn and L["预计回血（拍卖行+卖店）"] or L["预计回血（全部卖商人）"],
                            right = ra and ra.MoneyStr and ra.MoneyStr(shownRec, "copper") or tostring(shownRec) }
        if ahRecOn then
            rows[#rows + 1] = { kind = "row", h = PD.ROW_H1, col = 2,
                                text = L["直接卖商人保底"],
                                right = ra and ra.MoneyStr and ra.MoneyStr(data.productNPC or 0, "copper") or tostring(data.productNPC or 0) }
        end
        local net = useRealRec and (tonumber(data.netTotal) or ((total or 0) - shownRec)) or ((total or 0) - shownRec)
        if net >= 0 then
            rows[#rows + 1] = { kind = "row", h = PD.ROW_H1, col = 2,
                                text = L["预计净花费"],
                                right = ra and ra.MoneyStr and ra.MoneyStr(net, "copper") or tostring(net) }
        else
            rows[#rows + 1] = { kind = "row", h = PD.ROW_H1, col = 2,
                                text = L["预计净花费"],
                                right = format(L["净赚 %s"], ra and ra.MoneyStr and ra.MoneyStr(-net, "copper") or tostring(-net)) }
        end
        if (data.recoveryMissing or 0) > 0 or (not useRealRec and data.productPartial) then
            PushText(rows, L["部分产物暂缺价格：回血为估算下限"], 11,
                     { 0.95, 0.75, 0.4 }, 2)
        end
        PushGap(rows, 2, 2)
        for i = #rows, 1, -1 do
            local sp = rows[i]
            if sp.kind == "gap" and sp.col == 2 and sp.h <= 4 then
                sp.sec = goldSec + 1
                sp.goldSec = true
            elseif sp.kind ~= "gap" and sp.col == 2 then
                sp.sec = goldSec + 1
                sp.goldSec = true
            else
                break
            end
        end
        PD.secCount = goldSec + 1
    end
end

function PD.RouteSupplyItems(plan)
    local ids,seen={},{}
    local function add(id)
        if type(id)=="number" and id>0 and not seen[id] then seen[id]=true;ids[#ids+1]=id end
    end
    for _,list in ipairs({plan and plan.mats or {},plan and plan.formulas or {}}) do
        for _,entry in ipairs(list) do
            local source=PD.PurchaseSourceKind(entry)
            if not entry.known and (source=="ah" or source=="auction") then add(entry.id or entry[1]) end
        end
    end
    for _,d in ipairs(plan and plan.auctionSupplyShortages or {}) do add(d.item) end
    for _,d in ipairs(plan and plan.blockingDiagnostics or {}) do
        if d.code=="auctionSupplyLimited" or d.code=="formulaAuctionSupplyUnknown"
            or d.code=="formulaAuctionSupplyInsufficient" then add(d.item) end
    end
    table.sort(ids);return ids
end

function PD.RouteSupplyNeedsRescan(plan)
    local bridge=getBridge()
    local ids=PD.RouteSupplyItems(plan)
    for _,id in ipairs(ids) do
        if not (bridge and bridge.GetAuctionSupply and bridge.GetAuctionSupply(id)) then return true end
    end
    return false
end

function PD.TrackingStartState(slug)
    slug = slug or PD.cur
    local T = getExec()
    if not T or slug == "poisons" or PD.IsGatherRoute(slug) then
        return false, nil, nil
    end
    if T.IsCombatPaused and T.IsCombatPaused() then
        return false, L["战斗中暂停追踪，脱战后自动恢复。"], nil
    end
    local res = (PD.autoSnapshotSlug == slug) and PD.autoSnapshot or nil
    if res and res.manualActivityPending then
        return false, L["先完成指南中的手动步骤，再按当前技能重新查看路线。"], res
    end
    local computing = res and (res.status == "searching" or res.finalizing)
    if computing then
        return false, ((res and res.restoring) and L["正在恢复已保存路线…"] or L["正在计算升级路线…"]), res
    end
    local hasSteps = (res
        and res.feasible ~= false
        and res.status ~= "selection_required"
        and res.status ~= "recalculate_required"
        and #(res.steps or {}) > 0) and true or false
    if not hasSteps then
        local noRouteMsg = (PD.AutoRouteEnabled(slug) and not PD.HasExistingRoute(slug))
            and L["尚未计算路线，点击「开始计算」"]
            or L["当前没有可追踪的路线：请先点「重新计算」生成升级路线。"]
        return false, noRouteMsg, res
    end
    local scanWarn, scanBlocked = PD.ReplicateScanWarning()
    if scanBlocked and scanWarn then
        return false, scanWarn, res
    end
    return true, nil, res
end

function PD.LevelTool()
    local routeSlug = PD.cur
    local fishRoute = PD.CookingFishingMode and PD.CookingFishingMode() or false
    local recMode = PD.RecoveryModeActive(routeSlug)
    local showExcl = PD.AutoRouteEnabled(routeSlug) and not PD.FixedOnly(routeSlug) and not fishRoute
    if not recMode and PD.autoPage == "recovery" then
        PD.autoPage = "route"
    end
    if not showExcl and PD.autoPage == "exclusions" then
        PD.autoPage = "route"
    end
    local onLog = PD.autoPage == "log"
    local onRec = recMode and PD.autoPage == "recovery" or false
    local onExcl = showExcl and PD.autoPage == "exclusions" or false
    local list = {
        { key = "page_route", text = L["路线"],     on = PD.autoPage ~= "shop" and not onLog and not onRec and not onExcl },
        { key = "page_shop",  text = L["购物清单"], on = PD.autoPage == "shop" },
        { key = "page_log",   text = L["制作记录"], on = onLog },
    }
    if recMode then
        list[#list + 1] = { key = "page_rec", text = L["出售列表"], on = onRec }
    end
    if showExcl then
        local banR, banM = PD.CountBans()
        local nBan = banR + banM
        local exclTip = { { L["图样 / 材料使用管理"], 1, 0.82, 0 } }
        if banR > 0 then exclTip[#exclTip + 1] = { format(L["已禁用图样：%d"], banR), 0.88, 0.42, 0.38 } end
        if banM > 0 then exclTip[#exclTip + 1] = { format(L["已禁用材料：%d"], banM), 0.88, 0.42, 0.38 } end
        if nBan == 0 then exclTip[#exclTip + 1] = { L["管理不使用的图样与材料"], 0.7, 0.7, 0.7 } end
        list[#list + 1] = {
            key = "page_excl",
            text = nBan > 0 and format(L["排除 (%d)"], nBan) or L["排除"],
            on = onExcl,
            tip = exclTip,
        }
    end
    if not onLog and not onRec and not onExcl and PD.autoPage ~= "shop" then
        local snap = (PD.autoSnapshotSlug == PD.cur) and PD.autoSnapshot or nil
        local notes = PD.warnNotes
        if not (notes and notes.slug == PD.cur and notes.plan == snap and PD.PlanHasSteps(snap))
            or snap.status == "selection_required" or snap.status == "recalculate_required" then
            snap, notes = nil, nil
        end
        local head, detail
        if snap then head, detail = PD.PlanSupplyParts(snap) end
        local tip = {}
        if head then tip[#tip + 1] = { head, 0.95, 0.75, 0.4 } end
        if detail then tip[#tip + 1] = { detail, 0.85, 0.85, 0.85 } end
        for _, ln in ipairs(notes and notes.warnings or {}) do tip[#tip + 1] = ln end
        if notes and #notes > 0 then list[1].tip = notes end
        if #tip > 0 then
            list[#list + 1] = { key = "supply_warn",
                                icon = hostMedia("WarnTri"),
                                iconColor = { 1, 1, 1 }, tip = tip }
        end
        local rankTip = PD.RankReminderTip()
        if rankTip then
            list[#list + 1] = { key = "rank_warn",
                                icon = hostMedia("WarnTri"),
                                iconColor = { 1, 1, 1 }, tip = rankTip }
        end
    end
    if not PD.FixedOnly() and PD.cur ~= "mining" then
        if fishRoute or PD.Setting("autoRoute") then
            local pairContext = not fishRoute and PD.RoutePairContext() or nil
            if pairContext and pairContext.requiresPartner then
                list[#list + 1] = {key = "partner", align = "right",
                                   text = L["搭配专业"], on = PD.partnerPicker == PD.cur}
            end
        end
    end
    local xp = getExec()
    if xp and PD.cur ~= "poisons" and not PD.IsGatherRoute() then
        local trackRun, trackPlan = TrackRunOf(PD.cur)
        if trackRun then
            local total = trackPlan and #(trackPlan.steps or {}) or 0
            local cur = math.min(trackRun.currentIndex or 1, total)
            list[#list + 1] = { key = "track", align = "right", on = true, tone = "blue",
                                text = trackPlan and format(L["追踪 %d/%d"], cur, total) or L["结束追踪"], tip = {
                                    { L["结束追踪"], 1, 0.82, 0 },
                                    { trackPlan and L["不再升级时，请点击此按钮结束追踪；制作记录保留。"]
                                        or L["执行计划缺失或无法读取；请结束追踪后重新计算。"] },
                                    { L["连续 48 小时无制作（含离线）自动结束；战斗中暂停，脱战后恢复。"], 0.85, 0.85, 0.85 },
                                    { L["关闭 HUD 只隐藏窗口，不会结束追踪。"], 0.85, 0.85, 0.85 },
                                } }
        else
            local ready, reasonText = PD.TrackingStartState(PD.cur)
            local tip = {
                { L["开始追踪"], 1, 0.82, 0 },
                { L["固定当前路线，记录制作与产出，更新步骤进度和材料缺口。"] },
            }
            if not ready and reasonText then
                tip[#tip + 1] = { reasonText, 0.98, 0.60, 0.46 }
            else
                tip[#tip + 1] = { L["连续 48 小时无制作（含离线）自动结束；战斗中暂停，脱战后恢复。"], 0.85, 0.85, 0.85 }
                tip[#tip + 1] = { L["不再升级时，请再次点击此按钮结束追踪；制作记录保留。"], 0.85, 0.85, 0.85 }
            end
            list[#list + 1] = {
                key = "track",
                align = "right",
                tone = "blue",
                disabled = not ready,
                text = L["开始追踪"],
                tip = tip,
            }
        end
    end
    if not PD.FixedOnly() then
        local hist = { key = "route_history", align = "right",
                       text = L["历史路线"], on = (PD.histOpenSlug == PD.cur),
                       tip = { { L["历史路线"], 1, 0.82, 0 },
                           { format(L["最近 %d 次计算的时间、起始与目标等级、步数与总花费。"], PD.HISTORY_MAX), 0.85, 0.85, 0.85 } } }
        list[#list + 1] = hist
    end
    do
        local automatic = PD.AutoRouteEnabled()
        local hasRoute = automatic and PD.HasExistingRoute(routeSlug) or false
        local need = PD.RecalcNeeded()
        local recText
        if not automatic then
            recText = L["刷新费用"]
        elseif not hasRoute then
            recText = L["开始计算"]
        elseif PD.policyDirty and PD.policyDirty[PD.cur] then
            recText = L["重新计算（应用排除）"]
        else
            recText = L["重新计算"]
        end
        local rec = { key = "recalc", align = "right", primary = need, glow = need, text = recText }
        if not automatic then
            rec.tip = { { rec.text, 1, 0.82, 0 },
                { L["按最新报价刷新固定参考路线的采购费用，配方顺序不变。"], 0.85, 0.85, 0.85 } }
        elseif not hasRoute then
            rec.tip = { { rec.text, 1, 0.82, 0 },
                { L["按当前设置与拍卖行行情计算升级路线。"], 0.85, 0.85, 0.85 } }
        elseif need then
            rec.tip = { { rec.text, 1, 0.82, 0 },
                { L["设置、排除或拍卖行行情已变化，点击重新计算更新路线。"], 0.85, 0.85, 0.85 } }
        else
            rec.tip = { { rec.text, 1, 0.82, 0 },
                { L["手动按当前价格与设置重新计算升级路线。"], 0.85, 0.85, 0.85 } }
        end
        list[#list + 1] = rec
    end
    return list, function(k)
        if k == "page_route" then
            if PD.autoPage == "exclusions" then PD.FlushPolicies() end
            PD.autoPage = "route"
            PD.exclusionsOpen = false
        elseif k == "page_shop" then
            if PD.autoPage == "exclusions" then PD.FlushPolicies() end
            PD.autoPage = "shop"
            PD.exclusionsOpen = false
        elseif k == "page_log" then
            if PD.autoPage == "exclusions" then PD.FlushPolicies() end
            PD.autoPage = "log"
            PD.exclusionsOpen = false
        elseif k == "page_rec" then
            if PD.autoPage == "exclusions" then PD.FlushPolicies() end
            PD.autoPage = "recovery"
            PD.exclusionsOpen = false
        elseif k == "page_excl" then
            PD.autoPage = "exclusions"
            PD.partnerPicker = nil
        elseif k == "goto_watchlist" then
            if PD.WatchlistSupported(PD.cur) then
                PD.wlPicking = false
                PD.SetTab("watchlist")
                return
            end
        elseif k == "eng_spec" then
            PD.ShowSpecChoiceMenu(PD.RecipeChip("eng_spec"), PD.cur)
        elseif k == "supply_warn" then
            if PD.autoPage == "exclusions" then PD.FlushPolicies() end
            PD.autoPage = "shop"
            PD.exclusionsOpen = false
        elseif k == "shop_group" then
            PD.shopGroup = not PD.shopGroup
            PD.RequestRender()
        elseif k == "import_list" then
            local pf = getFollow()
            local p = profEntryOf(PD.cur)
            local name = (p and p.name) or PD.cur
            if pf and pf.ImportShoppingList then pcall(pf.ImportShoppingList, PD.cur, name) end
            playSoundSafe(1)
        elseif k == "route_history" then
            PD.ToggleRouteHistory()
        elseif k == "recalc" then
            if PD.cur ~= routeSlug then return end
            PD.DoRecalc(routeSlug)
        elseif k == "exclusions" then
            if PD.autoPage == "exclusions" then
                PD.FlushPolicies()
                PD.autoPage = "route"
            else
                PD.autoPage = "exclusions"
                PD.partnerPicker = nil
            end
        elseif k == "ex_sub_recipe" then
            PD.exSub = "recipe"
        elseif k == "ex_sub_material" then
            PD.exSub = "material"
        elseif k == "partner" then
            if PD.partnerPicker == PD.cur then PD.partnerPicker = nil
            else PD.partnerPicker = PD.cur end
            if PD.autoPage == "exclusions" then PD.autoPage = "route" end
            PD.exclusionsOpen = false
            PD.FlushPolicies()
        elseif k == "restore_all" then
            local E = getEco()
            if E and E.ResetPolicies then E.ResetPolicies(PD.cur) end
            PD.policyDirty = PD.policyDirty or {}; PD.policyDirty[PD.cur] = true
            PD.exReg = nil
            local mdb = ProfDB()
            if mdb.matBan then mdb.matBan[PD.cur] = nil end
            PD.MarkRouteStale(PD.cur, "settings")
        elseif k == "stop_search" then
            local ra = raMod()
            if ra and ra.Cancel then ra.Cancel(PD.cur) end
        elseif k == "track" then
            local T = getExec()
            if T and T.GetActive and T.GetActive(PD.cur) then
                local follow = getFollow()
                if follow and follow.RequestEndTracking then
                    follow.RequestEndTracking(PD.cur)
                else
                    if follow and follow.SuspendAutoTrack then
                        follow.SuspendAutoTrack(PD.cur)
                    end
                    local ra = raMod()
                    if ra and ra.EndExecution then
                        ra.EndExecution(PD.cur)
                    elseif T.End then
                        T.End(PD.cur, "cancel")
                    end
                    PD.autoSnapshotSlug = nil
                end
            else
                local ready, reasonText, res = PD.TrackingStartState(PD.cur)
                local bound, reason
                if ready and T and T.StartNew then bound, reason = T.StartNew(PD.cur, res) end
                if not bound then
                    local msg = PD.ReplicateScanMessage(reason) or reasonText
                        or PD.ReplicateScanWarning()
                        or L["当前没有可追踪的路线：请先点「重新计算」生成升级路线。"]
                    if UIErrorsFrame and UIErrorsFrame.AddMessage then
                        pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, msg, 1, 0.82, 0.4)
                    elseif DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
                        pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME, msg, 1, 0.82, 0.4)
                    end
                end
            end
        end
        PD.RequestRender()
    end
end

function PD.PurgeProfCaches()
    PD.__warmedSlugs = {}
    PD.__writSelState = nil
    PD.__crateSelState = nil
    local dbMod = getDBMod()
    local prof = (dbMod and dbMod.Ensure and dbMod.Ensure()) or ProfDB()
    if type(prof) ~= "table" then return false end
    prof.routeCache = nil
    prof.routeHistory = nil
    local economy = type(prof.economy) == "table" and prof.economy or nil
    if economy then
        local E = getEco()
        local me = E and E.CharacterKey and E.CharacterKey() or nil
        for key in pairs(economy) do
            if key ~= me then economy[key] = nil end
        end
    end
    local XP = getExec()
    if XP and XP.PruneAll then pcall(XP.PruneAll, 1) end
    return true
end

function PD.ClearScanData()
    local bridge = getBridge()
    local cleared = false
    if bridge and bridge.ClearSavedScans then
        cleared = bridge.ClearSavedScans() and true or false
    end
    PD.autoSnapshot = nil
    PD.autoSnapshotSlug = nil
    PD.PurgeProfCaches()
    if PD.built and pageVisible(PD.page) then PD.RequestRender() end
    return cleared
end

function PD.AskClearScanData()
    if not (StaticPopupDialogs and StaticPopup_Show) then return PD.ClearScanData() end
    StaticPopupDialogs.DF_PROF_CLEAR_SCAN = StaticPopupDialogs.DF_PROF_CLEAR_SCAN or {
        text = L["清空扫描数据与无用缓存？行情扫描副本、旧版本路线缓存、其他角色的配方数据、已归档的路线执行记录与历史方案都会被删除；进行中的路线保留。"],
        button1 = L["清空"], button2 = L["取消"],
        OnAccept = function() PD.ClearScanData() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
    StaticPopup_Show("DF_PROF_CLEAR_SCAN")
    return true
end

PD.SET_ROW_H = 24
PD.SET_MORE = ">"
PD.SET_GRP_COLOR = { 0.60, 0.66, 0.76 }
PD.SET_GROUPS = {
    { L["路线计算"], { "autoFromCurrent", "autoStartSkill", "autoUseBagMaterials", "autoRouteRiskMode", "autoCraftTools", "autoSecondaryLeveling" }, 1 },
    { L["制造台与设施"], { "allowT2CampStations", "allowT3CampStations" }, 1 },
    { L["界面显示"], { "greyPassed", "hlCurrent" }, 1 },
    { L["数据维护"], { "clearScanData" }, 1 },
    { L["材料与配方来源"], { "autoOnlyAH", "autoBuyLimitedFormulas", "autoAllowDropFormulas", "autoAllowCurrencyFormulas", "allowQuestSources", "allowInstanceVendors", "allowInstanceTrainers" }, 2 },
    { L["回血设置"], { "auctionRecoveryEnabled", "recoveryFee" }, 2 },
}

PD.MINING_SMELT_SET_GROUPS = {
    { L["路线计算"], { "autoFromCurrent", "autoStartSkill", "autoUseBagMaterials", "autoRouteRiskMode", "autoOnlyAH" }, 1 },
    { L["界面显示"], { "greyPassed", "hlCurrent" }, 2 },
    { L["数据维护"], { "clearScanData" }, 2 },
}

function PD.SettingsResetSpecs(slug)
    slug = slug or PD.cur
    local fixedOnly = PD.FixedOnly(slug)
    local gatherRoute = PD.IsGatherRoute(slug)
    local miningSmelt = PD.IsMiningSmelt(slug)
    local fishRoute = PD.CookingFishingMode(slug)
    local autoRouteOn = PD.AutoRouteEnabled(slug) and not fixedOnly
    local recModeOn = PD.RecoveryModeActive(slug)
    local specs = {
        { k = "greyPassed", route = false },
        { k = "hlCurrent", route = false },
    }
    if miningSmelt then
        local fromCurrent = PD.Setting("autoFromCurrent", slug)
        specs[#specs + 1] = { k = "autoFromCurrent", route = true }
        specs[#specs + 1] = { k = "autoStartSkill", route = true, num = true, visible = not fromCurrent }
        if PD.BagMaterialsAvailable(slug) then
            specs[#specs + 1] = { k = "autoUseBagMaterials", route = true }
        end
        specs[#specs + 1] = { k = "autoRouteRiskMode", route = true, raw = true }
        specs[#specs + 1] = { k = "autoOnlyAH", route = true }
        return specs, true
    end
    if autoRouteOn and not fixedOnly and not gatherRoute then
        local fromCurrent = PD.Setting("autoFromCurrent", slug)
        specs[#specs + 1] = { k = "autoFromCurrent", route = true }
        specs[#specs + 1] = { k = "autoStartSkill", route = true, num = true, visible = not fromCurrent }
        if PD.BagMaterialsAvailable(slug) then
            specs[#specs + 1] = { k = "autoUseBagMaterials", route = true }
        end
        if not fishRoute then
            specs[#specs + 1] = { k = "autoRouteRiskMode", route = true, raw = true }
        end
        specs[#specs + 1] = { k = "autoCraftTools", route = true }
        if not fishRoute then
            specs[#specs + 1] = { k = "autoSecondaryLeveling", route = true }
        end
        specs[#specs + 1] = { k = "autoOnlyAH", route = true }
        specs[#specs + 1] = { k = "autoBuyLimitedFormulas", route = true }
        specs[#specs + 1] = { k = "autoAllowDropFormulas", route = true }
        specs[#specs + 1] = { k = "autoAllowCurrencyFormulas", route = true }
        specs[#specs + 1] = { k = "autoExcludeQuestRecipes", route = true }
        specs[#specs + 1] = { k = "autoExcludeQuestTrainers", route = true }
        specs[#specs + 1] = { k = "autoExcludeQuestVendors", route = true }
        specs[#specs + 1] = { k = "autoExcludeInstanceVendors", route = true }
        specs[#specs + 1] = { k = "autoExcludeInstanceTrainers", route = true }
        specs[#specs + 1] = { k = "autoExcludeT2CampStations", route = true }
        specs[#specs + 1] = { k = "autoExcludeT3CampStations", route = true }
    end
    if recModeOn and not fixedOnly and not gatherRoute then
        local ahRecOn = PD.Setting("auctionRecoveryEnabled", slug)
        specs[#specs + 1] = { k = "auctionRecoveryEnabled", route = true }
        specs[#specs + 1] = { k = "recoveryFeePercent", route = true, num = true, visible = ahRecOn }
    end
    return specs, autoRouteOn and not fixedOnly and not gatherRoute
end

local function settingDiffers(spec, slug)
    local def = PD.SettingDefault(spec.k, slug)
    if spec.num then
        local cur = tonumber(PD.SettingRaw(spec.k, slug))
        local want = tonumber(def)
        if cur == nil then cur = want end
        return cur ~= want, want
    elseif spec.raw then
        return PD.SettingRaw(spec.k, slug) ~= def, def
    else
        local want = def and true or false
        return PD.Setting(spec.k, slug) ~= want, want
    end
end

function PD.HasCustomLevelingSettings(slug)
    slug = slug or PD.cur
    local specs = PD.SettingsResetSpecs(slug)
    for _, spec in ipairs(specs) do
        if spec.visible ~= false then
            local diff = settingDiffers(spec, slug)
            if diff then return true end
        end
    end
    return false
end

function PD.ResetLevelingSettings(slug)
    slug = slug or PD.cur
    local specs, autoActive = PD.SettingsResetSpecs(slug)
    if autoActive and type(PD.setEdits) == "table" then
        local defStart = tonumber(PD.SettingDefault("autoStartSkill", slug)) or 1
        for _, eb in ipairs(PD.setEdits) do
            if eb and eb.HasFocus and eb:HasFocus() then
                if eb.SetText then eb:SetText(tostring(defStart)) end
                if eb.ClearFocus then eb:ClearFocus() end
            end
        end
    end
    if feeForm and feeForm.IsShown and feeForm:IsShown() then
        feeForm:Hide()
    end
    if budgetForm and budgetForm.IsShown and budgetForm:IsShown() then
        budgetForm:Hide()
    end
    local displayChanged, routeChanged = false, false
    for _, spec in ipairs(specs) do
        local diff, want = settingDiffers(spec, slug)
        if diff then
            PD.SetSettingRaw(spec.k, want, slug)
            if spec.route then
                if spec.visible ~= false then routeChanged = true end
            else
                displayChanged = true
            end
        end
    end
    if routeChanged then
        PD.MarkRouteStale(slug, "settings")
    elseif displayChanged then
        PD.RequestRender()
    end
    return displayChanged or routeChanged, routeChanged
end

local function EnsureSetResetBtn()
    if PD.setResetBtn then return PD.setResetBtn end
    if not (PD.child and type(CreateFrame) == "function") then return nil end
    local label = L["默认设置"]
    local w = select(1, PD.ToolSize(label))
    local bt = NewButton(PD.child, label, w, PD.TOOL_H, 14)
    if not bt or type(bt.SetPoint) ~= "function" then return nil end
    SetButtonSelected(bt, false)
    if bt.SetMotionScriptsWhileDisabled then bt:SetMotionScriptsWhileDisabled(true) end
    bt:SetScript("OnClick", function()
        PD.ResetLevelingSettings(PD.cur)
        playSoundSafe(1)
    end)
    bt:HookScript("OnEnter", function(self)
        PD.TipShow(self, self.__tip)
    end)
    bt:HookScript("OnLeave", function()
        if GameTooltip and GameTooltip.Hide then GameTooltip:Hide() end
    end)
    bt:Hide()
    PD.setResetBtn = bt
    return bt
end

function PD.RowsSettings(rows)
    PD.noZebra = true
    PD.gridSepOn = true
    local fixedOnly = PD.FixedOnly()
    local gatherRoute = PD.IsGatherRoute()
    local miningSmelt = PD.IsMiningSmelt()
    local fishRoute = PD.CookingFishingMode()
    local autoRouteOn = PD.AutoRouteEnabled() and not fixedOnly
    local recModeOn = PD.RecoveryModeActive()
    PushHead(rows, L["升级页设置"])
    rows[#rows].resetBtn = true
    PushGap(rows, 6)
    if not autoRouteOn and not fixedOnly and not gatherRoute then
        PushText(rows, L["当前为固定参考模式；切换顶部「模式」为「自动」后，可调整选路与配方来源设置。"], 14, C_GREY)
    else
        PushText(rows, L["这里的开关只作用于当前专业「升级」页的路线与显示，不影响其他页签。"], 14, C_GREY)
    end
    local function markRouteDirty()
        local ra = raMod()
        if ra and ra.Invalidate then ra.Invalidate() end
    end
    local defs = {
        { k = "greyPassed", name = L["已过段落灰显"],
          desc = L["当前技能已经超过的步骤整行变暗，方便聚焦后面要做的步骤。"],
          d1 = L["开启：已过步骤文字变暗、图标去色。"],
          d2 = L["关闭：所有步骤保持正常亮度。"] },
        { k = "hlCurrent", name = L["当前段落高亮"],
          desc = L["给当前正在做的步骤加一圈绿色边框，一眼定位进度。"],
          d1 = L["开启：当前步骤显示主题绿描边外框。"],
          d2 = L["关闭：不显示高亮外框。"] },
        { k = "autoFromCurrent", name = L["从当前技能开始"],
          desc = L["决定自动路线是从角色当前技能接着算，还是从指定起点算全程。"],
          d1 = L["开启：从当前技能算到目标等级，适合边练边看。"],
          d2 = L["关闭：从下方自定义起始点数（默认 1）算全程，适合预估总花费。"] },
        { k = "autoUseBagMaterials", name = L["使用背包已有材料"],
          desc = L["优先消耗背包里现成的材料，减少额外购买（不包含银行）。"],
          d1 = L["开启：背包已有材料按零支出参与选路与采购，缺口再去比价购买。"],
          d2 = L["关闭：按全部材料都需要购买来计算路线与花费。"] },
        { k = "autoRouteRiskMode", name = L["全程优先稳健配方"],
          desc = L["控制选路时有多倾向于避开不一定涨点的黄、绿配方。"],
          d1 = L["关闭（默认）：以更省钱为主，只在后期高价段避开看脸的黄、绿配方。"],
          d2 = L["开启：全程尽量少选黄、绿配方，宁可多花一点金币也追求稳妥升点。"],
          togGet = function()
              return PD.SettingRaw("autoRouteRiskMode", PD.cur) == "quantile"
          end,
          togSet = function()
              local nextOn = PD.SettingRaw("autoRouteRiskMode", PD.cur) ~= "quantile"
              PD.ChangeRouteSetting("autoRouteRiskMode", nextOn and "quantile" or "expected", PD.cur)
              markRouteDirty()
              return nextOn
          end },
        { k = "autoCraftTools", name = L["自动备齐专业工具"],
          desc = L["自动把升级必需但尚未拥有的工具（如铁匠锤、符文棒）纳入采购或制作。"],
          d1 = L["开启：已有工具不重复准备，缺少的工具自动比较购买与自制。"],
          d2 = L["关闭：不额外安排工具准备。"] },
        { k = "autoSecondaryLeveling", name = L["联合升级另一主专业"],
          desc = L["允许另一主专业一起自制中间材料并同步升级，以降低总支出。"],
          d1 = L["关闭（默认）：只规划当前专业，其他专业产物直接购买。"],
          d2 = L["开启：计入另一主专业所需的材料与费用，最高 300 级。"] },
        { k = "autoOnlyAH", name = L["跳过无报价材料"],
          desc = L["材料在商人和拍卖行都查不到价格时，是否跳过对应配方。"],
          d1 = L["开启（默认）：跳过缺价配方，算出的路线花费更准确。"],
          d2 = L["关闭：缺价配方也可排入路线，但总花费仅供参考。"] },
        { k = "autoBuyLimitedFormulas", name = L["允许限量商人图纸"],
          desc = L["允许路线选用限量刷新的 NPC 图纸参与比价。"],
          d1 = L["关闭（默认）：不依赖限量商人；拍卖行有货时仍可正常选用。"],
          d2 = L["开启：可能推荐限量商人出售的图纸，但到场时可能已被别人买空。"] },
        { k = "autoAllowDropFormulas", name = L["允许掉落拾取绑定图纸"],
          desc = L["允许通过怪物掉落、宝箱等非购买方式获得的拾取绑定图纸参与路线。"],
          d1 = L["关闭（默认）：不选用需要自己刷的拾取绑定图纸。"],
          d2 = L["开启：允许纳入路线，并在购物清单里单独提醒获取方式。"] },
        { k = "autoAllowCurrencyFormulas", name = L["允许通货兑换图纸"],
          desc = L["允许需要用声望币、物品等通货兑换的图纸参与路线。"],
          d1 = L["关闭（默认）：不选用通货兑换图纸（拍卖行可买的图纸不受限）。"],
          d2 = L["开启：允许将通货兑换图纸纳入路线。"] },
        { k = "allowQuestSources", name = L["允许任务配方与任务NPC"],
          desc = L["允许需要完成前置任务才能获取的配方、训练师或商人参与路线。"],
          d1 = L["关闭（默认）：避开任务配方及需任务解锁的训练师和商人；已学会或背包已有的配方仍正常可用。"],
          d2 = L["开启：允许任务奖励配方与任务解锁 NPC 参与选路。"],
          togGet = function()
              return not (PD.Setting("autoExcludeQuestRecipes", PD.cur)
                  and PD.Setting("autoExcludeQuestTrainers", PD.cur)
                  and PD.Setting("autoExcludeQuestVendors", PD.cur))
          end,
          togSet = function()
              local curAllow = not (PD.Setting("autoExcludeQuestRecipes", PD.cur)
                  and PD.Setting("autoExcludeQuestTrainers", PD.cur)
                  and PD.Setting("autoExcludeQuestVendors", PD.cur))
              local nextAllow = not curAllow
              local ex = not nextAllow
              PD.SetSettingRaw("autoExcludeQuestRecipes", ex, PD.cur)
              PD.SetSettingRaw("autoExcludeQuestTrainers", ex, PD.cur)
              PD.ChangeRouteSetting("autoExcludeQuestVendors", ex, PD.cur)
              markRouteDirty()
              return nextAllow
          end },
        { k = "allowInstanceVendors", name = L["允许副本内商人"],
          desc = L["允许路线向地下城或团队副本内的图纸商人购买图纸。"],
          d1 = L["关闭（默认）：避开副本内商人；若拍卖行或野外商人有货仍正常选用。"],
          d2 = L["开启：允许去黑石深渊、厄运之槌等副本内商人处采购图纸。"],
          togGet = function()
              return not PD.Setting("autoExcludeInstanceVendors", PD.cur)
          end,
          togSet = function()
              local nextAllow = PD.Setting("autoExcludeInstanceVendors", PD.cur)
              PD.ChangeRouteSetting("autoExcludeInstanceVendors", not nextAllow, PD.cur)
              markRouteDirty()
              return nextAllow
          end },
        { k = "allowInstanceTrainers", name = L["允许副本内训练师"],
          desc = L["允许路线向地下城或团队副本内的训练师学习配方（如奥达曼安诺拉）。"],
          d1 = L["关闭（默认）：避开副本内训练师的配方；不影响 225 级大师上限指引。"],
          d2 = L["开启：允许采用副本内训练师配方（附魔专业默认开启，因 225 级必去奥达曼）。"],
          togGet = function()
              return not PD.Setting("autoExcludeInstanceTrainers", PD.cur)
          end,
          togSet = function()
              local nextAllow = PD.Setting("autoExcludeInstanceTrainers", PD.cur)
              PD.ChangeRouteSetting("autoExcludeInstanceTrainers", not nextAllow, PD.cur)
              markRouteDirty()
              return nextAllow
          end },
        { k = "allowT2CampStations", name = L["允许 T2 营地制造台"],
          desc = L["允许路线选用需要 T2 营地制造台（纺车、制革架、发酵桶）的配方；主城铁砧不受限制。"],
          d1 = L["关闭（默认）：排除需要 T2 营地制造台的配方（已学会的图纸也会避开）。"],
          d2 = L["开启：允许 T2 营地制造台配方参与自动选路。"],
          togGet = function()
              return not PD.Setting("autoExcludeT2CampStations", PD.cur)
          end,
          togSet = function()
              local nextAllow = PD.Setting("autoExcludeT2CampStations", PD.cur)
              PD.ChangeRouteSetting("autoExcludeT2CampStations", not nextAllow, PD.cur)
              markRouteDirty()
              return nextAllow
          end },
        { k = "allowT3CampStations", name = L["允许 T3 营地制造台"],
          desc = L["允许路线选用需要 T3 营地制造台（织布机、缝纫机、铁炉、大师级熔炉、炼金实验室、奥术熔炉、工作台等）的配方。"],
          d1 = L["关闭（默认）：排除需要 T3 营地制造台的配方（已学会的图纸也会避开）；副本内制造台始终禁止。"],
          d2 = L["开启：允许 T3 营地制造台配方参与自动选路（需自行或借用他人营地设施）。"],
          togGet = function()
              return not PD.Setting("autoExcludeT3CampStations", PD.cur)
          end,
          togSet = function()
              local nextAllow = PD.Setting("autoExcludeT3CampStations", PD.cur)
              PD.ChangeRouteSetting("autoExcludeT3CampStations", not nextAllow, PD.cur)
              markRouteDirty()
              return nextAllow
          end },
        { k = "auctionRecoveryEnabled", name = L["拍卖行回血（易卖清单与自选）"],
          desc = L["决定回血模式里剩余产物是全部卖商人，还是对易卖物品按拍卖行估价。"],
          d1 = L["开启（默认）：易卖白名单产物与玩家自选回血配方按拍卖行净价算回血，其余仍按卖商人算。"],
          d2 = L["关闭：所有剩余产物统一按卖给商人价格算回血。"] },
    }
    local byKey = {}
    for _, d in ipairs(defs) do byKey[d.k] = d end
    local MINING_SMELT_ALLOWED = {
        greyPassed = true,
        hlCurrent = true,
        autoFromCurrent = true,
        autoUseBagMaterials = true,
        autoRouteRiskMode = true,
        autoOnlyAH = true,
    }
    local function allowed(k)
        if k == "greyPassed" or k == "hlCurrent" then return true end
        if fixedOnly or gatherRoute then return false end
        if miningSmelt then
            if not MINING_SMELT_ALLOWED[k] then return false end
            if k == "autoUseBagMaterials" then return PD.BagMaterialsAvailable() end
            return true
        end
        if k == "auctionRecoveryEnabled" then return recModeOn end
        if not autoRouteOn then return false end
        if k == "autoUseBagMaterials" then return PD.BagMaterialsAvailable() end
        if fishRoute and (k == "autoRouteRiskMode" or k == "autoSecondaryLeveling") then return false end
        return true
    end
    local fee = tonumber(PD.SettingRaw("recoveryFeePercent")) or 5

    local function pushTextCol(text, fs, color, col)
        for _, ln in ipairs(PD.Wrap(text, fs, ColTextW(col))) do
            rows[#rows + 1] = { kind = "text", text = ln, fs = fs, color = color,
                                col = col, fcol = col, noSpan = true }
        end
    end
    local function pushGapCol(h, col)
        rows[#rows + 1] = { kind = "gap", h = h, col = col, fcol = col, noSpan = true }
    end
    local function pushToggle(d, col)
        local togKey = nil
        if not d.togGet then togKey = d.k end
        rows[#rows + 1] = {
            kind = "row", h = PD.SET_ROW_H, col = col, fcol = col, fs = 14,
            text = d.name,
            togKey = togKey,
            togGet = d.togGet,
            togSet = d.togSet,
            help = { { d.name }, { d.desc, 0.7, 0.7, 0.7 }, { d.d1, 0.7, 0.7, 0.7 }, { d.d2, 0.7, 0.7, 0.7 } },
        }
    end
    local function pushFee(col)
        rows[#rows + 1] = {
            kind = "row", h = PD.SET_ROW_H, col = col, fcol = col, fs = 14,
            text = L["拍卖行手续费"],
            right = format("%d%%  %s", fee, PD.SET_MORE),
            act = function(row) PD.ShowRecoveryFeeMenu(row) end,
            help = { { L["拍卖行手续费"], 1, 1, 1 },
                     { L["开启拍卖行回血后，卖出产物时扣除的佣金比例；只影响回血与净成本，不影响采购价。"], 0.7, 0.7, 0.7 },
                     { format(L["当前 %d%%；点击选择常用比例或自定义（0–25%%）。"], fee), 0.7, 0.7, 0.7 } },
        }
    end
    for _, grp in ipairs(miningSmelt and PD.MINING_SMELT_SET_GROUPS or PD.SET_GROUPS) do
        local gcol = (grp[3] == 2) and 2 or 1
        local items = {}
        for _, key in ipairs(grp[2]) do
            local kk = key
            if kk == "recoveryFee" then
                if recModeOn and PD.Setting("auctionRecoveryEnabled") then
                    items[#items + 1] = pushFee
                end
            elseif kk=="autoStartSkill" and autoRouteOn and not PD.Setting("autoFromCurrent") then
                items[#items+1]=function(col)
                    rows[#rows+1]={kind="row",h=PD.SET_ROW_H,col=col,fcol=col,fs=14,
                        text=L["起始技能点数"],editKey="autoStartSkill",
                        help={{L["起始技能点数"]},
                            {L["关闭「从当前技能开始」后生效：路线从这里输入的点数开始算，而不是 1。"],.7,.7,.7},
                            {L["输入 1–300 之间的整数，默认 1。"],.7,.7,.7}}}
                end
            elseif kk=="clearScanData" and not fixedOnly and not gatherRoute then
                items[#items+1]=function(col)
                    rows[#rows+1]={kind="row",h=PD.SET_ROW_H,col=col,fcol=col,fs=14,
                        text=L["清理缓存与扫描数据"],right=L["清空"],rightColor={0.98,0.62,0.5},
                        act=PD.AskClearScanData,
                        help={{L["清理缓存与扫描数据"]},
                            {L["清空本插件保存的拍卖行副本、旧路线缓存与历史路线；进行中的追踪不受影响。"],.7,.7,.7},
                            {L["不会删除拍卖行插件自己保存的数据；清空后重新扫描一次拍卖行即可更新价格。"],.7,.7,.7}}}
                end
            elseif byKey[kk] and allowed(kk) then
                local d = byKey[kk]
                items[#items + 1] = function(col) pushToggle(d, col) end
            end
        end
        if #items > 0 then
            pushGapCol(10, gcol)
            pushTextCol(grp[1], 14, PD.SET_GRP_COLOR, gcol)
            pushGapCol(6, gcol)
            for i = 1, #items do
                items[i](gcol)
                if i < #items then pushGapCol(6, gcol) end
            end
        end
    end
end

function PD.PlaceSettingsToggles(rows)
    local n = math.min(#(rows or {}), PD.ROW_CAP)
    local ti, hi, ei = 0, 0, 0
    local resetShown = false
    for i = 1, n do
        local spec = rows[i]
        local rr = PD.rows[i]
        if PD.setOpen and rr then
            rr.a:SetWidth(0)
            if spec.togKey or spec.togGet then rr.a:SetWordWrap(false) end
            if spec.resetBtn then
                local bt = EnsureSetResetBtn()
                if bt then
                    local label = L["默认设置"]
                    if bt.__lbl ~= label then
                        bt.__lbl = label
                        local w = select(1, PD.ToolSize(label))
                        bt:SetSize(w, PD.TOOL_H)
                        bt:SetText(label)
                    end
                    local _, autoActive = PD.SettingsResetSpecs(PD.cur)
                    local miningSmelt = PD.IsMiningSmelt(PD.cur)
                    local modified = PD.HasCustomLevelingSettings(PD.cur)
                    if bt.SetEnabled then bt:SetEnabled(modified) end
                    local tip = {
                        { label, 1, 0.82, 0 },
                        { miningSmelt
                            and L["将采矿熔炼「升级」页的路线计算与界面显示设置恢复为默认配置。"]
                            or (autoActive
                            and L["将当前专业「升级」页的路线计算、配方来源、回血与界面显示设置恢复为默认配置。"]
                            or L["将「升级」页的界面显示开关恢复为默认配置。"]), 0.85, 0.85, 0.85 },
                    }
                    if miningSmelt then
                        tip[#tip + 1] = { L["不影响模式、备料方式、目标等级、排除项与扫描数据。"], 0.7, 0.7, 0.7 }
                    elseif autoActive then
                        tip[#tip + 1] = { L["不影响模式、路线方案、资金预算、目标等级、专精、排除项、易卖清单与扫描数据。"], 0.7, 0.7, 0.7 }
                    end
                    if not modified then
                        tip[#tip + 1] = { L["当前已全部为默认设置。"], 0.55, 0.85, 0.6 }
                    end
                    bt.__tip = tip
                    bt:ClearAllPoints()
                    bt:SetPoint("RIGHT", rr, "RIGHT", -8, 0)
                    bt:SetFrameLevel((rr:GetFrameLevel() or 0) + 10)
                    bt:Show()
                    resetShown = true
                end
            end
            if spec.togKey or spec.togGet then
                ti = ti + 1
                local tg = PD.setToggles[ti]
                tg:ClearAllPoints()
                tg:SetPoint("RIGHT", rr, "RIGHT", -8, 0)
                tg:SetFrameLevel((rr:GetFrameLevel() or 0) + 10)
                local checked
                if type(spec.togGet) == "function" then
                    checked = spec.togGet() and true or false
                else
                    checked = PD.Setting(spec.togKey)
                end
                tg:SetChecked(checked)
                tg.__key = spec.togKey
                tg.__onToggle = spec.togSet
                tg:Show()
            end
            if spec.editKey then
                ei = ei + 1
                local eb = PD.setEdits[ei]
                if eb then
                    eb:ClearAllPoints()
                    eb:SetPoint("RIGHT", rr, "RIGHT", -8, 0)
                    eb:SetFrameLevel((rr:GetFrameLevel() or 0) + 10)
                    local cur = tonumber(PD.SettingRaw(spec.editKey)) or 1
                    if not eb:HasFocus() then eb:SetText(tostring(cur)) end
                    eb:Show()
                end
            end
            if spec.help then
                hi = hi + 1
                local hp = PD.setHelps[hi]
                if hp then
                    hp:ClearAllPoints()
                    hp:SetPoint("LEFT", rr.a, "RIGHT", 6, 0)
                    hp:SetFrameLevel((rr:GetFrameLevel() or 0) + 10)
                    hp.__tip = spec.help
                    hp.icon:SetVertexColor(C_HELP[1], C_HELP[2], C_HELP[3])
                    hp:Show()
                end
            end
        end
    end
    for j = ti + 1, #PD.setToggles do PD.setToggles[j]:Hide() end
    for j = ei + 1, #PD.setEdits do PD.setEdits[j]:Hide() end
    for j = hi + 1, #PD.setHelps do PD.setHelps[j]:Hide() end
    if not resetShown and PD.setResetBtn then PD.setResetBtn:Hide() end
end

PD.CRATE_SPLIT = 0.60
PD.CRATE_OWN_R = 100
PD.OWN_SHIFT = 0.08
function PD.OwnR()
    local lw = tonumber(PD.splitLW) or tonumber(PD.COL_LW) or 0
    return PD.CRATE_OWN_R + math.floor(lw * PD.OWN_SHIFT)
end
function PD.CrateColumns(writ)
    local function two(s)
        if type(s) == "string" and #s == 12 then return s:sub(1, 6) .. "\n" .. s:sub(7) end
        return s
    end
    local cols = {
        { fs = "c2", value = "rightOwn", text = two(L["自身价格"]), zone = "hsOwn", act = "ownAct", on = "ownOn", arrow = 2 },
        { fs = "c", value = "right", text = two(writ and L["拍卖总价"] or L["总价格"]), zone = "hsTot", act = "act", on = "sortOn", arrow = 1 },
    }
    if writ then cols[#cols + 1] = { fs = "d", value = "right2", text = two(L["制造总价"]), zone = "hsCraft", act = "craftAct", on = "craftOn", arrow = 3 } end
    cols[#cols + 1] = { fs = "e", value = "rightUnit", text = two(writ and L["每点声望"] or L["每点青睐"]), zone = "hsGap", act = "unitAct", on = "unitOn", arrow = 4 }
    cols[#cols + 1] = { favCol = true, text = L["收藏"] }
    local FLOOR = { rightOwn = 80, right = 80, right2 = 80, rightUnit = 58 }
    if not PD.crateMeasure and UIParent then
        PD.crateMeasure = MakeFS(UIParent, 12, C_GREY, "RIGHT")
        if PD.crateMeasure and PD.crateMeasure.Hide then PD.crateMeasure:Hide() end
    end
    local measure = PD.crateMeasure
    if measure and measure.SetFont then
        measure:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 12, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        measure:SetWidth(0)
        measure:SetWordWrap(false)
    end
    local right = 6
    for i = #cols, 1, -1 do
        local c = cols[i]
        local mtext = (c.text:gsub("\n.+$", ""))
        if measure and measure.SetText then
            measure:SetText(mtext)
            c.textW = math.ceil(FSW(measure, PD.TextW(mtext, 12)))
        else
            c.textW = math.ceil(PD.TextW(mtext, 12))
        end
        c.w = c.favCol and math.max(44, c.textW + 20) or math.max(FLOOR[c.value] or 88, c.textW + 24)
        c.r = right
        right = right + c.w
    end
    cols.nameR = right + 6
    local avail = PD.GRID_W - PD.OV_GUT
    PD.splitLW = math.max(math.floor(avail * PD.CRATE_SPLIT), math.min(avail - 180, cols.nameR + 132))
    PD.splitRW = avail - PD.splitLW - 8
    return cols
end
function PD.ShortItemName(name)
    if type(name) ~= "string" or name == "" then return name end
    local i, n = 1, #name
    while i <= n do
        local c = string.byte(name, i)
        if c == 0x3A then
            local s = string.sub(name, i + 1)
            return (s ~= "") and s or name
        end
        if c == 0xEF then
            local b2, b3 = string.byte(name, i + 1, i + 2)
            if b2 == 0xBC and b3 == 0x9A then
                local s = string.sub(name, i + 3)
                return (s ~= "") and s or name
            end
        end
        if c < 0x80 then
            i = i + 1
        elseif c >= 0xF0 then
            i = i + 4
        elseif c >= 0xE0 then
            i = i + 3
        elseif c >= 0xC0 then
            i = i + 2
        else
            return name
        end
    end
    return name
end
PD.__crateLineHCache = {}
function PD.CrateRowHeight(text, cols, extraSub)
    local fs = PD.crateMeasure
    if not (fs and fs.SetFont) then return extraSub and 56 or 44 end
    local fontPath = getFont() or "Fonts\\FRIZQT__.TTF"
    local cache = PD.__crateLineHCache
    local lineH = cache[fontPath]
    if not lineH then
        fs:SetFont(fontPath, 13, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        fs:SetWidth(0)
        fs:SetWordWrap(false)
        fs:SetNonSpaceWrap(true)
        fs:SetText((type(text) == "string" and text ~= "") and text or "Ag")
        lineH = math.ceil(fs:GetStringHeight() or 0)
        if lineH <= 0 then lineH = 14 end
        cache[fontPath] = lineH
    end
    local h = math.max(44, lineH + 24)
    if extraSub then h = math.max(56, h + 16) end
    return h
end
function PD.PaintCrateColumns(r, spec, h, padL)
    local head = spec.kind == "colhead"
    if head then
        r.a:SetText(spec.text or "")
        r.a:SetTextColor(Unpack(C_GREY))
        r.a:ClearAllPoints()
        r.a:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.b:SetText(""); r.d:SetText(""); r.e:SetText(""); r.f:SetText("")
    end
    local nameW = math.max(0, (r:GetWidth() or 0) - spec.priceCols.nameR - (padL or 6))
    r.a:SetWidth(nameW)
    r.a:SetWordWrap(false)
    local _, afs = r.a:GetFont()
    r.a:SetText(PD.Fit(r.a:GetText() or "", afs or 13, nameW))
    r.b:SetWidth(nameW)
    if not head then
        local topPad = 4
        local gapAB = 2
        local gapB2 = 2
        r.b:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 11, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
        local b2 = r.b2
        if spec.sub2 then
            b2:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 11, getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE")
            b2:SetText(spec.sub2)
            b2:SetTextColor(Unpack(C_GREY))
            b2:SetWidth(nameW)
            b2:SetHeight(math.max(1, b2:GetStringHeight() or 0))
            b2:Show()
            local nameH = math.max(1, r.a:GetStringHeight() or 0)
            local subH = math.max(1, r.b:GetStringHeight() or 0)
            local sub2H = math.max(1, b2:GetStringHeight() or 0)
            gapAB = 4
            gapB2 = 3
            local rowH = r:GetHeight() or h or 0
            local total = nameH + gapAB + subH + gapB2 + sub2H
            topPad = math.floor((rowH - total) / 2 + 0.5)
            if topPad < 4 then topPad = 4 end
        else
            b2:SetText("")
            b2:Hide()
        end
        r.a:ClearAllPoints()
        r.a:SetPoint("TOPLEFT", r, "TOPLEFT", padL or 6, -topPad)
        r.a:SetHeight(math.max(1, r.a:GetStringHeight() or 0))
        r.a:SetNonSpaceWrap(true)
        r.a:SetJustifyV("TOP")
        r.b:ClearAllPoints()
        r.b:SetPoint("TOPLEFT", r.a, "BOTTOMLEFT", 0, -gapAB)
        if spec.tag and r.tagChip:IsShown() then
            local chipW = r.tagChip:GetWidth() or 0
            local chipX = math.max(0, nameW - chipW)
            local subTxt = r.b:GetText() or ""
            if PD.TextW(subTxt, 11) > chipX then
                r.b:SetText(PD.Fit(subTxt, 11, chipX))
            end
            r.tagChip:ClearAllPoints()
            r.tagChip:SetPoint("LEFT", r.b, "LEFT", chipX, 0)
            r.b:SetWidth(nameW)
        end
        if spec.doneToday then
            local chip = PD.DoneChip(r)
            local hui = getHui()
            local ink = { 0.25, 0.85, 0.25 }
            local cfill = chip.__chipFill or chip.__fillPieces
            chip.fs:SetText(spec.doneToday)
            if hui and hui.PaintSolidFill and cfill and hui.ChipSolidBase then
                chip.fs:SetTextColor(1, 1, 1)
                hui.PaintSolidFill(cfill, hui.ChipSolidBase(ink))
                if chip.__chipBorder then
                    for _, t in ipairs(chip.__chipBorder) do
                        t:SetVertexColor(ink[1], ink[2], ink[3])
                        t:SetAlpha(1)
                    end
                end
            else
                chip.fs:SetTextColor(Unpack(ink))
            end
            local pad = (hui and hui.CHIP_S_PAD) or 5
            local minw = (hui and hui.CHIP_S_MIN_W) or 24
            local chipW = math.max(FSW(chip.fs, PD.TextW(spec.doneToday, 11)) + pad * 2, minw)
            local chipH = (hui and hui.ChipH and hui.ChipH(13)) or 15
            chip:SetSize(chipW, chipH)
            local fitW = nameW - chipW - 12
            if fitW > 40 then
                r.a:SetText(PD.Fit(spec.text or r.a:GetText() or "", afs or 13, fitW))
            end
            local aW = math.min(FSW(r.a, PD.TextW(r.a:GetText() or "", afs or 13)), fitW > 40 and fitW or nameW)
            chip:ClearAllPoints()
            chip:SetPoint("LEFT", r.a, "LEFT", aW + 8, (hui and hui.ChipDY and hui.ChipDY(13)) or -0.8)
            chip:SetFrameLevel((r:GetFrameLevel() or 0) + 2)
            chip:Show()
        end
        if spec.sub2 then
            b2:ClearAllPoints()
            b2:SetPoint("TOPLEFT", r.b, "BOTTOMLEFT", 0, -gapB2)
            b2:SetWidth(nameW)
        end
    end
    r.b:SetWordWrap(false)
    local fontPath = getFont() or "Fonts\\FRIZQT__.TTF"
    local fontFlags = getHui() and getHui().FontFlags and getHui().FontFlags("OUTLINE") or "OUTLINE"
    for _, c in ipairs(spec.priceCols) do
        if c.favCol then
            local fm = PD.FavMark(r)
            fm.lab:SetFont(fontPath, head and 12 or 24, fontFlags)
            if head then
                fm.lab:SetText(c.text or "")
                fm.lab:SetTextColor(Unpack(C_GREY))
                fm.__fav = nil
                fm.__act = nil
            else
                fm.lab:SetText("★")
                fm.__fav = spec.fav and true or false
                if spec.fav then
                    fm.lab:SetTextColor(1, 0.82, 0)
                else
                    fm.lab:SetTextColor(0.45, 0.47, 0.50)
                end
                fm.__act = spec.favAct
            end
            fm.__tipLines = nil
            fm.__it = nil
            fm.__spell = nil
            fm:ClearAllPoints()
            fm:SetPoint("CENTER", r, "RIGHT", -(c.r + c.w / 2), 0)
            fm:SetSize(c.w, h or 30)
            fm:Show()
        else
            local fs = r[c.fs]
            fs:SetFont(fontPath, 12, fontFlags)
            fs:SetText(head and c.text or spec[c.value] or "")
            fs:SetTextColor(Unpack(head and C_GREY or c.value == "rightOwn" and C_TEXT or C_GOLD))
            fs:SetJustifyH("RIGHT")
            fs:SetWordWrap(head and true or false)
            fs:ClearAllPoints()
            fs:SetPoint("RIGHT", r, "RIGHT", -c.r, 0)
            fs:SetWidth(head and (c.textW + 2) or (c.w - 4))
            if head then
                local up, dn = PD.HeadArrow(r, c.arrow)
                PD.PaintHeadArrow(up, dn, spec[c.on], false)
                PD.LayoutHeaderArrow(up, dn, fs, -4)
                local z = r[c.zone]
                z:ClearAllPoints()
                z:SetPoint("RIGHT", r, "RIGHT", -c.r, 0)
                z:SetSize(c.w - 4, h)
                z.__act = spec[c.act]
                z:Show()
            end
        end
    end
end
PD.crateSel = nil
PD.writSel = nil
PD.writZones = {}
PD.writFavOnly = false
PD.crateSort = "favor"
PD.writSort = "rep"
PD.plunderSel = nil
PD.plunderSort = "cost"
PD.recipeSort = nil
PD.recipeSortDesc = false
PD.wlSort = nil
PD.wlSortDesc = false

local CC = {}
do
local PLUNDER_CAT_LABELS = {
    ingot = L["锭与石材"],
    herb = L["草药"],
    leather = L["皮革"],
    enchant = L["附魔"],
    potion = L["药水与药剂"],
    food = L["食物"],
    bandage = L["绷带"],
    device = L["炸弹与装置"],
    gear = L["武器与护甲"],
    other = L["其他"],
}

local function getPlunderCatLabel(cat)
    if type(cat) ~= "string" or cat == "" then return "" end
    local ds = getDS()
    local raw = ds and ds.RawText and ds.RawText("category", cat)
    if type(raw) == "string" and raw ~= "" then return raw end
    local uc = getUICfg()
    local cats = uc and uc.COMMERCE_LABELS and uc.COMMERCE_LABELS.PLUNDER_CATS
    if type(cats) == "table" then
        for i = 1, #cats do
            if cats[i] == cat and PLUNDER_CAT_LABELS[cat] then
                return PLUNDER_CAT_LABELS[cat]
            end
        end
    end
    return PLUNDER_CAT_LABELS[cat] or cat
end

local function crateTiers()
    local uc = getUICfg()
    local raw = uc and uc.COMMERCE_LABELS and uc.COMMERCE_LABELS.CRATE_TIERS
    if type(raw) == "table" and #raw > 0 then
        local out = {}
        for i = 1, #raw do out[i] = L[raw[i]] or raw[i] end
        return out
    end
    return { L["学徒"], L["熟练"], L["专家"], L["工匠"] }
end

local CRATE_GREEN = { 0.25, 0.85, 0.25 }
local CRATE_SHORT_COLOR = { 0.95, 0.65, 0.30 }
CC.GREEN = CRATE_GREEN

local function CrateOptCost(itemId, qty)
    local ra = getRA()
    if ra and ra.KnownQtyCost then
        local cost, info = ra.KnownQtyCost(itemId, qty or 1)
        return cost, info
    end
    local p = ra and ra.AHPriceOf and ra.AHPriceOf(itemId) or nil
    if not p then return nil end
    return p * (qty or 1)
end
CC.CrateOptCost = CrateOptCost

local function ShortageTag(info)
    if type(info) == "table" and info.shortage then
        return {
            text = format(L["缺货（仅有 %d/%d）"], math.floor(info.available or 0), math.floor(info.required or 0)),
            color = CRATE_SHORT_COLOR,
        }
    end
    return nil
end

local function CrateSnapText()
    return PD.ScanSnapshotText() or L["请扫描拍卖行"]
end

local function CrateMetaRow(rows, label, val, valOk, fs)
    local ra = getRA()
    rows[#rows + 1] = {
        kind = "row", col = 2, h = PD.ROW_H1, fs = fs,
        text = label,
        right = (valOk and ra and ra.MoneyStr) and ra.MoneyStr(val) or "—",
        rightColor = valOk and C_TEXT or C_GREY,
    }
end

CC._cratesMemo = setmetatable({}, { __mode = "k" })
local function sortedCratesList()
    local ds = getDS()
    local raw = ds and ds.Crates and ds.Crates()
    if type(raw) ~= "table" then return {} end
    local hit = CC._cratesMemo[raw]
    if hit then return hit end
    local list = {}
    for _, c in pairs(raw) do
        if type(c) == "table" and type(c.itemID) == "number" then
            list[#list + 1] = c
        end
    end
    table.sort(list, function(a, b)
        local ta, tb = a.tier or 0, b.tier or 0
        if ta ~= tb then return ta < tb end
        return (a.itemID or 0) < (b.itemID or 0)
    end)
    CC._cratesMemo[raw] = list
    return list
end

CC._writsMemo = setmetatable({}, { __mode = "k" })
local function sortedWritsList()
    local ds = getDS()
    local raw = ds and ds.Writs and ds.Writs()
    if type(raw) ~= "table" then return {} end
    local hit = CC._writsMemo[raw]
    if hit then return hit end
    local list = {}
    for _, w in pairs(raw) do
        if type(w) == "table" then
            list[#list + 1] = w
        end
    end
    table.sort(list, function(a, b)
        return (a.questID or a.targetItemID or 0) < (b.questID or b.targetItemID or 0)
    end)
    CC._writsMemo[raw] = list
    return list
end

CC._plunderMemo = setmetatable({}, { __mode = "k" })
local function sortedPlunderList()
    local ds = getDS()
    local raw = ds and ds.PlunderGoods and ds.PlunderGoods()
    if type(raw) ~= "table" then return {} end
    local hit = CC._plunderMemo[raw]
    if hit then return hit end
    local list = {}
    for _, g in pairs(raw) do
        if type(g) == "table" and type(g.itemID) == "number" then
            list[#list + 1] = g
        end
    end
    table.sort(list, function(a, b)
        return (a.itemID or 0) < (b.itemID or 0)
    end)
    CC._plunderMemo[raw] = list
    return list
end

function CC.PaintFixedSideDetail(detailRows, secCount, secPadL)
    if not (PD.sideFixed and PD.side) then return false end
    local y0 = (secCount and secCount > 0) and PD.SEC_PAD or 0
    local y2 = y0
    local bb, bgold = {}, {}
    local lw = PD.splitLW or PD.COL_LW
    local rw = PD.splitRW or PD.COL_RW
    local xBase = PD.GRID_X + lw + PD.OV_GUT
    local n = #detailRows
    local sideSpecs = {}
    for i = 1, n do
        local spec = detailRows[i]
        local h = PD.RowHeight(spec)
        if spec.sec then
            local nxt
            for j = i + 1, n do
                local s2 = detailRows[j]
                if s2.kind ~= "gap" then nxt = s2 break end
            end
            spec._lastInSec = not (nxt and nxt.sec == spec.sec)
        end
        if spec.kind == "gap" then
            y2 = y2 + h
        else
            local top = y2
            local w = rw
            if spec.sec and spec.sec > 0 and not PD.noSecCard then
                w = w - PD.SEC_IN
            end
            if spec.kind == "exgrid" then
                w = w - 14
            elseif spec.wpad then
                w = w - spec.wpad
            end
            spec.z = nil
            spec.__fixed = true
            spec.__gx, spec.__gw, spec.__gtop, spec.__gh = xBase, w, top, h
            sideSpecs[#sideSpecs + 1] = spec
            if spec.sec then
                local b = bb[spec.sec]
                if spec.goldSec then bgold[spec.sec] = true end
                if not b then
                    bb[spec.sec] = { x0 = xBase, y0 = top, x1 = xBase + w, y1 = top + h }
                else
                    b.x0 = math.min(b.x0, xBase)
                    b.y0 = math.min(b.y0, top)
                    b.x1 = math.max(b.x1, xBase + w)
                    b.y1 = math.max(b.y1, top + h)
                end
            end
            y2 = top + h + 2
        end
    end
    PD.PaintSide(sideSpecs)
    if PD.sideCards then
        for i = 1, #PD.sideCards do PD.sideCards[i]:Hide() end
    end
    if PD.sidePlainCards then
        for i = 1, #PD.sidePlainCards do PD.sidePlainCards[i]:Hide() end
    end
    if secCount and secCount > 0 and not PD.noSecCard then
        local ciP, ciS = 0, 0
        local padL = secPadL or PD.SEC_PAD_X
        local ox = PD.__sideOffX or 0
        for s = 1, secCount do
            local b = bb[s]
            if b then
                local pool, idx
                if bgold[s] then
                    ciS = ciS + 1; idx = ciS; pool = PD.sideCards
                else
                    ciP = ciP + 1; idx = ciP; pool = PD.sidePlainCards
                end
                local c = pool and pool[idx]
                if c then
                    c:ClearAllPoints()
                    c:SetPoint("TOPLEFT", PD.side, "TOPLEFT",
                               b.x0 - padL - ox, -(b.y0 - PD.SEC_PAD))
                    c:SetSize((b.x1 - b.x0) + padL + PD.SEC_PAD_X,
                              (b.y1 - b.y0) + 2 * PD.SEC_PAD)
                    c:Show()
                end
            end
        end
    end
    PD.side:SetHeight(math.max(y2 + PD.SEC_PAD + 10, 10))
    if PD.sideScroll then
        local sKey = tostring(PD.__pageKey) .. "|" .. tostring(PD.writSel) .. "|" .. tostring(PD.crateSel)
        PD.__sideScrollKey = sKey
        PD.sideScroll:SetVerticalScroll(0)
    end
    if PD.UpdateSideVScroll then PD.UpdateSideVScroll() end
    PD.RequestRows(detailRows)
    return true
end

function CC.BuildCrateDetailRows(rows, sc)
    if not sc then return end
    local ra = getRA()
    PD.secPadL = 0
    local secH = #rows + 1
    rows[#rows + 1] = {
        kind = "head", col = 2, h = 28, fs = 16,
        it = { sc.itemID },
        text = PD.ItemName(sc.itemID),
    }
    local favTxt = sc.rewardAmount and format(L["青睐 +%d"], sc.rewardAmount) or L["青睐未验证"]
    PushText(rows, favTxt .. format(L[" · 需等级 %d"], sc.minLevel or 0), 12, C_GREY, 2)
    MarkSec(rows, secH, #rows, 1)
    PushGap(rows, PD.SEC_GAP + 2 * PD.SEC_PAD - 2, 2)
    local secO = #rows + 1
    PushHead(rows, L["凑法（任满其一）"], 2)
    local opts, cheapest, cheapestOpt, optCostMap, optInfoMap = {}, nil, nil, {}, {}
    for _, o in ipairs(sc.options or {}) do opts[#opts + 1] = o end
    for _, o in ipairs(opts) do
        local v, oinfo = CrateOptCost(o.itemID, o.count)
        optCostMap[o] = v
        optInfoMap[o] = oinfo
        if v and (not cheapest or v < cheapest) then cheapest, cheapestOpt = v, o end
    end
    table.sort(opts, function(a, b)
        local ca, cb = optCostMap[a], optCostMap[b]
        if ca and cb then return ca < cb end
        if ca or cb then return ca ~= nil end
        return (a.itemID or 0) < (b.itemID or 0)
    end)
    for _, o in ipairs(opts) do
        local v, oinfo = optCostMap[o], optInfoMap[o]
        local isBest = cheapestOpt and o.itemID == cheapestOpt.itemID and o.count == cheapestOpt.count
        local tag = isBest and { text = L["最省"], color = CRATE_GREEN } or ShortageTag(oinfo)
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
            it = { o.itemID }, qItem = o.itemID,
            text = PD.ItemName(o.itemID) .. " ×" .. (o.count or 1),
            tag = tag,
            right = (v and ra and ra.MoneyStr) and ra.MoneyStr(v) or "—",
            rightColor = isBest and CRATE_GREEN or (v and C_TEXT or C_GREY),
            tipExtra = function() return PD.PriceTipLines(o.itemID) end,
        }
    end
    MarkSec(rows, secO, #rows, 2)
    local own, ownInfo = CrateOptCost(sc.itemID, 1)
    if not cheapestOpt and opts[1] then cheapestOpt = opts[1] end
    PushGap(rows, PD.SEC_GAP + 2 * PD.SEC_PAD - 2, 2)
    local secS = #rows + 1
    PushHead(rows, L["总结"], 2)
    if ownInfo and ownInfo.shortage then
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
            text = L["自身成本"],
            tag = ShortageTag(ownInfo),
            right = "—",
            rightColor = C_GREY,
        }
    else
        CrateMetaRow(rows, L["自身成本"], own, own, 14)
    end
    rows[#rows + 1] = {
        kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
        text = cheapestOpt and format(L["购买 %s"],
                 PD.MatIconTex(cheapestOpt.itemID, 14) .. " " .. PD.ItemName(cheapestOpt.itemID)
                 .. " ×" .. (cheapestOpt.count or 1)) or "—",
        tag = (not cheapest) and cheapestOpt and ShortageTag(optInfoMap[cheapestOpt]) or nil,
        right = (cheapest and ra and ra.MoneyStr) and ra.MoneyStr(cheapest) or "—",
        rightColor = cheapest and CRATE_GREEN or C_GREY,
        tipExtra = cheapestOpt and function() return PD.PriceTipLines(cheapestOpt.itemID) end or nil,
    }
    local total = (own and cheapest) and (own + cheapest) or nil
    CrateMetaRow(rows, L["合计"], total, total, 14)
    if total and (sc.rewardAmount or 0) > 0 then
        CrateMetaRow(rows, L["每点青睐"], total / sc.rewardAmount, true, 14)
    end
    MarkSec(rows, secS, #rows, 3)
    PushGap(rows, 8, 2)
    local plan = PD.CrateBuyPlan and PD.CrateBuyPlan(sc) or { items = {} }
    local tipLines = { { format(L["板条箱 ×1 · %s"], L["最省凑法"]), 0.85, 0.85, 0.85 } }
    for _, e in ipairs(plan.items or {}) do
        tipLines[#tipLines + 1] = { format("%s ×%d", PD.ItemName(e[1]), e[2] or 1), 0.95, 0.8, 0.4 }
    end
    if plan.cost and ra and ra.MoneyStr then
        tipLines[#tipLines + 1] = { format(L["预计花费 %s"], ra.MoneyStr(plan.cost)), 0.42, 0.94, 0.62 }
    end
    rows[#rows + 1] = {
        kind = "writbtn", col = 2, h = 30,
        text = L["一键导入拍卖行"],
        act = function(_, button)
            if button ~= "LeftButton" then return end
            playSoundSafe(1)
            if PD.CrateImportOne then PD.CrateImportOne(sc) end
        end,
        tipLines = tipLines,
    }
    PD.hasSecs = true
    PD.secCount = 3
    PushGap(rows, 6, 2)
    PushText(rows, CrateSnapText(), 11, C_GREY, 2)
end

function PD.SelectCrate(itemID)
    if PD.crateSel == itemID then return end
    local oldKey = PD.crateSel
    PD.crateSel = itemID
    local st = PD.__crateSelState
    if st and PD.built and PD.page and PD.sideFixed and PD.side
       and PD.cur == "crates" and PD.tab == "crate" and not PD.setOpen
       and PD.curRows == st.rows and st.byKey[itemID] then
        local oldIdx = oldKey and st.rowIdx[oldKey]
        if oldIdx and PD.curRows[oldIdx] then
            PD.curRows[oldIdx].cur = false
            local rr = PD.rows and PD.rows[oldIdx]
            if rr and rr.__spec == PD.curRows[oldIdx] then PD.RowBorder(rr, false) end
        end
        local newIdx = st.rowIdx[itemID]
        if newIdx and PD.curRows[newIdx] then
            PD.curRows[newIdx].cur = true
            local rr = PD.rows and PD.rows[newIdx]
            if rr and rr.__spec == PD.curRows[newIdx] then PD.RowBorder(rr, true) end
        end
        local detailRows = {}
        CC.BuildCrateDetailRows(detailRows, st.byKey[itemID])
        CC.PaintFixedSideDetail(detailRows, 3, 0)
        return
    end
    PD.RequestRender(true)
end

function PD.CrateRows(rows)
    local list = sortedCratesList()
    local tiers = crateTiers()
    local ra = getRA()
    local q = PD.CrateQuery()
    if q then
        local f = {}
        for _, c in ipairs(list) do
            local hit = PD.CrateNameHit(c.itemID, q)
            if not hit then
                hit = string.find(string.lower(tiers[c.tier] or ""), q, 1, true) and true or false
            end
            if not hit then
                for _, o in ipairs(c.options or {}) do
                    if PD.CrateNameHit(o.itemID, q) or PD.CrateProfProduct(o.itemID) then hit = true break end
                end
            end
            if hit then f[#f + 1] = c end
        end
        list = f
        local valid
        for _, c in ipairs(list) do
            if c.itemID == PD.crateSel then valid = true break end
        end
        if not valid then PD.crateSel = list[1] and list[1].itemID end
    end
    local cols = PD.CrateColumns(false)
    if not PD.crateSel and list[1] then PD.crateSel = list[1].itemID end
    local sel = PD.crateSel
    local owns, bests, units, tags = {}, {}, {}, {}
    for i, c in ipairs(list) do
        local own, ownInfo = CrateOptCost(c.itemID, 1)
        local mat, bestShortInfo
        for _, o in ipairs(c.options or {}) do
            local v, oinfo = CrateOptCost(o.itemID, o.count)
            if v then
                if not mat or v < mat then mat = v end
            elseif oinfo and oinfo.shortage and not bestShortInfo then
                bestShortInfo = oinfo
            end
        end
        owns[i] = own
        bests[i] = (own and mat) and (own + mat) or nil
        local fav = c.rewardAmount or 0
        units[i] = (bests[i] and fav > 0) and (bests[i] / fav) or nil
        if ownInfo and ownInfo.shortage then
            tags[i] = ShortageTag(ownInfo)
        elseif not mat and bestShortInfo then
            tags[i] = ShortageTag(bestShortInfo)
        end
    end
    local mode = PD.crateSort
    local order = {}
    for i = 1, #list do order[i] = i end
    if mode then
        local key = (mode == "favor") and units or (mode == "own") and owns or bests
        table.sort(order, function(a, b)
            local ca, cb = key[a], key[b]
            if ca ~= cb then
                if ca and cb then return ca < cb end
                return ca ~= nil
            end
            return (list[a].itemID or 0) < (list[b].itemID or 0)
        end)
    end
    rows[#rows + 1] = { kind = "colhead", col = 1, h = 36, priceCols = cols,
                        text = L["名称"], right = L["总价格"], ownRight = L["自身价格"],
                        sortOn = (mode == "total"), ownOn = (mode == "own"),
                        unitText = L["每点青睐"], unitOn = (mode == "favor"),
                        unitAct = function()
                            PD.crateSort = (mode ~= "favor") and "favor" or nil
                            PD.RequestRender(true)
                        end,
                        act = function()
                            PD.crateSort = (mode ~= "total") and "total" or nil
                            PD.RequestRender(true)
                        end,
                        ownAct = function()
                            PD.crateSort = (mode ~= "own") and "own" or nil
                            PD.RequestRender(true)
                        end }
    if q and #list == 0 then
        PD.__crateSelState = nil
        PushText(rows, L["没有匹配的条目"], 12, C_GREY, 1)
        return
    end
    local byKey, rowIdx = {}, {}
    for _, i in ipairs(order) do
        local c = list[i]
        local name = PD.ItemName(c.itemID)
        local disp = PD.ShortItemName(name)
        local rIdx = #rows + 1
        local fav = PD.WritFav(c.itemID)
        byKey[c.itemID] = c
        rowIdx[c.itemID] = rIdx
        local spec = {
            kind = "row", col = 1, h = PD.CrateRowHeight(disp, cols), priceCols = cols,
            it = { c.itemID }, qItem = c.itemID,
            text = disp,
            sub = tiers[c.tier] or "?",
            tag = tags[i],
            right = (bests[i] and ra and ra.MoneyStr) and ra.MoneyStr(bests[i]) or "—",
            rightOwn = (owns[i] and ra and ra.MoneyStr) and ra.MoneyStr(owns[i]) or "—",
            rightUnit = (units[i] and ra and ra.MoneyStr) and ra.MoneyStr(units[i]) or "—",
            rightOwnColor = C_TEXT,
            fav = fav,
            cur = (c.itemID == sel),
            act = function()
                if PD.crateSel ~= c.itemID then PD.SelectCrate(c.itemID) end
            end,
        }
        spec.favAct = function(btn, button)
            if button ~= "LeftButton" then return end
            PD.WritFavFlip(c.itemID, btn and btn.GetParent and btn:GetParent() or nil, spec)
        end
        rows[rIdx] = spec
    end
    PD.__crateSelState = { rows = rows, byKey = byKey, rowIdx = rowIdx }
    local sc = sel and byKey[sel] or nil
    if not sc then return end
    CC.BuildCrateDetailRows(rows, sc)
end

local function CraftInfoForItem(itemID, learnedFilter)
    local ds = getDS()
    local spells = type(itemID) == "number" and ds and ds.CraftIndex and ds.CraftIndex(itemID)
    if type(spells) ~= "table" or #spells == 0 then return nil end
    local fallback
    for _, sid in ipairs(spells) do
        local slug = ds.RecipeProfession and ds.RecipeProfession(sid)
        if not learnedFilter or (slug and learnedFilter[slug]) then
            local rec = ds.Recipe and ds.Recipe(sid)
            if type(rec) == "table" and rec.availability == "live" then
                local entry = {
                    rec = v2ToCompatRow(rec),
                    recipe = rec,
                    slug = slug,
                }
                if not fallback then fallback = entry end
                local ra = getRA()
                if ra and ra.SpellKnown and ra.SpellKnown(sid) then
                    return entry
                end
            end
        end
    end
    return fallback
end
CC.CraftInfo = CraftInfoForItem

local function WritBadge(cinfo, learned)
    if not cinfo then return nil end
    local ra = getRA()
    if ra and ra.SpellKnown and ra.SpellKnown(cinfo.rec[1]) then
        return { text = L["已学"], color = { 1, 0.82, 0 } }
    end
    if learned[cinfo.slug] then
        return { text = L["本专业"], color = { 0.62, 0.86, 1.00 } }
    end
    local p = profEntryOf(cinfo.slug)
    return { text = p and p.name or cinfo.slug, color = { 0.55, 0.57, 0.62 } }
end

function PD.WritDoneToday(questId)
    if type(questId) ~= "number" then return nil end
    if C_QuestLog and type(C_QuestLog.IsQuestFlaggedCompleted) == "function" then
        local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, questId)
        if ok then return done and true or nil end
    end
    if type(IsQuestFlaggedCompleted) == "function" then
        local ok, done = pcall(IsQuestFlaggedCompleted, questId)
        if ok then return done and true or nil end
    end
    return nil
end

function PD.WritFav(item)
    if type(item) ~= "number" then return nil end
    local db = ProfDB()
    return type(db.writFav) == "table" and db.writFav[item] and true or nil
end

function PD.WritFavFlip(item, rowRef, specRef)
    if type(item) ~= "number" then return nil end
    local db = ProfDB()
    if type(db.writFav) ~= "table" then db.writFav = {} end
    local nowOn
    if db.writFav[item] then
        db.writFav[item] = nil
        nowOn = nil
    else
        db.writFav[item] = true
        nowOn = true
    end
    playSoundSafe(1)
    if type(specRef) == "table" then
        specRef.fav = nowOn
        local fm = rowRef and rowRef.__favMark
        if fm then
            fm.__fav = nowOn and true or false
            if fm.lab then
                if nowOn then
                    fm.lab:SetTextColor(1, 0.82, 0)
                else
                    fm.lab:SetTextColor(0.45, 0.47, 0.50)
                end
            end
        end
        return nowOn
    end
    PD.RequestRender(true)
    return nowOn
end

do
local function WritSay(msg)
    local frame = _G.DEFAULT_CHAT_FRAME
    if type(frame) == "table" and type(frame.AddMessage) == "function" then
        frame:AddMessage("|cffffd100" .. tostring(msg) .. "|r")
    end
end

local function WritBuyPlan(w)
    local plan = { mode = "buy", items = {} }
    if type(w) ~= "table" then return plan end
    local wid = w.writItemID
    if type(wid) == "number" then
        plan.items[#plan.items + 1] = { wid, 1 }
    end
    local own = type(wid) == "number" and CrateOptCost(wid, 1) or nil
    local qty = w.qty or 1
    local targetID = w.targetItemID
    local ra = getRA()
    local cinfo = type(targetID) == "number" and CraftInfoForItem(targetID) or nil
    local rec = cinfo and cinfo.rec or nil
    local known = rec and ra and ra.SpellKnown and ra.SpellKnown(rec[1]) or nil
    local buyCost = type(targetID) == "number" and CrateOptCost(targetID, qty) or nil
    if known and rec and type(rec[12]) == "table" and #rec[12] > 0 then
        local batches = math.ceil(qty / (rec[3] or 1))
        local craftCost, allPriced = 0, true
        for _, m in ipairs(rec[12]) do
            local mc = CrateOptCost(m[1], (m[2] or 1) * batches)
            if mc then
                craftCost = craftCost + mc
            else
                allPriced = false
            end
        end
        if allPriced and (not buyCost or craftCost < buyCost) then
            plan.mode = "craft"
            plan.cost = (own and (own + craftCost)) or craftCost
            for _, m in ipairs(rec[12]) do
                plan.items[#plan.items + 1] = { m[1], (m[2] or 1) * batches }
            end
            return plan
        end
    end
    plan.mode = "buy"
    plan.cost = (own and buyCost and (own + buyCost)) or buyCost
    if type(targetID) == "number" then
        plan.items[#plan.items + 1] = { targetID, qty }
    end
    return plan
end
PD.WritBuyPlan = WritBuyPlan

local function CrateBuyPlan(c)
    local plan = { mode = "opt", items = {} }
    if type(c) ~= "table" then return plan end
    if type(c.itemID) == "number" then
        plan.items[#plan.items + 1] = { c.itemID, 1 }
    end
    local own = type(c.itemID) == "number" and CrateOptCost(c.itemID, 1) or nil
    local best, bestCost
    for _, o in ipairs(c.options or {}) do
        local v = CrateOptCost(o.itemID, o.count)
        if v and (not bestCost or v < bestCost) then best, bestCost = o, v end
    end
    if not best then best = c.options and c.options[1] or nil end
    if best and type(best.itemID) == "number" then
        plan.items[#plan.items + 1] = { best.itemID, best.count or 1 }
    end
    plan.cost = (own and bestCost and (own + bestCost)) or bestCost
    return plan
end
PD.CrateBuyPlan = CrateBuyPlan

local function FavBuyPlans()
    local db = ProfDB()
    local fav = type(db.writFav) == "table" and db.writFav or {}
    local plans = {}
    for _, x in ipairs(sortedWritsList()) do
        local wid = x.writItemID or x.targetItemID
        if type(wid) == "number" and fav[wid] then
            plans[#plans + 1] = WritBuyPlan(x)
        end
    end
    for _, c in ipairs(sortedCratesList()) do
        if type(c.itemID) == "number" and fav[c.itemID] then
            plans[#plans + 1] = CrateBuyPlan(c)
        end
    end
    return plans
end

local importTries = 0
local function ImportPlans(plans)
    local merged, missing = {}, 0
    local hb = getHostBridge()
    for _, plan in ipairs(plans or {}) do
        for _, e in ipairs(plan.items or {}) do
            local nm, got = PD.ItemName(e[1])
            if not got then
                missing = missing + 1
                if hb and hb.RequestItem then hb.RequestItem(e[1]) end
                if C_Item and C_Item.RequestLoadItemDataByID then
                    pcall(C_Item.RequestLoadItemDataByID, e[1])
                end
            else
                local slot
                for _, it in ipairs(merged) do
                    if it.id == e[1] then slot = it; break end
                end
                if slot then
                    slot.need = (slot.need or 0) + (e[2] or 1)
                else
                    merged[#merged + 1] = { id = e[1], name = nm, need = (e[2] or 1) }
                end
            end
        end
    end
    if missing > 0 and importTries < 3 then
        importTries = importTries + 1
        if C_Timer and C_Timer.After then
            C_Timer.After(1, function() ImportPlans(plans) end)
            return
        end
    end
    importTries = 0
    if #merged == 0 then
        WritSay(L["暂时没有客户端数据"])
        return
    end
    local se = getFrom("ProfShoppingExport") or getFrom("AuctionBridge")
    if se and se.DoImport then
        se.DoImport(L["收藏"], merged)
    end
end

PD.ImportAll = function()
    local plans = FavBuyPlans()
    if #plans == 0 then
        WritSay(L["还没有收藏的条目"])
        return
    end
    ImportPlans(plans)
end
PD.WritImportOne = function(w) ImportPlans({ WritBuyPlan(w) }) end
PD.CrateImportOne = function(c) ImportPlans({ CrateBuyPlan(c) }) end
end

local function WritOwnList(list)
    local learned = PD.ProfLearned()
    local filtered, ownMap = {}, {}
    for _, w in ipairs(list) do
        local craft = w.targetItemID and CraftInfoForItem(w.targetItemID, learned)
        if craft then
            filtered[#filtered + 1] = w
            ownMap[w.targetItemID] = craft
        end
    end
    return filtered, ownMap
end

local function writKeyOf(w)
    return w.questID or w.writItemID or w.targetItemID
end

local function writZoneKeyOf(w)
    local key = writKeyOf(w)
    local z = key and PD.WritZoneOf(key)
    if type(z) == "number" and z > 0 then return z end
    return "unknown"
end

function PD.WritFavSet()
    local db = ProfDB()
    local s = db.writFavZones
    if type(s) ~= "table" then s = {}; db.writFavZones = s end
    return s
end

function PD.WritFavToggle(key)
    if key == nil then return end
    local s = PD.WritFavSet()
    if s[key] then s[key] = nil else s[key] = true end
end

function PD.WritZoneCounts()
    local list = sortedWritsList()
    if PD.Setting("writOwnProfessionsOnly") then list = WritOwnList(list) end
    local counts, order, unknown = {}, {}, 0
    for _, w in ipairs(list) do
        local z = writZoneKeyOf(w)
        if z == "unknown" then
            unknown = unknown + 1
        else
            if not counts[z] then counts[z] = 0; order[#order + 1] = z end
            counts[z] = counts[z] + 1
        end
    end
    table.sort(order, function(a, b)
        if counts[a] ~= counts[b] then return counts[a] > counts[b] end
        return (PD.ZoneNameOf(a) or tostring(a)) < (PD.ZoneNameOf(b) or tostring(b))
    end)
    return order, counts, unknown, #list
end

function PD.WritZoneCleanup()
    local order, counts, unknown = PD.WritZoneCounts()
    local valid = {}
    for _, z in ipairs(order) do valid[z] = true end
    if unknown > 0 then valid["unknown"] = true end
    if type(PD.writZones) ~= "table" then PD.writZones = {}; return end
    for k in pairs(PD.writZones) do
        if not valid[k] then PD.writZones[k] = nil end
    end
end

function PD.WritZoneMenu(anchor)
    local hui = getHui()
    if not (hui and hui.ShowMenu) then return end
    local order, counts, unknown, total = PD.WritZoneCounts()
    local sel = PD.writZones or {}
    local fav = PD.WritFavSet()
    local function reopen()
        local h = getHui()
        if h and h.HideDFMenu then h.HideDFMenu() end
        PD.RequestRender(true)
        local chip = PD.RecipeChip(PD.DD_WRIT_ZONE)
        if chip then PD.WritZoneMenu(chip) end
    end
    local function favSelectedAll()
        local any = false
        for k in pairs(PD.WritFavSet()) do
            any = true
            if not sel[k] then return false end
        end
        return any
    end
    local items = {}
    items[#items + 1] = {
        text = L["勾选收藏"],
        checked = favSelectedAll(),
        func = function()
            if favSelectedAll() then
                PD.writZones = {}
            else
                local nz = {}
                for k in pairs(PD.WritFavSet()) do nz[k] = true end
                PD.writZones = nz
            end
            reopen()
        end,
    }
    items[#items + 1] = {
        text = format(L["全部地点 %d"], total),
        checked = (next(sel) == nil),
        func = function()
            PD.writZones = {}
            if PD.scroll then PD.scroll:SetVerticalScroll(0) end
            reopen()
        end,
    }
    for _, z in ipairs(order) do
        local nm = PD.ZoneNameOf(z) or tostring(z)
        items[#items + 1] = {
            text = format("%s %d", nm, counts[z]),
            checked = sel[z] and true or false,
            star = { on = fav[z] and true or false,
                     func = function() PD.WritFavToggle(z); reopen() end },
            func = function()
                if sel[z] then sel[z] = nil else sel[z] = true end
                reopen()
            end,
        }
    end
    if unknown > 0 then
        items[#items + 1] = {
            text = format("%s %d", L["未知地点"], unknown),
            checked = sel["unknown"] and true or false,
            star = { on = fav["unknown"] and true or false,
                     func = function() PD.WritFavToggle("unknown"); reopen() end },
            func = function()
                if sel["unknown"] then sel["unknown"] = nil else sel["unknown"] = true end
                reopen()
            end,
        }
    end
    hui.ShowMenu(items, { owner = anchor, anchor = anchor, columns = 2 })
end

function PD.WritZoneActive()
    return next(PD.writZones or {}) ~= nil
end

function PD.WritZoneChipText()
    local n, last = 0, nil
    for k in pairs(PD.writZones or {}) do
        n = n + 1
        last = (k == "unknown") and L["未知地点"] or (PD.ZoneNameOf(k) or tostring(k))
    end
    if n == 0 then return L["全部地点"] end
    if n == 1 then return last end
    return format(L["已选 %d 个地点"], n)
end

function PD.WritTool()
    local x1 = (PD.subTabEndX or (2 * PD.SUB_STEP)) + 6
    local w1 = PD.ToolSize(L["仅显示本角色专业"], false)
    local x2 = x1 + w1 + PD.TOOL_GAP
    if type(PD.writZones) ~= "table" then PD.writZones = {} end
    PD.WritZoneCleanup()
    local ztxt = PD.WritZoneChipText()
    local favW = (PD.favBtn and PD.favBtn.GetWidth and PD.favBtn:GetWidth()) or 148
    local room = math.min(PD.TOOL_MAX_W, math.max(76, PD.RIGHT_W - (PD.LIST_PAD + PD.SEARCH_EB_W + favW + 24) - x2))
    return {
        { key = "writ_professions", text = L["仅显示本角色专业"], on = PD.Setting("writOwnProfessionsOnly"),
          subRow = x1,
          tip = {{L["按本角色已学专业筛选文书，不要求已学会对应配方。"], 0.85, 0.85, 0.85}} },
        { key = PD.DD_WRIT_ZONE, text = PD.RecipeChipText(ztxt, L["全部地点"], room),
          on = PD.WritZoneActive(), dd = true, subRow = x2 },
    }, function(k)
        if k == PD.DD_WRIT_ZONE then
            PD.WritZoneMenu(PD.RecipeChip(PD.DD_WRIT_ZONE))
            return
        end
        if k ~= "writ_professions" then return end
        PD.SetSettingRaw("writOwnProfessionsOnly", not PD.Setting("writOwnProfessionsOnly"))
        PD.__scrollV = 0
        if PD.scroll then PD.scroll:SetVerticalScroll(0) end
        PD.RequestRender(true)
    end
end

local function CrateProfPrepare(q)
    local ds = getDS()
    local hit
    for _, slug in ipairs(getProfCfg().ORDER or {}) do
        local p = profEntryOf(slug)
        local nm = p and string.lower(tostring(p.name or "")) or ""
        if (nm ~= "" and string.find(nm, q, 1, true))
            or string.find(string.lower(slug), q, 1, true) then
            hit = hit or {}
            hit[slug] = true
        end
    end
    if not hit then
        PD.__crateProfProducts = nil
        PD.__crateProfQ = nil
        return
    end
    if PD.__crateProfProducts and PD.__crateProfQ == q then return end
    local items = {}
    local function checkItem(iid)
        if type(iid) ~= "number" or items[iid] then return end
        local spells = ds and ds.CraftIndex and ds.CraftIndex(iid)
        if type(spells) == "table" then
            for _, sid in ipairs(spells) do
                local slug = ds.RecipeProfession and ds.RecipeProfession(sid)
                if slug and hit[slug] then items[iid] = true; break end
            end
        end
    end
    for _, w in pairs((ds and ds.Writs and ds.Writs()) or {}) do
        if type(w) == "table" then checkItem(w.targetItemID) end
    end
    for _, c in pairs((ds and ds.Crates and ds.Crates()) or {}) do
        if type(c) == "table" then
            for _, o in ipairs(c.options or {}) do checkItem(o.itemID) end
        end
    end
    PD.__crateProfProducts = items
    PD.__crateProfQ = q
end

function PD.CrateQuery()
    local q = PD.searchQ
    if not q or q == "" then
        PD.__crateProfProducts = nil
        PD.__crateProfQ = nil
        return nil
    end
    CrateProfPrepare(q)
    return q
end

function PD.CrateNameHit(id, q)
    local nm = string.lower(PD.ItemName(id) or "")
    return nm ~= "" and string.find(nm, q, 1, true) and true or false
end

function PD.CrateProfProduct(id)
    local set = PD.__crateProfProducts
    return (set and set[id]) and true or false
end

function CC.BuildWritDetailRows(rows, sw, craftMap, learned)
    if not sw then return end
    local ra = getRA()
    local wid = sw.writItemID or sw.targetItemID
    local wu, wuInfo
    if wid then wu, wuInfo = CrateOptCost(wid, 1) end
    local buyQty = sw.qty or 1
    local buyAll, buyInfo
    if sw.targetItemID then buyAll, buyInfo = CrateOptCost(sw.targetItemID, buyQty) end
    local cinfo = sw.targetItemID and craftMap and craftMap[sw.targetItemID]
    local craft = cinfo and cinfo.rec or nil
    local craftOnceSum, craftOnceOk, craftCost, allPriced, craftShortInfo
    if craft then
        craftOnceSum, craftOnceOk = 0, true
        craftCost, allPriced = 0, true
        local batches = math.ceil(buyQty / (craft[3] or 1))
        for _, m in ipairs(craft[12] or {}) do
            local onceCost = CrateOptCost(m[1], m[2] or 1)
            if onceCost then craftOnceSum = craftOnceSum + onceCost else craftOnceOk = false end
            local batchCost, minfo = CrateOptCost(m[1], batches * (m[2] or 1))
            if batchCost then
                craftCost = craftCost + batchCost
            else
                allPriced = false
                if minfo and minfo.shortage and not craftShortInfo then craftShortInfo = minfo end
            end
        end
        if not craftOnceOk then craftOnceSum = nil end
        if not allPriced then craftCost = nil end
    end
    local secH = #rows + 1
    rows[#rows + 1] = {
        kind = "head", col = 2, h = 28, fs = 16,
        it = { wid },
        text = PD.ItemName(wid),
        tag = cinfo and WritBadge(cinfo, learned) or nil,
    }
    PushText(rows, format(L["声望 +%d · 需等级 %d"], sw.repReward or 0, sw.minLevel or 0), 12, C_GREY, 2)
    local turnIn = PD.WritTurnInOf(sw.questID or sw.writItemID or sw.targetItemID)
    if turnIn then
        local locLabel = turnIn.zoneName or ""
        if turnIn.npcName then
            locLabel = (locLabel ~= "") and (locLabel .. " · " .. turnIn.npcName) or turnIn.npcName
        end
        local hasCoord = type(turnIn.x) == "number" and type(turnIn.y) == "number"
        local mapID = turnIn.uiMapID
        local actFn, tipLines
        if hasCoord and mapID then
            tipLines = {
                { locLabel, 1, 0.82, 0.4 },
                { L["点击在世界地图上标记交付位置"], 0.78, 0.86, 0.96 },
            }
            actFn = function() PD.MarkMapPoint(mapID, turnIn.x, turnIn.y) end
        elseif mapID then
            tipLines = {
                { locLabel, 1, 0.82, 0.4 },
                { L["点击打开世界地图"], 0.78, 0.86, 0.96 },
            }
            actFn = function() PD.OpenMapID(mapID) end
        end
        local rowW = math.max(120, (PD.splitRW or PD.COL_RW) - (PD.SEC_IN or 0) - 12)
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1, fs = 13,
            text = PD.Fit(L["交付地点"] .. ": " .. locLabel, 13, rowW),
            lines = tipLines,
            act = actFn,
        }
    else
        PushText(rows, L["交付地点"] .. ": " .. L["暂未收录"], 12, C_GREY, 2)
    end
    MarkSec(rows, secH, #rows, 1)
    PushGap(rows, PD.SEC_GAP + 2, 2)
    local buyPriceText = (buyAll and ra and ra.MoneyStr) and ra.MoneyStr(buyAll)
        or (buyInfo and buyInfo.shortage and format(L["缺货（仅有 %d/%d）"], buyInfo.available or 0, buyInfo.required or buyQty))
        or "—"
    local craftPriceText = (craftCost and ra and ra.MoneyStr) and ra.MoneyStr(craftCost)
        or (craftShortInfo and format(L["缺货（仅有 %d/%d）"], craftShortInfo.available or 0, craftShortInfo.required or 0))
        or "—"
    local cards = {
        { lab = L["直接买齐"], it = sw.targetItemID, priceOk = buyAll and true or false,
          name = format(L["%s ×%d"], PD.ItemName(sw.targetItemID), buyQty),
          price = buyPriceText,
          tipExtra = function() return PD.PriceTipLines(sw.targetItemID) end },
        nil,
    }
    if craft then
        local yn = craft[3] or 1
        cards[2] = {
            lab = L["自己制造"], it = craft[2], priceOk = craftCost and true or false,
            name = yn > 1 and format(L["%s ×%d"], PD.ItemName(craft[2]), yn) or PD.ItemName(craft[2]),
            price = craftPriceText,
            tipExtra = function() return PD.PriceTipLines(craft[2]) end,
        }
    else
        cards[2] = { lab = L["自己制造"], name = L["未登记配方"], dim = true }
    end
    if craftCost and buyAll then
        if craftCost < buyAll then
            cards[2].win = true
        elseif craftCost > buyAll then
            cards[1].win = true
        end
    end
    rows[#rows + 1] = { kind = "vs", col = 2, h = PD.VsHeight(PD.splitRW), vw = PD.splitRW, cards = cards }
    if craft and #(craft[12] or {}) > 0 then
        PushGap(rows, PD.SEC_GAP + 2, 2)
        local secA = #rows + 1
        rows[#rows + 1] = { kind = "head", col = 2,
                            text = L["自己制造材料明细"], right = L["制造一次"] }
        local batches = math.ceil(buyQty / (craft[3] or 1))
        for _, m in ipairs(craft[12]) do
            local onceCost = CrateOptCost(m[1], m[2] or 1)
            local _, batchInfo = CrateOptCost(m[1], batches * (m[2] or 1))
            rows[#rows + 1] = {
                kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
                it = { m[1] }, qItem = m[1],
                text = PD.ItemName(m[1]) .. " ×" .. (m[2] or 1),
                tag = ShortageTag(batchInfo),
                right = (onceCost and ra and ra.MoneyStr) and ra.MoneyStr(onceCost) or "—",
                rightColor = onceCost and C_TEXT or C_GREY,
                tipExtra = function() return PD.PriceTipLines(m[1]) end,
            }
        end
        CrateMetaRow(rows, L["制造一次的成本"], craftOnceSum, craftOnceOk, 14)
        CrateMetaRow(rows, L["制造上交所需物的成本"], craftCost, allPriced, 14)
        MarkSec(rows, secA, #rows, 2)
    end
    local buyTotal = (wu and buyAll) and (wu + buyAll) or nil
    local craftTotal = (wu and craftCost) and (wu + craftCost) or nil
    local lowest
    if buyTotal and craftTotal then
        lowest = math.min(buyTotal, craftTotal)
    else
        lowest = buyTotal or craftTotal
    end
    local cheapest = (buyTotal and craftTotal and craftTotal < buyTotal) and "craft"
                    or (buyTotal and craftTotal and buyTotal < craftTotal) and "buy" or nil
    local rep = sw.repReward or 0
    local repUnit = (lowest and rep > 0) and (lowest / rep) or nil
    PushGap(rows, PD.SEC_GAP + 2 * PD.SEC_PAD - 2, 2)
    local secB = #rows + 1
    PushHead(rows, L["成本汇总"], 2)
    if wuInfo and wuInfo.shortage then
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
            text = L["文书自身成本"],
            tag = ShortageTag(wuInfo),
            right = "—",
            rightColor = C_GREY,
        }
    else
        CrateMetaRow(rows, L["文书自身成本"], wu, wu, 14)
    end
    rows[#rows + 1] = {
        kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
        text = L["直接买齐总成本"],
        right = (buyTotal and ra and ra.MoneyStr) and ra.MoneyStr(buyTotal) or "—",
        rightColor = buyTotal and (cheapest == "buy" and { 0.42, 0.94, 0.62 } or C_TEXT) or C_GREY,
    }
    rows[#rows + 1] = {
        kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
        text = L["自己制造总成本"],
        right = (craftTotal and ra and ra.MoneyStr) and ra.MoneyStr(craftTotal) or "—",
        rightColor = craftTotal and (cheapest == "craft" and { 0.42, 0.94, 0.62 } or C_TEXT) or C_GREY,
    }
    MarkSec(rows, secB, #rows, 3)
    PushGap(rows, PD.SEC_GAP + 2 * PD.SEC_PAD - 2, 2)
    local secC = #rows + 1
    PushHead(rows, L["总结"], 2)
    if cheapest == "buy" then
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
            text = L["直接买便宜"],
            right = (ra and ra.MoneyStr) and ra.MoneyStr(craftTotal - buyTotal) or "—",
            rightColor = { 0.42, 0.94, 0.62 },
        }
    elseif cheapest == "craft" then
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1, fs = 14,
            text = L["自己造省"],
            right = (ra and ra.MoneyStr) and ra.MoneyStr(buyTotal - craftTotal) or "—",
            rightColor = { 0.42, 0.94, 0.62 },
        }
    end
    CrateMetaRow(rows, L["每点声望"], repUnit, repUnit, 14)
    MarkSec(rows, secC, #rows, 4)
    PushGap(rows, 8, 2)
    local plan = PD.WritBuyPlan and PD.WritBuyPlan(sw) or { mode = "buy", items = {} }
    local planDesc
    if plan.mode == "craft" then
        local matCount = math.max(0, #(plan.items or {}) - (sw.writItemID and 1 or 0))
        planDesc = format(L["买材料 %d 种"], matCount)
    else
        planDesc = format(L["买成品 ×%d"], sw.qty or 1)
    end
    local tipLines = { { format(L["文书 ×1 · %s"], planDesc), 0.85, 0.85, 0.85 } }
    for _, e in ipairs(plan.items or {}) do
        tipLines[#tipLines + 1] = { format("%s ×%d", PD.ItemName(e[1]), e[2] or 1), 0.95, 0.8, 0.4 }
    end
    if plan.cost and ra and ra.MoneyStr then
        tipLines[#tipLines + 1] = { format(L["预计花费 %s"], ra.MoneyStr(plan.cost)), 0.42, 0.94, 0.62 }
    end
    rows[#rows + 1] = {
        kind = "writbtn", col = 2, h = 30,
        text = L["一键导入拍卖行"],
        act = function(_, button)
            if button ~= "LeftButton" then return end
            playSoundSafe(1)
            if PD.WritImportOne then PD.WritImportOne(sw) end
        end,
        tipLines = tipLines,
    }
    PD.hasSecs = true
    PD.secCount = 4
    PushGap(rows, 6, 2)
    PushText(rows, CrateSnapText(), 11, C_GREY, 2)
end

function PD.SelectWrit(key)
    if PD.writSel == key then return end
    local oldKey = PD.writSel
    PD.writSel = key
    local st = PD.__writSelState
    if st and PD.built and PD.page and PD.sideFixed and PD.side
       and PD.cur == "crates" and PD.tab == "writ" and not PD.setOpen
       and PD.curRows == st.rows and st.byKey[key] then
        local oldIdx = oldKey and st.rowIdx[oldKey]
        if oldIdx and PD.curRows[oldIdx] then
            PD.curRows[oldIdx].cur = false
            local rr = PD.rows and PD.rows[oldIdx]
            if rr and rr.__spec == PD.curRows[oldIdx] then PD.RowBorder(rr, false) end
        end
        local newIdx = st.rowIdx[key]
        if newIdx and PD.curRows[newIdx] then
            PD.curRows[newIdx].cur = true
            local rr = PD.rows and PD.rows[newIdx]
            if rr and rr.__spec == PD.curRows[newIdx] then PD.RowBorder(rr, true) end
        end
        local detailRows = {}
        CC.BuildWritDetailRows(detailRows, st.byKey[key], st.craftMap, st.learned)
        CC.PaintFixedSideDetail(detailRows, 4, 0)
        return
    end
    PD.RequestRender(true)
end

function PD.WritRows(rows)
    PD.secPadL = 0
    local list = sortedWritsList()
    local cols = PD.CrateColumns(true)
    local order, owns, priced, craftT, pcts, units = {}, {}, {}, {}, {}, {}
    local craftMap = {}
    local learned = PD.ProfLearned()
    local ownOnly = PD.Setting("writOwnProfessionsOnly")
    if ownOnly then
        list, craftMap = WritOwnList(list)
    else
        for _, w in ipairs(list) do
            if w.targetItemID and not craftMap[w.targetItemID] then
                craftMap[w.targetItemID] = CraftInfoForItem(w.targetItemID)
            end
        end
    end
    if PD.WritZoneActive() then
        local f = {}
        local sel = PD.writZones or {}
        for _, w in ipairs(list) do
            local z = writZoneKeyOf(w)
            if sel[z] then f[#f + 1] = w end
        end
        list = f
    end
    local q = PD.CrateQuery()
    if q then
        local f = {}
        local byProf = PD.__crateProfProducts and true or false
        for _, w in ipairs(list) do
            local hit
            if byProf then
                hit = PD.CrateProfProduct(w.targetItemID)
            else
                hit = PD.CrateNameHit(w.writItemID or w.targetItemID, q)
                if not hit and w.writItemID and w.targetItemID and w.writItemID ~= w.targetItemID then
                    hit = PD.CrateNameHit(w.targetItemID, q)
                end
                if not hit then
                    local ci = craftMap[w.targetItemID]
                    for _, m in ipairs(ci and ci.rec and ci.rec[12] or {}) do
                        if PD.CrateNameHit(m[1], q) then hit = true break end
                    end
                end
            end
            if not hit then
                local key = w.questID or w.writItemID or w.targetItemID
                local info = key and PD.WritTurnInOf(key)
                local zn = (info and info.zoneName) or (key and PD.ZoneNameOf(PD.WritZoneOf(key)))
                if zn and string.find(string.lower(zn), q, 1, true) then hit = true end
                if not hit and info and info.npcName and string.find(string.lower(info.npcName), q, 1, true) then
                    hit = true
                end
            end
            if hit then f[#f + 1] = w end
        end
        list = f
    end
    local ra = getRA()
    local rowShortTags = {}
    for i = 1, #list do
        order[i] = i
        local w = list[i]
        local wid = w.writItemID or w.targetItemID
        local own, ownInfo
        if wid then own, ownInfo = CrateOptCost(wid, 1) end
        local buyNeed = w.qty or 1
        local buyCost, buyInfo
        if w.targetItemID then buyCost, buyInfo = CrateOptCost(w.targetItemID, buyNeed) end
        owns[i] = own
        priced[i] = (own and buyCost) and (own + buyCost) or nil
        local ci = w.targetItemID and craftMap[w.targetItemID]
        local csum, ok, craftShortInfo
        if ci and ci.rec then
            csum, ok = 0, true
            local batches = math.ceil(buyNeed / (ci.rec[3] or 1))
            for _, m in ipairs(ci.rec[12] or {}) do
                local mc, minfo = CrateOptCost(m[1], batches * (m[2] or 1))
                if mc then
                    csum = csum + mc
                else
                    ok = false
                    if minfo and minfo.shortage and not craftShortInfo then craftShortInfo = minfo end
                end
            end
        end
        craftT[i] = (own and ok) and (own + csum) or nil
        local lowest = priced[i] and craftT[i] and math.min(priced[i], craftT[i]) or priced[i] or craftT[i]
        local rep = w.repReward or 0
        units[i] = (lowest and rep > 0) and (lowest / rep) or nil
        if ownInfo and ownInfo.shortage then
            rowShortTags[i] = ShortageTag(ownInfo)
        elseif not lowest then
            rowShortTags[i] = ShortageTag(buyInfo) or ShortageTag(craftShortInfo)
        end
        if craftT[i] and priced[i] and priced[i] > 0 then
            local d = math.floor((craftT[i] - priced[i]) / priced[i] * 100 + 0.5)
            if d > 0 then
                pcts[i] = { text = format("+%d%%", d), color = TIP_RED }
            elseif d < 0 then
                pcts[i] = { text = format("%d%%", d), color = { 0.42, 0.94, 0.62 } }
            else
                pcts[i] = { text = "0%", color = C_GREY }
            end
        end
    end
    local mode = PD.writSort
    table.sort(order, function(a, b)
        local wa, wb = list[a], list[b]
        if mode then
            local key = priced
            if mode == "own" then key = owns elseif mode == "craft" then key = craftT elseif mode == "rep" then key = units end
            local ca, cb = key[a], key[b]
            if ca ~= cb then
                if ca and cb then return ca < cb end
                return ca ~= nil
            end
            return (wa.targetItemID or 0) < (wb.targetItemID or 0)
        end
        if (wa.repReward or 0) ~= (wb.repReward or 0) then return (wa.repReward or 0) > (wb.repReward or 0) end
        local ca, cb = priced[a], priced[b]
        if ca and cb then return ca < cb end
        if ca or cb then return ca ~= nil end
        return (wa.targetItemID or 0) < (wb.targetItemID or 0)
    end)
    local sel
    for _, i in ipairs(order) do
        local key = list[i].questID or list[i].targetItemID
        if key == PD.writSel then sel = key; break end
    end
    if not sel and list[order[1]] then sel = list[order[1]].questID or list[order[1]].targetItemID end
    PD.writSel = sel
    rows[#rows + 1] = { kind = "colhead", col = 1, h = 36, priceCols = cols,
                        text = L["名称"], right = L["拍卖总价"], craftRight = L["制造总价"],
                        ownRight = L["自身价格"],
                        sortOn = (mode == "total"), craftOn = (mode == "craft"), ownOn = (mode == "own"),
                        unitText = L["每点声望"], unitOn = (mode == "rep"),
                        unitAct = function()
                            PD.writSort = (mode ~= "rep") and "rep" or nil
                            PD.RequestRender(true)
                        end,
                        act = function()
                            PD.writSort = (mode ~= "total") and "total" or nil
                            PD.RequestRender(true)
                        end,
                        craftAct = function()
                            PD.writSort = (mode ~= "craft") and "craft" or nil
                            PD.RequestRender(true)
                        end,
                        ownAct = function()
                            PD.writSort = (mode ~= "own") and "own" or nil
                            PD.RequestRender(true)
                        end }
    if q and #order == 0 then
        PD.__writSelState = nil
        PushText(rows, L["没有匹配的条目"], 12, C_GREY, 1)
        return
    end
    if PD.WritZoneActive() and #order == 0 then
        PD.__writSelState = nil
        PushText(rows, L["没有匹配的条目"], 12, C_GREY, 1)
        return
    end
    if ownOnly and #order == 0 then
        PD.__writSelState = nil
        PushText(rows, L["没有符合本角色专业的工匠文书。"], 12, C_GREY, 1)
        return
    end
    local byKey, rowIdx = {}, {}
    for _, i in ipairs(order) do
        local w = list[i]
        local wid = w.writItemID or w.targetItemID
        local craft = w.targetItemID and craftMap[w.targetItemID]
        local tag = rowShortTags[i] or (craft and WritBadge(craft, learned))
        local name = PD.ItemName(wid)
        local disp = PD.ShortItemName(name)
        local wkey = w.questID or w.writItemID or w.targetItemID
        local selKey = w.questID or w.targetItemID
        local zone = wkey and PD.ZoneNameOf(PD.WritZoneOf(wkey))
        local doneToday = w.questID and PD.WritDoneToday(w.questID) and L["今日已完成"] or nil
        local fav = PD.WritFav(wid)
        local rIdx = #rows + 1
        byKey[selKey] = w
        rowIdx[selKey] = rIdx
        local spec = {
            kind = "row", col = 1, h = PD.CrateRowHeight(disp, cols, zone ~= nil), priceCols = cols,
            it = { wid }, qItem = wid,
            text = disp,
            sub = format(L["声望 +%d"], w.repReward or 0),
            sub2 = zone and format(L["地点: %s"], zone) or nil,
            tag = tag,
            doneToday = doneToday,
            fav = fav,
            right = (priced[i] and ra and ra.MoneyStr) and ra.MoneyStr(priced[i]) or "—",
            right2 = (craftT[i] and ra and ra.MoneyStr) and ra.MoneyStr(craftT[i]) or "—",
            right2Color = C_GOLD,
            pct = pcts[i],
            rightOwn = (owns[i] and ra and ra.MoneyStr) and ra.MoneyStr(owns[i]) or "—",
            rightUnit = (units[i] and ra and ra.MoneyStr) and ra.MoneyStr(units[i]) or "—",
            rightOwnColor = C_TEXT,
            cur = (selKey == sel),
            act = function()
                if PD.writSel ~= selKey then PD.SelectWrit(selKey) end
            end,
        }
        spec.favAct = function(btn, button)
            if button ~= "LeftButton" then return end
            PD.WritFavFlip(wid, btn and btn.GetParent and btn:GetParent() or nil, spec)
        end
        rows[rIdx] = spec
    end
    PD.__writSelState = { rows = rows, byKey = byKey, rowIdx = rowIdx, craftMap = craftMap, learned = learned }
    local sw = sel and byKey[sel] or nil
    if not sw then return end
    CC.BuildWritDetailRows(rows, sw, craftMap, learned)
end

function PD.PlunderRows(rows)
    local list = sortedPlunderList()
    local ra = getRA()
    if not PD.plunderSel and list[1] then PD.plunderSel = list[1].itemID end
    local sel = PD.plunderSel
    local costs = {}
    for i, g in ipairs(list) do
        local mats = g.materials
        if type(mats) == "table" and #mats > 0 then
            local sum, ok = 0, true
            for _, m in ipairs(mats) do
                local iid = m.itemID or m[1]
                local cnt = m.count or m[2] or 1
                local p = ra and ra.AHPriceOf and iid and ra.AHPriceOf(iid) or nil
                if p then sum = sum + p * cnt else ok = false end
            end
            costs[i] = ok and sum or nil
        end
    end
    local mode = PD.plunderSort
    local order = {}
    for i = 1, #list do order[i] = i end
    if mode then
        table.sort(order, function(a, b)
            local ca, cb = costs[a], costs[b]
            if ca and cb then return ca < cb end
            if ca or cb then return ca ~= nil end
            return (list[a].itemID or 0) < (list[b].itemID or 0)
        end)
    end
    rows[#rows + 1] = { kind = "colhead", col = 1, h = PD.TEXT_H,
                        text = L["名称"], right = L["装填成本"],
                        sortOn = (mode == "cost"),
                        act = function()
                            PD.plunderSort = (mode ~= "cost") and "cost" or nil
                            PD.RequestRender(true)
                        end }
    for _, i in ipairs(order) do
        local g = list[i]
        rows[#rows + 1] = {
            kind = "row", col = 1, h = PD.ROW_H,
            it = { g.itemID }, qItem = g.itemID,
            text = PD.ItemName(g.itemID),
            sub = getPlunderCatLabel(g.category),
            right = (costs[i] and ra and ra.MoneyStr) and ra.MoneyStr(costs[i]) or "",
            cur = (g.itemID == sel),
            act = function()
                if PD.plunderSel ~= g.itemID then PD.plunderSel = g.itemID; PD.RequestRender(true) end
            end,
        }
    end
    local sg
    for _, g in ipairs(list) do if g.itemID == sel then sg = g break end end
    if not sg then return end
    PushHead(rows, PD.ItemName(sg.itemID), 2, 16)
    local meta = getPlunderCatLabel(sg.category)
    if meta == "" then meta = "—" end
    meta = meta .. " · " .. format(L["等级 %s"], tostring(sg.levelBand or "—"))
    PushText(rows, meta, 12, C_GREY, 2)
    PushGap(rows, 6, 2)
    PushHead(rows, L["装填材料"], 2)
    local mats = sg.materials
    local sum, ok = 0, type(mats) == "table" and #mats > 0
    for _, m in ipairs(mats or {}) do
        local iid = m.itemID or m[1]
        local cnt = m.count or m[2] or 1
        local p = ra and ra.AHPriceOf and iid and ra.AHPriceOf(iid) or nil
        if p then sum = sum + p * cnt else ok = false end
        rows[#rows + 1] = {
            kind = "row", col = 2, h = PD.ROW_H1,
            it = { iid }, qItem = iid,
            text = PD.ItemName(iid) .. " ×" .. cnt,
            right = (p and ra and ra.MoneyStr) and ra.MoneyStr(p * cnt) or "—",
            rightColor = p and C_TEXT or C_GREY,
            tipExtra = function() return PD.PriceTipLines(iid) end,
        }
    end
    PushGap(rows, 6, 2)
    CrateMetaRow(rows, L["装填成本"], ok and sum or nil, ok)
    PushText(rows, CrateSnapText(), 11, C_GREY, 2)
end

function PD.RowsCrates(rows)
    local ds = getDS()
    if not (ds and ds.Crates) then
        PushText(rows, L["暂时没有客户端数据"], 12, C_GREY)
        return
    end
    PD.lvSplit = true
    PD.splitLW = math.floor((PD.GRID_W - PD.OV_GUT) * PD.CRATE_SPLIT)
    PD.splitRW = PD.GRID_W - PD.OV_GUT - PD.splitLW - 8
    if PD.tab == "writ" then
        PD.WritRows(rows)
    elseif PD.tab == "plunder" then
        PD.PlunderRows(rows)
    else
        PD.CrateRows(rows)
    end
end
end

local function PY()
    if coroutine.running and coroutine.running() then coroutine.yield() end
end

function PD.Render()
    if not (PD.built and PD.page) or not PD.cur then return end
    PD.ResetItemNameMemo()
    PD.lvRouteHead = nil
    if PD.tab == "overview" and not PD.setOpen and PD.cur ~= "__index"
       and PD.subTabSlug ~= PD.cur then
        PD.SyncSubTab(PD.cur)
    end
    if PD.wlPickSlug ~= PD.cur then
        PD.wlPickSlug = PD.cur
        PD.wlPicking = false
    end
    PD.PickNav()
    PD.PickTabs()
    local crateTab = (PD.tab == "crate" or PD.tab == "writ")
    local wlTab = (PD.tab == "watchlist" and not PD.setOpen)
    if not crateTab and PD.tab ~= "recipe" and not wlTab and (PD.searchQ or "") ~= "" then
        PD.searchQ = ""
        if PD.searchBox then
            PD.searchBox.eb:SetText("")
            PD.searchBox.eb:ClearFocus()
        end
    end
    RememberLast()
    local cw = getCDWatch()
    if cw and cw.AutoScan and PD.cur and PD.cur ~= "__index" and PD.HasCooldownRecipes(PD.cur) then
        pcall(cw.AutoScan, PD.cur)
    end

    local rows = {}
    local tool, handler = {}, nil
    PD.lvSplit = false
    PD.gridSplit = false
    PD.wantIndexGrid = false
    PD.wantGCards = false
    PD.gcSpec = nil
    PD.wantTrainerBoard = false
    PD.wantMoonBoard = false
    PD.hasSecs = false
    PD.noSecCard = false
    PD.sideFixed = false
    PD.noZebra = false
    PD.gridSepOn = false
    PD.secPadL = nil
    PD.splitLW, PD.splitRW = nil, nil
    PD.hideDivider = false
    PD.pcSpanAll = false
    PD.secCount = 0
    PD.capNow = PD.ROW_CAP
    PD.__pendRows = {}
    do
        local pk = tostring(PD.cur) .. "|" .. tostring(PD.tab) .. "|"
                   .. tostring(PD.autoPage) .. "|" .. tostring(PD.setOpen) .. "|" .. tostring(PD.exclusionsOpen)
                   .. "|" .. tostring(PD.exSub) .. "|" .. tostring(PD.wlSub) .. "|" .. tostring(PD.wlPicking)
                   .. "|" .. tostring(PD.wlFilter)
                   .. "|" .. tostring(PD.partnerPicker) .. "|" .. tostring(PD.partnerUIRevision)
                   .. "|" .. tostring(PD.shopGroup) .. "|" .. tostring(PD.subTab)
        if pk ~= PD.__pageKey then
            PD.__pageKey = pk
            PD.gcOpen = {}
            for _, rr in pairs(PD.rows) do PD.WipeRow(rr) end
            if PD.sideRows then
                for _, rr in pairs(PD.sideRows) do PD.WipeRow(rr) end
            end
            if PD.secCards then
                for i = 1, #PD.secCards do PD.secCards[i]:Hide() end
                for i = 1, #PD.secGoldCards do PD.secGoldCards[i]:Hide() end
            end
        end
    end

    if PD.setOpen then
        PD.gridSplit = true
        PD.RowsSettings(rows)
    elseif PD.tab == "overview" then
        PD.lvSplit = false
        PD.wantIndexGrid = (PD.cur == "__index")
        PD.hasSecs = true
        PD.noSecCard = true
        PD.hideDivider = true
        if PD.cur == "__index" then
            PD.RowsOverview(rows)
        elseif PD.subTab == "mgr" and PD.HasCooldownRecipes(PD.cur) then
            PD.pcSpanAll = true
            PD.RowsWatchMgr(rows)
        else
            PD.subTab = "doc"
            PD.RowsOverview(rows)
        end
    elseif PD.tab == "trainer" then
        PD.wantTrainerBoard = true
    elseif PD.tab == "moonwell" then
        PD.wantMoonBoard = true
    elseif PD.tab == "recipe" then
        PD.capNow = PD.RECIPE_CAP
        local ds = getDS()
        tool, handler = PD.RecipeTool(ds and ds.Recipes and ds.Recipes(PD.cur))
        PD.RowsRecipe(rows)
    elseif PD.tab == "crate" or PD.tab == "plunder" or PD.tab == "writ" then
        if PD.tab == "writ" then tool, handler = PD.WritTool() end
        PD.sideFixed = (PD.tab == "crate" or PD.tab == "writ")
        PD.RowsCrates(rows)
    elseif PD.tab == "gather" then
        PD.gridSplit = false
        if PD.cur == "fishing" then
            PD.RowsGather(rows)
        else
            PD.gcSpec = PD.GatherCards(rows)
            PD.wantGCards = true
        end
    elseif PD.tab == "watchlist" then
        PD.lvSplit = false
        PD.gridSplit = false
        tool, handler = PD.WatchlistTool()
        PD.RowsWatchlist(rows)
    elseif PD.tab == "leveling" then
        if PD.IsGatherRoute() then
            PD.lvSplit = false
            PD.gridSplit = false
            PD.autoPage = nil
            PD.lvSummary, PD.lvRouteHead = nil, nil
            PD.RowsRankReminder(rows, PD.LvTarget())

            local gcards = PD.GatherRouteCards(rows)
            if gcards then
                PD.gcSpec = gcards
                PD.wantGCards = #gcards > 0
            else
                PD.RowsGatherRoute(rows)
            end
        else
        if PD.autoPage == "shop" then
            PD.lvSplit = true
            PD.splitLW = math.floor((PD.GRID_W - PD.OV_GUT) * PD.SHOP_SPLIT)
            PD.splitRW = PD.GRID_W - PD.OV_GUT - PD.splitLW - 8
            PD.sideFixed = true
        else
            PD.lvSplit = false
        end
        PD.RowsLeveling(rows)
        tool, handler = PD.LevelTool()
        end
    else
        PD.RowsOverview(rows)
    end

    PY()
    local headText = tool and PD.lvRouteHead and PD.lvRouteHead.progress or nil
    local solverText = PD.SolverText()
    if solverText then headText = solverText end
    local parseText, parseFrac = PD.AuctionParseText()
    local barFrac = PD.solverFrac
    if parseText then headText, barFrac = parseText, parseFrac end
    PD.PaintToolProgress(headText, barFrac)
    do
        local stale
        local raStale = raMod()
        local busy = (PD.SolverText() ~= nil) or (raStale and raStale.HasWork and raStale.HasWork(PD.cur))
        if tool and PD.tab == "leveling" and not busy then
            local trackRun, trackPlan = TrackRunOf(PD.cur)
            if PD.AutoRouteEnabled() then
                if not PD.HasExistingRoute(PD.cur) then
                    stale = L["尚未计算路线，点击「开始计算」"]
                elseif PD.policyDirty and PD.policyDirty[PD.cur] then
                    stale = L["排除项已修改，点击「重新计算」生效"]
                elseif PD.autoSnapshotSlug == PD.cur and PD.autoSnapshot and PD.autoSnapshot.stale then
                    stale = PD.PlanCacheText(PD.autoSnapshot)
                    if stale == PD.ReplicateScanWarning() then stale = nil end
                elseif PD.RecalcNeeded() then
                    stale = L["设置或行情已变化，点击「重新计算」更新"]
                end
            end
            if trackRun and trackPlan then
                local total = #(trackPlan.steps or {})
                local cur = math.min(trackRun.currentIndex or 1, total)
                if stale and stale ~= "" then
                    stale = L["追踪中（已锁定）· 设置或行情已变，可重新计算更新"]
                elseif total > 0 then
                    stale = format(L["追踪中 · 已锁定当前方案（%d/%d）"], cur, total)
                end
            end
        end
        PD.PaintToolStale(stale)
    end

    local function layoutTools()
        local toolH
        if PD.tab == "leveling" and not PD.setOpen then
            toolH = PD.PaintLvTiles() + PD.PaintTool(tool, handler, PD.LV_TILE_H + 8) - 8
        else
            toolH = PD.PaintLvTiles() + PD.PaintTool(tool, handler)
        end
        local lvExtra = PD.PlaceLvRange() or 0
        if lvExtra > 0 then
            toolH = (toolH or 0) + lvExtra
        end
        PD.gcTopPad = (toolH and toolH > 0) and 8 or 0
        PD.Layout(toolH)
    end
    layoutTools()

    if PD.searchBox then
        local sBox = PD.searchBox
        if crateTab and not PD.setOpen then
            sBox:ClearAllPoints()
            sBox:SetPoint("TOPRIGHT", PD.page, "TOPRIGHT",
                          -(PD.CARD_INSET + PD.LIST_PAD), -(PD.SUB_Y))
            sBox.label:Hide()
            sBox.eb.ph:SetText(PD.tab == "writ" and L["名称 / 地点"] or L["搜索"])
            sBox:Show()
            local has = (sBox.eb:GetText() or "") ~= ""
            if not has and not sBox.eb:HasFocus() then sBox.eb.ph:Show() else sBox.eb.ph:Hide() end
            sBox.eb.clear:SetShown(has)
            if PD.favBtn then
                PD.favBtn:ClearAllPoints()
                PD.favBtn:SetPoint("TOPRIGHT", sBox.eb, "TOPLEFT", -8, 0)
                PD.favBtn:Show()
            end
        elseif wlTab then
            sBox:ClearAllPoints()
            sBox:SetPoint("TOPRIGHT", PD.page, "TOPRIGHT",
                          -(PD.CARD_INSET + PD.LIST_PAD), -(PD.SUB_Y))
            sBox.label:Hide()
            sBox.eb.ph:SetText(L["搜索配方 / 产物名"])
            sBox:Show()
            local has = (sBox.eb:GetText() or "") ~= ""
            if not has and not sBox.eb:HasFocus() then sBox.eb.ph:Show() else sBox.eb.ph:Hide() end
            sBox.eb.clear:SetShown(has)
            if PD.favBtn then PD.favBtn:Hide() end
        elseif PD.tab == "recipe" and not PD.setOpen then
            sBox:ClearAllPoints()
            sBox:SetPoint("TOPRIGHT", PD.page, "TOPRIGHT",
                          -(PD.CARD_INSET + PD.LIST_PAD), -(PD.BODY_TOP))
            sBox.label:Show()
            sBox.eb.ph:SetText(L["配方名 / 材料名"])
            sBox:Show()
            if PD.favBtn then PD.favBtn:Hide() end
        else
            sBox:Hide()
            if PD.favBtn then PD.favBtn:Hide() end
        end
    end

    PD.specs = rows
    PD.curRows, PD.visMode = nil, false
    local sig = table.concat({
        tostring(PD.tab), tostring(PD.cur), tostring(PD.exclusionsOpen),
        tostring(PD.exSub), tostring(PD.autoPage), tostring(PD.wlSub), tostring(PD.wlPicking), tostring(PD.wlFilter),
        tostring(PD.setOpen), tostring(PD.splitLW),
        PD.searchBox and PD.searchBox:IsShown() and PD.searchBox.eb
        and PD.searchBox.eb:GetText() or "",
    }, "|")
    local keepV = (PD.__scrollSig == sig) and PD.__scrollV or 0
    PD.__scrollSig = sig
    PD.scroll:SetVerticalScroll(keepV)
    PY()
    PD.truncated = PD.PaintRows(rows)
    if PD.UpdateJumpButton() then
        layoutTools()
        PD.truncated = PD.PaintRows(rows)
    end
    perfMark("首屏")
    PD.PlaceSettingsToggles(rows)
    PD.scroll:Show()
    PD.RequestRows(rows)
    PD.WarmNames()
    if PD.UpdateVScroll then PD.UpdateVScroll() end
end

do
local _warmTok = 0
local PD_WARM_PER_FRAME = 96
PD.__warmedSlugs = PD.__warmedSlugs or {}
function PD.WarmId(id)
    if not id then return end
    local _, got = PD.ItemName(id)
    if got then return end
    if C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, id)
    end
    local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(gi) == "function" then pcall(gi, id) end
end
function PD.WarmNames()
    local slug = PD.cur
    if not slug or slug == "__index" then return end
    if PD.__warmedSlugs and PD.__warmedSlugs[slug] then return end
    local ds = getDS()
    local d = ds and ds.Recipes and ds.Recipes(slug)
    local recMap = d and d.recipes
    if type(recMap) ~= "table" or next(recMap) == nil then return end
    if not (C_Timer and C_Timer.After) then return end
    local all = {}
    for _, rec in pairs(recMap) do
        if type(rec) == "table" and rec.availability == "live" then all[#all + 1] = rec end
    end
    if #all == 0 then return end
    PD.__warmedSlugs = PD.__warmedSlugs or {}
    PD.__warmedSlugs[slug] = true
    _warmTok = _warmTok + 1
    local tok = _warmTok
    local i, n = 0, math.min(#all, PD.capNow or PD.ROW_CAP)
    local function feed()
        if tok ~= _warmTok then return end
        local hb = getHostBridge()
        if hb and hb.Stepping and hb.Stepping() then C_Timer.After(0, feed) return end
        local ok = pcall(function()
            local budget = PD_WARM_PER_FRAME
            local t0 = debugprofilestop and debugprofilestop() or 0
            while i < n and budget > 0 do
                i = i + 1
                local r = all[i]
                if r then
                    PD.WarmId(r.outputItemID)
                    for _, m in ipairs(r.reagents or {}) do PD.WarmId(m and (m.itemID or m[1])) end
                end
                budget = budget - 1
                if debugprofilestop and (debugprofilestop() - t0) >= 6 then break end
            end
        end)
        if not ok then return end
        if i < n then C_Timer.After(0, feed) end
    end
    C_Timer.After(0, feed)
end
end

function PD.RequestRows(rows)
    local hb = getHostBridge()
    if not (hb and hb.ItemName) then return end
    local wait = {}
    local seen = {}
    local function want(id)
        if not id or seen[id] then return end
        seen[id] = true
        local hasName = select(2, PD.ItemName(id))
        if hasName then return end
        if C_Item and C_Item.RequestLoadItemDataByID then
            pcall(C_Item.RequestLoadItemDataByID, id)
        end
        local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
        if type(gi) == "function" then pcall(gi, id) end
        wait[#wait + 1] = id
    end
    local n = math.min(#rows, PD.capNow or PD.ROW_CAP)
    for i = 1, n do
        local spec = rows[i]
        if spec.it then want(spec.it[1]) end
        for _, m in ipairs(spec._mats or {}) do want(m[1]) end
    end
    PD.notReady = (#wait > 0) and wait or nil
    if PD.notReady and not PD.sweeping then PD.ScheduleSweep() end
end

function PD.IsNavSlug(slug)
    if type(slug) ~= "string" or slug == "" then return false end
    local pcfg = getProfCfg()
    if type(pcfg.BY_SLUG) == "table" and pcfg.BY_SLUG[slug] then return true end
    if type(pcfg.VIRTUAL_ENTRIES) == "table" and pcfg.VIRTUAL_ENTRIES[slug] then return true end
    return false
end

function PD.Show(slug, tab, subTab)
    if type(slug) ~= "string" then return end
    if slug ~= "__index" and not PD.IsNavSlug(slug) then
        slug = PD.DefaultSlug()
        if not slug then return end
    end
    perfBegin("专业·" .. tostring(slug))
    PD.HideVendorPick()
    if slug ~= PD.cur then
        if PD.autoPage == "exclusions" then
            PD.FlushPolicies()
            PD.autoPage = "route"
        end
        PD.wlPicking = false
        PD.__planShown = nil
        PD.__planPending = nil
        PD.ClearPlanCache()
        PD.cur = slug
        PD.toolKey = nil
        PD.moneyKey = nil
        PD.specKey = nil
        PD.qualityKey = nil
        PD.favOnly = nil
        PD.tab = "overview"
        PD.setOpen = false
        PD.searchQ = nil
        if PD.searchBox then PD.searchBox.eb:SetText("") end
    end
    if type(tab) == "string" and tab ~= "" then
        PD.tab = tab
        PD.setOpen = false
    end
    if subTab == "doc" or (subTab == "mgr" and PD.HasCooldownRecipes(slug)) then
        PD.subTab = subTab
        PD.subTabSlug = slug
        local db = ProfDB()
        if type(db.subTab) ~= "table" then db.subTab = {} end
        if slug ~= "__index" then db.subTab[slug] = subTab end
    end
    if not PD.built then
        PD.wantOpen = true
    end
    PD.RequestRender(true)
end

function PD.SetTab(key)
    if PD.tab == "leveling" and PD.autoPage == "exclusions" and key ~= "leveling" then
        PD.FlushPolicies()
    end
    PD.setOpen = false
    PD.wlPicking = false
    PD.subTabSlug = nil
    PD.ResetItemNameMemo()
    if not (PD.avail and PD.avail[key]) then return end
    local wasCrate = (PD.tab == "crate" or PD.tab == "writ")
    local nowCrate = (key == "crate" or key == "writ")
    if wasCrate ~= nowCrate and (PD.searchQ or "") ~= "" then
        PD.searchQ = ""
        if PD.searchBox then
            PD.searchBox.eb:SetText("")
            PD.searchBox.eb:ClearFocus()
        end
    end
    if key == "crate" then
        PD.crateSort = "favor"
    elseif key == "writ" then
        PD.writSort = "rep"
    end
    PD.tab = key
    PD.RequestRender(true)
end

function PD.DefaultSlug()
    local learned = PD.ProfLearned()
    local fallback
    for _, slug in ipairs(PD.navOrder or (getProfCfg().ORDER or {})) do
        local p = profEntryOf(slug)
        if p and not fallback then fallback = slug end
        if learned[slug] and p and p.kind == "primary" then return slug end
    end
    for _, slug in ipairs(PD.navOrder or (getProfCfg().ORDER or {})) do
        if learned[slug] then return slug end
    end
    return fallback
end

function PD.EnsureCur()
    if PD.cur and PD.cur ~= "__index" and PD.IsNavSlug(PD.cur) then return end
    local db = ProfDB()
    local slug = db.lastSlug
    if not (slug and PD.IsNavSlug(slug) and profEntryOf(slug)) then slug = PD.DefaultSlug() end
    if slug then
        PD.cur = slug
        PD.toolKey = nil
        PD.moneyKey = nil
        PD.specKey = nil
        PD.qualityKey = nil
        PD.favOnly = nil
        PD.tab = (type(db.lastTab) == "string") and db.lastTab or "overview"
        PD.setOpen = false
    end
end

do
local function HookTrack()
    if PD.__trackHooked then return end
    local T = getExec()
    if not T or not T.OnChanged then return end
    PD.__trackHooked = true
    T.OnChanged(function()
        if not PD.built then return end
        if PD.__trackPend then return end
        PD.__trackPend = true
        local function go()
            PD.__trackPend = nil
            if pageVisible(PD.page) then PD.RequestRender() end
        end
        if C_Timer and C_Timer.After then C_Timer.After(0.25, go) else go() end
    end)
end

local RD_MIN_MS = 100
function PD.RequestRender(immediate)
    PD.UpdateCalculationNotice()
    HookTrack()
    if not PD.built then
        PD.wantOpen = true
        return
    end
    local running = coroutine.running and coroutine.running() or nil
    if PD.__inRender and (not PD.__renderCo or PD.__renderCo == running) then
        PD.__pend = true
        return
    end
    local paint, idle = getFrom("ProfPaint"), getFrom("ProfIdle")
    if paint and paint.Active and paint.Active("Profession") then
        if immediate and paint.Cancel then
            paint.Cancel("Profession")
            PD.__inRender = false
            PD.__renderCo = nil
            PD.__pend = false
        else
            PD.__pend = true
            return
        end
    end
    local now = debugprofilestop and debugprofilestop() or nil
    if now then
        if immediate then
            PD.__rdWait = nil
            PD.__rdLast = now
        else
            local wait = PD.__rdLast and (PD.__rdLast + RD_MIN_MS - now) or 0
            if wait > 0 and C_Timer and C_Timer.After then
                if not PD.__rdWait then
                    PD.__rdWait = true
                    C_Timer.After(wait / 1000, function()
                        if not PD.__rdWait then return end
                        PD.__rdWait = nil
                        PD.RequestRender()
                    end)
                end
                return
            end
            PD.__rdLast = now
        end
    end
    if not (paint and paint.Run and idle) then
        PD.__inRender = true
        PD.__renderCo = nil
        local ok, err = pcall(PD.Render)
        PD.__inRender = false
        if not ok then error(err, 0) end
        if PD.__pend then
            PD.__pend = false
            PD.RequestRender()
        end
        return
    end
    paint.Run("Profession", function()
        PD.__inRender = true
        PD.__renderCo = coroutine.running and coroutine.running() or nil
        PD.Render()
        PD.__inRender = false
        PD.__renderCo = nil
    end, function()
        PD.__inRender = false
        PD.__renderCo = nil
        if PD.__pend then
            PD.__pend = false
            PD.RequestRender()
        end
    end)
end
end

function PD.Open()
    if not PD.built then
        PD.wantOpen = true
        return
    end
    PD.ResetItemNameMemo()
    PD.EnsureCur()
    PD.RequestRender(true)
end

function PD.Refresh()
    if not PD.built then
        PD.wantOpen = true
        return
    end
    PD.EnsureCur()
    PD.RequestRender()
end

PD.DEMO_SAVE = nil

function PD.StartGateDemo()
    if PD.DEMO_SAVE then PD.EndGateDemo() end
    local hb = getHostBridge()
    PD.DEMO_SAVE = {
        syncMax  = PD.ROW_SYNC_MAX,
        minSteps = hb and hb.GetGateMinSteps and hb.GetGateMinSteps(),
        rowCap   = hostConst("LOOT_ROW_FRAME_CAP"),
    }
    PD.ROW_SYNC_MAX = 0
    if hb and hb.SetGateMinSteps then hb.SetGateMinSteps(0) end
    if hb and hb.SetLootRowFrameCap then hb.SetLootRowFrameCap(2) end
    for i = #PD.rows, 1, -1 do PD.rows[i]:Hide() end
    PD.rows = {}
    PD.RequestRender()
end

function PD.EndGateDemo()
    local s = PD.DEMO_SAVE
    PD.DEMO_SAVE = nil
    if not s then return end
    local hb = getHostBridge()
    PD.ROW_SYNC_MAX = s.syncMax
    if hb and hb.SetGateMinSteps then hb.SetGateMinSteps(s.minSteps) end
    if hb and hb.SetLootRowFrameCap then hb.SetLootRowFrameCap(s.rowCap) end
end

if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERPROFGATE1 = "/dfprofgate"
    SlashCmdList["DUNGEONSFOREVERPROFGATE"] = function()
        if PD.DEMO_SAVE then
            PD.EndGateDemo()
            print("|cff46bf72[无限副本手册]|r " .. L["已还原。"])
            return
        end
        if not PD.built or not PD.cur then
            print("|cff46bf72[无限副本手册]|r "
                  .. L["先打开一个专业的配方页，再运行这个命令。"])
            return
        end
        PD.StartGateDemo()
        print("|cff46bf72[无限副本手册]|r "
              .. L["演示：每帧只建 2 行，进度条会走完一遍。"])
    end
end

PD.PERF     = false
PD.PERF_MIN = 6

do
local function initPerf()
local pfUnpack = unpack
if not pfUnpack and type(table) == "table" then pfUnpack = table.unpack end
if not pfUnpack then pfUnpack = function(t) return t[1] end end

local PF_DEPTH, PF_MS, PF_N, PF_WHERE = 0, nil, nil, ""
local PF_TAIL = nil
local PF_SCAN = nil
local PF_SUB, PF_SET = nil, nil
local PF_SKIN0 = nil
local PF_TB0 = nil
local PF_STR0 = nil
local PF_STRM0 = nil
local PF_STRS0 = nil
local PF_ORDER = { "导航", "数据", "工具P", "工具R", "工具L", "信息卡",
                   "布局", "铺行", "开关", "请求" }
local PF_KIND  = { "量宽", "量宽调用", "取名", "取名(引擎)", "发包", "完整预热", "建行", "上数据" }

local function pfNow()
    if type(debugprofilestop) == "function" then return debugprofilestop() end
    if type(GetTime) == "function" then return GetTime() * 1000 end
    return 0
end

local function pfOut(s) print("|cff46bf72[DF性能]|r " .. s) end

function PD.__pfT0()
    if not PF_SUB then return nil end
    return pfNow()
end

function PD.__pfMark(tag, t0)
    if not PF_SUB or not t0 then return end
    local dt = pfNow() - t0
    local e = PF_SUB[tag]
    if e then e[1] = e[1] + 1; e[2] = e[2] + dt
    else PF_SUB[tag] = { 1, dt } end
end

function PD.__pfAdd(tag, n)
    if not PF_SUB or not n then return end
    local e = PF_SUB[tag]
    if e then e[1] = e[1] + n else PF_SUB[tag] = { n, 0 } end
end

local function pfBegin(where)
    PF_DEPTH = PF_DEPTH + 1
    if PF_DEPTH == 1 then
        PF_MS, PF_N = {}, {}
        PF_SUB, PF_SET = {}, {}
        PF_SKIN0 = (getHui() and getHui().__skinBuilds) or 0
        PF_TB0 = (getHui() and getHui().__tryBuilds) or 0
        local _st = getHui() and getHui().__stripStat
        if _st then
            local a, b, c = _st()
            PF_STR0, PF_STRM0, PF_STRS0 = a or 0, b or 0, c or 0
        else
            PF_STR0, PF_STRM0, PF_STRS0 = 0, 0, 0
        end
        PF_WHERE = where or ""
        local t = PF_TAIL
        if t then
            PF_TAIL = nil
            pfOut(string.format("  └ 顺上一次的分帧段：%d 帧 / %.1fms / %d 行",
                                t.frames, t.ms, t.rows))
        end
    end
end

local function pfTick(tag, t0)
    if PF_MS then PF_MS[tag] = (PF_MS[tag] or 0) + (pfNow() - t0) end
end

local function pfHit(tag, dt)
    if not PF_N then return end
    local e = PF_N[tag]
    if e then e[1] = e[1] + 1; e[2] = e[2] + (dt or 0)
    else PF_N[tag] = { 1, dt or 0 } end
end

local function pfEnd()
    PF_DEPTH = PF_DEPTH - 1
    if PF_DEPTH > 0 then return end
    local ms, n, where = PF_MS, PF_N, PF_WHERE
    PF_MS, PF_N = nil, nil
    if not ms then return end
    local total, other = 0, 0
    local floor = (PD.PERF == "all") and -1 or 0.05
    local parts, seen = {}, {}
    for _, k in ipairs(PF_ORDER) do
        seen[k] = true
        local v = ms[k]
        if v and v >= floor then
            total = total + v
            parts[#parts + 1] = string.format("%s %.1f", k, v)
        end
    end
    for k, v in pairs(ms) do
        if not seen[k] and k ~= "入口" then other = other + v end
    end
    local entry = ms["入口"]
    local grand = entry or (total + other)

    if PD.PERF == "scan" then
        PF_SCAN = PF_SCAN or {}
        PF_SCAN[#PF_SCAN + 1] = { where ~= "" and where or "?", grand, entry }
        return
    end
    if PD.PERF ~= "all" and grand < (PD.PERF_MIN or 6) then return end

    local head = string.format("%.1fms  %s", grand, where ~= "" and where or "?")
    if other >= 0.05 then head = head .. string.format("  （未归类 %.1f）", other) end
    pfOut(head)
    if #parts > 0 then pfOut("  └ " .. table.concat(parts, " · ")) end
    local cnt = {}
    for _, k in ipairs(PF_KIND) do
        local e = n[k]
        if e then cnt[#cnt + 1] = string.format("%s %d次/%.1fms", k, e[1], e[2]) end
    end
    if #cnt > 0 then pfOut("  └ " .. table.concat(cnt, " · ")) end
    local sub = {}
    for _, k in ipairs({ "扫描", "建spec", "列宽材料", "材料串", "单条spec",
                        "工具尺寸", "搜索预留" }) do
        local e = PF_SUB and PF_SUB[k]
        if e then sub[#sub + 1] = string.format("%s %d次/%.1f", k, e[1], e[2]) end
    end
    if #sub > 0 then pfOut("  └ 细分（已含在上面某一段里，不相加）：" .. table.concat(sub, " · ")) end
    local st = {}
    for _, k in ipairs({ "SetText", "SetTextColor", "SetPoint", "SetSize",
                        "SetShown", "Show", "Hide" }) do
        local e = PF_SET and PF_SET[k]
        if e then st[#st + 1] = string.format("%s %d次", k, e[1]) end
    end
    if #st > 0 then pfOut("  └ setter 调用：" .. table.concat(st, " · ")) end
    local sk = ((getHui() and getHui().__skinBuilds) or 0) - (PF_SKIN0 or 0)
    local tb = ((getHui() and getHui().__tryBuilds) or 0) - (PF_TB0 or 0)
    pfOut(string.format("  └ 皮按钮帧：建 %d 次 · TryBuild 调用 %d 次（rev14）", sk, tb))
    local zg = PF_SUB and PF_SUB["闸-合计"]
    if zg then
        local seg, hit = {}, 0
        for _, kv in ipairs({ { "闸-尺寸", "尺寸" }, { "闸-锚点", "锚点" },
                              { "闸-文本", "文本" }, { "闸-显示", "显示" } }) do
            local e = PF_SUB[kv[1]]
            if e then
                seg[#seg + 1] = string.format("%s %.1f", kv[2], e[2])
                hit = e[1]
            end
        end
        pfOut(string.format("  └ 工具闸门（已含在「工具P」里）：%d 开 / %.1fms = %s（其中已显 %d）",
                            hit, zg[2], table.concat(seg, " + "),
                            (PF_SUB["闸-已显"] and PF_SUB["闸-已显"][1]) or 0))
    end
    local stn, stms, stscan = 0, 0, 0
    if getHui() and getHui().__stripStat then stn, stms, stscan = getHui().__stripStat() end
    pfOut(string.format("  └ 皮条纹复算：%d 次 / %.1fms / 共扫 %d 条（rev15）",
                        stn - (PF_STR0 or 0), stms - (PF_STRM0 or 0), stscan - (PF_STRS0 or 0)))
end

local function pfTime(t, key, tag)
    if type(t) ~= "table" then return end
    local fn = t[key]
    if type(fn) ~= "function" then return end
    t[key] = function(...)
        if not PD.PERF then return fn(...) end
        local t0 = pfNow()
        local r = { fn(...) }
        pfTick(tag or key, t0)
        return pfUnpack(r)
    end
end

local function pfCount(t, key, tag)
    if type(t) ~= "table" then return end
    local fn = t[key]
    if type(fn) ~= "function" then return end
    t[key] = function(...)
        if not PD.PERF then return fn(...) end
        local t0 = pfNow()
        local r = { fn(...) }
        pfHit(tag or key, pfNow() - t0)
        return pfUnpack(r)
    end
end

local function pfWhere()
    local who = PD.cur or "?"
    local bt = PD.navKey and PD.navKey[who]
    if bt and type(bt.GetText) == "function" then
        local s = bt:GetText()
        if type(s) == "string" and s ~= "" then who = s end
    end
    return string.format("「%s·%s」", tostring(who),
                         PD.setOpen and "设置" or tostring(PD.tab or "?"))
end

local function pfEntry(key, label)
    local fn = PD[key]
    if type(fn) ~= "function" then return end
    PD[key] = function(...)
        if not PD.PERF then return fn(...) end
        pfBegin(label)
        local t0 = pfNow()
        local r = { fn(...) }
        if PF_DEPTH == 1 then
            pfTick("入口", t0)
            PF_WHERE = label .. " " .. pfWhere()
        end
        pfEnd()
        return pfUnpack(r)
    end
end

local function pfSub(t, key, tag)
    if type(t) ~= "table" then return end
    local fn = t[key]
    if type(fn) ~= "function" then return end
    t[key] = function(...)
        if not PD.PERF or not PF_SUB then return fn(...) end
        local t0 = pfNow()
        local r = { fn(...) }
        local e = PF_SUB[tag]
        if e then e[1] = e[1] + 1; e[2] = e[2] + (pfNow() - t0)
        else PF_SUB[tag] = { 1, pfNow() - t0 } end
        return pfUnpack(r)
    end
end
pfSub(PD, "ScanRecipe",    "扫描")
pfSub(PD, "RecipeList",    "建spec")
pfSub(PD, "FitRecipeCols", "列宽材料")
pfSub(PD, "MatCol",        "材料串")
pfSub(PD, "RecipeSpec",    "单条spec")
pfSub(PD, "ToolSize",      "工具尺寸")
pfSub(PD, "SearchReserve", "搜索预留")

local function pfWrapSetter(obj, meth)
    if type(obj) ~= "table" then return end
    local fn = obj[meth]
    if type(fn) ~= "function" or obj["__dfw" .. meth] then return end
    obj["__dfw" .. meth] = true
    obj[meth] = function(self, ...)
        if PF_SET then
            local e = PF_SET[meth]
            if e then e[1] = e[1] + 1 else PF_SET[meth] = { 1 } end
        end
        return fn(self, ...)
    end
end
local function pfWrapEl(f)
    if type(f) ~= "table" then return end
    pfWrapSetter(f, "SetText")
    pfWrapSetter(f, "SetPoint")
    pfWrapSetter(f, "SetSize")
    pfWrapSetter(f, "SetShown")
    pfWrapSetter(f, "Show")
    pfWrapSetter(f, "Hide")
    if type(f.GetFontString) == "function" then
        local ok, gs = pcall(f.GetFontString, f)
        if ok then
            pfWrapSetter(gs, "SetText")
            pfWrapSetter(gs, "SetTextColor")
        end
    end
end
local function pfWrapAll()
    for _, bt in pairs(PD.toolBtns or {}) do pfWrapEl(bt) end
    for _, bt in pairs(PD.subBtns or {}) do pfWrapEl(bt) end
    for _, bt in pairs(PD.navKey or {}) do pfWrapEl(bt) end
    local rows = PD.rows or {}
    for i = 1, #rows do
        local r = rows[i]
        if type(r) == "table" then
            for _, k in ipairs({ "a", "b", "c", "d", "e", "f", "dv", "tagFs" }) do
                pfWrapSetter(r[k], "SetText")
                pfWrapSetter(r[k], "SetTextColor")
            end
            for _, fs in pairs(r.mn or {}) do pfWrapSetter(fs, "SetText") end
        end
    end
end

do
    local raw = PD.Render
    PD.Render = function(...)
        if not PD.PERF then return raw(...) end
        pfWrapAll()
        pfBegin(PF_DEPTH == 0 and pfWhere() or nil)
        local ok, e = pcall(raw, ...)
        pfEnd()
        if not ok then error(e, 0) end
    end
end

do
    local raw = PD.BuildPendRows
    if type(raw) == "function" then
        PD.BuildPendRows = function()
            if not PD.PERF then return raw() end
            local t0 = pfNow()
            local before = #(PD.__pendRows or {})
            local ok, e = pcall(raw)
            local after = #(PD.__pendRows or {})
            local t = PF_TAIL
            if not t then t = { frames = 0, ms = 0, rows = 0 }; PF_TAIL = t end
            t.frames = t.frames + 1
            t.ms = t.ms + (pfNow() - t0)
            if before > after then t.rows = t.rows + (before - after) end
            if not ok then error(e, 0) end
        end
    end
end

pfTime(PD, "PickNav",   "导航")
pfTime(PD, "PickTabs",  "导航")
pfTime(PD, "RowsRecipe",   "数据")
pfTime(PD, "RowsOverview", "数据")
pfTime(PD, "RowsGather",   "数据")
pfTime(PD, "RowsFishing",  "数据")
pfTime(PD, "RowsLeveling", "数据")
pfTime(PD, "RowsAutoShop", "数据")
pfTime(PD, "RowsCamp",     "数据")
pfTime(PD, "RowsLegacy",   "数据")
pfTime(PD, "RowsNotes",    "数据")
pfTime(PD, "RowsSettings", "数据")
pfTime(PD, "PaintLvTiles", "信息卡")
pfTime(PD, "PaintTool",    "工具P")
pfTime(PD, "RecipeTool",   "工具R")
pfTime(PD, "LevelTool",    "工具L")
pfTime(PD, "Layout",      "布局")
pfTime(PD, "PaintRows",   "铺行")
pfTime(PD, "PlaceSettingsToggles", "开关")
pfTime(PD, "RequestRows", "请求")

pfCount(getHui(), "TextW",   "量宽")
pfCount(PD, "TextW",       "量宽调用")
pfCount(PD, "ItemName",    "取名")
do
    local hb = getHostBridge()
    local dg = hb and hb.DG and hb.DG()
    if dg then
        pfCount(dg, "ItemInfo",    "取名(引擎)")
        pfCount(dg, "RequestItem", "完整预热")
    end
end
if type(C_Item) == "table" then
    pfCount(C_Item, "RequestLoadItemDataByID", "发包")
end
pfCount(PD, "Row",         "建行")
pfCount(PD, "BindRow",     "上数据")

pfEntry("Show",       "切专业")
pfEntry("SetTab",     "点页签")
pfEntry("Open",       "打开")
pfEntry("Refresh",    "刷新")
pfEntry("SweepNames", "物品到货重渲")

if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERPROFPERF1 = "/dfprofperf"
    SlashCmdList["DUNGEONSFOREVERPROFPERF"] = function(msg)
        msg = string.lower(tostring(msg or ""))
        msg = msg:gsub("^%s+", ""):gsub("%s+$", "")
        PF_DEPTH, PF_MS, PF_N, PF_TAIL = 0, nil, nil, nil
        if msg == "all" then
            PD.PERF = "all"
            pfOut("已开启：全部打印（含很快的）。/dfprofperf off 关闭。")
            return
        end
        if msg == "off" then
            PD.PERF = false
            pfOut("已关闭。")
            return
        end
        if msg == "rep" then
            if not (PD.built and PD.page) then
                pfOut("先打开专业页（/df zy）再 rep。")
                return
            end
            local save, saveMin = PD.PERF, PD.PERF_MIN
            PD.PERF, PD.PERF_MIN = "all", 0
            for i = 1, 3 do
                pfOut("  ---- 第 " .. i .. " 次 ----")
                PD.Render()
            end
            PD.PERF, PD.PERF_MIN = save, saveMin
            pfOut("rep 完成（第 1 次含建帧，后两次是热路径）。")
            return
        end
        if msg == "scan" then
            if not (PD.built and PD.page) then
                pfOut("先打开专业页（/df zy）再 scan。")
                return
            end
            local save = PD.PERF
            PD.PERF = "scan"
            PF_SCAN = {}
            local n = 0
            local ds = getDS()
            for _, slug in ipairs(PD.navOrder or {}) do
                local r = ds and ds.Recipes and ds.Recipes(slug)
                if r and ((r.recipes and next(r.recipes) ~= nil) or (r.catalogEntries and next(r.catalogEntries) ~= nil)) then
                    PD.Show(slug)
                    PD.SetTab("recipe")
                    n = n + 1
                end
            end
            PD.PERF = save
            local list = PF_SCAN or {}
            table.sort(list, function(a, b) return a[2] > b[2] end)
            pfOut(string.format("扫描完成：%d 个专业 / %d 次渲染，按耗时排序 ——", n, #list))
            for i = 1, math.min(#list, 30) do
                pfOut(string.format("  %2d. %-26s %.1fms", i, list[i][1], list[i][2]))
            end
            return
        end
        if msg == "bench" then
            if not (PD.built and PD.page) then
                pfOut("先打开专业页（/df zy）再 bench。")
                return
            end
            local save = PD.PERF
            PD.PERF = false
            local f = CreateFrame("Button", nil, PD.page)
            f:SetSize(160, 22)
            f:SetPoint("TOPLEFT", PD.page, "TOPLEFT", 0, 0)
            local fsb = f:CreateFontString()
            fsb:SetAllPoints()
            fsb:SetFont((getFont() or "Fonts\\FRIZQT__.TTF"), 12, "OUTLINE")
            f:SetFontString(fsb)
            f:Show()
            local N = 400
            local togg = true
            local function bench(name, fn)
                fn() fn()
                local t0 = pfNow()
                for _ = 1, N do fn() end
                pfOut(string.format("  > %-16s %7.2f us/次", name, (pfNow() - t0) / N * 1000))
            end
            pfOut(string.format("setter 单价（各 %d 次；这是实机真实引擎调用）：", N))
            bench("SetText 中文", function() fsb:SetText("全部 511 条配方") end)
            bench("SetText 空串", function() fsb:SetText("") end)
            bench("SetTextColor", function() fsb:SetTextColor(1, 0.82, 0) end)
            bench("SetShown 切换", function() togg = not togg; f:SetShown(togg) end)
            bench("Clear+SetPoint", function()
                f:ClearAllPoints()
                f:SetPoint("TOPLEFT", PD.page, "TOPLEFT", 0, 0)
            end)
            bench("SetSize", function() f:SetSize(160, 22) end)
            bench("Show", function() f:Show() end)
            bench("Hide", function() f:Hide() end)
            f:Hide()
            PD.PERF = save
            pfOut("bench 完成 —— 把上面这组单价发我，配合「细分 / setter 调用」两行即可定位下一刀。")
            return
        end
        if PD.PERF then
            PD.PERF = false
            pfOut("已关闭。")
        else
            PD.PERF = true
            pfOut(string.format("已开启：只打慢过 %dms 的。点几下配方页即可；"
                                .. "/dfprofperf all 连快的也打，scan 挨个专业跑一遍。",
                                PD.PERF_MIN or 6))
        end
    end
end

function PD.AuditRows(all)
    if not (PD.built and PD.page) then
        pfOut("先打开专业页（/df zy）再 /dfprofrows。")
        return
    end
    local buf = {}
    local function out(s) buf[#buf + 1] = s; pfOut(s) end
    local function sink(s) buf[#buf + 1] = s end
    local specN = #(PD.specs or {})
    local idxOf, idxs = {}, {}
    local nPool, nShown = 0, 0
    for i, rr in pairs(PD.rows or {}) do
        idxOf[rr] = i
        idxs[#idxs + 1] = i
        nPool = nPool + 1
        if rr.IsShown and rr:IsShown() then nShown = nShown + 1 end
    end
    table.sort(idxs)
    out(string.format("页面 cur=%s tab=%s 子页=%s 设置页=%s",
                        tostring(PD.cur), tostring(PD.tab),
                        tostring(PD.autoPage), tostring(PD.setOpen)))
    out(string.format("行池 %d 帧 / 显示中 %d / 本页 spec %d",
                        nPool, nShown, specN))
    local nSec, nSecG = 0, 0
    if PD.secCards then
        for _, c in ipairs(PD.secCards) do if c.IsShown and c:IsShown() then nSec = nSec + 1 end end
    end
    if PD.secGoldCards then
        for _, c in ipairs(PD.secGoldCards) do if c.IsShown and c:IsShown() then nSecG = nSecG + 1 end end
    end
    out(string.format("段落卡 可见 %d / 金卡 可见 %d", nSec, nSecG))
    local known = {}
    if PD.secCards then for _, c in ipairs(PD.secCards) do known[c] = true end end
    if PD.secGoldCards then for _, c in ipairs(PD.secGoldCards) do known[c] = true end end
    if PD.setToggles then for _, c in ipairs(PD.setToggles) do known[c] = true end end
    if PD.setHelps then for _, c in ipairs(PD.setHelps) do known[c] = true end end
    if PD.setResetBtn then known[PD.setResetBtn] = true end

    local function texts(r)
        local t = {}
        for _, k in ipairs({ "e", "a", "b", "c", "d", "f", "dv" }) do
            local fs = r[k]
            if fs and fs.GetText then
                local ok, v = pcall(fs.GetText, fs)
                if ok and v and v ~= "" then
                    t[#t + 1] = k .. "=" .. tostring(v)
                end
            end
        end
        return table.concat(t, " | ")
    end
    local function shown(f)
        return (f and f.IsShown and f:IsShown()) and true or false
    end
    local function shape(r)
        local nblk = 0
        for j = 1, #(r.blk or {}) do
            local b = r.blk[j]
            if b.ic and shown(b.ic) then nblk = nblk + 1 end
        end
        local nmn, nmz = 0, 0
        for j, mfs in pairs(r.mn or {}) do if shown(mfs) then nmn = nmn + 1 end end
        for j = 1, #(r.mz or {}) do if shown(r.mz[j]) then nmz = nmz + 1 end end
        return string.format("材料块=%d 分段字串=%d 分段热区=%d %s",
                             nblk, nmn, nmz, shown(r.dv) and "商人半段○" or "商人半段-")
    end

    local bad = 0
    for _, i in ipairs(idxs) do
        local r = PD.rows[i]
        if shown(r) and not (PD.specs and PD.specs[i]) then
            bad = bad + 1
            out(string.format("  [越界行] idx=%d (%s) %s", i, shape(r), texts(r)))
        end
    end

    local function isRowLike(f)
        return (f.a or f.mn or f.blk) and true or false
    end
    local nOrphan = 0
    local function scan(f, where)
        if not (f and type(f.GetChildren) == "function") then return end
        local ok, kids = pcall(function() return { f:GetChildren() } end)
        if not ok or type(kids) ~= "table" then return end
        for _, ch in ipairs(kids) do
            if ch ~= f and type(ch) == "table" and shown(ch)
               and isRowLike(ch) and not idxOf[ch] and not known[ch] then
                nOrphan = nOrphan + 1
                out(string.format("  [孤儿帧] %s @%s %sx%s %s", tostring(where),
                                    tostring(rawget(ch, "__name")),
                                    tostring(ch.GetWidth and ch:GetWidth()),
                                    tostring(ch.GetHeight and ch:GetHeight()),
                                    texts(ch)))
            end
        end
    end
    scan(PD.child, "child")
    scan(PD.page, "page")

    local nMisc = 0
    local function geom(f)
        local l, b = -1, -1
        pcall(function() l = math.floor((f:GetLeft() or 0) + 0.5) end)
        pcall(function() b = math.floor((f:GetBottom() or 0) + 0.5) end)
        return l, b
    end
    local function scanMisc(f, where)
        if not (f and type(f.GetChildren) == "function") then return end
        local ok, kids = pcall(function() return { f:GetChildren() } end)
        if not ok or type(kids) ~= "table" then return end
        for _, ch in ipairs(kids) do
            if ch ~= f and type(ch) == "table" and shown(ch)
               and not idxOf[ch] and not known[ch] then
                nMisc = nMisc + 1
                if nMisc <= 20 then
                    local l, b = geom(ch)
                    out(string.format("  [杂帧] %s @%s x=%d y=%d %s %s",
                                        tostring(where),
                                        tostring(rawget(ch, "__name")),
                                        l, b, shape(ch), texts(ch)))
                end
            end
        end
    end
    scanMisc(PD.child, "child")

    if all then
        for _, i in ipairs(idxs) do
            local r = PD.rows[i]
            local sp = PD.specs and PD.specs[i]
            if shown(r) then
                local stxt = ""
                if sp then
                    stxt = tostring(sp.text or sp.sub or "")
                    if PD.GlyphLen(stxt) > 18 then stxt = PD.GlyphPrefix(stxt, 18) .. "…" end
                end
                local l = geom(r)
                sink(string.format("  行 idx=%d kind=%s spec[%s] x=%d %s || %s", i,
                                   tostring(sp and sp.kind), stxt, l,
                                   shape(r), texts(r)))
            end
        end
    end
    out(string.format("结论：越界行 %d / 孤儿帧 %d / 杂帧 %d -> %s", bad, nOrphan, nMisc,
                      (bad + nOrphan + nMisc == 0) and "干净" or "★ 有残留，见上面几行"))
    out("全量已存档（profAudit），/reload 后游戏外直接读文件，无需复制。")
    do
        ProfDB().profAudit = {
            t = date("%Y-%m-%d %H:%M:%S"),
            page = tostring(PD.cur) .. "/" .. tostring(PD.tab) .. "/" .. tostring(PD.autoPage),
            n = #buf,
            lines = buf,
        }
    end
end

function PD.CensusText()
    if not (PD.built and PD.page) then
        pfOut("先打开专业页再普查。")
        return
    end
    local buf = {}
    local function sink(s) buf[#buf + 1] = s end
    local idxOf = {}
    for i, rr in pairs(PD.rows or {}) do idxOf[rr] = i end
    local n = 0
    local function coords(f)
        local l, b = -1, -1
        pcall(function() l = math.floor((f:GetLeft() or 0) + 0.5) end)
        pcall(function() b = math.floor((f:GetBottom() or 0) + 0.5) end)
        return l, b
    end
    local function fieldOf(r, fs)
        if fs == r.f then return "f" end
        if fs == r.dv then return "dv" end
        for _, k in ipairs({ "a", "b", "c", "d", "e" }) do
            if fs == r[k] then return k end
        end
        if fs == r.tagFs then return "tag" end
        for j, mfs in pairs(r.mn or {}) do
            if fs == mfs then return "mn[" .. j .. "]" end
        end
        for j = 1, #(r.blk or {}) do
            local b = r.blk[j]
            if fs == b.nm then return "blk[" .. j .. "].nm" end
            if fs == b.ct then return "blk[" .. j .. "].ct" end
        end
        return "?"
    end
    local function auditRow(r, idx)
        local rs = "行#" .. idx .. "(" .. (r.IsShown and r:IsShown() and "显示" or "自身隐藏") .. ")"
        local ok, regions = pcall(function() return { r:GetRegions() } end)
        if not (ok and type(regions) == "table") then return end
        for _, fs in ipairs(regions) do
            if type(fs) == "table" and fs.GetText and fs.IsVisible and fs:IsVisible() then
                local ok2, t = pcall(fs.GetText, fs)
                if ok2 and t and t ~= "" then
                    n = n + 1
                    if n <= 4000 then
                        local l, b = coords(fs)
                        sink(string.format("  [字串] %s.%s x=%d y=%d %s", rs,
                                           fieldOf(r, fs), l, b,
                                           (tostring(t):gsub("|", "¦"))))
                    end
                end
            end
        end
    end
    local function walk(f, path, depth)
        if depth > 8 then return end
        local ok, regions = pcall(function() return { f:GetRegions() } end)
        if ok and type(regions) == "table" then
            for _, r in ipairs(regions) do
                if type(r) == "table" and r.GetText and r.IsVisible and r:IsVisible() then
                    local ok2, t = pcall(r.GetText, r)
                    if ok2 and t and t ~= "" then
                        n = n + 1
                        if n <= 4000 then
                            local l, b = coords(r)
                            sink(string.format("  [字串] %s x=%d y=%d %s", path, l, b,
                                               (tostring(t):gsub("|", "¦"))))
                        end
                    end
                end
            end
        end
        local okk, kids = pcall(function() return { f:GetChildren() } end)
        if okk and type(kids) == "table" then
            for _, ch in ipairs(kids) do
                if type(ch) == "table" and ch.IsVisible and ch:IsVisible() then
                    if idxOf[ch] then
                        auditRow(ch, idxOf[ch])
                    else
                        walk(ch, path .. ">" .. tostring(rawget(ch, "__name") or "?"), depth + 1)
                    end
                end
            end
        end
    end
    walk(PD.page, "page", 0)
    sink(string.format("普查：实际可见的非空字串 %d 条", n))
    do
        ProfDB().profAudit = {
            t = date("%Y-%m-%d %H:%M:%S"),
            page = tostring(PD.cur) .. "/" .. tostring(PD.tab) .. "/" .. tostring(PD.autoPage),
            n = #buf,
            lines = buf,
        }
    end
    pfOut(string.format("全文本普查完成：%d 条可见字串，已存档（/reload 后游戏外读）。", n))
end

if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERPROFROWS1 = "/dfprofrows"
    SlashCmdList["DUNGEONSFOREVERPROFROWS"] = function(msg)
        local m = string.lower(tostring(msg or "")):gsub("^%s+", ""):gsub("%s+$", "")
        if m == "hide" then
            if PD.page and PD.page.Hide then
                PD.page:Hide()
                pfOut("专业面板已整体隐藏（画面别动）。残留还在 -> 不在面板里；"
                      .. "跟着消失 -> 在面板里。/dfprofrows show 恢复。")
            end
            return
        end
        if m == "show" then
            if PD.page and PD.page.Show then
                PD.page:Show()
                pfOut("专业面板已恢复。")
            end
            return
        end
        if m == "text" then
            PD.CensusText()
            return
        end
        PD.AuditRows(m == "all")
    end
end
end
initPerf()
end

do
local function HookRoutePlans()
if not PD.writSkillWatch and type(CreateFrame) == "function" then
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("SKILL_LINES_CHANGED")
    frame:SetScript("OnEvent", function()
        if PD.built and PD.tab == "writ" and PD.Setting("writOwnProfessionsOnly") and pageVisible(PD.page) then PD.RequestRender() end
    end)
    PD.writSkillWatch = frame
end
PD.__onBridgeChanged = function(_, reason)
    if (reason=="supply" or reason=="scan-status") and PD.built and pageVisible(PD.page) then PD.RequestRender() end
end
local bridge = getBridge()
if bridge and bridge.OnChanged and PD.__hookedBridge ~= bridge then
    PD.__hookedBridge = bridge
    bridge.OnChanged(function(...) if PD.__onBridgeChanged then PD.__onBridgeChanged(...) end end)
end
PD.__onPlanChanged = function(slug, plan)
    PD.craftAll = nil
    PD.craftAllFull = nil
    if type(slug) == "table" then plan = slug; slug = plan.slug end
    if slug == PD.cur and plan and (not plan.slug or plan.slug == slug) then
        local xp = getExec()
        local frozen=xp and xp.GetPlan and xp.GetPlan(slug) or nil
        if frozen and frozen.slug and frozen.slug~=slug then frozen=nil end
        PD.autoSnapshot = frozen or plan
        PD.autoSnapshotSlug = slug
    end
    PD.UpdateCalculationNotice()
    local visible = PD.built and pageVisible(PD.page)
    if visible and (slug == nil or slug == PD.cur) then
        PD.RequestRender()
    end
end
PD.__onPlanProgress = function(slug)
    if slug==PD.cur and PD.built and pageVisible(PD.page) then
        PD.UpdateCalculationNotice()
        local text = PD.SolverText()
        PD.PaintToolProgress(text, PD.solverFrac)
    end
end
PD.__onPricesChanged = function()
    local pf = getFollow()
    if pf and pf.InvalidateRoute then pcall(pf.InvalidateRoute) end
    if PD.autoSnapshotSlug == PD.cur and type(PD.autoSnapshot) == "table" and PD.autoSnapshot.mode ~= "fixed" then
        PD.autoSnapshot.stale = true
        PD.autoSnapshot.staleReason = "prices"
    end
    if PD.built and pageVisible(PD.page) then
        PD.RequestRender()
    end
end
local ra = getRA()
local planState = ra and ra._planState or ra
if ra and ra.OnPlanChanged and PD.__hookedPlanState ~= planState then
    PD.__hookedPlanState = planState
    ra.OnPlanChanged(function(...) if PD.__onPlanChanged then PD.__onPlanChanged(...) end end)
    if ra.OnProgress then
        ra.OnProgress(function(...) if PD.__onPlanProgress then PD.__onPlanProgress(...) end end)
    end
end
if ra and ra.OnPricesChanged and PD.__hookedPricesRA ~= ra then
    PD.__hookedPricesRA = ra
    ra.OnPricesChanged(function(...) if PD.__onPricesChanged then PD.__onPricesChanged(...) end end)
end
end
do
    local hb = getHostBridge()
    if PD.built then
        HookRoutePlans()
    elseif hb and type(hb.OnInit) == "function" then
        hb.OnInit(HookRoutePlans)
    else
        HookRoutePlans()
    end
end
end

function PD.CrateOf(id)
    local ex = getEX()
    return ex and ex.CrateOf and ex.CrateOf(id) or nil
end

function PD.WritOf(id)
    local ex = getEX()
    return ex and ex.WritOf and ex.WritOf(id) or nil
end

function PD.CrateTipLines(id)
    local tt = getTT()
    return tt and tt.CrateTipLines and tt.CrateTipLines(id) or nil
end

function PD.WritTipLines(id)
    local tt = getTT()
    return tt and tt.WritTipLines and tt.WritTipLines(id) or nil
end

function PD.WrapRenderForProfile(wrapper)
    if type(wrapper) ~= "function" or type(PD.Render) ~= "function" then return nil end
    local orig = PD.Render
    PD.Render = function(...)
        return wrapper(orig, ...)
    end
    return function()
        if PD.Render ~= orig then
            PD.Render = orig
        end
    end
end

do
    local apiMod = getAPI()
    if apiMod and apiMod.RegisterDelegate then
        apiMod.RegisterDelegate("ui", {
            Build = PD.Build,
            Open = PD.Open,
            Refresh = PD.Refresh,
            Show = PD.Show,
            OnItemData = PD.OnItemData,
            Fit = PD.Fit,
            TextW = PD.TextW,
            HoverRow = function() return PD.hoverRow end,
            WrapRenderForProfile = PD.WrapRenderForProfile,
            ProfLearned = PD.ProfLearned,
            PatternIndex = PD.PatternIndex,
            ResetItemNameMemo = PD.ResetItemNameMemo,
            ItemName = PD.ItemName,
            ProductCraftTitle = PD.ProductCraftTitle,
            ProfKnows = PD.ProfKnows,
            PatternTipLines = PD.PatternTipLines,
            ProductTipLines = PD.ProductTipLines,
            CrateOf = PD.CrateOf,
            WritOf = PD.WritOf,
            WritTurnInOf = PD.WritTurnInOf,
            WritZoneOf = PD.WritZoneOf,
            WritNeedOf = PD.WritNeedOf,
            CrateTipLines = PD.CrateTipLines,
            WritTipLines = PD.WritTipLines,
            CrateNeedLines = PD.CrateNeedLines,
            WritNeedLines = PD.WritNeedLines,
        })
    end
end
