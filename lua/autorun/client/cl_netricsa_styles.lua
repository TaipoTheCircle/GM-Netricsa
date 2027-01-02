-- cl_netricsa_styles.lua
if CLIENT then
    -- =======================
    -- Стили
    -- =======================
STYLES = {
    Revolution = {
        grid    = "netricsa/grid.png",
        model   = "netricsa/model_bg.png",
        text    = "netricsa/text_bg.png",
        mail    = "netricsa/mail_bg.png",
        content = "netricsa/content_bg.png",
        bg      = "netricsa/bg_netricsa.png",
        exit = "netricsa/exit_bg.png",
        left     = "netricsa/left_bg.png",
        up       = "netricsa/up_bg.png",
        score   = "netricsa/score_bg.png",
        cursor  = "netricsa/cursor.png",  -- Добавлено
        color   = Color(209,171,88)
    },

    TSE = {
        grid    = "netricsa/grid_alt1.png",
        model   = "netricsa/model_bg_alt1.png",
        text    = "netricsa/text_bg_alt1.png",
        mail    = "netricsa/mail_bg_alt1.png",
        content = "netricsa/content_bg_alt1.png",
        bg      = "netricsa/bg_netricsa_alt1.png",
        exit = "netricsa/exit_bg_alt1.png",
        left     = "netricsa/left_bg_alt1.png",
        up       = "netricsa/up_bg_alt1.png",
        score   = "netricsa/score_bg_alt1.png",
        cursor  = "netricsa/cursor.png",  -- Можешь сделать разные курсоры для стилей
        color   = Color(100, 200, 255)
    },

    TFE = {
        grid    = "netricsa/grid_alt2.png",
        model   = "netricsa/model_bg_alt2.png",
        text    = "netricsa/text_bg_alt2.png",
        mail    = "netricsa/mail_bg_alt2.png",
        content = "netricsa/content_bg_alt2.png",
        bg      = "netricsa/bg_netricsa_alt2.png",
        exit = "netricsa/exit_bg_alt2.png",
        left     = "netricsa/left_bg_alt2.png",
        up       = "netricsa/up_bg_alt2.png",
        score   = "netricsa/score_bg_alt2.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(0, 255, 0)
    },

    Red = {
        grid    = "netricsa/grid_alt3.png",
        model   = "netricsa/model_bg_alt3.png",
        text    = "netricsa/text_bg_alt3.png",
        mail    = "netricsa/mail_bg_alt3.png",
        content = "netricsa/content_bg_alt3.png",
        bg      = "netricsa/bg_netricsa_alt3.png",
        exit = "netricsa/exit_bg_alt3.png",
        left     = "netricsa/left_bg_alt3.png",
        up       = "netricsa/up_bg_alt3.png",
        score   = "netricsa/score_bg_alt3.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(255, 80, 80)
    },

    Orange = {
        grid    = "netricsa/grid_alt4.png",
        model   = "netricsa/model_bg_alt4.png",
        text    = "netricsa/text_bg_alt4.png",
        mail    = "netricsa/mail_bg_alt4.png",
        content = "netricsa/content_bg_alt4.png",
        bg      = "netricsa/bg_netricsa_alt4.png",
        exit = "netricsa/exit_bg_alt4.png",
        left     = "netricsa/left_bg_alt4.png",
        up       = "netricsa/up_bg_alt4.png",
        score   = "netricsa/score_bg_alt4.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(255, 140, 0)
    },

    Yellow = {
        grid    = "netricsa/grid_alt5.png",
        model   = "netricsa/model_bg_alt5.png",
        text    = "netricsa/text_bg_alt5.png",
        mail    = "netricsa/mail_bg_alt5.png",
        content = "netricsa/content_bg_alt5.png",
        bg      = "netricsa/bg_netricsa_alt5.png",
        exit = "netricsa/exit_bg_alt5.png",
        left     = "netricsa/left_bg_alt5.png",
        up       = "netricsa/up_bg_alt5.png",
        score   = "netricsa/score_bg_alt5.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(255, 255, 0)
    },

    ["NE-HD"] = {
        grid    = "netricsa/grid_alt6.png",
        model   = "netricsa/model_bg_alt6.png",
        text    = "netricsa/text_bg_alt6.png",
        mail    = "netricsa/mail_bg_alt6.png",
        content = "netricsa/content_bg_alt6.png",
        bg      = "netricsa/bg_netricsa_alt6.png",
        exit = "netricsa/exit_bg_alt6.png",
        left     = "netricsa/left_bg_alt6.png",
        up       = "netricsa/up_bg_alt6.png",
        score   = "netricsa/score_bg_alt6.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(255, 105, 180)
    },

    BFE = {
        grid    = "netricsa/grid_alt7.png",
        model   = "netricsa/model_bg_alt7.png",
        text    = "netricsa/text_bg_alt7.png",
        mail    = "netricsa/mail_bg_alt7.png",
        content = "netricsa/content_bg_alt7.png",
        bg      = "netricsa/bg_netricsa_alt7.png",
        exit = "netricsa/exit_bg_alt7.png",
        left     = "netricsa/left_bg_alt7.png",
        up       = "netricsa/up_bg_alt7.png",
        score   = "netricsa/score_bg_alt7.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(255, 255, 255)
    },

    SS2 = {
        grid    = "netricsa/grid_alt8.png",
        model   = "netricsa/model_bg_alt8.png",
        text    = "netricsa/text_bg_alt8.png",
        mail    = "netricsa/mail_bg_alt8.png",
        content = "netricsa/content_bg_alt8.png",
        bg      = "netricsa/bg_netricsa_alt8.png",
        exit = "netricsa/exit_bg_alt8.png",
        left     = "netricsa/left_bg_alt8.png",
        up       = "netricsa/up_bg_alt8.png",
        score   = "netricsa/score_bg_alt8.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(65, 177, 255)
    },

    BD = {
        grid    = "netricsa/grid_alt9.png",
        model   = "netricsa/model_bg_alt9.png",
        text    = "netricsa/text_bg_alt9.png",
        mail    = "netricsa/mail_bg_alt9.png",
        content = "netricsa/content_bg_alt9.png",
        bg      = "netricsa/bg_netricsa_alt9.png",
        exit = "netricsa/exit_bg_alt9.png",
        left     = "netricsa/left_bg_alt9.png",
        up       = "netricsa/up_bg_alt9.png",
        score   = "netricsa/score_bg_alt9.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(177, 105, 24)
    },

    SSA = {
        grid    = "netricsa/grid_alt10.png",
        model   = "netricsa/model_bg_alt10.png",
        text    = "netricsa/text_bg_alt10.png",
        mail    = "netricsa/mail_bg_alt10.png",
        content = "netricsa/content_bg_alt10.png",
        bg      = "netricsa/bg_netricsa_alt10.png",
        exit = "netricsa/exit_bg_alt10.png",
        left     = "netricsa/left_bg_alt10.png",
        up       = "netricsa/up_bg_alt10.png",
        score   = "netricsa/score_bg_alt10.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(248, 224, 0)
    },

    ["Next Encounter"] = {
        grid    = "netricsa/grid_alt11.png",
        model   = "netricsa/model_bg_alt11.png",
        text    = "netricsa/text_bg_alt11.png",
        mail    = "netricsa/mail_bg_alt11.png",
        content = "netricsa/content_bg_alt11.png",
        bg      = "netricsa/bg_netricsa_alt11.png",
        exit = "netricsa/exit_bg_alt11.png",
        left     = "netricsa/left_bg_alt11.png",
        up       = "netricsa/up_bg_alt11.png",
        score   = "netricsa/score_bg_alt11.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(250, 250, 251)
    },

    WX2 = {
        grid    = "netricsa/grid_alt12.png",
        model   = "netricsa/model_bg_alt12.png",
        text    = "netricsa/text_bg_alt12.png",
        mail    = "netricsa/mail_bg_alt12.png",
        content = "netricsa/content_bg_alt12.png",
        bg      = "netricsa/bg_netricsa_alt12.png",
        exit = "netricsa/exit_bg_alt12.png",
        left     = "netricsa/left_bg_alt12.png",
        up       = "netricsa/up_bg_alt12.png",
        score   = "netricsa/score_bg_alt12.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(0, 255, 169)
    },

    HL = {
        grid    = "netricsa/grid_alt13.png",
        model   = "netricsa/model_bg_alt13.png",
        text    = "netricsa/text_bg_alt13.png",
        mail    = "netricsa/mail_bg_alt13.png",
        content = "netricsa/content_bg_alt13.png",
        bg      = "netricsa/bg_netricsa_alt13.png",
        exit = "netricsa/exit_bg_alt13.png",
        left     = "netricsa/left_bg_alt13.png",
        up       = "netricsa/up_bg_alt13.png",
        score   = "netricsa/score_bg_alt13.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(248, 156, 0)
    },

    OPFOR = {
        grid    = "netricsa/grid_alt14.png",
        model   = "netricsa/model_bg_alt14.png",
        text    = "netricsa/text_bg_alt14.png",
        mail    = "netricsa/mail_bg_alt14.png",
        content = "netricsa/content_bg_alt14.png",
        bg      = "netricsa/bg_netricsa_alt14.png",
        exit = "netricsa/exit_bg_alt14.png",
        left     = "netricsa/left_bg_alt14.png",
        up       = "netricsa/up_bg_alt14.png",
        score   = "netricsa/score_bg_alt14.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(58, 183, 35)
    },

    Combine = {
        grid    = "netricsa/grid_alt15.png",
        model   = "netricsa/model_bg_alt15.png",
        text    = "netricsa/text_bg_alt15.png",
        mail    = "netricsa/mail_bg_alt15.png",
        content = "netricsa/content_bg_alt15.png",
        bg      = "netricsa/bg_netricsa_alt15.png",
        exit = "netricsa/exit_bg_alt15.png",
        left     = "netricsa/left_bg_alt15.png",
        up       = "netricsa/up_bg_alt15.png",
        score   = "netricsa/score_bg_alt15.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(24, 52, 96)
    },

    ["Araxer's Bestiary"] = {
        grid    = "netricsa/grid_alt16.png",
        model   = "netricsa/model_bg_alt16.png",
        text    = "netricsa/text_bg_alt16.png",
        mail    = "netricsa/mail_bg_alt16.png",
        content = "netricsa/content_bg_alt16.png",
        bg      = "netricsa/bg_netricsa_alt16.png",
        exit = "netricsa/exit_bg_alt16.png",
        left     = "netricsa/left_bg_alt16.png",
        up       = "netricsa/up_bg_alt16.png",
        score   = "netricsa/score_bg_alt16.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(239, 216, 171)
     },

    SSEE = {
        grid    = "netricsa/grid_alt17.png",
        model   = "netricsa/model_bg_alt17.png",
        text    = "netricsa/text_bg_alt17.png",
        mail    = "netricsa/mail_bg_alt17.png",
        content = "netricsa/content_bg_alt17.png",
        bg      = "netricsa/bg_netricsa_alt17.png",
        exit = "netricsa/exit_bg_alt17.png",
        left     = "netricsa/left_bg_alt17.png",
        up       = "netricsa/up_bg_alt17.png",
        score   = "netricsa/score_bg_alt17.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(229,142,2)
     },

    SSXBOX = {
        grid    = "netricsa/grid_alt18.png",
        model   = "netricsa/model_bg_alt18.png",
        text    = "netricsa/text_bg_alt18.png",
        mail    = "netricsa/mail_bg_alt18.png",
        content = "netricsa/content_bg_alt18.png",
        bg      = "netricsa/bg_netricsa_alt18.png",
        exit = "netricsa/exit_bg_alt18.png",
        left     = "netricsa/left_bg_alt18.png",
        up       = "netricsa/up_bg_alt18.png",
        score   = "netricsa/score_bg_alt18.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(191,172,26)
     },

    Oblivion = {
        grid    = "netricsa/grid_alt19.png",
        model   = "netricsa/model_bg_alt19.png",
        text    = "netricsa/text_bg_alt19.png",
        mail    = "netricsa/mail_bg_alt19.png",
        content = "netricsa/content_bg_alt19.png",
        bg      = "netricsa/bg_netricsa_alt19.png",
        exit = "netricsa/exit_bg_alt19.png",
        left     = "netricsa/left_bg_alt19.png",
        up       = "netricsa/up_bg_alt19.png",
        score   = "netricsa/score_bg_alt19.png",
        cursor  = "netricsa/cursor.png",
        color   = Color(105,48,23)
     },
     
        Q4M = {
        grid    = "netricsa/grid_alt20.png",
        model   = "netricsa/model_bg_alt20.png",
        text    = "netricsa/text_bg_alt20.png",
        mail    = "netricsa/mail_bg_alt20.png",
        content = "netricsa/content_bg_alt20.png",
        bg      = "netricsa/bg_netricsa_alt20.png",
        exit = "netricsa/exit_bg_alt20.png",
        left     = "netricsa/left_bg_alt20.png",
        up       = "netricsa/up_bg_alt20.png",
        score   = "netricsa/score_bg_alt20.png",
        cursor  = "netricsa/cursor_bg_alt20.png",
        color   = Color(250, 250, 251)
     },
             Q4S = {
        grid    = "netricsa/grid_alt21.png",
        model   = "netricsa/model_bg_alt21.png",
        text    = "netricsa/text_bg_alt21.png",
        mail    = "netricsa/mail_bg_alt21.png",
        content = "netricsa/content_bg_alt21.png",
        bg      = "netricsa/bg_netricsa_alt21.png",
        exit = "netricsa/exit_bg_alt21.png",
        left     = "netricsa/left_bg_alt21.png",
        up       = "netricsa/up_bg_alt21.png",
        score   = "netricsa/score_bg_alt21.png",
        cursor  = "netricsa/cursor_bg_alt21.png",
        color   = Color(250, 250, 251)
     },
                  Q4CW = {
        grid    = "netricsa/grid_alt22.png",
        model   = "netricsa/model_bg_alt22.png",
        text    = "netricsa/text_bg_alt22.png",
        mail    = "netricsa/mail_bg_alt22.png",
        content = "netricsa/content_bg_alt22.png",
        bg      = "netricsa/bg_netricsa_alt22.png",
        exit = "netricsa/exit_bg_alt22.png",
        left     = "netricsa/left_bg_alt22.png",
        up       = "netricsa/up_bg_alt22.png",
        score   = "netricsa/score_bg_alt22.png",
        cursor  = "netricsa/cursor_bg_alt22.png",
        color   = Color(250, 250, 251)
     },
}

