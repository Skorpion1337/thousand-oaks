---@diagnostic disable: need-check-nil, unnecessary-if, undefined-field, param-type-mismatch, inject-field
VERSION = "v0.0.1_3" -- remember to change version with every new release, it formats old data structures, even saves
IDENT = "thousandoakz" -- remember to change ident if you make a new derivative of the game to avoid same files, be careful because appdata IDENT is formatted every new version
Save = {}
Save.gamename = "Thousand Oaks: The Mining Empire"

VERSION_FILE = "version"

MINIMUM_SCREEN_SCALE = 25
SCREENRATIO = 16/9
TILERATIO = 32/1920

MINIFONT = 0.0095
SMALLFONT = 0.0125
BIGFONT = 0.02
NORMAL_SIZE_AT_PX = 1689.6
LINE_SIZE = 0.005

--remember to fix sizes to current map size eg. CURRENT_MAP_SIZE(200)/MAP_SIZE
MAX_WATER = 0.80
MAP_SIZE = 300
MIN_LAKE_SIZE = 0.1*200/MAP_SIZE
MAX_LAKE_SIZE = 0.2*200/MAP_SIZE
MAPSPEEDSEC = 0.01
FLASHSEC = 0.25
MAX_VOLCANO = 0.04
MAX_VEGETATION = 0.3
MAX_MONSTERS = 0.6
VOLCANISM = 1/7
MAXCARDS = 7

DELIMITER = "+"

SMALLFONTDRAWS = 3
SCROLLLINES = 8

BUTTONHOOVERCOLOR = {0.5,0,0}
BUTTONNORMALCOLOR = {0.5,0.5,0.5}
CARDWIDTHRATIO = 0.1337

SAVEFILE = "savefile" -- +n
COMPRESSION = "zlib"
COMPRESSION_LEVEL = 6
SAVENAMEFILE = "savenames"
OPTIONSFILE = "options"
SAVEFILEAMOUNT = 11

SILO_STORAGE = 150
ROAD_PER_TURN = 4
Save.BuiltRoad = 0
DECIMALS = 2

PLANET_AMOUNT = 20
Planet_properties = {
    { name="Solar System", levels={} },
    { name="Planet", levels={} },
    { name="", levels={} },
    { name="Temperature", levels={"Glacial", "Freezing", "Cold", "Temperate", "Warm", "Hot", "Infernal"} },
    { name="Water", levels={"Barren", "Dry", "Damp", "Wet", "Swampy", "Waterlogged", "Flooded"} },
    { name="Radiation", levels={"Zero", "Negligible", "Ambient", "Moderate", "Toxic", "Hazardous", "Lethal"} },
    { name="Volcanism", levels={"Dormant", "Cool", "Stable", "Active", "Unstable", "Magmatic", "Apocalyptic"} },
    { name="Biodiversity", levels={"Lifeless", "Barren", "Sparse", "Balanced", "Vibrant", "Hyperdiverse", "Primordial"} },
    { name="Vegetation", levels={"Cleared", "Scrubland", "Patchy", "Balanced", "Dense", "Jungle", "Choking"} },
    { name="Mineral Richness", levels={"Depleted", "Trace", "Lean", "Standard", "Rich", "Abundant", "Motherlode"} },
    { name="Storm Activity", levels={"Calm", "Mild", "Variable", "Active", "Violent", "Furious", "Apocalyptic"} }
}
local function property_level(name, planet)
    local level=nil
    if planet == nil then
        planet = Save.PlanetChoice
    end
    for i=1, #Planet_properties do
        if Planet_properties[i].name == name then
            level = Save.planets[planet][i].level
            break
        end
    end
    return level
end
local function get_planet_name(planet)
    if planet == nil then
        planet = Save.PlanetChoice
    end
    local level_name
    for i=1, #Planet_properties do
        if Planet_properties[i].name == "Planet" then
            level_name = Save.planets[planet][i].level_name
            break
        end
    end
    return level_name
