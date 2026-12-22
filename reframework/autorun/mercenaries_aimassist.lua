--[[
    RE4R Mercenaries Aim Assist — runtime forced enable (v2)
    RE4R 佣兵模式辅助瞄准 —— 运行时强制启用 (v2)
    =================================================
    EN: Do not change whether the game agrees — change the answer it reads.
    ZH: 不改游戏"同不同意"，直接改它读到的答案。

      1) hook PlayerBaseContext.get_IsEnableAimAssist() -> true
      2) hook PlayerBaseContext.get_AimAssistType()     -> LEVEL
      3) sync OptionID 68 to LEVEL so the menu shows the same value
         顺手把 OptionID 68 的选项值写成 LEVEL，菜单显示一致

    EN: Do not guess type names: take the runtime player object, use its own
        type_definition to find the methods, and hook those. Fall back to
        name lookup only if that fails.
    ZH: 类型不靠猜名字：先拿运行时玩家对象，用它自己的 type_definition
        取方法再 hook；拿不到才回退到按名字查。

    Install / 安装: <game dir>\reframework\autorun\mercenaries_aimassist.lua
    Log / 日志:     <game dir>\reframework\data\aimassist_live.txt
    Disable / 关闭: ENABLE = false, or delete the file / 或删文件
]]

local ENABLE  = true
local LEVEL   = 2          -- 1 = Low, 2 = High / 1 = 低, 2 = 高
local LOG     = "aimassist_live.txt"
local RETRY   = 30         -- retry every 30 frames / 每 30 帧试一次

local hooked_enable, hooked_type = false, false
local opt_writes, frame, lineNo  = 0, 0, 0
local lastSig = ""
local dumpedTypes = false

local function append(s)
    local f = io.open(LOG, "a+")
    if f == nil then return end
    f:write(os.date("[%H:%M:%S] ") .. s .. "\n")
    f:close()
end

local function log(s)
    pcall(print, "[MCAimAssist] " .. tostring(s))
    pcall(append, tostring(s))
end

-- ============ get player object / 拿玩家对象 ============
local function player_ctx()
    local cm
    pcall(function() cm = sdk.get_managed_singleton("chainsaw.CharacterManager") end)
    if cm == nil then return nil end
    local pc
    pcall(function() pc = cm:call("getPlayerContextRef") end)
    return pc
end

-- ============ type definitions / 取 type definition ============
local function ctx_type_defs(pc)
    local out = {}
    if pc ~= nil then
        local td
        pcall(function() td = pc:get_type_definition() end)
        if td ~= nil then out[#out+1] = { td = td, label = "runtime" } end
    end
    for _, n in ipairs({ "chainsaw.PlayerBaseContext", "PlayerBaseContext", "app.PlayerBaseContext" }) do
        local td
        pcall(function() td = sdk.find_type_definition(n) end)
        if td ~= nil then out[#out+1] = { td = td, label = "byname:" .. n } end
    end
    return out
end

-- ============ dump aim-related method names once for troubleshooting / 一次性把方法面板写日志，便于排错 ============
local function dump_methods(td, label)
    if dumpedTypes then return end
    dumpedTypes = true
    local ms
    pcall(function() ms = td:get_methods() end)
    if ms == nil then return end
    for i = 1, #ms do
        local n
        pcall(function() n = ms[i]:get_name() end)
        if n ~= nil and (string.find(n, "Aim") or string.find(n, "aim")) then
            log("  method[" .. label .. "] " .. n)
        end
    end
end

-- ============ hook ============
local function try_hook_enable()
    if hooked_enable then return end
    for _, t in ipairs(ctx_type_defs(player_ctx())) do
        local m
        pcall(function() m = t.td:get_method("get_IsEnableAimAssist") end)
        if m ~= nil then
            local ok = pcall(function()
                sdk.hook(m, nil, function(retval)
                    return sdk.to_ptr(true)  -- bool: same pattern as no_item_popup.lua / bool：本机 no_item_popup 同写法
                end)
            end)
            if ok then
                hooked_enable = true
                log("HOOK OK: " .. t.label .. ".get_IsEnableAimAssist -> true")
                return
            end
        end
        dump_methods(t.td, t.label)
    end
end

local function try_hook_type()
    if hooked_type then return end
    for _, t in ipairs(ctx_type_defs(player_ctx())) do
        local m
        pcall(function() m = t.td:get_method("get_AimAssistType") end)
        if m ~= nil then
            local ok = pcall(function()
                sdk.hook(m, nil, function(retval)
                    return sdk.to_ptr(LEVEL)
                end)
            end)
            if ok then
                hooked_type = true
                log("HOOK OK: " .. t.label .. ".get_AimAssistType -> " .. LEVEL)
                return
            end
        end
    end
end

-- ============ sync option value / 选项值同步 ============
local function items_of()
    local om = sdk.get_managed_singleton("chainsaw.OptionManager")
    if om == nil then return nil end
    local pod
    pcall(function() pod = om.PlayerOptionSettingDatas end)
    if pod == nil then pcall(function() pod = om:get_field("<PlayerOptionSettingDatas>k__BackingField") end) end
    if pod == nil then return nil end
    local cur
    pcall(function() cur = pod["<CurrentOptionSettingDatas>k__BackingField"] end)
    if cur == nil then pcall(function() cur = pod:get_field("<CurrentOptionSettingDatas>k__BackingField") end) end
    if cur == nil then return nil end
    local items
    pcall(function() items = cur._items end)
    if items == nil then pcall(function() items = cur:get_field("_items") end) end
    return items
end

local function sync_option()
    local items = items_of()
    if items == nil then return end
    for i = 1, #items do
        local e = items[i]
        if e ~= nil then
            local oid
            pcall(function() oid = e._OptionID end)
            if oid == nil then pcall(function() oid = e:get_field("_OptionID") end) end
            if oid == 68 then
                local v
                pcall(function() v = e._OptionValue end)
                if v == nil then pcall(function() v = e:get_field("_OptionValue") end) end
                if v ~= LEVEL then
                    pcall(function() e._OptionValue = LEVEL end)
                    pcall(function() e:set_field("_OptionValue", LEVEL) end)
                    opt_writes = opt_writes + 1
                end
                local sig = string.format("opt68=%s writes=%d", tostring(v), opt_writes)
                if sig ~= lastSig then lastSig = sig; log(sig) end
                return
            end
        end
    end
end

if not ENABLE then return end
pcall(append, "=== mercenaries_aimassist v2 loaded (LEVEL=" .. LEVEL .. ") ===")

re.on_frame(function()
    frame = frame + 1
    if frame % RETRY ~= 0 then return end
    pcall(try_hook_enable)
    pcall(try_hook_type)
    pcall(sync_option)
end)

re.on_draw_ui(function()
    if imgui.tree_node("Mercenaries Aim Assist") then
        imgui.text("enable hook: " .. tostring(hooked_enable))
        imgui.text("type hook:   " .. tostring(hooked_type))
        imgui.text("opt writes:  " .. tostring(opt_writes))
        imgui.text("last: " .. tostring(lastSig))
        imgui.tree_pop()
    end
end)