-- HD remasters are separate selectable presentations. Inherit non-interface
-- assets (score/mail/background icons) so the user's existing HUD is preserved.
local function HDStyle(base,c)
    local out={};for k,v in pairs(base)do out[k]=v end
    out.color=c;return out
end
STYLES["TFE-HD"]=HDStyle(STYLES.TFE,Color(92,235,77))
STYLES["TSE-HD"]=HDStyle(STYLES.TSE,Color(145,188,207))
STYLES["NE-HD"].color=Color(207,133,187)

STYLES["Build Engine"]=HDStyle(STYLES.Revolution,Color(126,233,225))
STYLES.Shatterverse=HDStyle(STYLES.Revolution,Color(242,205,49))
for _,k in ipairs({"grid","text","content","left","model","up"})do STYLES.Shatterverse[k]="netricsa/shatterverse/panel.png" end

STYLES.Jackoverse=HDStyle(STYLES.Revolution,Color(239,111,35))
STYLES["Someone Fishy"]=HDStyle(STYLES.Revolution,Color(196,78,143))
STYLES["The Suffering"]=HDStyle(STYLES.Oblivion,Color(79,50,24))

STYLES["NETRISCA v2.01"]=HDStyle(STYLES.Revolution,Color(0,221,255))

STYLES["Serious Sam Alpha"]=HDStyle(STYLES.TFE,Color(52,255,42))
STYLES["HD Beta"]=HDStyle(STYLES["TSE-HD"],Color(219,219,219))
STYLES["HD Beta"].bg="netricsa/hd_beta/netricsa.png"