end
--temperature decides terrain&water and vegetation type
--radiation decides biodiversity type
SeverityColors = {
    { 0.478, 0.545, 0.600, 1.0 }, -- None: Slate Gray (#7A8B99)
    { 0.306, 0.659, 0.871, 1.0 }, -- Minimal: Sky Blue (#4EA8DE)
    { 0.322, 0.718, 0.533, 1.0 }, -- Low: Sage Green (#52B788)
    { 0.914, 0.769, 0.416, 1.0 }, -- Medium: Warm Sand (#E9C46A)
    { 0.957, 0.635, 0.380, 1.0 }, -- High: Amber Orange (#F4A261)
    { 0.906, 0.435, 0.318, 1.0 }, -- Extreme: Burnt Coral (#E76F51)
    { 0.839, 0.157, 0.157, 1.0 }, -- Critical: Crimson Red (#D62828)
}
StatMax = #SeverityColors
TemperatureColors= {
    {0.0, 0.2, 1.0}, -- 1. Blue
    {0.0, 0.7, 0.6}, -- 2. Teal
    {0.1, 0.8, 0.2}, -- 3. Green
    {0.6, 0.8, 0.0}, -- 4. Lime / Yellow-Green
    {0.9, 0.5, 0.0}, -- 5. Amber / Orange
    {1.0, 0.2, 0.0}, -- 6. Red-Orange
    {1.0, 0.0, 0.0}  -- 7. Bright Red
}

Pieces = {
    {name="volcano1", size_max = 8, size_min = 2}, -- keep same
    {name="mountain1", size_max = 8, size_min = 2}, -- keep same
    {name="tree1", size_max = 4, size_min = 2},
    {name="tree2", size_max = 3, size_min = 2},
    {name="forest1", size_max = 5, size_min = 2},
    {name="forest2", size_max = 5, size_min = 2},
}
local function find_pieces_with_prefix(name)
    local node = {}
    for i=1, #Pieces do
        if string.sub(Pieces[i].name,1,string.len(name)) == name then
            node[#node+1] = Pieces[i]
        end
    end
    return node
end
MaxPieceSize = 0
for i=1, #Pieces do
    if Pieces[i].size_max > MaxPieceSize then
        MaxPieceSize = Pieces[i].size_max
    end
end

Check1 = ""
Check2 = ""
Check3 = ""
Check4 = ""
Save.PlanetsGenerated = false
Save.Loaded = false
Save.MapGenerated = false

local ActionOn = false-- actions set this flag so no new action starts !!! !!!

--local fast_func, fast_func2 --declare fast later declared globals here !!! !!!
local Canvas

Changers = {}

local love = require("love")
local binser = require("lib.binser")
local utf8 = require("utf8")

love.filesystem.setIdentity(IDENT)

local HELP_TEXT, _ = love.filesystem.read("additional_help.txt")

local gfx = love.graphics

local randomgen = love.math.newRandomGenerator()
randomgen:setSeed(os.time())
math.randomseed(os.time())

Currentx, Currenty = 0, 0

function SaveData(file, data)
    local compressed = love.data.compress("string", COMPRESSION, binser.serialize(data), COMPRESSION_LEVEL)
    love.filesystem.write(file, compressed)
end

function LoadData(file)
    local read, _ = binser.deserialize(love.data.decompress("string", COMPRESSION, love.filesystem.read(file)))
    return read[1]
end

local function savefile(save_number)
    SaveData(SAVEFILE..save_number, Save)
end

local function debugbox(value)
    love.window.showMessageBox("Debug Info", value, {"OK"}, "info", true)
end

local function load_file(save_number)
    Save = LoadData(SAVEFILE..save_number)
end

local function clamp(val, lower, upper)
    if val < lower then return lower end
    if val > upper then return upper end
    return val
end

local function concatLists(...)
    local result = {}
    local args = {...}

    for _, list in ipairs(args) do
        if type(list) == "table" then
            for _, value in ipairs(list) do
                table.insert(result, value)
            end
        end
    end

    return result
end

local function split(str, sep)
    sep = sep or "%s"
    local t = {}
    for s in string.gmatch(str, "([^" .. sep .. "]+)") do
        t[#t + 1] = s
    end
    return t
end

local function get_index(x, y, width)
    return (y - 1) * width + x
end

local function has_value(tab, val)
    for _, value in ipairs(tab) do
        if value == val then
            return true
        end
    end

    return false
end


local function tiles_with_prefix(prefix)
    local tiles = {}
    for i = 1, #Tiles do
        if string.sub(Tiles[i].name,1,string.len(prefix)) == prefix then
            tiles[#tiles+1] = i
        end
    end
    return tiles
end

local function find_hoovered_button(x, y)
    State.hoover = 0
    local len = #Buttons[State.leaf]
    for i=1,len do
        local button = Buttons[State.leaf][i]
        if x > button.x and x < button.x + button.width and y > button.y and y < button.y + button.height then
            State.hoover = i
            break
        end
    end
end

local function generate_refresh_resources(mine)
    mine.refresh_resources = {}
    mine.log = ""
    for x=mine.x-MaxPieceSize,mine.x+mine.size+MaxPieceSize do
        for y=mine.y-MaxPieceSize, mine.y+mine.size+MaxPieceSize do
            local current_position = Save.structure_locations[get_index(x,y,MAP_SIZE)]
            if current_position then
                local structure = Save.structures[current_position]
                if structure.x+structure.size <= mine.x+mine.size+MaxPieceSize
                    and structure.y+structure.size <= mine.y+mine.size+MaxPieceSize then
                    for material, amount in pairs(structure.refresh_resources) do
                        local rounded = round_to(amount)
                        mine.refresh_resources[material] = (mine.refresh_resources[material] or 0) + rounded
                        mine.log = mine.log..structure.name.." gave "..FormatNumber(rounded,DECIMALS).." "..material.."\n"
                    end
                    if structure.connected_monster then
                        local monster = Save.structures[structure.connected_monster]
                        local monster_tile =  MonsterTiles[Save.RadiationLevel][monster.power_level]
                        for material, amount in pairs(monster_tile.resources) do
                            local rounded = round_to(amount*MaxResources)
                            mine.refresh_resources[material] = (mine.refresh_resources[material] or 0) + rounded
                            mine.log = mine.log..monster_tile.name.." gave "..rounded.." "..material.."\n"
                        end
                    end
                end
            end
        end
    end
end

local function quitmessage()
    local pressedbutton = love.window.showMessageBox("Want to Quit?", "All unsaved progress will be lost", {"OK", "No!", enterbutton = 2}, "warning", true)
    if pressedbutton == 1 then
        love.event.quit()
    end
end

local function change_page(n, dialog_on)
    if not dialog_on then
        State.old_leaf = State.leaf
    else
        if State.leaf ~= 7 then
            State.dialog_leaf = State.leaf
        end
    end
    DialogEntry.text = ""
    State.leaf = n
    State.hoover = 0
    find_hoovered_button(Currentx, Currenty)
end

local function continuegame()
    if Save.Loaded then
        change_page(6)
    end
end

local function save_n(n)
    savefile(n)
    Buttons[3][n].text = DialogEntry.text
    Buttons[4][n].text = DialogEntry.text
    local names = {}
    for i = 1, SAVEFILEAMOUNT do
        names[i] = Buttons[3][i].text
    end
    SaveData(SAVENAMEFILE, names)
    debugbox("Saved slot "..n.."!")
end

local function load_n(n)
    if love.filesystem.getInfo(SAVEFILE..n) == nil then
        debugbox("Unloaded Save File")
    else
        local pressedbutton = love.window.showMessageBox("Lose all data when loading", "Loading a game formats the current memory. Want to continue?", {"OK", "No!", enterbutton = 2}, "warning", true)
        if pressedbutton == 1 then
            load_file(n)
            if Save.map ~= nil then
                Save.MapGenerated = true
                Save.Loaded = true
                love.window.setTitle(Save.gamename)
                continuegame()
            else
                change_page(2)
            end
        end
    end
end

local function set_screen_dimension()
    local _, _, displayIndex = love.window.getPosition()
    local x, y = love.window.getDesktopDimensions(displayIndex)
    ScreenWidth, ScreenHeight = x*DEFSCREENSPACE/100, x/SCREENRATIO*DEFSCREENSPACE/100

    if ScreenHeight > y*DEFSCREENSPACE/100 then
        ScreenWidth, ScreenHeight = y*SCREENRATIO*DEFSCREENSPACE/100, y*DEFSCREENSPACE/100
    end
end

local function save_game()
    change_page(3)
end

-- Encapsulate data and functions inside a single table
local StarGen = {
    prefixes = {"Alpha", "Beta", "Gamma", "Delta", "Epsilon", "Zeta", "Nova", "Sol", "Kepler", "Orion", "Vega", "Rigel", "Sirius", "Polaris"},
    roots = {"Prime", "Centauri", "Majoris", "Minor", "Draconis", "Cygni", "Eridani", "Persei", "Tauri", "System"},
    numerals = {"I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"},
    consonants = {"b", "c", "d", "f", "g", "h", "j", "k", "l", "m", "n", "p", "r", "s", "t", "v", "w", "x", "z"},
    vowels = {"a", "e", "i", "o", "u", "ae", "oo", "ou"}
}

-- Helper function stored in the namespace
function StarGen.randomChoice(t)
    return t[math.random(#t)]
end

-- Generates a pronounceable alien-sounding word
function StarGen.generateAlienName()
    local name = ""
    local syllableCount = math.random(2, 3)
    for _ = 1, syllableCount do
        local part = StarGen.randomChoice(StarGen.consonants):upper() .. StarGen.randomChoice(StarGen.vowels)
        if math.random() > 0.4 then
            part = part .. StarGen.randomChoice(StarGen.consonants)
        end
        name = name .. part
    end
    return name
end

-- Main function to generate a star system name
function StarGen.generateSystemName()
    local style = math.random(1, 3)

    if style == 1 then
        return StarGen.randomChoice(StarGen.prefixes) .. " " .. StarGen.randomChoice(StarGen.roots) .. " " .. StarGen.randomChoice(StarGen.numerals)
    elseif style == 2 then
        local letters = StarGen.randomChoice(StarGen.consonants):upper() .. StarGen.randomChoice(StarGen.consonants):upper()
        local numbers = math.random(100, 999)
        return "Sector " .. letters .. "-" .. numbers
    else
        return StarGen.generateAlienName() .. "-" .. math.random(1, 99)
    end
end

-- Encapsulate planet data and generator functions inside a single table
local PlanetGen = {
    catalogs = {"Kepler", "HD", "GJ", "TRAPPIST", "HIP", "WASP"},
    prefixes = {"Terra", "Aethel", "Xylos", "Valen", "Orion", "Chronos", "Ares", "Helios"},
    adjectives = {"New", "Greater", "Outer", "Inner", "Prime", "Deep"},
    romanNumerals = {"I", "II", "III", "IV", "V", "VI", "VII"},
    exoplanetSuffixes = {"b", "c", "d", "e", "f"},
    consonants = {"b", "c", "d", "f", "g", "h", "j", "k", "l", "m", "n", "p", "r", "s", "t", "v", "w", "x", "z"},
    vowels = {"a", "e", "i", "o", "u", "ae", "oo", "ou"}
}

-- Helper function stored in the namespace
function PlanetGen.randomChoice(t)
    return t[math.random(#t)]
end

-- Generates a pronounceable alien-sounding base word
function PlanetGen.generateAlienWord()
    local name = ""
    local syllableCount = math.random(2, 3)
    for _ = 1, syllableCount do
        local part = PlanetGen.randomChoice(PlanetGen.consonants):upper() .. PlanetGen.randomChoice(PlanetGen.vowels)
        if math.random() > 0.4 then
            part = part .. PlanetGen.randomChoice(PlanetGen.consonants)
        end
        name = name .. part
    end
    return name
end

-- Main function to generate a planet name
function PlanetGen.generateName()
    local style = math.random(1, 3)

    if style == 1 then
        -- Style 1: Scientific / Exoplanet Designation (e.g., Kepler-452b)
        local catalog = PlanetGen.randomChoice(PlanetGen.catalogs)
        local number = math.random(10, 999)
        local suffix = PlanetGen.randomChoice(PlanetGen.exoplanetSuffixes)
        return catalog .. "-" .. number .. suffix
    elseif style == 2 then
        -- Style 2: Colonized / Descriptive Name (e.g., New Terra IV or Aethel Prime)
        if math.random() > 0.5 then
            return PlanetGen.randomChoice(PlanetGen.adjectives) .. " " .. PlanetGen.randomChoice(PlanetGen.prefixes) .. " " .. PlanetGen.randomChoice(PlanetGen.romanNumerals)
        else
            return PlanetGen.randomChoice(PlanetGen.prefixes) .. " Prime"
        end
    else
        -- Style 3: Procedural Alien Planet (e.g., Xylos-III)
        return PlanetGen.generateAlienWord() .. "-" .. PlanetGen.randomChoice(PlanetGen.romanNumerals)
    end
end

local function generate_planets()
    Save.planets = {}
    for i=1,PLANET_AMOUNT do
        local planet = {}
        for j=1,#Planet_properties do
            planet[j] = {}
            planet[j].name = Planet_properties[j].name
            if Planet_properties[j].name == "Solar System" then
                planet[j].level_name = StarGen.generateSystemName()
            elseif Planet_properties[j].name == "Planet" then
                planet[j].level_name = PlanetGen.generateName()
            elseif Planet_properties[j].name == "" then
                planet[j].level_name = ""
            else
                local max_levels = #Planet_properties[j].levels
                local base_index = math.random(1, max_levels)

                local offset = 0
                ---@diagnostic disable-next-line
                if math.noise then-- luacheck: ignore
                    -- Pass BOTH the planet ID and property index 'j' into 2D noise.
                    -- Multiplying 'j' by a larger number (like 10.0) breaks the table-order link!
                    ---@diagnostic disable-next-line
                    local noise_val = math.noise(i * 1.2, j * 10.0)-- luacheck: ignore
                    offset = math.floor(noise_val * 3) -- shifts between -3 and +3
                end

                local severity_level = math.max(1, math.min(base_index + offset, max_levels))

                planet[j].level_name=Planet_properties[j].levels[severity_level]
                planet[j].level = severity_level
            end
        end
        planet.x = math.random()
        planet.y = math.random()
        Save.planets[i] = planet
    end
    Save.PlanetChoice = math.random(PLANET_AMOUNT)
    Save.PlanetsGenerated = true
end

local function newmine()
    if not ActionOn then
        ActionOn = true
        Save.BuildingMine = true
    end
end

local function newgame()
    local pressedbutton = love.window.showMessageBox("Remember to save map first", "Generating a new game formats the current one in memory. Want to continue?", {"OK", "No!", enterbutton = 2}, "warning", true)
    if pressedbutton == 1 then
        change_page(2)
    end

end

local function loadgame()
    change_page(4)
end

local function explode(inputstr, sep)
    sep=sep or '%s'
    local t={}
    for field,s in string.gmatch(inputstr, "([^"..sep.."]*)("..sep.."?)") do
        table.insert(t,field)
        if s=="" then return t
        end
    end
end

local function load_help_text(prefix)
    local lines = explode(HELP_TEXT, "\n")
    local fits = (Buttons[State.leaf][3].y-(Buttons[State.leaf][2].y+Buttons[State.leaf][2].height+State.helppadding))/SmallFont:getHeight()
    local sliced = {}
    for i=0, fits do
        sliced[i] = lines[prefix+i]
    end
    local nstring = table.concat(sliced, "\n")
    State.savedhelpprefix = prefix
    return nstring
end

local function helpwindow()
    change_page(5)
    State.help_text = load_help_text(State.savedhelpprefix)
end

local function quitgame()
    quitmessage()
end

local function translatexy(x1, y1)
    x1 = x1*ScreenWidth
    y1 = y1*ScreenHeight
    return x1, y1
end

local function backtomain()
    if not ActionOn then
        change_page(1)
    end
end

local function scrollhelpup()
    State.savedhelpprefix = State.savedhelpprefix - SCROLLLINES
    if State.savedhelpprefix < 0 then
        State.savedhelpprefix = 0
    end
    State.help_text = load_help_text(State.savedhelpprefix)
end

local function scrollhelpdown()
    State.savedhelpprefix = State.savedhelpprefix + SCROLLLINES
    State.help_text = load_help_text(State.savedhelpprefix)
end

local function calculate_property_ratio(name, planet)
    planet = planet or Save.PlanetChoice

   return (property_level(name, planet)-1)/(StatMax-1)
end

local function calculate_property_ratio_plus_one(name, planet)
    planet = planet or Save.PlanetChoice

    return property_level(name, planet)/StatMax
end

local function random_float(min, max)
    return min + math.random() * (max - min)
end

local function mean_value(list_of_values)
    if #list_of_values == 0 then
        return 0 -- Handle empty lists to avoid division by zero
    end

    local sum = 0
    for i = 1, #list_of_values do
        sum = sum + list_of_values[i]
    end

    return sum / #list_of_values
end


function DeepCopy(orig, seen)
    if type(orig) ~= "table" then
        return orig
    end

    seen = seen or {}

    if seen[orig] ~= nil then
        return seen[orig]
    end

    local copy = {}
    seen[orig] = copy

    for k, v in pairs(orig) do
        copy[DeepCopy(k, seen)] = DeepCopy(v, seen)
    end

    return copy
end

function DeepCopyWithMeta(orig, seen)
    if type(orig) ~= "table" then
        return orig
    end

    seen = seen or {}
    if seen[orig] ~= nil then
        return seen[orig]
    end

    local copy = {}
    seen[orig] = copy

    for k, v in pairs(orig) do
        copy[DeepCopyWithMeta(k, seen)] = DeepCopyWithMeta(v, seen)
    end

    local mt = debug and debug.getmetatable and debug.getmetatable(orig) or getmetatable(orig)
    if type(mt) == "table" then
        -- Use setmetatable(copy, mt) instead if metatables should be shared (e.g. classes).
        pcall(setmetatable, copy, DeepCopyWithMeta(mt, seen))
    end

    return copy
end

local function make_noise_volc(size)
    local factor = 3
    local scaled_size = math.floor(size / factor)

    local weights = {}
    local total_weight = 0.0

    for i = 1, scaled_size do
        local major_range = math.abs(math.cos(i * 0.01))
        local jagged_peaks = math.abs(math.sin(i * 0.04))
        local raw_height = (major_range * 0.7) + (jagged_peaks * 0.3)

        local widened_height = math.max(0, raw_height - 0.4)

        -- Fast multiplication instead of power (^3)
        local weight = widened_height * widened_height * widened_height

        weights[i] = weight
        total_weight = total_weight + weight
    end

    local random_target = math.random() * total_weight
    local running_total = 0
    local chosen_index = 1

    for i = 1, scaled_size do
        running_total = running_total + weights[i]

        if random_target <= running_total then
            chosen_index = i
            break
        end
    end

    return chosen_index * factor
end

local make_noise_veg = (function()
    local x = 0
    return function(size)
        x = x + 1 -- Automatically advances every time you call it!

        -- Fast O(1) wave calculation for natural clustering
        local wave = math.sin(x * 0.05) + (math.cos(x * 0.12) * 0.5)
        local normalized = (wave + 1.5) / 3.0

        local index = math.floor(normalized * size) + 1
        if index < 1 then return 1 end
        if index > size then return size end
        return index
    end
end)()

local function generate_lake(start_x, start_y, width,height,limit,visited,tile_n,draw_tiles)
    local cx = start_x + width / 2
    local cy = start_y + height / 2
    local rx = width / 2
    local ry = height / 2

    for x = start_x, start_x + width - 1 do
        for y = start_y, start_y + height - 1 do
            local through = false
            if not (x > 0 and y > 0 and x < MAP_SIZE+1 and y < MAP_SIZE+1) then
                through = true
            elseif not visited[get_index(x, y, MAP_SIZE)] then
                through = true
            end
            if through then
                -- Normalized distance from center (-1 to 1 range roughly)
                local dx = (x - cx) / rx
                local dy = (y - cy) / ry

                -- Add minor sine/cosine variation for an organic, wavy shoreline
                local noise = math.sin(x * 0.7) * math.cos(y * 0.7) * 0.15
                local distance = (dx * dx) + (dy * dy) + noise

                if distance <= 1.0 then
                    if x > 0 and y > 0 and x < MAP_SIZE+1 and y < MAP_SIZE+1 then
                        Save.map[get_index(x, y, MAP_SIZE)] = draw_tiles[math.random(#draw_tiles)]
                        visited[get_index(x, y, MAP_SIZE)] = true
                        limit = limit + 1
                        if limit >= tile_n then
                            return nil, nil, true
                        end
                    end
                end
            end
        end
    end
    return limit, visited, false
end

local function normalize_keep_path(path)
    if type(path) == "table" then
        local keys = {}
        for i = 1, #path do
            local key = path[i]
            if key == nil then
                return nil
            end
            -- Reject NaN table keys
            if type(key) == "number" and key ~= key then
                return nil
            end
            keys[i] = key
        end
        return #keys > 0 and keys or nil
    end

    if type(path) == "string" then
        local keys = {}
        for key in path:gmatch("[^.]+") do
            keys[#keys + 1] = key
        end
        return #keys > 0 and keys or nil
    end

    return nil
end

--[[ClearTableWithKeep(state, {
    --    "random",                 -- shorthand for { "random" }
    --    "notall.all",             -- shorthand for { "notall", "all" }
    --    { "notall.all" },         -- literal key containing a dot
    --    { "users", 1, "name" },   -- nested path with an integer key
    --})]]--

function ClearTableWithKeep(clear_table, keep)
    if type(clear_table) ~= "table" then
        return
    end

    keep = keep or {}
    local preserved = {}

    for _, path in ipairs(keep) do
        local keys = normalize_keep_path(path)
        if keys then
            local value = clear_table

            for _, key in ipairs(keys) do
                if type(value) ~= "table" then
                    value = nil
                    break
                end

                value = rawget(value, key)
            end

            if value ~= nil then
                preserved[#preserved + 1] = {
                    keys = keys,
                    value = value,
                }
            end
        end
    end

    -- Clear top-level keys
    for key in next, clear_table do
        rawset(clear_table, key, nil)
    end

    -- Restore preserved values
    for _, entry in ipairs(preserved) do
        local current = clear_table
        local valid = true

        for i = 1, #entry.keys - 1 do
            local key = entry.keys[i]
            local child = rawget(current, key)

            if child == nil then
                child = {}
                rawset(current, key, child)
            elseif type(child) ~= "table" then
                valid = false
                break
            end

            current = child
        end

        if valid then
            rawset(current, entry.keys[#entry.keys], entry.value)
        end
    end
end

local function generate_map()
    -- list what you want to keep
    ClearTableWithKeep(Save, {"planets", "PlanetChoice", "PlanetsGenerated"})

    Save.gamename = get_planet_name()
    love.window.setTitle(Save.gamename)
    Save.mapx = MAP_SIZE/2
    Save.mapy = MAP_SIZE/2

    local ground_tiles = tiles_with_prefix("ground")
    Save.map={}
    Save.roads = {}
    for x =-MaxPieceSize, MAP_SIZE do
        Save.roads[x] = {}
    end
    Save.BuiltRoad = 0

    for x=1, MAP_SIZE do
        for y=1, MAP_SIZE do
            Save.map[get_index(x, y, MAP_SIZE)] = ground_tiles[math.random(#ground_tiles)]
        end
    end

    local water_ratio = calculate_property_ratio("Water")*MAX_WATER
    local water_tile_n = water_ratio * MAP_SIZE * MAP_SIZE
    if water_tile_n > 0 then
        local visited = {}
        ---@diagnostic disable-next-line
        local tiles = 0
        local breakout_limit
        local draw_tiles = tiles_with_prefix("water")
        repeat
            local width = math.floor(MAP_SIZE*random_float(MIN_LAKE_SIZE, MAX_LAKE_SIZE))
            local height = math.floor(MAP_SIZE * random_float(MIN_LAKE_SIZE, MAX_LAKE_SIZE))
            ---@diagnostic disable-next-line
            tiles, visited, breakout_limit = generate_lake(
                    math.random(-width,MAP_SIZE+width),
                    math.random(-height,MAP_SIZE+height),
                    width,
                    height,
                    tiles,
                    visited,
                    water_tile_n,
                    draw_tiles)
        until breakout_limit
    end

    local free_lookup = {}
    local visited = {}
    local free_tiles = 0
    for x = 1, MAP_SIZE do
        for y = 1, MAP_SIZE do
            if has_value(ground_tiles, Save.map[get_index(x, y, MAP_SIZE)]) then
                free_lookup[#free_lookup+1] = {x=x,y=y}
                free_tiles = free_tiles + 1
            else
                visited[get_index(x, y, MAP_SIZE)] = true
            end
        end
    end

    -- this is actually wrong but works, at least the side(the mean value calc) should be squared but who cares
    local mountain_ratio = calculate_property_ratio("Volcanism")*MAX_VOLCANO
    local volcano1 = find_pieces_with_prefix("volcano")[1]
    local amount_of_mountains = mountain_ratio*free_tiles/( (volcano1.size_min+volcano1.size_max)/2 )
    local mean_of_sizes = (volcano1.size_min+volcano1.size_max)/2

    Save.structure_locations = {}

    Save.structures = {}
    local mountain_tile = tiles_with_prefix("mountain")[1]
    local volcano_tile = tiles_with_prefix("volcano")[1]
    if amount_of_mountains > 0 then
        for _ = 1, amount_of_mountains do
            local mountain = {}
            local free
            local used = {}
            local fits
            repeat
                local noise
                repeat
                    noise = make_noise_volc(#free_lookup)
                until not used[noise]
                used[noise] = true -- this should be done when it checks that it fits not immediately, but it works
                free = free_lookup[noise]

                mountain.size = math.random(volcano1.size_min,volcano1.size_max)
                fits = true
                for x=free.x, math.min(MAP_SIZE,free.x+mountain.size-1) do
                    for y=free.y, math.min(MAP_SIZE,free.y+mountain.size-1) do
                        if visited[get_index(x, y, MAP_SIZE)] then
                            fits = false
                        end
                    end
                end
            until fits

            local each = 1/VOLCANISM
            local mountainfull = math.random(each)
            if mountainfull == 1 then
                mountain.tile = volcano_tile
                mountain.name = "Volcano"..mountain.size.."x"..mountain.size

                mountain.refresh_resources = {}
                mountain.refresh_resources["sulphur"] = mountain.size/mean_of_sizes*0.5*MaxResources*calculate_property_ratio_plus_one("Mineral Richness")*2
            else
                mountain.tile = mountain_tile
                mountain.name = "Mountain"..mountain.size.."x"..mountain.size

                local index1 = math.random(1, #MountainResourceNames)
                local index2
                repeat
                    index2 = math.random(1, #MountainResourceNames)
                until index2 ~= index1
                local name1 = MountainResourceNames[index1]
                local name2 = MountainResourceNames[index2]
                mountain.refresh_resources = {}
                mountain.refresh_resources[name1] = mountain.size/mean_of_sizes*0.5*MaxResources*calculate_property_ratio_plus_one("Mineral Richness")
                mountain.refresh_resources[name2] = mountain.size/mean_of_sizes*0.5*MaxResources*calculate_property_ratio_plus_one("Mineral Richness")
            end
            mountain.x = free.x
            mountain.y = free.y
            Save.structure_locations[get_index(free.x, free.y, MAP_SIZE)] = #Save.structures+1
            Save.structures[#Save.structures+1] = mountain

            for x=free.x, math.min(MAP_SIZE,free.x+mountain.size-1) do
                for y=free.y, math.min(MAP_SIZE,free.y+mountain.size-1) do
                    visited[get_index(x, y, MAP_SIZE)] = true
                    free_tiles = free_tiles - 1
                    AddRoad(x,y)
                end
            end
        end
    end
    local free_lookup_mountains = {}
    for x = 1, MAP_SIZE do
        for y = 1, MAP_SIZE do
            if not visited[get_index(x, y, MAP_SIZE)] then
                free_lookup_mountains[#free_lookup_mountains +1] = { x=x, y=y}
            end
        end
    end

    local all_pieces = {}
    local forests = find_pieces_with_prefix("forest")
    for i=1, #forests do
        all_pieces[#all_pieces+1] = forests[i]
    end
    local trees = find_pieces_with_prefix("tree")
    for i=1, #trees do
        all_pieces[#all_pieces+1] = trees[i] --2.33 with 3 and 2.25 with 4
    end
    local sum_of_means = 0
    for i=1, #all_pieces do
        sum_of_means = sum_of_means + mean_value({all_pieces[i].size_min, all_pieces[i].size_max})
    end
    local final_mean = sum_of_means / #all_pieces

    -- this is actually wrong but works, at least the side (final_mean) should be squared but who cares
    local forest_ratio = calculate_property_ratio("Vegetation")*MAX_VEGETATION
    local amount_of_trees = forest_ratio*free_tiles/final_mean*0.1

    if amount_of_trees > 0 then
        for _ =1, amount_of_trees do
            local tree = {}
            local free
            local used = {}
            local piece
            local fits
            repeat
                local noise
                repeat
                    noise = make_noise_veg(#free_lookup_mountains)
                until not used[noise]
                used[noise] = true  -- this should be done when it checks that it fits not immediately, but it works
                free = free_lookup_mountains[noise]

                local index = math.random(#all_pieces)
                -- Add noise: shift by -1, 0, or +1
                local noise2 = math.random(-1, 1)
                local targetIndex = clamp(index + noise2, 1, #all_pieces)

                piece = all_pieces[targetIndex]
                tree.size = math.random(piece.size_min, piece.size_max)

                tree.refresh_resources = {}
                if string.sub(piece.name,1,string.len("tree")) == "tree" then
                    tree.refresh_resources["oak"] = tree.size/final_mean*0.5*MaxResources*0.66
                elseif string.sub(piece.name,1,string.len("forest")) == "forest" then
                    tree.refresh_resources["oak"] = tree.size/final_mean*0.5*MaxResources

                end
                tree.name = piece.name.." "..tree.size.."x"..tree.size --overshadowing .name

                fits = true
                for x=free.x, math.min(MAP_SIZE,free.x+tree.size-1) do
                    for y=free.y, math.min(MAP_SIZE,free.y+tree.size-1) do
                        if visited[get_index(x, y, MAP_SIZE)] then
                            fits = false
                        end
                    end
                end
            until fits

            local tiles = tiles_with_prefix(piece.name)
            tree.tile = tiles[math.random(#tiles)]

            tree.x = free.x
            tree.y = free.y
            Save.structure_locations[get_index(free.x, free.y, MAP_SIZE)] = #Save.structures+1
            Save.structures[#Save.structures+1] = tree

            for x=free.x, math.min(MAP_SIZE,free.x+tree.size-1) do
                for y=free.y, math.min(MAP_SIZE,free.y+tree.size-1) do
                    visited[get_index(x, y, MAP_SIZE)] = true
                    free_tiles = free_tiles - 1
                    AddRoad(x,y)
                end
            end
        end
    end

    local all_pieces_tree = {}
    local forests2 = find_pieces_with_prefix("forest")
    for i=1, #forests2 do
        all_pieces_tree[#all_pieces_tree +1] = forests2[i]
    end
    local trees2 = find_pieces_with_prefix("tree")
    for i=1, #trees2 do
        all_pieces_tree[#all_pieces_tree +1] = trees2[i] --2.33 with 3 and 2.25 with 4
    end
    local mountains = find_pieces_with_prefix("mountain")
    for i=1, #mountains do
        all_pieces_tree[#all_pieces_tree +1] = mountains[i] --2.33 with 3 and 2.25 with 4
    end
    local volcanos = find_pieces_with_prefix("volcano")
    for i=1, #volcanos do
        all_pieces_tree[#all_pieces_tree +1] = volcanos[i] --2.33 with 3 and 2.25 with 4
    end
    local sum_of_means2 = 0
    for i=1, #all_pieces_tree do
        sum_of_means2 = sum_of_means2 + mean_value({ all_pieces_tree[i].size_min, all_pieces_tree[i].size_max})
    end
    local final_mean2 = sum_of_means2 / #all_pieces_tree

    local count = 0
    for _ in pairs(Save.structure_locations) do
        count = count + 1
    end

    -- may not be perfect
    local monster_amount = MAX_MONSTERS*count* final_mean2 ^2/MonsterSide^2
    monster_amount = math.min(MAX_MONSTERS*count, monster_amount)
    monster_amount = calculate_property_ratio("Biodiversity") * monster_amount

    local keys = {}
    for k, _ in pairs(Save.structure_locations) do
        keys[#keys + 1] = k
    end

    Save.RadiationLevel = 7 --property_level("Radiation")

    local created_monsters = 0
    repeat
        if #keys == 0 then break end
        local base_index = math.random(1, #keys)

        local offset = 0
        ---@diagnostic disable-next-line
        if math.noise then-- luacheck: ignore
            -- Note: passing a random base_index to math.noise makes it act like random numbers.
            -- If you want true smooth noise wandering, use a persistent counter/time variable instead!
            ---@diagnostic disable-next-line
            offset = math.floor(math.noise(base_index) * 3)-- luacheck: ignore
        end

        local final_index = math.max(1, math.min(base_index + offset, #keys))

        local structure = Save.structures[Save.structure_locations[keys[final_index]]]
        table.remove(keys, final_index)

        -- if monsterside fits structure sides
        if structure.size >= MonsterSide then
            created_monsters = created_monsters + 1

            local base = math.random(1, MonsterNumber)
            local noise = (math.random() - 0.5) * 0.4 -- Adds slight variation (-0.2 to +0.2)
            local monster_roll = math.max(1.0, math.min(3.0, base + noise))
            local monster_tile = MonsterTiles[Save.RadiationLevel][math.floor(monster_roll)]

            -- Maximum limit for your grid
            local max_limit = structure.size - MonsterSide
            -- Pick a base position
            local base_x = math.random(0, max_limit)
            local base_y = math.random(0, max_limit)
            -- Add integer noise (-1, 0, or +1 tile shift)
            local noise_x = math.random(-1, 1)
            local noise_y = math.random(-1, 1)
            -- Calculate final position and clamp it so it never goes out of bounds
            local posx = math.floor(math.max(0, math.min(max_limit, base_x + noise_x)))
            local posy = math.floor(math.max(0, math.min(max_limit, base_y + noise_y)))
            local monster = {power_level=monster_tile.i, posx=posx, posy=posy, size = MonsterSide}

            local list_len = #Save.structures+1
            structure.connected_monster = list_len
            Save.structures[list_len] = monster
        end

    until created_monsters >= monster_amount

    Save.TemperatureLevel = property_level("Temperature")
    Save.BuiltFirst = false
    Save.BuildingMine = false
    Save.mine_locations = {}
    Save.mines = {}
    -- mine locations in Save.mine_locations -> Save.structures, and Save.mines.

    Save.CardInventory = {}
    local _, suit, rank = CardDeck:getRandomCard()
    Save.CardInventory[1] = {}
    Save.CardInventory[1].rank = rank
    Save.CardInventory[1].suit = suit
    local _, suit2, rank2 = CardDeck:getRandomCard()
    Save.CardInventory[2] = {}
    Save.CardInventory[2].rank = rank2
    Save.CardInventory[2].suit = suit2
end

local function calculate_planet_pos(i, x, y, scale)
    local posx = (Buttons[2][1].width/scale+Save.planets[i].x*(ScreenWidth/scale-Buttons[2][1].width/scale-x))/ScreenWidth
    local posy = (Save.planets[i].y*(ScreenHeight/scale-y))/ScreenHeight
    return posx, posy
end

local function reset_options()
    DEFSCREENSPACE = 88
    set_screen_dimension()
end

local function save_options()
    SaveData(OPTIONSFILE, DEFSCREENSPACE..DELIMITER.." ")
end

local function load_option_values()
    local contents = LoadData(OPTIONSFILE)
    contents = split(contents, DELIMITER)
    DEFSCREENSPACE = tonumber(contents[1])
    set_screen_dimension()
end

local function set_options()
    set_screen_dimension()
    RefreshState()
end

local function load_options()
    if love.filesystem.getInfo(OPTIONSFILE) == nil then
        reset_options()
        save_options()
    else
        load_option_values()
    end
    set_options()
end

local function open_options_page()
    local words = split(SpecialButtons.WindowScaleButton.text, " ")
    words[4] = tostring(DEFSCREENSPACE)
    SpecialButtons.WindowScaleButton.text = table.concat(words," ")

    change_page(8)
end

local function start_game()
    if Save.PlanetsGenerated then
        generate_map()
        Save.MapGenerated = true
        Save.Loaded = true
        continuegame()
    end
end

-- 0: normal operation
-- 1: overflow (no changes made)
-- 2: underflow (no changes made)  USE THESE
function ExchangeBetweenBases(fromMine, toMine, material, amount)
    -- Step 1: Try to remove material from the source base
    local res1 = ChangeMaterial(fromMine, material, -amount)
    if res1 ~= 0 then
        -- Source base had an underflow (not enough resources) or other error
        return res1
    end

    -- Step 2: Try to add the material to the target base
    local res2 = ChangeMaterial(toMine, material, amount)
    if res2 ~= 0 then
        -- Target base hit an overflow!
        -- Rollback: give the material back to the source base.
        ChangeMaterial(fromMine, material, amount)
        return res2 -- Returns 1 (overflow)
    end

    -- Transfer completed successfully between both bases
    return 0
end

function round_to(val, decimals)
    local places = math.floor(decimals or DECIMALS or 2)
    if places < 0 then places = 0 end
    if places > 6 then places = 6 end

    local scale = 10 ^ places
    if val >= 0 then
        return math.floor(val * scale + 0.5) / scale
    else
        return math.ceil(val * scale - 0.5) / scale
    end
end
-- 0 normal operation, 1 overflow so not deposited, 2 underflow so not withdrawn USE THESE
function ChangeMaterial(mine, material, amount)
    amount = round_to(amount)
    if amount > 0 and mine.silos.overflow then return 1 end
    if amount < 0 and (not mine.resources[material] or mine.resources[material] < -amount) then return 2 end
    if amount == 0 then return 0 end

    mine.resources[material] = round_to((mine.resources[material] or 0) + amount)
    if mine.resources[material] <= 0 and not mine.refresh_resources[material] then mine.resources[material] = nil end

    mine.silos.stored = round_to(mine.silos.stored + amount)
    if mine.silos.stored < mine.silos.storage then mine.silos.overflow = false
    else mine.silos.overflow = true end

    return 0
end

local function show_dialog(type, params)
    State.dialog_type = type
    State.dialog_param = params
    if type == "save" then
        DialogPrompt.text = "Give the save name, please."
    elseif type == "change_window_scale" then
        DialogPrompt.text = "Give the window scale percentage from the screen ["..MINIMUM_SCREEN_SCALE.."-100], please."
    elseif type == "admin_tools" then
        DialogPrompt.text = "Give an admin command, please."
    elseif type == "build_mine" then
        DialogPrompt.text = "Give the name for this bold mining venture, please."
    elseif type == "change_card" then
        DialogPrompt.text = "You can have "..MAXCARDS.." cards. Right now you have "..#Save.CardInventory..". Choose one:\n"
        for i=1, #Save.CardInventory do
            DialogPrompt.text = DialogPrompt.text.."\""..Save.CardInventory[i].rank.." of "..Save.CardInventory[i].suit.."\", "
            if i%4 == 0 then
                DialogPrompt.text = DialogPrompt.text.."\n"
            end
        end
    elseif type == "change_mine_name" then
        DialogPrompt.text = "Rename "..State.ChosenMine.name..", please."
    elseif type == "transfer_resources_mat" then
        DialogPrompt.text = "Choose the resource in the origin mine to transfer, please.\nAvailable materials: "
        local total_items = 0
        for _, amount in pairs(State.DialogBuild[1].resources) do
            if amount > 0 then
                total_items = total_items+1
            end
        end
        if total_items == 0 then
            DialogPrompt.text = DialogPrompt.text.."none"
        else
            local newlines = 0
            for material, amount in pairs(State.DialogBuild[1].resources) do
                if amount > 0 then
                    newlines = newlines +1
                    if newlines%8 == 0 then DialogPrompt.text = DialogPrompt.text.."\n" end
                    DialogPrompt.text = DialogPrompt.text..material..", "
                end
            end
        end
    elseif type == "transfer_resources_amount" then
        local maximum = State.DialogBuild[2].silos.storage-State.DialogBuild[2].silos.stored
        local maximum_mine = 2
        if State.DialogBuild[1].resources[State.DialogBuild[4]] < maximum then
            maximum = State.DialogBuild[1].resources[State.DialogBuild[4]]
            maximum_mine = 1
        end
        if maximum < 0 then maximum = 0 end
        DialogPrompt.text = "Choose the amount of "..State.DialogBuild[4].." to transfer [0-"..FormatNumber(maximum, DECIMALS).."], please.\n"
        if maximum_mine == 2 then
            DialogPrompt.text = DialogPrompt.text..FormatNumber(maximum, DECIMALS).." is the maximum amount of space left in the destination!"
        else
            DialogPrompt.text = DialogPrompt.text..FormatNumber(maximum, DECIMALS).." is the amount of material in the origin and fits destination fine."
        end
        State.DialogBuild[6] = maximum
    end
    change_page(7, true)
end

local function process_dialog()
    if State.dialog_type == "save" then
        save_n(State.dialog_param.number)
    elseif State.dialog_type == "change_window_scale" then
        local number = tonumber(DialogEntry.text)
        if type(number) == "number" then
            if number < MINIMUM_SCREEN_SCALE then
                number = MINIMUM_SCREEN_SCALE
            elseif number > 100 then
                number = 100
            end
            DEFSCREENSPACE = number

            set_screen_dimension()
            Refresh_options_window()
        end
    elseif State.dialog_type == "build_mine" then
        if DialogEntry.text ~= "" then
            local mine = {}
            mine.name = DialogEntry.text
            mine.size = MineSide

            local minex = Save.mapx+State.dialog_param.x
            local miney = Save.mapy+State.dialog_param.y

            mine.x = minex
            mine.y = miney

            mine.resources = {}

            generate_refresh_resources(mine)

            for material, _ in pairs(mine.refresh_resources) do
                mine.resources[material] = 0
            end

            mine.silos = {}
            mine.silos.stored = 0
            mine.silos.storage = SILO_STORAGE
            mine.silos.amount = 0

            for x=mine.x, mine.x+mine.size-1 do
                for y=mine.y, mine.y+mine.size-1 do
                    AddRoad(x,y)
                end
            end

            mine.card = {}
            mine.card.suit = "background"
            mine.card.rank = 1

            if not Save.mines then Save.mines = {} end
            Save.mines[#Save.mines+1] = mine -- there's xy checkup and then there's simple list
            Save.mine_locations[get_index(minex, miney, MAP_SIZE)] = #Save.structures+1
            Save.structures[#Save.structures+1] = mine
            Save.BuiltFirst = true
        end
        Save.BuildingMine = false
        ActionOn = false
    elseif State.dialog_type == "admin_tools" then
        ActionOn = false
        local args = split(DialogEntry.text)
        if args[1] == "quit" then
            quitmessage()
        elseif args[1] == "mm" then
            Ignore_return_from_dialog = true
            change_page(2)
            generate_planets()
            start_game()
            newmine()
        elseif args[1] == "nm" then
            newmine()
        elseif args[1] == "t" then
            if args[2] then
                for _=1, tonumber(args[2]) do
                    EnterTurn()
                end
            else
                EnterTurn()
            end
        elseif args[1] == "road" then
            if not ShowRoad then
                ShowRoad = true
            else
                ShowRoad = false
            end
        elseif args[1] == "m" then
           Ignore_return_from_dialog = true
           change_page(2)
           generate_planets()
           start_game()
        end
    elseif State.dialog_type == "change_card" then
        ActionOn = false
        local vars = split(DialogEntry.text)
        local rank
        local suit
        if #vars >= 3 and vars[2] == "of" then
            rank = tonumber(vars[1])
            suit = string.lower(vars[3])
        end
        local found_card = false
        for i=1, #Save.CardInventory do
            if Save.CardInventory[i].rank == rank and Save.CardInventory[i].suit == suit then
                found_card = true
            end
        end
        if found_card then
            State.ChosenMine.card.rank = rank
            State.ChosenMine.card.suit = suit
        end
    elseif State.dialog_type == "change_mine_name" then
        if DialogEntry.text ~= "" then
            State.ChosenMine.name = DialogEntry.text
        end
    elseif State.dialog_type == "transfer_resources_mat" then
        State.DialogBuild[3] = false
        for material, amount in pairs(State.DialogBuild[1].resources) do
            if string.lower(DialogEntry.text) == material and amount > 0 then
                State.DialogBuild[3] = true
                State.DialogBuild[4] = material
                Ignore_return_from_dialog = true
                break
            end
        end
    elseif State.dialog_type == "transfer_resources_amount" then
        local amount = tonumber(DialogEntry.text)
        if amount then
            if amount < 0 then amount = 0
            elseif amount > State.DialogBuild[6] then amount = State.DialogBuild[6] end

            local result = ExchangeBetweenBases(State.DialogBuild[1], State.DialogBuild[2], State.DialogBuild[4], amount)
            if result == 1 then
                love.window.showMessageBox("No Action", "No action because "..State.DialogBuild[2].name.." would overflow", {"OK"}, "info", true)
            elseif result == 2 then
                love.window.showMessageBox("No Action", "No action because "..State.DialogBuild[1].name.." would underflow", {"OK"}, "info", true)
            else
                love.window.showMessageBox("Resource Transfer Successful", "Moved "..FormatNumber(amount, DECIMALS).." of "..State.DialogBuild[4].." from "..State.DialogBuild[1].name.." to "..State.DialogBuild[2].name, {"OK"}, "info", true)
            end
        else
            love.window.showMessageBox("No Action", "No action because input is not a number", {"OK"}, "info", true)
        end
    end
end

function ClearDialogParams()
    State.dialog_type = nil
    State.dialog_param = nil
    State.DialogBuild = {}
end
local function end_dialog(ok_press, cancel_press)
    local dialog_end = State.dialog_type
    if not Ignore_return_from_dialog then
        change_page(State.dialog_leaf, true)
    end
    Ignore_return_from_dialog = false
    if ok_press then -- construct State.DialogBuild[#State.DialogBuild+1] until do it all from it at the last nest or use the values in it between these calls
        if State.dialog_type == "transfer_resources_mat" then
            if not State.DialogBuild[3] then
                show_dialog("transfer_resources_mat")
            else
                show_dialog("transfer_resources_amount")
            end
        else
            ClearDialogParams()
        end
    elseif cancel_press then
        if State.dialog_type == "build_mine" then
            Save.BuildingMine = false
            ActionOn = false
        elseif State.dialog_type == "admin_tools" then
            ActionOn = false
        elseif State.dialog_type == "change_card" then
            ActionOn = false
        elseif State.dialog_type == "transfer_resources_mat" then
            ActionOn = false
            Flags.TransferringResources = false
        end
        ClearDialogParams()
    end
    if dialog_end == "transfer_resources_amount" then
        ActionOn = false
        Flags.TransferringResources = false
    end
end

local function dialog_accept()
    process_dialog()
    end_dialog(true, _)
end

local function dialog_cancel()
    end_dialog(false, true)
end

local function menu_cancel_options()
    load_options()
    backtomain()
end

local function menu_save_options()
    save_options()
    backtomain()
end

Refresh_options_window = function()
    set_options()
    open_options_page()
end

local function menu_reset_options()
    reset_options()
    Refresh_options_window()
end

local function optionwindow()
    open_options_page()
end

local function menu_change_window_scale()
    show_dialog("change_window_scale")
end

local function save_file(i)
    if Save.PlanetsGenerated then
        local pressedbutton = love.window.showMessageBox("Want to save slot "..i.."?", "Old data will be lost.", {"OK", "No!", enterbutton = 2}, "warning", true)
        if pressedbutton == 1 then
            show_dialog("save", {number=i})
        end
    end
end

function OpenMine(mine)
    State.ChosenMine = mine
    change_page(9)
end

function PrepareTurn()
    if State.TurnWon then
        PrepColor = {math.random(), math.random(), math.random(), 1}
        State.TurnWon = false
        State.MemoryGame = MemoryGame:new()
    end
    change_page(10)
end

function EnterTurn()
    if Save.mines then
        for i=1, #Save.mines do
            local mine = Save.mines[i]
            for material, amount in pairs(mine.refresh_resources) do
                local check_overflow = ChangeMaterial(mine, material, amount)
                if check_overflow == 1 then break end
            end
        end
    end

    Save.BuiltRoad = 0

    change_page(6)
end

function FormatNumber(num, decimalplaces)
    local str = string.format("%."..decimalplaces.."f", num)
    -- Only strip trailing zeros if a decimal point actually exists in the string
    if str:find("%.") then
        str = str:gsub("0+$", ""):gsub("%.$", "")
    end
    return str
end

-- Function to check if two roads are connected
function AreRoadsConnected(roads, startX, startY, targetX, targetY)
    -- 1. Verify that both start and target are actually roads
    if not roads[startX] or not roads[startX][startY] then return false end
    if not roads[targetX] or not roads[targetX][targetY] then return false end

    -- If start and target are the same place
    if startX == targetX and startY == targetY then return true end

    -- 2. Initialize the queue for BFS
    local queue = {}
    local head = 1
    local tail = 1

    -- Track visited coordinates to avoid infinite loops
    local visited = {}
    local function markVisited(x, y)
        if not visited[x] then visited[x] = {} end
        visited[x][y] = true
    end

    local function isVisited(x, y)
        return visited[x] and visited[x][y]
    end

    -- Push the starting position into the queue
    queue[tail] = {x = startX, y = startY}
    tail = tail + 1
    markVisited(startX, startY)

    -- Possible movement directions (Up, Down, Left, Right)
    local directions = {
        {x = 0, y = 1},   -- North
        {x = 0, y = -1},  -- South
        {x = 1, y = 0},   -- East
        {x = -1, y = 0}   -- West
    }

    -- 3. Run the BFS loop
    while head < tail do
        local current = queue[head]
        head = head + 1

        -- Check if we reached the target
        if current.x == targetX and current.y == targetY then
            return true
        end

        -- Check all 4 neighboring directions
        for _, dir in ipairs(directions) do
            local nx, ny = current.x + dir.x, current.y + dir.y

            -- Check if the neighbor exists, is a road, and hasn't been visited yet
            if roads[nx] and roads[nx][ny] and not isVisited(nx, ny) then
                markVisited(nx, ny)
                queue[tail] = {x = nx, y = ny}
                tail = tail + 1
            end
        end
    end

    -- If the queue empties without finding the target, no path exists
    return false
end

function AddRoad(x, y)
    Save.roads[x][y] = true
end

function BuildRoad()
    if not ActionOn then
        ActionOn = true
        BuildingRoad = true
        Changers.OldOne = Changers.RoadButton.text
        Changers.RoadButton.text = "Stop building road"
        Changers.RoadButton.focus = true
    elseif Changers.RoadButton.text == "Stop building road" then
        Changers.RoadButton.text = Changers.OldOne
        ActionOn = false
        BuildingRoad = false
        Changers.RoadButton.focus = false
    end
end

function ChangeCard()
    if not ActionOn then
        ActionOn = true
        show_dialog("change_card")
    end
end

CardDeck = {
    SUITS = {"clubs", "diamonds", "hearts", "spades"},
    -- We define standard ranks from 2 to 14 (where 14 is the Ace)
    MIN_RANK = 2,
    MAX_RANK = 14,
    JOKER_COUNT = 4,

    tiles = {
        suits = {},
        jokers = {},
        background = nil
    },

    pool = {}
}

function CardDeck:init()
    for _, suit in ipairs(self.SUITS) do
        self.tiles.suits[suit] = {}
    end

    local suitRows = { clubs = 1, diamonds = 2, hearts = 3, spades = 4 }

    for _, suit in ipairs(self.SUITS) do
        local row = suitRows[suit]
        for rank = self.MIN_RANK, self.MAX_RANK do
        -- Map your 2-14 rank system to columns 1-13 in your sprite sheet
        -- If Ace (14) is at column 13, and 2-13 are columns 1-12:
            local col
            if rank == 14 then
                col = 1 -- Ace maps to column 13
            else
                col = rank
            end

            local path = string.format("graphics/cards/row-%d-column-%d.png", row, col)
            local img = gfx.newImage(path)

            -- Store using 14 for Ace
            self.tiles.suits[suit][rank] = img

            table.insert(self.pool, {
                suit = suit,
                rank = rank,
                image = img
            })
        end
    end

    -- Load Jokers and Background normally...
    for i = 1, self.JOKER_COUNT do
        self.tiles.jokers[i] = gfx.newImage(string.format("graphics/cards/joker_%d.png", i))
        table.insert(self.pool, { suit = "joker", rank = i, image = self.tiles.jokers[i] })
    end

    self.tiles.background = gfx.newImage("graphics/cards/card_back.png")
end

-- Clean lookup: no rank shifting required when calling this
function CardDeck:getCard(suit, rank)
    if suit == "background" then
        return self.tiles.background
    elseif suit == "joker" then
        return self.tiles.jokers[rank]
    else
        return self.tiles.suits[suit][rank]
    end
end

function CardDeck:getRandomCard()
    local randomIndex = math.random(1, #self.pool)
    local selectedCard = self.pool[randomIndex]
    return selectedCard.image, selectedCard.suit, selectedCard.rank
end

MemoryGame = {}

function MemoryGame.new()
    local game = {
        gridSize = 10,
        totalPairs = 6,
        cards = {},          -- Array representing the board items
        flippedCards = {},   -- Indices of currently flipped cards (max 2)
        matchedPairs = 0,    -- Count of successfully matched pairs
        turns = 0,           -- Total turns taken (no limit)
        isLocked = false, -- Prevents clicking while checking a match
        bg = gfx.newImage("graphics/memgame/bg.png"),
        images = {},
        CardRatio = 0.05
    }
    game.x = ScreenWidth/2-game.totalPairs*game.CardRatio*ScreenWidth
    game.y = ScreenHeight/3
    for i=1, game.totalPairs do
        game.images[i] = gfx.newImage("graphics/memgame/"..i..".png")
    end
    setmetatable(game, { __index = MemoryGame })
    game:init()
    return game
end

function MemoryGame:init()
-- Define 6 pairs (using numbers 1 to 6)
    local baseItems = {1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6}

    for i = #baseItems, 2, -1 do
        local j = math.random(i)
        baseItems[i], baseItems[j] = baseItems[j], baseItems[i]
    end

    -- Build the card objects
    self.cards = {}
    for _, value in ipairs(baseItems) do
        table.insert(self.cards, {
            value = value,
            isFlipped = false,
            isMatched = false,
            img = self.images[value]
        })
    end

    self.flippedCards = {}
    self.matchedPairs = 0
    self.turns = 0
    self.isLocked = false
end

function MemoryGame:handleCardClick(index)
    if not ActionOn or PlayingMemoryGame then
        local card = self.cards[index]
        -- Ignore click if board is locked, card is already matched, or card is already flipped
        if self.isLocked or card.isMatched or card.isFlipped then
            return
        end

        ActionOn = true
        PlayingMemoryGame = true

        -- Flip the card
        card.isFlipped = true
        table.insert(self.flippedCards, index)

        -- If two cards are flipped, check for a match
        if #self.flippedCards == 2 then
            self.turns = self.turns + 1
            ActionOn = false
            PlayingMemoryGame = false
            self:checkForMatch()
        end
    end
end

function MemoryGame:checkForMatch()
    self.isLocked = true
    local firstIndex = self.flippedCards[1]
    local secondIndex = self.flippedCards[2]
    local card1 = self.cards[firstIndex]
    local card2 = self.cards[secondIndex]

    if card1.value == card2.value then
    -- Match found!
        card1.isMatched = true
        card2.isMatched = true
        self.matchedPairs = self.matchedPairs + 1

        --self:resetTurnState()
        self.flippedCards = {}
        self.isLocked = false

        -- Check for win condition
        if self.matchedPairs == self.totalPairs then
            self:triggerWinCondition()
        end
    else
    -- No match: flip them back after a delay
    -- Note: In a real game loop, you'd handle this timer via your engine's update delta time.
    -- This is a simulated delay block for logic structure:
        self:scheduleFlipBack(card1, card2, 1)
    end
end

function MemoryGame:resetTurnState()
    ActionOn = false
    if self.Waiting1 then
        self.Waiting1.isFlipped = false
        self.Waiting1 = nil
    end
    if self.Waiting2 then
        self.Waiting2.isFlipped = false
        self.Waiting2 = nil
    end
    self.flippedCards = {}
    self.isLocked = false
end

function MemoryGame.triggerWinCondition()
    State.TurnWon = true
end

function MemoryGame:scheduleFlipBack(card1, card2, dt) --, delaySeconds
-- Implement engine-specific coroutine or timer here.
-- Example placeholder for un-flipping after delay:
    ActionOn = true
    self.Waiting1 = card1
    self.Waiting2 = card2
    self.WaitingFlip = true
    self.WaitingTime = dt
end

function TransferMineResources()
    if not ActionOn then
        ActionOn = true
        Flags.TransferringResources = true
        State.DialogBuild = {}
        love.window.showMessageBox("Origin Mine", "Select a base to transfer from, please.", {"OK"}, "info", true)
    end
end

function ChangeMineName()
    show_dialog("change_mine_name")
end
function RefreshState()
    local _, _, displayIndex = love.window.getPosition()
    ---@type any
    local windowFlags = {resizable = false, borderless = false, centered = false, display = displayIndex}
    love.window.setMode(ScreenWidth, ScreenHeight, windowFlags)

    love.window.setTitle(Save.gamename)
    love.window.setVSync(-1)
    love.keyboard.setKeyRepeat(true)
    love.window.setIcon(love.image.newImageData("graphics/large_purple.png"))

    Canvas = gfx.newCanvas(ScreenWidth, ScreenHeight)

    local fontsize, _ = translatexy(MINIFONT, 0)
    MiniFont = gfx.newFont(fontsize)
    fontsize, _ = translatexy(SMALLFONT,0)
    SmallFont = gfx.newFont(fontsize)
    fontsize, _ = translatexy(BIGFONT, 0)
    BigFont = gfx.newFont(fontsize)

    local newgamebuttonw, newgamebuttonh = translatexy(0.25, 0.07)
    local _, newbuttonstarth = translatexy(0.5, 0.3)
    local _, newgamebuttonpadding = translatexy(0.5, 0.02)
    SpecialButtons = {}
    Buttons = {{}}
    Labels = {{}}
    Buttons[1] = {{size=1, text="Continue", x = ScreenWidth/2.0-newgamebuttonw/2.0, y = newbuttonstarth, width = newgamebuttonw, height=newgamebuttonh, call = continuegame}, {size=1, text="New Game", x = ScreenWidth/2.0-newgamebuttonw/2.0, y = newbuttonstarth+newgamebuttonh+newgamebuttonpadding, width = newgamebuttonw, height=newgamebuttonh, call = newgame},{size=1, text="Save Game", x = ScreenWidth/2.0-newgamebuttonw/2.0, y =  newbuttonstarth+2*newgamebuttonh+2*newgamebuttonpadding, width = newgamebuttonw, height=newgamebuttonh, call = save_game}, {size=1, text="Load Game", x = ScreenWidth/2.0-newgamebuttonw/2.0, y = newbuttonstarth+3*newgamebuttonh+3*newgamebuttonpadding, width = newgamebuttonw, height=newgamebuttonh, call = loadgame}, {size=1, text="Options", x = ScreenWidth/2.0-newgamebuttonw/2.0, y = newbuttonstarth+4*newgamebuttonh+4*newgamebuttonpadding, width = newgamebuttonw, height=newgamebuttonh, call = optionwindow}, {size=1, text="Help", x = ScreenWidth/2.0-newgamebuttonw/2.0, y = newbuttonstarth+5*newgamebuttonh+5*newgamebuttonpadding, width = newgamebuttonw, height=newgamebuttonh, call = helpwindow}, {size=1, text="Quit", x = ScreenWidth/2.0-newgamebuttonw/2.0, y = newbuttonstarth+6*newgamebuttonh+6*newgamebuttonpadding, width = newgamebuttonw, height=newgamebuttonh, call = quitgame}}
    Labels[1] ={}

    local newbuttonwidth, newbuttonheight = translatexy(0.23,0.05)
    local _, paddingy = translatexy(0.01,0.01)
    local _, startpaddingy = translatexy(0.1,0.1)
    Buttons[2] = {
        {size=1, text="Generate Star Map", x = 0, y = startpaddingy, width = newbuttonwidth, height=newbuttonheight, call = generate_planets},
        {size=1, text="Start Mining on Planet", x = 0, y = 1*newbuttonheight+1*paddingy+startpaddingy, width = newbuttonwidth, height=newbuttonheight, call = start_game},
        {size=1, text="Back to Main", x = 0, y = 2*newbuttonheight+2*paddingy+startpaddingy, width = newbuttonwidth, height=newbuttonheight, call = backtomain},
    }
    Labels[2] ={}
    State.star_of_dawn_scale = ScreenWidth/State.star_of_dawn:getWidth()*0.05

    Buttons[3] = {{}}
    local buttonwidth, buttonheight = translatexy(0.33, 0.05)
    local continuebuttonx, continuebuttony = translatexy(0.115, 0.035)
    local buttonpadding, _ = translatexy(0.01, 0)
    for i = 1, SAVEFILEAMOUNT do
        Buttons[3][i] = {size=1, text="Empty MAP File "..i, x = continuebuttonx, y = continuebuttony+buttonheight*i+buttonpadding*i, width = buttonwidth, height=buttonheight, call = save_file}
    end
    local amount = SAVEFILEAMOUNT+1
    Buttons[3][amount] = {size=1, text="Back to Main", x = continuebuttonx, y = continuebuttony+buttonheight*amount+buttonpadding*amount, width = buttonwidth, height=buttonheight, call = backtomain}
    Labels[3] ={}

    Buttons[4] = {{}}
    for i = 1, SAVEFILEAMOUNT do
        Buttons[4][i] = {size=1, text="Empty MAP File "..i, x = continuebuttonx, y = continuebuttony+buttonheight*i+buttonpadding*i, width = buttonwidth, height=buttonheight, call = load_n}
    end
    amount = SAVEFILEAMOUNT+1
    Buttons[4][amount] = {size=1, text="Back to Main", x = continuebuttonx, y = continuebuttony+buttonheight*amount+buttonpadding*amount, width = buttonwidth, height=buttonheight, call = backtomain}
    Labels[4] ={}

    local helpbuttonw, helpbuttonh = translatexy(0.3, 0.07)
    local _, helpbuttonstarty = translatexy(0, 0.1)
    local centeredx = ScreenWidth/2.0-helpbuttonw/2.0
    Buttons[5] = {{size=1, text="Back to Main", x = centeredx, y = helpbuttonstarty, width = helpbuttonw, height=helpbuttonh, call = backtomain}, {size=1, text="Scroll Up", x = centeredx, y = helpbuttonstarty+helpbuttonh, width = helpbuttonw, height=helpbuttonh, call = scrollhelpup}, {size=1, text="Scroll Down", x = centeredx, y = helpbuttonstarty+10*helpbuttonh, width = helpbuttonw, height=helpbuttonh, call = scrollhelpdown}}
    Labels[5] ={}

    local gamebuttonw, gamebuttonh = translatexy(0.115, 0.03)
    local wpadding, hpadding = translatexy(0.13,0.15)
    local _, barheight = translatexy(0.,0.05)
    Buttons[6] = {{size=2, text="Build First Mine", x = wpadding, y = barheight, width = gamebuttonw, height=gamebuttonh, call = newmine}, {size=2, text="Back to Main", x = 0, y = 1*gamebuttonh+hpadding, width = gamebuttonw/1.1, height=gamebuttonh, call = backtomain}, {size=2, text="Build Road x"..ROAD_PER_TURN.." per turn", x = 0, y = 2*gamebuttonh+hpadding, width = gamebuttonw*1.337, height=gamebuttonh, call = BuildRoad}, {size=2, text="Transfer Resources", x = 0, y = 3*gamebuttonh+hpadding, width = gamebuttonw*1.15, height=gamebuttonh, call = TransferMineResources}, {size=1, text="NEXT TURN", x = ScreenWidth-gamebuttonw*1.337, y = ScreenHeight-gamebuttonh*1.337, width = gamebuttonw, height=gamebuttonh, call = PrepareTurn}, }
    Labels[6] ={}
    SpecialButtons.FirstMineButton = Buttons[6][1]
    Changers.RoadButton = Buttons[6][3]

    State.dialog_width, State.dialog_height = translatexy(0.5, 0.4)
    local button_width, button_height = translatexy(0.115, 0.03)
    local padding, _ = translatexy(0.013, 0)
    Buttons[7] = {{size=2, text="OK", x = ScreenWidth/2+State.dialog_width/2-button_width, y = ScreenHeight/2+State.dialog_height/2-button_height, width = button_width, height=button_height, call = dialog_accept}, {size=2, text="CANCEL", x = ScreenWidth/2+State.dialog_width/2-button_width*2-padding, y = ScreenHeight/2+State.dialog_height/2-button_height, width = button_width, height=button_height, call = dialog_cancel},}
    Labels[7] ={{size=2, text="null dialog", color={0.5,0.25,0}, x = ScreenWidth/2-State.dialog_width/2+padding, y = ScreenHeight/2-State.dialog_height/2+padding}, {size=2, text="", color={0.5,0,0}, x = ScreenWidth/2-State.dialog_width/2+3*padding, y = ScreenHeight/2-padding}}

    DialogEntry = Labels[7][2]
    DialogPrompt = Labels[7][1]

    local button_width2, button_height2 = translatexy(0.2, 0.1)
    local padding2, _ = translatexy(0.077, 0)
    Buttons[8] = { { size=1, text="Cancel", x = padding2, y = ScreenHeight- button_height2 *1.5, width = button_width2, height = button_height2, call=menu_cancel_options}, { size=1, text="Save", x = padding2 +1.1* button_width2, y = ScreenHeight- button_height2 *1.5, width = button_width2, height = button_height2, call=menu_save_options}, { size=1, text="Reset", x = padding2 +2*1.1* button_width2, y = ScreenHeight- button_height2 *1.5, width = button_width2, height = button_height2, call=menu_reset_options}, { size=2, text="Window Scale Percentage: 50", x = padding2, y = button_height2 *5, width = button_width2 *1.1, height = button_height2 /2, call=menu_change_window_scale},}
    Labels[8] = {}

    SpecialButtons.WindowScaleButton = Buttons[8][4]

    local card_width, _ = translatexy(CARDWIDTHRATIO, 0)
    Buttons[9] = {{size=1, text="Back to Map", x = padding2, y = ScreenHeight- button_height2 *1.5, width = button_width2, height = button_height2, call=continuegame}, {size=2, text="Copy Card", x = ScreenWidth/2-card_width, y = ScreenHeight/2, width = card_width, height = button_height2, call=ChangeCard}, {size=2, text="Change Mine Name", x = ScreenWidth/1.337, y = ScreenHeight/9, width = card_width, height = button_height2, call=ChangeMineName}}
    Labels[9] = {}

    Buttons[10] = {{ size=1, text="GO TO NEXT TURN", x = padding2, y = ScreenHeight- button_height2 *1.5, width = button_width2*2, height = button_height2, call=EnterTurn}, {size=1, text="GO BACK TO OLD TURN", x = ScreenWidth-gamebuttonw*3, y = ScreenHeight-gamebuttonh*1.337, width = gamebuttonw*2.5, height=gamebuttonh, call=continuegame} }
    Labels[10] = {}
    SpecialButtons.HideTurnButton = Buttons[10][1]

    if love.filesystem.getInfo(SAVENAMEFILE) == nil then
        local names = {}
        for n=1,SAVEFILEAMOUNT do
            names[n] = "Unloaded File "..n
        end
        SaveData(SAVENAMEFILE, names)
    end
    local names = LoadData(SAVENAMEFILE)
    for n=1, SAVEFILEAMOUNT do
        if names[n] == nil then
            names[n] = "Unloaded File"
        end
        Buttons[3][n].text = names[n]
        Buttons[4][n].text = names[n]
    end

    for i=1,State.mainmenubgsamount do
        State.mainmenubgs[i] = gfx.newImage("graphics/mainmenu/"..i..".png")
    end

    for i=1,State.mainmenubgsamount do
        for j=1, State.mainmenurepeat do
            State.mainmenubgslocation[j+(i-1)*State.mainmenurepeat] = {i,randomgen:random(1,ScreenWidth-State.mainmenubgs[i]:getWidth()), randomgen:random(1,ScreenHeight-State.mainmenubgs[i]:getHeight())}
        end
    end
end

function love.textinput(key)
    if State.leaf == 7 then
        DialogEntry.text = DialogEntry.text..key
    end
end

function love.keypressed(key)
    if key == "tab" then
        if not ActionOn then
            ActionOn = true
            show_dialog("admin_tools")
        end
    elseif State.leaf == 7 then
        if key == "backspace" then
            local byteoffset = utf8.offset(DialogEntry.text, -1)

            if byteoffset then
                DialogEntry.text = string.sub(DialogEntry.text, 1, byteoffset - 1)
            end
        elseif key == "return" then
            dialog_accept()
        end
    end
end

function love.keyreleased(key, _, _)
    if key == "escape" then
        if not ActionOn then
            if State.leaf == 1 then
                quitmessage()
            else
                backtomain()
            end
        end
    end
end

local function print_to_debug(text)
    local width, height = translatexy(0, 1)
    gfx.setColor(0.5,0.2,0.1)
    local height2 = SmallFont:getHeight()
    gfx.rectangle("fill",0,height-height2,SmallFont:getWidth(text), height2)
    gfx.setFont(SmallFont)
    gfx.setColor(1,0,0)
    for _ =1, SMALLFONTDRAWS do
        gfx.print(text, width, height-height2)
    end
end

function love.mousemoved(x, y, _, _, _)
    find_hoovered_button(x, y)
    Currentx, Currenty = x, y
end

function clearSaveDirectory()
-- Guard against wiping the shared parent LOVE directory if identity isn't set
    if not love.filesystem.getIdentity() then
        error("love.filesystem identity must be set before clearing the save directory.")
    end

    local saveDir = love.filesystem.getSaveDirectory()

    local identity = IDENT
    if type(identity) ~= "string" or identity == "" then
        error("IDENT must be a non-empty string before clearing the save directory.")
    end

    local normalizedSaveDir = saveDir:gsub("[/\\]+$", "")
    local directoryName = normalizedSaveDir:match("([^/\\]+)$")
    if directoryName ~= identity then
        error("Save directory path does not match game identity.")
    end

    local function recursivelyDelete(item)
        -- 1. Detect symlinks first so we never recurse into a linked directory
        if love.filesystem.getInfo(item, "symlink") then
            love.filesystem.remove(item)
            return
        end

        -- 2. Skip items not backed directly by the save directory
        if love.filesystem.getRealDirectory(item) ~= saveDir then
            return
        end

        local info = love.filesystem.getInfo(item)
        if not info then return end

        if info.type == "directory" then
            for _, child in ipairs(love.filesystem.getDirectoryItems(item)) do
                recursivelyDelete(item .. "/" .. child)
            end
        end

        love.filesystem.remove(item)
    end

    for _, item in ipairs(love.filesystem.getDirectoryItems("")) do
        recursivelyDelete(item)
    end
end

local function reset_dirs()
    clearSaveDirectory()
    SaveData(VERSION_FILE, VERSION)
end

function love.load()
    local info = love.filesystem.getInfo(VERSION_FILE)
    if not info then
        reset_dirs()
    else
        local success, contained_version = pcall(LoadData, VERSION_FILE)
        --local contained_version = LoadData(VERSION_FILE)
        if not success then
            reset_dirs()
        elseif contained_version ~= VERSION then
            reset_dirs()
        end
    end

    Save.planets = {}
    Flags = {}
    Flags.TransferringResources = false

    State = { leaf = 1, old_leaf = 1, dialog_type = nil, dialog_param=nil, DialogBuild = nil, hoover = 0, logo = gfx.newImage("graphics/logo.png"), logo2 = gfx.newImage("graphics/logo2.png"), button_bg = nil, button_bg_quad = nil, button_bg_hover = nil, bg_tile = gfx.newImage("graphics/bg_tile.png"), banner = gfx.newImage("graphics/banner.png"), bannerx = gfx.newImage("graphics/red.png"), bannerm = gfx.newImage("graphics/yellow.png"), red_crystal = gfx.newImage("graphics/crystal.png"), helpbg = gfx.newImage("graphics/forest.png"), helppadding = 0.0, savedhelpprefix=0, xprefix=0, yprefix=0, lovepotion=gfx.newImage("graphics/potion.jpg"), sulphur_mining = gfx.newImage("graphics/sulphur_mining_PD.jpg"), horsehead_nebula = gfx.newImage("graphics/horsehead_PD.jpg"), new_machine = gfx.newImage("graphics/new_machine.png"), star_of_dawn = gfx.newImage("graphics/star_of_dawn.png"), star_of_dawn_scale = 0.0, aim = gfx.newImage("graphics/aim.png"), heart = gfx.newImage("graphics/heart.png"), MushroomWorker = gfx.newImage("graphics/mushroom_worker.png"), mainmenubgs = {}, mainmenubgslocation = {}, mainmenubgsamount= 10, mainmenurepeat = 10, dialog_width = 0, dialog_height = 0}
    Timers = {Map=MAPSPEEDSEC, Road=FLASHSEC, RoadFlash = false}

    local gradientData = love.image.newImageData(2, 1, 'rgba8', '\200\200\200' .. '\255' .. '\050\050\050' .. '\255')
    State.button_bg = gfx.newImage(gradientData)
    ---@diagnostic disable-next-line
    State.button_bg:setFilter('linear', 'linear')

    gradientData = love.image.newImageData(2, 1, 'rgba8', '\050\050\050' .. '\255' .. '\200\200\200' .. '\255')
    State.button_bg_hover = gfx.newImage(gradientData)
    ---@diagnostic disable-next-line
    State.button_bg_hover:setFilter('linear', 'linear')

    State.button_bg_quad = gfx.newQuad(0.5, 0, 1, 1, 2, 1)

    -- Save the name into pieces[] as well!!
    Tiles = {}
    Tiles[#Tiles+1]={i = #Tiles+1, name="ground1", obstacle = false}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/ground1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="ground2", obstacle = false}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/ground2.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="water1", obstacle = false}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/water1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="water2", obstacle = false}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/water2.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="forest1", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/forest1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="forest2", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/forest2.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="tree1", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/tree1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="tree2", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/"..i.."/tree2.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="mountain1", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/mountain1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="volcano1", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/volcano1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="mine1", obstacle = true}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/mine1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="road1", obstacle = false}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/road1.png")
    end
    Tiles[#Tiles+1]={i = #Tiles+1, name="roadmarker", obstacle = false}
    for i = 1, StatMax do
        Tiles[#Tiles][i] = gfx.newImage("graphics/terrain/roadmarker.png")
    end

    MineSide = 3
    MineTile = Tiles[tiles_with_prefix("mine")[1]][1]

    TreeResourceNames = {"oak"}
    MonsterResourceNames = {"meat", "bone", "blood", "leather", "venom"}
    MountainResourceNames =  {"sulphur", "gold", "iron", "copper", "tin", "aluminium", "obsidian", "rune", "zinc", "voidstone", "uranium"}
    AllNames = concatLists(TreeResourceNames, MonsterResourceNames, MountainResourceNames)
    ---@type table<string, love.Image>
    ResourceIcons = {}
    for i=1, #AllNames do
        ResourceIcons[AllNames[i]] = gfx.newImage("graphics/resources/"..AllNames[i]..".png")
    end

    MonsterTiles = {
        { -- rad level 1
            {i=1, },
            {i=2, },
            {i=3, },
        },
        { -- rad level 2
            {i=1, },
            {i=2, },
            {i=3, },
        },
        { -- rad level 3
            {i=1, },
            {i=2, },
            {i=3, },
        },
        { -- rad level 4
            {i=1, name = "Bat", tile = gfx.newImage("graphics/monsters/4/1.png"), resources={blood=0.5, leather=0.5}},
            {i=2, },
            {i=3, },
        },
        { -- rad level 5
            {i=1, name = "Frost Biter", tile = gfx.newImage("graphics/monsters/5/1.png"), resources={meat=0.5, bone=0.5}},
            {i=2, },
            {i=3, },
        },
        { -- rad level 6
            {i=1, name = "Dead Priest", tile = gfx.newImage("graphics/monsters/6/1.png"), resources={blood=0.8, bone=0.2}},
            {i=2, },
            {i=3, },
        },
        { -- rad level 7
            {i=1, name = "Hell Goat", tile = gfx.newImage("graphics/monsters/7/1.png"), resources={venom=1}},
            {i=2, name = "Shadow", tile = gfx.newImage("graphics/monsters/7/2.png"), resources={blood=1}},
            {i=3, name = "White Centaur", tile = gfx.newImage("graphics/monsters/7/3.png"), resources={meat=0.333, bone=0.333, leather=0.333}}
        }
    }
    MonsterNumber = 3
    MaxResources = 10
    MonsterSide = 2
    -- "meat", "bone", "blood", "leather", "venom"
    -- Radiation decides the type of monsters and biodiversity their amount
    -- current_size/mean_of_current_item_size*2resourcesfloat*MaxResources*mineralrichness is the amount of res for 2 metals
    -- give trees less than max float of 1.0 oak resource to make them less rich than forests

    --Hooveredx, Hooveredy = 0, 0

    CardDeck:init()
    State.TurnWon = true -- initializes turn game and becomes false

    load_options()
    --Random
    State.helppadding = ScreenWidth*0.2*0.1
end

function love.mousepressed(x, y, _, _, _)
    local max_width = 1 / TILERATIO
    local max_height = (1 / TILERATIO)/SCREENRATIO
    local mouse_x = x/ScreenWidth*max_width --math.floor these later with the shenanigans
    local mouse_y = y/ScreenHeight*max_height
    if State.leaf == 2 then
        for i=#Save.planets, 1, -1 do
            local xpos, ypos = calculate_planet_pos(i, State.star_of_dawn:getWidth(), State.star_of_dawn:getHeight(), State.star_of_dawn_scale)
            xpos, ypos = xpos*State.star_of_dawn_scale, ypos*State.star_of_dawn_scale
            if x > xpos*ScreenWidth and x < xpos*ScreenWidth+State.star_of_dawn_scale*State.star_of_dawn:getWidth() and y > ypos*ScreenHeight and y < ypos*ScreenHeight+State.star_of_dawn_scale*State.star_of_dawn:getHeight() then
                Save.PlanetChoice = i
                break
            end
        end
    elseif State.leaf == 6 then
        if ActionOn then
            if BuildingRoad and State.hoover == 0 then
                local xpos = Save.mapx+math.floor(mouse_x)
                local ypos = Save.mapy+math.floor(mouse_y)
                if Save.BuiltRoad < ROAD_PER_TURN and not Save.roads[xpos][ypos] then
                    Save.BuiltRoad = Save.BuiltRoad +1
                    AddRoad(xpos, ypos)
                end
            end
        end
    elseif State.leaf == 10 then
        ---@class MemoryGame
        ---@type MemoryGame
        local game = State.MemoryGame
        for i, _ in ipairs(game.cards) do
            if x>=game.x+(i-1)*game.CardRatio*ScreenWidth and x<game.x+(i)*game.CardRatio*ScreenWidth and y >= game.y and y < game.y+game.CardRatio*ScreenWidth then
                game:handleCardClick(i)
            end
        end
    end
end

function love.mousereleased(x, y, button, _, _)
    local max_width = 1 / TILERATIO
    local max_height = (1 / TILERATIO)/SCREENRATIO
    local mouse_x = x/ScreenWidth*max_width --math.floor these later with the shenanigans
    local mouse_y = y/ScreenHeight*max_height

    local button_found
    for _, item in pairs(Changers) do
        if item == Buttons[State.leaf][State.hoover] then
            button_found = true
        end
    end
    if not ActionOn or State.leaf == 7 or button_found then
        if button == 1 and State.hoover > 0 then
            if State.leaf == 3 or State.leaf == 4 then
                Buttons[State.leaf][State.hoover].call(State.hoover)
            elseif State.leaf == 6 and Buttons[State.leaf][State.hoover] == SpecialButtons.FirstMineButton and Save.BuiltFirst then
                local _ = 0
            elseif State.leaf == 10 and Buttons[State.leaf][State.hoover] == SpecialButtons.HideTurnButton and not State.TurnWon then
                local _ = 0
            else
                Buttons[State.leaf][State.hoover].call()
            end
        elseif State.leaf == 6 then
            if button == 1 then
                local found = false
                for xp=Save.mapx+math.floor(mouse_x-MineSide+1), Save.mapx+math.floor(mouse_x) do
                    for yp=Save.mapy+math.floor(mouse_y-MineSide+1), Save.mapy+math.floor(mouse_y) do
                        if Save.mine_locations[get_index(xp,yp,MAP_SIZE)] then
                            OpenMine(Save.structures[Save.mine_locations[get_index(xp,yp,MAP_SIZE)]])
                            found = true
                            break
                        end
                    end
                    if found then break end
                end
            end
        end
    elseif ActionOn then
        if State.leaf == 6 then
            if button == 1 and Save.BuildingMine then
                local xpos = math.floor(x/ScreenWidth*max_width-MineSide/2+0.5)
                local ypos = math.floor(y/ScreenHeight*max_height-MineSide/2+0.5)
                local minex = Save.mapx+xpos
                local miney = Save.mapy+ypos

                local water_tiles = tiles_with_prefix("water")
                local no_obstacles = true
                for xp=minex, minex+MineSide-1 do
                    for yp=miney, miney+MineSide-1 do
                        if has_value(water_tiles, Save.map[get_index(xp, yp, MAP_SIZE)]) then
                            no_obstacles = false
                        end
                    end
                end
                for xp=math.max(1, Save.mapx-MaxPieceSize), math.min(MAP_SIZE, Save.mapx+max_width) do
                    for yp=math.max(1, Save.mapy-MaxPieceSize), math.min(MAP_SIZE, Save.mapy+max_height) do
                        if Save.structure_locations[get_index(xp,yp,MAP_SIZE)] then
                            local structure = Save.structures[Save.structure_locations[get_index(xp,yp,MAP_SIZE)]]
                            for i=0, structure.size-1 do
                                for j=0, structure.size-1 do
                                    for minei=0, MineSide-1 do
                                        for minej=0, MineSide-1 do
                                            if minex+minei == xp+i and miney+minej == yp+j then
                                                no_obstacles = false
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                for xp=math.max(1, Save.mapx-MaxPieceSize), math.min(MAP_SIZE,Save.mapx+max_width) do
                    for yp=math.max(1, Save.mapy-MaxPieceSize), math.min(MAP_SIZE,Save.mapy+max_height) do
                        if Save.mine_locations[get_index(xp,yp,MAP_SIZE)] then
                            local structure = Save.structures[Save.mine_locations[get_index(xp,yp,MAP_SIZE)]]
                            for i=0, structure.size-1 do
                                for j=0, structure.size-1 do
                                    for minei=0, MineSide-1 do
                                        for minej=0, MineSide-1 do
                                            if minex+minei == xp+i and miney+minej == yp+j then
                                                no_obstacles = false
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                if not no_obstacles then
                    love.window.showMessageBox("Cannot build here", "Obstacle in the way", {"OK"}, "error", true)
                else
                    show_dialog("build_mine", {x=xpos,y=ypos})
                end
            elseif button == 1 and Flags.TransferringResources and State.hoover == 0 then
                local found
                if not found then -- luacheck: ignore
                    for xp=Save.mapx+math.floor(mouse_x-MineSide+1), Save.mapx+math.floor(mouse_x) do
                        for yp=Save.mapy+math.floor(mouse_y-MineSide+1), Save.mapy+math.floor(mouse_y) do
                            if Save.mine_locations[get_index(xp,yp,MAP_SIZE)] then
                                Check1 = "through "..math.random(9999999)
                                State.DialogBuild[#State.DialogBuild+1] = Save.structures[Save.mine_locations[get_index(xp,yp,MAP_SIZE)]]
                                if #State.DialogBuild == 1 then
                                    love.window.showMessageBox("Destination Mine", "Select a base to transfer to, please.", {"OK"}, "info", true)
                                end
                                found = true
                            end
                            if found then break end
                        end
                        if found then break end
                    end
                end
                if not found then
                    ActionOn = false
                    Flags.TransferringResources = false
                    love.window.showMessageBox("No Action", "Did not choose a mine!", {"OK"}, "warning", true)
                elseif #State.DialogBuild == 2 then
                    if State.DialogBuild[1] == State.DialogBuild[2] then
                        love.window.showMessageBox("No Action", "Chose same mine!", {"OK"}, "error", true)
                        ActionOn = false
                        Flags.TransferringResources = false
                    elseif not AreRoadsConnected(Save.roads, State.DialogBuild[1].x,State.DialogBuild[1].y,State.DialogBuild[2].x,State.DialogBuild[2].y) then
                        love.window.showMessageBox("No Route between Mines", "The mines are not connected by roads, mountains and trees.", {"OK"}, "error", true)
                        ActionOn = false
                        Flags.TransferringResources = false
                    else
                        show_dialog("transfer_resources_mat")
                    end
                end
            end
        end
    end
    State.hoover = 0
    find_hoovered_button(x, y)
end

function love.update(dt)
    if State.leaf == 6 then
        Timers.Map = Timers.Map - dt
        if Timers.Map < 0 then
            Timers.Map = MAPSPEEDSEC
            if love.keyboard.isDown('w') then
                Save.mapy = math.max(1, Save.mapy - 1)
            end
            if love.keyboard.isDown('s') then
                local visible_rows = (1 / TILERATIO) / SCREENRATIO
                Save.mapy = math.floor(math.min(MAP_SIZE - visible_rows - 1, Save.mapy + 1))
            end
            if love.keyboard.isDown('a') then
                Save.mapx = math.max(1, Save.mapx - 1)
            end
            if love.keyboard.isDown('d') then
                Save.mapx = math.floor(math.min(MAP_SIZE - 1 / (TILERATIO) - 1, Save.mapx + 1))
            end
        end
        if BuildingRoad then
            Timers.Road = Timers.Road + dt
            if Timers.Road >= FLASHSEC then
                Timers.Road = 0
                Timers.RoadFlash = not Timers.RoadFlash
            end
        end
    elseif State.leaf == 10 then
        local game = State.MemoryGame
        if game.WaitingFlip then
            if game.WaitingTime >= 0 then
                game.WaitingTime = game.WaitingTime - dt
            else
                game.WaitingFlip = false
                game:resetTurnState()
            end
        end
    end
end

function love.draw()
    gfx.setCanvas(Canvas)

    gfx.setColor(1, 1, 1, 1)

    local max_width = 1 / TILERATIO
    local max_height = (1 / TILERATIO) / SCREENRATIO

    if State.leaf == 1 then
        gfx.push()
        local scale = ScreenWidth/NORMAL_SIZE_AT_PX
        gfx.scale(scale, scale)
        for x = 0, ScreenWidth/(State.bg_tile:getWidth()*scale) do
            for y = 0, ScreenHeight/(State.bg_tile:getHeight()*scale) do
                gfx.draw(State.bg_tile, x*State.bg_tile:getWidth(), y*State.bg_tile:getHeight())
            end
        end
        gfx.pop()

        local iconsize = ScreenWidth/State.mainmenubgs[1]:getWidth()*0.033
        gfx.push()
        gfx.scale(iconsize, iconsize)
        for i=1,State.mainmenubgsamount do
            for j=1, State.mainmenurepeat do
                gfx.draw(State.mainmenubgs[i], State.mainmenubgslocation[j+(i-1)*State.mainmenurepeat][2]/iconsize, State.mainmenubgslocation[j+(i-1)*State.mainmenurepeat][3]/iconsize)
            end
        end
        gfx.pop()
        gfx.push()
        local padding, my = translatexy(0.007, 0.166)
        local scalex = ScreenWidth*0.55/State.logo:getWidth()
        gfx.scale(scalex, scalex)
        gfx.draw(State.logo, ScreenWidth/scalex/2-State.logo:getWidth()/2,my/scalex-State.logo:getHeight())
        gfx.draw(State.logo2, ScreenWidth/scalex/2-State.logo2:getWidth()/2,my/scalex-State.logo2:getHeight()+State.logo:getHeight()+padding/scalex)
        gfx.pop()
    elseif State.leaf == 2 then
        gfx.push()
        local scalex = ScreenWidth/State.horsehead_nebula:getWidth()
        local scaley = ScreenHeight/State.horsehead_nebula:getHeight()
        gfx.scale(scalex, scaley)
        gfx.draw(State.horsehead_nebula, 0, 0)
        gfx.pop()
        gfx.push()
        gfx.setColor(1, 1, 1, 0.33)
        local round, _ = translatexy(0.01,0)
        gfx.rectangle("fill", 0, ScreenHeight/3, Buttons[2][1].width, ScreenHeight-ScreenHeight/3-SmallFont:getHeight(), round, round)
        gfx.setFont(MiniFont)
        gfx.pop()
        if #Save.planets ~= 0 then
            gfx.push()
            local planet = Save.planets[Save.PlanetChoice]
            local xstart, ypad = translatexy(0.015, 0.03)
            local ypadcollect = 0
            for i = 1, #planet do
                gfx.setColor(0.8,0,0)
                if planet[i].name ~= "" then
                    gfx.print(planet[i].name..":", xstart, ScreenHeight/3+round+ypadcollect)
                end
                if planet[i].name == "Solar System" then
                    gfx.setColor(0.8,0.6,0)
                    gfx.print(planet[i].level_name, xstart+MiniFont:getWidth(planet[i].name..": "), ScreenHeight/3+round+ypadcollect)
                elseif planet[i].name == "Planet" then
                    gfx.setColor(0.8,0.6,0)
                    gfx.print(planet[i].level_name, xstart+MiniFont:getWidth(planet[i].name..": "), ScreenHeight/3+round+ypadcollect)
                elseif planet[i].name ~= "" then
                    local shade, _ = translatexy(0.0005, 0)
                    gfx.setColor(0, 0, 0, 1)
                    local textsize = MiniFont:getWidth(planet[i].name..": ")
                    gfx.print(planet[i].level_name, xstart+textsize+shade, ScreenHeight/3+round+ypadcollect+shade)
                    gfx.setColor(SeverityColors[planet[i].level])
                    gfx.print(planet[i].level_name, xstart+textsize, ScreenHeight/3+round+ypadcollect)
                end
                ypadcollect = ypadcollect + ypad
            end
            local scale = ScreenWidth/State.new_machine:getWidth()*0.2
            gfx.setColor(1, 1, 1, 1)
            gfx.scale(scale, scale)
            gfx.draw(State.new_machine, xstart/scale, (ScreenHeight/3+round*2+ypadcollect)/scale)
            gfx.pop()
            gfx.push()
            local scale2 = State.star_of_dawn_scale
            gfx.scale(scale2, scale2)
            for i=1, PLANET_AMOUNT do
                local x, y = calculate_planet_pos(i, State.star_of_dawn:getWidth(), State.star_of_dawn:getHeight(), scale2)
                gfx.setColor(TemperatureColors[property_level("Temperature",i)])
                gfx.draw(State.star_of_dawn, x*ScreenWidth, y*ScreenHeight)
            end
            gfx.pop()
            gfx.push()
            local scale3 = ScreenWidth/State.aim:getWidth()*0.05
            gfx.scale(scale3, scale3)
            gfx.setColor(1, 1, 1)
            local planet2 = Save.planets[Save.PlanetChoice]
            local offsetx, offsety = translatexy(0.0025,0.03)
            gfx.draw(State.aim,
                    Buttons[2][1].width/ scale3 -offsetx/ scale3 + planet2.x*(ScreenWidth/ scale3 -Buttons[2][1].width/ scale3 -offsetx/ scale3 -State.aim:getWidth()),
                    planet2.y*(ScreenHeight/ scale3 -offsety/ scale3 -State.aim:getHeight()) )
            gfx.pop()
        end
    elseif State.leaf == 3 then
        gfx.setColor(0.1,0.45,0.1)
        gfx.rectangle("fill", 0, 0, ScreenWidth, ScreenHeight)
        gfx.setColor(1, 1, 1, 1)
        gfx.push()
        ---@type love.Image
        local imagefile = State.lovepotion
        local scale = ScreenHeight/imagefile:getHeight()
        gfx.scale(scale, scale)
        gfx.draw(imagefile, ScreenWidth/scale-imagefile:getWidth(), 0)
        gfx.pop()
    elseif State.leaf == 4 then
        gfx.setColor(0,0,0,1)
        gfx.rectangle("fill", 0, 0, ScreenWidth, ScreenHeight)
        gfx.setColor(0.7,0.1,0.1)
        gfx.push()
        ---@type love.Image
        local rotatefile = State.lovepotion
        local rotatescale = ScreenHeight/rotatefile:getHeight()
        gfx.scale(rotatescale, rotatescale)
        gfx.draw(rotatefile, ScreenWidth/rotatescale-rotatefile:getWidth(), math.max(0,ScreenHeight/2-rotatefile:getHeight()/2))
        gfx.pop()
    elseif State.leaf == 5 then
        gfx.setColor(1, 1, 1, 1)
        gfx.push()
        local scalex = ScreenWidth/State.helpbg:getWidth()
        local scaley = ScreenHeight/State.helpbg:getHeight()
        gfx.scale(scalex, scaley)
        gfx.draw(State.helpbg, 0, 0)
        gfx.pop()
        gfx.setColor(0.72,0.59,0.33)
        local beyondbuttonw, _ = translatexy(0.2, 0.2)
        gfx.rectangle("fill", Buttons[State.leaf][2].x-beyondbuttonw, Buttons[State.leaf][2].y+Buttons[State.leaf][2].height, Buttons[State.leaf][2].width+ 2*beyondbuttonw, Buttons[State.leaf][3].y-(Buttons[State.leaf][2].y+Buttons[State.leaf][2].height))
        gfx.setColor(1,1,1)
        gfx.rectangle("line", Buttons[State.leaf][2].x-beyondbuttonw, Buttons[State.leaf][2].y+Buttons[State.leaf][2].height, Buttons[State.leaf][2].width+ 2*beyondbuttonw, Buttons[State.leaf][3].y-(Buttons[State.leaf][2].y+Buttons[State.leaf][2].height))
        gfx.print(State.help_text, Buttons[State.leaf][2].x-beyondbuttonw+State.helppadding, Buttons[State.leaf][2].y+Buttons[State.leaf][2].height+State.helppadding/3)
        local text = "The clutter directory is "..love.filesystem.getSaveDirectory().."\nIf the game becomes unresponsive, delete the file \"version\" or the whole contents\nPlease remember that there are save files present, even deleting \"version\" will erase them"
        local width = SmallFont:getWidth(text)
        gfx.printf(text, ScreenWidth/2-width/2, Buttons[State.leaf][3].y+Buttons[State.leaf][3].height*1.17, width)
    elseif State.leaf == 6 then
        gfx.push()
        for x=Save.mapx,Save.mapx+max_width+1 do
            for y=Save.mapy,Save.mapy+max_height+1 do
                gfx.push()
                local tile = Tiles[Save.map[get_index(x, y, MAP_SIZE)]][Save.TemperatureLevel]
                local scale = ScreenWidth/tile:getWidth()*TILERATIO
                gfx.scale(scale, scale)
                gfx.draw(tile, (x-Save.mapx)*ScreenWidth*TILERATIO/scale, (y-Save.mapy)*ScreenWidth*TILERATIO/scale)
                gfx.pop()
            end
        end
        local road_tile = Tiles[tiles_with_prefix("road")[1]][1]
        gfx.push()
        local normal_tile_scale = ScreenWidth/road_tile:getWidth()*TILERATIO
        gfx.scale(normal_tile_scale, normal_tile_scale)
        for x=Save.mapx-MaxPieceSize, Save.mapx+max_width+1 do
            for y=Save.mapy-MaxPieceSize, Save.mapy+max_height+1 do
                if Save.roads[x][y] then
                    gfx.draw(road_tile, (x-Save.mapx)*ScreenWidth*TILERATIO/ normal_tile_scale, (y-Save.mapy)*ScreenWidth*TILERATIO/ normal_tile_scale)
                end
            end
        end
        gfx.pop()
        if BuildingRoad and Timers.RoadFlash then
            gfx.push()
            local scale = ScreenWidth / State.heart:getWidth() * TILERATIO
            gfx.scale(scale, scale)
            local xpos = math.floor(Currentx/ScreenWidth*max_width)
            local ypos = math.floor(Currenty/ScreenHeight*max_height)
            gfx.draw(State.heart, xpos/max_width*ScreenWidth/scale, ypos/max_height*ScreenHeight/scale)
            gfx.pop()
        end
        for x=math.max(1,Save.mapx-MaxPieceSize),math.min(MAP_SIZE, Save.mapx+max_width) do
            for y=math.max(1, Save.mapy-MaxPieceSize),math.min(MAP_SIZE, Save.mapy+max_height) do
                gfx.push()
                local structure
                if Save.structure_locations[get_index(x, y, MAP_SIZE)] ~= nil then
                    structure = Save.structures[Save.structure_locations[get_index(x, y, MAP_SIZE)]]
                    local tile = Tiles[structure.tile][Save.TemperatureLevel]
                    local scale = ScreenWidth/tile:getWidth()*TILERATIO*structure.size
                    gfx.scale(scale, scale)
                    gfx.draw(tile,
                            (x-Save.mapx)*ScreenWidth*TILERATIO/scale,
                            (y-Save.mapy)*ScreenWidth*TILERATIO/scale)
                end
                gfx.pop()
                if structure ~= nil and structure.connected_monster ~= nil then
                    gfx.push()
                    local monster_tile = Save.structures[structure.connected_monster]
                    ---@type love.Image
                    local gfx_tile = MonsterTiles[Save.RadiationLevel][monster_tile.power_level].tile
                    local scale = ScreenWidth/gfx_tile:getWidth()*TILERATIO*monster_tile.size
                    gfx.scale(scale, scale)
                    gfx.draw(gfx_tile,
                            (x-Save.mapx+monster_tile.posx)*ScreenWidth*TILERATIO/scale,
                            (y-Save.mapy+monster_tile.posy)*ScreenWidth*TILERATIO/scale)
                    gfx.pop()
                end
            end
        end
        local scale = ScreenWidth/MineTile:getWidth()*TILERATIO*MineSide
        gfx.setFont(SmallFont)
        for x=Save.mapx-MaxPieceSize,Save.mapx+max_width+1 do
            for y=Save.mapy-MaxPieceSize,Save.mapy+max_height+1 do
                local mine_loc = Save.mine_locations[get_index(x,y,MAP_SIZE)]
                if mine_loc ~= nil then
                    gfx.push()
                    gfx.scale(scale, scale)
                    gfx.setColor(1, 1, 1, 1)
                    gfx.draw(MineTile, (x-Save.mapx)*TILERATIO*ScreenWidth/scale, (y-Save.mapy)*TILERATIO*ScreenWidth/scale)
                    gfx.pop()
                    gfx.push()
                    local xloc = (x-Save.mapx)*TILERATIO*ScreenWidth+MineTile:getWidth()*scale/2-SmallFont:getWidth(Save.structures[mine_loc].name)/2
                    local yloc = (y-Save.mapy)*TILERATIO*ScreenWidth-SmallFont:getHeight()
                    gfx.setColor(0, 0, 0, 0.8)
                    local pad,_ = translatexy(0.001, 0)
                    gfx.print(Save.structures[mine_loc].name, xloc+pad, yloc+pad)
                    gfx.setColor(0.56, 0.0, 1.0, 1)
                    gfx.print(Save.structures[mine_loc].name, xloc, yloc)
                    gfx.pop()
                    gfx.setColor(1,1,1,1)
                    local xloc2 = (x-Save.mapx)*TILERATIO*ScreenWidth
                    local yloc2 = (y-Save.mapy+MineSide-1)*TILERATIO*ScreenWidth
                    for material in pairs(Save.structures[mine_loc].refresh_resources) do
                        gfx.push()
                        local tile = ResourceIcons[material]
                        local scale2 = ScreenWidth/tile:getWidth()*TILERATIO*1.337
                        gfx.scale(scale2, scale2)
                        gfx.draw(tile, xloc2 / scale2, yloc2 / scale2)
                        xloc2 = xloc2 + tile:getWidth()* scale2
                        gfx.pop()
                    end
                end
            end
        end
        if ShowRoad then
            local road_marker = Tiles[tiles_with_prefix("roadmarker")[1]][1]
            gfx.push()
            local normal_tile_scale2 = ScreenWidth/ road_marker:getWidth()*TILERATIO
            gfx.scale(normal_tile_scale2, normal_tile_scale2)
            for x=Save.mapx-MaxPieceSize, Save.mapx+max_width+1 do
                for y=Save.mapy-MaxPieceSize, Save.mapy+max_height+1 do
                    if Save.roads[x][y] then
                        gfx.draw(road_marker, (x-Save.mapx)*ScreenWidth*TILERATIO/ normal_tile_scale2, (y-Save.mapy)*ScreenWidth*TILERATIO/ normal_tile_scale2)
                    end
                end
            end
            gfx.pop()
        end
        if Save.BuildingMine then
            gfx.push()
            local xpos = math.floor(Currentx/ScreenWidth*max_width-MineSide/2+0.5)
            local ypos = math.floor(Currenty/ScreenHeight*max_height-MineSide/2+0.5)
            local scale2 = ScreenWidth/MineTile:getWidth()*TILERATIO*MineSide
            gfx.scale(scale2, scale2)
            gfx.setColor(1, 1, 1, 1)
            gfx.draw(MineTile, xpos*TILERATIO*ScreenWidth/ scale2, ypos*TILERATIO*ScreenWidth/ scale2)
            gfx.pop()
            gfx.push()
            gfx.setColor(1, 1, 1, 0.5)
            local original = gfx.getLineWidth()
            local line_size,_ = translatexy(LINE_SIZE, 0)
            gfx.setLineWidth(line_size)
            gfx.line(
                    (xpos-MaxPieceSize)*TILERATIO*ScreenWidth, (ypos-MaxPieceSize)*TILERATIO*ScreenWidth,
                    (xpos+MineSide+MaxPieceSize)*TILERATIO*ScreenWidth, (ypos-MaxPieceSize)*TILERATIO*ScreenWidth,
                    (xpos+MineSide+MaxPieceSize)*TILERATIO*ScreenWidth, (ypos+MineSide+MaxPieceSize)*TILERATIO*ScreenWidth,
                    (xpos-MaxPieceSize)*TILERATIO*ScreenWidth, (ypos+MineSide+MaxPieceSize)*TILERATIO*ScreenWidth,
                    (xpos-MaxPieceSize)*TILERATIO*ScreenWidth, (ypos-MaxPieceSize)*TILERATIO*ScreenWidth)
            gfx.setLineWidth(original)
            gfx.pop()
        end
        gfx.pop()
    elseif State.leaf == 7 then
        gfx.push()
        gfx.setColor(0.72,0.59,0.33,1)
        gfx.rectangle("fill", ScreenWidth/2-State.dialog_width/2, ScreenHeight/2-State.dialog_height/2, State.dialog_width, State.dialog_height)
        gfx.setColor(1,1,1,1)
        local _, pos = translatexy(0, 0.1)
        local iconsize = ScreenWidth/State.red_crystal:getWidth()*0.03
        gfx.scale(iconsize, iconsize)
        gfx.draw(State.red_crystal, (ScreenWidth/2-State.dialog_width/2.2)/iconsize, (ScreenHeight/2-State.dialog_height/2+pos)/iconsize)
        gfx.pop()
    elseif State.leaf == 8 then
        gfx.push()
        local scalex = ScreenWidth/State.sulphur_mining:getWidth()
        local scaley = ScreenHeight/State.sulphur_mining:getHeight()
        gfx.scale(scalex, scaley)
        gfx.draw(State.sulphur_mining, 0, 0)
        gfx.pop()
    elseif State.leaf == 9 then
        gfx.setColor(0.408, 0.525, 0.275, 1.0)
        gfx.rectangle("fill", 0, 0, ScreenWidth, ScreenHeight)
        gfx.setColor(1, 1, 1, 1)
        gfx.push()
        local scale2 = ScreenHeight / State.MushroomWorker:getHeight()
        gfx.scale(scale2, scale2)
        gfx.draw(State.MushroomWorker, ScreenWidth / scale2 - State.MushroomWorker:getWidth(), 0)
        gfx.pop()
        gfx.setColor(0, 0, 0, 1)
        local xpad, _ = translatexy(0.6, 0)
        gfx.printf(State.ChosenMine.log, xpad, ScreenHeight/4, ScreenWidth-xpad)
        local mine = State.ChosenMine
        gfx.setFont(SmallFont)
        gfx.setColor(1, 1, 1, 1)
        local xpad2, ypad2 = translatexy(0.05, 0.1)
        local ystep = SmallFont:getHeight()*1.5
        local fontpad = SmallFont:getHeight()*1.5
        for material, amount in pairs(mine.resources) do
            gfx.push()
            local tile = ResourceIcons[material]
            local scale = ScreenWidth/tile:getWidth()*TILERATIO*1.337
            gfx.scale(scale, scale)
            gfx.draw(tile, xpad2/2/scale, ypad2/scale)
            gfx.pop()
            local string = material.."="..FormatNumber(amount,DECIMALS)
            if mine.refresh_resources[material] then
                string = string.."+"..FormatNumber(mine.refresh_resources[material],DECIMALS)
            end
            gfx.print(string, xpad2, ypad2+fontpad/5)
            ypad2 = ypad2 + ystep
        end
        gfx.printf("Using "..FormatNumber(mine.silos.stored,DECIMALS).." storage out of "..FormatNumber(mine.silos.storage,DECIMALS).." total\n(+"..FormatNumber(mine.silos.storage-SILO_STORAGE, DECIMALS).." storage by "..FormatNumber(mine.silos.amount,DECIMALS).." hydrophonic silos).",xpad2, ypad2, ScreenWidth-xpad2)
        ypad2 = ypad2 + ystep
        if mine.silos.overflow then
            gfx.setColor(0, 0, 0.777, 1)
            gfx.printf("OVERFLOWING",xpad2, ypad2+ystep/2, ScreenWidth-xpad2)
        end
        gfx.setColor(1, 1, 1, 1)
        local tile = CardDeck:getCard(mine.card.suit, mine.card.rank)
        local scale = ScreenWidth/tile:getWidth()* CARDWIDTHRATIO
        gfx.push()
        gfx.scale(scale, scale)
        gfx.draw(tile, ScreenWidth/2/scale-tile:getWidth(), ScreenHeight/2/scale-tile:getHeight())
        gfx.pop()
    elseif State.leaf == 10 then
        gfx.setColor(PrepColor)
        gfx.rectangle("fill", 0, 0, ScreenWidth, ScreenHeight)
        gfx.setColor(1,1,1,1)
        local game = State.MemoryGame
        for i, card in ipairs(game.cards) do
            local tile
            if card.isFlipped or card.isMatched then
                tile = card.img
            else
                ---@type love.Image
                tile = game.bg
            end
            gfx.push()
            local scale = ScreenWidth/tile:getWidth()*game.CardRatio
            gfx.scale(scale, scale)
            gfx.draw(tile,game.x/scale+(i-1)*tile:getWidth(),game.y/scale)
            gfx.pop()
        end
    end

    for i=1,#Buttons[State.leaf] do
        local button = Buttons[State.leaf][i]
        local gothrough = true
        if button == SpecialButtons.FirstMineButton and Save.BuiltFirst then
            gothrough  = false
        elseif button == SpecialButtons.HideTurnButton and not State.TurnWon then
            gothrough = false
        end
        if gothrough then
            local width, height
            if button.size == 1 then
                gfx.setFont(BigFont)
                width = BigFont:getWidth(button.text)
                height = BigFont:getHeight()
            elseif button.size == 2 then
                gfx.setFont(SmallFont)
                width = SmallFont:getWidth(button.text)
                height = SmallFont:getHeight()
            end
            if State.hoover == i then
                if button.focus then gfx.setColor(1, 0, 0, 1)
                else gfx.setColor(1, 1, 1, 1) end
                gfx.draw(State.button_bg_hover, State.button_bg_quad, button.x, button.y, math.rad(0), button.width, button.height, 0, 0)
                gfx.setColor(BUTTONNORMALCOLOR)
                gfx.rectangle("line", button.x, button.y, button.width, button.height)
                gfx.print(button.text, button.x+button.width/2.0-width/2.0, button.y+button.height/2.0-height/2.0)
            else
                if button.focus then gfx.setColor(1, 0, 0, 1)
                else gfx.setColor(1, 1, 1, 1) end
                gfx.draw(State.button_bg, State.button_bg_quad, button.x, button.y, math.rad(0), button.width, button.height, 0, 0)
                gfx.rectangle("line", button.x, button.y, button.width, button.height)
                gfx.setColor(BUTTONHOOVERCOLOR)
                gfx.print(button.text, button.x+button.width/2.0-width/2.0, button.y+button.height/2.0-height/2.0)
            end
        end
    end

    for i=1,#Labels[State.leaf] do
        local label = Labels[State.leaf][i]
        if label.size == 1 then
            gfx.setFont(BigFont)
        elseif label.size == 2 then
            gfx.setFont(SmallFont)
        elseif label.size == 3 then
            gfx.setFont(MiniFont)
        end
        gfx.setColor(label.color)
        gfx.print(label.text, label.x, label.y)
    end

    print_to_debug(ScreenWidth.."x"..ScreenHeight..", vsync="..love.window.getVSync()..", fps="..love.timer.getFPS()..", mem="..FormatNumber(collectgarbage("count")/1000.0,DECIMALS).."MB, check1="..Check1..", check2="..Check2..", check3="..Check3..", check4="..Check4)

    gfx.setCanvas()
    gfx.setColor(1, 1, 1, 1)
    gfx.draw(Canvas, 0,0)
end