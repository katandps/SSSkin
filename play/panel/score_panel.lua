--- スコア関連情報表示

local nirmala_ui_bold = require("common/digits/nirmala_ui_bold")
local append_all = require("utils/append_all")
local load = require("utils/load")
local NUMBERS = require("play/consts").NUMBERS
local VALUES = require("play/consts").VALUES
local RESOURCE_IDS = require("play/consts").RESOURCE_IDS
local property = require("play/properties")
local main_state = require("main_state")
local ui_font = property.ui_font()

local unavailable = -2147483648

local function projected_score()
    local best = main_state.number(NUMBERS.NUMBER_HIGHSCORE)
    local diff = main_state.number(NUMBERS.NUMBER_DIFF_HIGHSCORE)
    if best == unavailable or diff == unavailable then
        return unavailable
    end
    return best + diff
end

local function projected_rate()
    local score = projected_score()
    local max_score = main_state.number(NUMBERS.NUMBER_MAXSCORE)
    if score == unavailable or max_score <= 0 then
        return unavailable
    end
    return math.floor(score * 10000 / max_score)
end

local geometry = require("play/geometry").build()
local panel_x = geometry.score_panel_x
local panel_y = geometry.score_panel_y
local panel_w = geometry.score_panel_w
local panel_h = geometry.score_panel_h
local value_right = panel_x + panel_w - 12
local skin = { value = {}, image = {}, text = {}, destination = {} }
load(skin, nirmala_ui_bold.skin, "score_panel_font")

append_all(skin.value, {
    nirmala_ui_bold.yellow({
        id = "score_panel_current_score",
        digit = 5,
        ref = NUMBERS.NUMBER_SCORE
    }),
    nirmala_ui_bold.yellow({
        id = "score_panel_current_rate_integer",
        digit = 3,
        ref = NUMBERS.NUMBER_SCORE_RATE
    }),
    nirmala_ui_bold.yellow({
        id = "score_panel_current_rate_decimal",
        digit = 2,
        zeropadding = VALUES.zeropadding.ZEROPADDING,
        ref = NUMBERS.NUMBER_SCORE_RATE_AFTERDOT
    }),
    nirmala_ui_bold.yellow({
        id = "score_panel_projected_score",
        digit = 5,
        value = projected_score
    }),
    nirmala_ui_bold.yellow({
        id = "score_panel_projected_rate_integer",
        digit = 3,
        value = function()
            local rate = projected_rate()
            return rate == unavailable and unavailable or math.floor(rate / 100)
        end
    }),
    nirmala_ui_bold.yellow({
        id = "score_panel_projected_rate_decimal",
        digit = 2,
        zeropadding = VALUES.zeropadding.ZEROPADDING,
        value = function()
            local rate = projected_rate()
            return rate == unavailable and unavailable or rate % 100
        end
    }),
    nirmala_ui_bold.white({
        id = "score_panel_best_score",
        digit = 5,
        ref = NUMBERS.NUMBER_HIGHSCORE
    }),
    nirmala_ui_bold.white_integer({
        id = "score_panel_best_diff",
        digit = 5,
        ref = NUMBERS.NUMBER_DIFF_HIGHSCORE
    }),
    nirmala_ui_bold.white({
        id = "score_panel_target_score",
        digit = 5,
        ref = NUMBERS.NUMBER_TARGET_SCORE
    }),
    nirmala_ui_bold.white_integer({
        id = "score_panel_target_diff",
        digit = 5,
        ref = NUMBERS.NUMBER_DIFF_TARGETSCORE
    }),
    nirmala_ui_bold.white({
        id = "score_panel_target_rate_integer",
        digit = 3,
        ref = NUMBERS.NUMBER_TARGET_SCORE_RATE
    }),
    nirmala_ui_bold.white({
        id = "score_panel_target_rate_decimal",
        digit = 2,
        zeropadding = VALUES.zeropadding.ZEROPADDING,
        ref = NUMBERS.NUMBER_TARGET_SCORE_RATE_AFTERDOT
    }),
})

append_all(skin.image, {
    nirmala_ui_bold.yellow_period({ id = "score_panel_current_rate_period", }),
    nirmala_ui_bold.yellow_percent({ id = "score_panel_current_rate_percent", }),
    nirmala_ui_bold.yellow_period({ id = "score_panel_projected_rate_period", }),
    nirmala_ui_bold.yellow_percent({ id = "score_panel_projected_rate_percent", }),
    nirmala_ui_bold.white_period({ id = "score_panel_target_rate_period", }),
    nirmala_ui_bold.white_percent({ id = "score_panel_target_rate_percent", }),
})

