local _, ns = ...
if type(ns) ~= "table" then ns = _G.DF_NS or {} end
local gns = _G.DF_NS

local PD = ns.ProfModule or (type(gns) == "table" and gns.ProfModule) or nil
if type(PD) ~= "table" then return end

local IO = PD.FavIO or {}
PD.FavIO = IO

local PREFIX = "WKFAV1"
local POPUP_EXPORT = "DungeonsForeverProf_FavExport"
local POPUP_IMPORT = "DungeonsForeverProf_FavImport"
local pendingText = ""

local function tr(k)
    local src = ns.L
    if type(src) == "table" then
        local v = src[k]
        if type(v) == "string" and v ~= "" then return v end
    end
    return k
end

local function Say(msg)
    local frame = _G.DEFAULT_CHAT_FRAME
    if type(frame) == "table" and type(frame.AddMessage) == "function" then
        frame:AddMessage((_G.DF_NS.VisualComp.Code("ffd100")) .. tostring(msg) .. "|r")
    end
end

local function skinPopup(self)
    local b = ns.ProfHostBridge or (type(gns) == "table" and gns.ProfHostBridge)
    if b and type(b.SkinPopupFont) == "function" then
        pcall(b.SkinPopupFont, self)
    end
end

local function bucketOf(slug)
    local db = _G.DungeonsForeverProfDB
    if type(db) ~= "table" then return nil, nil end
    local prof = db.prof
    if type(prof) ~= "table" then return nil, nil end
    if type(prof.recipeFav) ~= "table" then prof.recipeFav = {} end
    if type(slug) ~= "string" or slug == "" or slug == "__index" then return prof, nil end
    local bucket = prof.recipeFav[slug]
    if type(bucket) ~= "table" then bucket = {}; prof.recipeFav[slug] = bucket end
    return prof, bucket
end

local function sortedKeys(bucket)
    local out = {}
    if type(bucket) == "table" then
        for k, v in pairs(bucket) do
            if v and type(k) == "string" and k ~= "" then out[#out + 1] = k end
        end
    end
    table.sort(out)
    return out
end

function IO.ExportString(slug)
    slug = slug or PD.cur
    if type(slug) ~= "string" or slug == "" or slug == "__index" then return nil, "noslug" end
    local _, bucket = bucketOf(slug)
    local keys = sortedKeys(bucket)
    if #keys == 0 then return nil, "empty", slug end
    return PREFIX .. "." .. slug .. "." .. table.concat(keys, ","), "ok", slug, #keys
end

local function validKey(k)
    if type(k) ~= "string" or k == "" then return false end
    if not k:match("^[ise]") then return false end
    if #k > 64 then return false end
    if k:find("^[%w_]+$") == nil then return false end
    return true
end

function IO.Parse(str)
    if type(str) ~= "string" then return nil, "notstring" end
    str = str:gsub("%s+", "")
    if str == "" then return nil, "empty" end
    local head, rest = str:match("^([%w]+)%.(.*)$")
    if not head or head ~= PREFIX then return nil, "badprefix" end
    local slug, body = rest:match("^([%w_%-]+)%.(.*)$")
    if not slug or slug == "" then return nil, "badslug" end
    local seen, list = {}, {}
    for piece in body:gmatch("[^,]+") do
        if validKey(piece) then
            if not seen[piece] then seen[piece] = true; list[#list + 1] = piece end
        end
    end
    if #list == 0 then return nil, "nokeys" end
    return { slug = slug, keys = list }, "ok"
end

function IO.ImportString(str)
    local parsed, err = IO.Parse(str)
    if not parsed then return nil, err end
    local _, bucket = bucketOf(parsed.slug)
    if not bucket then return nil, "nodb" end
    local added, total = 0, #parsed.keys
    for i = 1, #parsed.keys do
        local k = parsed.keys[i]
        if not bucket[k] then added = added + 1 end
        bucket[k] = true
    end
    if type(PD.RequestRender) == "function" then
        pcall(PD.RequestRender, true)
    end
    return added, "ok", parsed.slug, total
end

function IO.ShowCopy(text, hint)
    pendingText = text or ""
    local dialogs = _G.StaticPopupDialogs
    local showFn = _G.StaticPopup_Show
    if type(dialogs) ~= "table" or type(showFn) ~= "function" then
        Say(text)
        return false
    end
    if not dialogs[POPUP_EXPORT] then
        dialogs[POPUP_EXPORT] = {
            text = tr("导出收藏：按 Ctrl+C 复制"),
            button1 = tr("关闭"),
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
            hasEditBox = true,
            editBoxWidth = 340,
            OnShow = function(self)
                local name = self.GetName and self:GetName() or ""
                local label = self.Text or (name ~= "" and _G[name .. "Text"])
                if hint and label and label.SetText then label:SetText(hint) end
                local edit = self.EditBox or self.editBox
                if edit then edit:SetText(pendingText); edit:HighlightText(); edit:SetFocus() end
                skinPopup(self)
            end,
            EditBoxOnEnterPressed = function(self)
                local p = self:GetParent(); if p and p.Hide then p:Hide() end
            end,
            EditBoxOnEscapePressed = function(self)
                local p = self:GetParent(); if p and p.Hide then p:Hide() end
            end,
        }
    end
    showFn(POPUP_EXPORT)
    return true
end

function IO.Export()
    local str, err, _, n = IO.ExportString(PD.cur)
    if not str then
        if err == "empty" then
            Say(tr("当前专业还没有收藏的配方，无可导出。"))
        else
            Say(tr("导出失败：请先进入某个专业的配方页。"))
        end
        return false
    end
    IO.ShowCopy(str, tr("导出收藏：按 Ctrl+C 复制（%d 条）"):format(n))
    return true
end

local function doPasteImport(self)
    local edit = self.EditBox or self.editBox
    local text = edit and edit:GetText() or ""
    local added, err, _, total = IO.ImportString(text)
    if not added then
        local why = err == "nokeys" and tr("文本里没有可识别的配方")
            or err == "badprefix" and tr("不是本插件的收藏文本（缺少前缀）")
            or err == "empty" and tr("文本为空")
            or tostring(err)
        Say(tr("导入失败：") .. why)
        return
    end
    Say(tr("已导入收藏：%d 条（共 %d 条）"):format(added, total))
end

function IO.Import()
    local dialogs = _G.StaticPopupDialogs
    local showFn = _G.StaticPopup_Show
    if type(dialogs) ~= "table" or type(showFn) ~= "function" then
        Say(tr("当前客户端不支持导入弹窗。"))
        return false
    end
    if not dialogs[POPUP_IMPORT] then
        dialogs[POPUP_IMPORT] = {
            text = tr("粘贴收藏文本后点导入"),
            button1 = tr("导入"),
            button2 = tr("取消"),
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
            hasEditBox = true,
            editBoxWidth = 340,
            OnShow = function(self)
                local edit = self.EditBox or self.editBox
                if edit then edit:SetText(""); edit:SetFocus() end
                skinPopup(self)
            end,
            OnAccept = function(self)
                doPasteImport(self)
                local p = self; if p and p.Hide then p:Hide() end
            end,
            EditBoxOnEnterPressed = function(self)
                local parent = self:GetParent()
                if parent and parent.OnAccept then parent:OnAccept() end
                if parent and parent.Hide then parent:Hide() end
            end,
            EditBoxOnEscapePressed = function(self)
                local parent = self:GetParent()
                if parent and parent.Hide then parent:Hide() end
            end,
        }
    end
    showFn(POPUP_IMPORT)
    return true
end
