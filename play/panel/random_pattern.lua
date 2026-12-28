--- 譜面オプションとランダム適用後のキー配置

local main_state = require("main_state")
local consts = require("play/consts")
local geometry = require("play/geometry").build()
local property = require("play/properties")
local ui_font = property.ui_font()
local player_side = property.player_side()

local panel_x = geometry.option_panel_x
local panel_top = geometry.option_panel_y + geometry.option_panel_h
local panel_w = geometry.option_panel_w
local key_values = {
    consts.VALUE.VALUE_RANDOM_1P_KEY1,
    consts.VALUE.VALUE_RANDOM_1P_KEY2,
    consts.VALUE.VALUE_RANDOM_1P_KEY3,
    consts.VALUE.VALUE_RANDOM_1P_KEY4,
    consts.VALUE.VALUE_RANDOM_1P_KEY5,
    consts.VALUE.VALUE_RANDOM_1P_KEY6,
    consts.VALUE.VALUE_RANDOM_1P_KEY7,
}
local option_names = {
    [0] = "OFF",
    [1] = "MIRROR",
    [2] = "RANDOM",
    [3] = "R-RANDOM",
    [4] = "S-RANDOM",
    [5] = "SPIRAL",
    [6] = "H-RANDOM",
    [7] = "ALL-SCR",
    [8] = "RANDOM+",
    [9] = "S-RANDOM+",
}

local function option()
    return main_state.event_index(consts.BUTTONS.BUTTON_RANDOM_1P)
end

local function option_name()
    local value = option()
    return option_names[value] or ("UNKNOWN (" .. tostring(value) .. ")")
end

local function is_random()
    return option() == 2
end

local function assigned_lane(value)
    if value == 8 then
        return "S"
    end
    return tostring(value)
end

local function pattern()
    local lanes = {}
    for key, value in ipairs(key_values) do
        local lane = main_state.event_index(value)
        if lane < 1 or lane > 8 then
            return "--"
        end
        lanes[key] = assigned_lane(lane)
    end

    local scratch = main_state.event_index(consts.VALUE.VALUE_RANDOM_1P_SCRATCH)
    if scratch >= 1 and scratch <= 8 then
        if player_side.SCRATCH == "LEFT" then
            table.insert(lanes, 1, assigned_lane(scratch))
        else
            table.insert(lanes, assigned_lane(scratch))
        end
    end
    return table.concat(lanes, " ")
end

local skin = {
    text = {
        { id = "random_pattern_title", font = ui_font.id, size = 16, constantText = "OPTION", align = 0 },
        { id = "random_pattern_option", font = ui_font.id, size = 20, value = option_name, align = 0 },
        { id = "random_pattern_value", font = ui_font.id, size = 22, value = pattern, align = 0 },
    },
    destination = {
        {
            id = consts.RESOURCE_IDS.WHITE,
            dst = { { x = panel_x, y = geometry.option_panel_y, w = panel_w, h = geometry.option_panel_h, r = 50, g = 50, b = 50, a = 128 } },
        },
        {
            id = "random_pattern_title",
            dst = { { x = panel_x + 12, y = panel_top - 21, w = panel_w - 24, h = 18 } },
        },
        {
            id = "random_pattern_option",
            dst = { { x = panel_x + 12, y = panel_top - 48, w = panel_w - 24, h = 23 } },
        },
        {
            id = "random_pattern_value",
            draw = is_random,
            dst = { { x = panel_x + 12, y = panel_top - 76, w = panel_w - 24, h = 25 } },
        },
    },
}

return skin