STYLES["MediEvil: Resurrection"]=HDStyle(STYLES.Oblivion,Color(113,69,27))

STYLES["I Hate Running Backwards"]=HDStyle(STYLES.Revolution,Color(220,43,51))
STYLES["I Hate Running Backwards"].bg="netricsa/ihrb/tomb_background.png"

local STYLE_FILE = "netricsa_style.txt"

local function NormalizeNetricsaStyle(name)
    if name == "OBLIVION" then return "Oblivion" end
    if name == "NE" then return "Next Encounter" end
    if name == "MineCraft" or name == "Minecraft" then return "Araxer's Bestiary" end
    return name
end

local function SaveNetricsaStyle(name)
    file.Write(STYLE_FILE, name)
end

local function LoadNetricsaStyle()
    if file.Exists(STYLE_FILE, "DATA") then
        local saved = string.Trim(file.Read(STYLE_FILE, "DATA") or "")
        local canonical = NormalizeNetricsaStyle(saved)
        if canonical ~= saved then SaveNetricsaStyle(canonical) end
        saved = canonical
        if STYLES[saved] then
            NetricsaStyle = STYLES[saved]
            return
        end
    end
    NetricsaStyle = STYLES.Revolution
end

    -- публичная функция смены стиля
function SetNetricsaStyle(name)
    name = NormalizeNetricsaStyle(name)
    if STYLES[name] then
        NetricsaStyle = STYLES[name]
        SaveNetricsaStyle(name)
        surface.PlaySound("netricsa/button_ssm_press.wav")
    end
end

    --  загружаем стиль сразу при старте
    LoadNetricsaStyle()

    -- и дополнительно в хуке (на всякий случай)
    hook.Add("Initialize", "NetricsaLoadSavedStyle", function()
        LoadNetricsaStyle()
    end)
end