local function add_text(id, text, size, x, y, w, h)
    table.insert(skin.text, {
        id = id,
        font = ui_font.id,
        size = size,
        constantText = text,
        align = 0,
    })
    table.insert(skin.destination, {
        id = id,
        dst = { { x = x, y = y, w = w, h = h } },
    })
end

local function add_number(id, y, digit, right)
    table.insert(skin.destination, {
        id = id,
        dst = {
            { x = right - nirmala_ui_bold.width * digit, y = y, w = nirmala_ui_bold.width, h = nirmala_ui_bold.height },
        },
    })
end

local function add_rate(integer_id, decimal_id, period_id, percent_id, y, right, draw)
    local rate_width = nirmala_ui_bold.width * 6 + nirmala_ui_bold.percent_w
    local x = right - rate_width

    add_number(integer_id, y, 3, x + nirmala_ui_bold.width * 3)
    add_number(decimal_id, y, 2, right - nirmala_ui_bold.percent_w)
    table.insert(skin.destination, {
        id = period_id,
        draw = draw,
        dst = {
            { x = x + nirmala_ui_bold.width * 3, y = y, w = nirmala_ui_bold.width, h = nirmala_ui_bold.height },
        },
    })
    table.insert(skin.destination, {
        id = percent_id,
        draw = draw,
        dst = {
            { x = right - nirmala_ui_bold.percent_w, y = y, w = nirmala_ui_bold.percent_w, h = nirmala_ui_bold.height },
        },
    })
end

table.insert(skin.destination, {
    id = RESOURCE_IDS.WHITE,
    dst = {
        { x = panel_x, y = panel_y, w = panel_w, h = panel_h, r = 50, g = 50, b = 50, a = 128 },
    },
})

local function add_label(id, text, size, y, width)
    add_text(id, text, size, panel_x + 12, panel_y + y, width, 18)
end

add_label("score_panel_best_title", "PERSONAL BEST", 16, 394, panel_w - 24)
add_label("score_panel_best_score_label", "BEST", 14, 365, 110)
add_label("score_panel_best_diff_label", "DIFF", 14, 332, 110)
add_label("score_panel_current_title", "CURRENT SCORE", 16, 300, panel_w - 24)
add_label("score_panel_current_score_label", "SCORE", 14, 274, 110)
add_label("score_panel_current_rate_label", "RATE", 14, 241, 110)
add_label("score_panel_projected_score_label", "PREDICT", 14, 208, 110)
add_label("score_panel_projected_rate_label", "PRED RATE", 14, 175, 110)
add_label("score_panel_target_title", "PACEMAKER", 16, 143, panel_w - 24)
add_label("score_panel_target_score_label", "TARGET", 14, 117, 110)
add_label("score_panel_target_diff_label", "DIFF", 14, 83, 110)
add_label("score_panel_target_rate_label", "RATE", 14, 49, 110)

add_number("score_panel_best_score", panel_y + 357, 5, value_right)
add_number("score_panel_best_diff", panel_y + 324, 5, value_right)
add_number("score_panel_current_score", panel_y + 266, 5, value_right)
add_rate(
    "score_panel_current_rate_integer",
    "score_panel_current_rate_decimal",
    "score_panel_current_rate_period",
    "score_panel_current_rate_percent",
    panel_y + 233,
    value_right
)
add_number("score_panel_projected_score", panel_y + 200, 5, value_right)
add_rate(
    "score_panel_projected_rate_integer",
    "score_panel_projected_rate_decimal",
    "score_panel_projected_rate_period",
    "score_panel_projected_rate_percent",
    panel_y + 167,
    value_right,
    function() return projected_rate() ~= unavailable end
)
add_number("score_panel_target_score", panel_y + 109, 5, value_right)
add_number("score_panel_target_diff", panel_y + 75, 5, value_right)
add_rate(
    "score_panel_target_rate_integer",
    "score_panel_target_rate_decimal",
    "score_panel_target_rate_period",
    "score_panel_target_rate_percent",
    panel_y + 41,
    value_right
)

return skin
