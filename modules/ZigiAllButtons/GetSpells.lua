SLASH_ZIGIGETSPELLS1 = "/zigigetspells"
local frame = CreateFrame("FRAME", "ZigiGetSpells")

-- Hardcoded exceptions for talents, totems, and pet abilities that cannot be exposed by the API.
local hardExceptions = {
    ["SHAMAN"] = {
        [8177]   = "Grounding Totem",
        [108273]  = "Windwalk Totem",
        [58875]  = "Skyfury Totem",
    },
    ["HUNTER"] = {
        [272682] = "Master's Call",
        [272679] = "Fortitude of the Bear",
    }
}

-- Ignore ruleset: spells we do not want in the DB
local ignoreSpells = {
    [26297] = true,   -- Berserking
    [134732] = true,  -- Battle Fatigue
    [76300] = true,   -- Weapon Skills
    [76275] = true,   -- Armor Skills
    [78635] = true,   -- Mr. Popularity
    [6603] = true,    -- Auto Attack
    [26290] = true,   -- Dead Eye
    [20557] = true,   -- Beast Slaying
    [83964] = true,   -- Bartering
    [78632] = true,   -- Fast Track
    [83966] = true,   -- Bountiful Bags
    [83960] = true,   -- Honorable Mention
    [58943] = true,   -- Da Voodoo Shuffle
    [79744] = true,   -- Languages
    [83943] = true,   -- Reinforce
    [83953] = true,   -- For Great Justice
    [20555] = true,   -- Regeneration
    [83949] = true,   -- Working Overtime
    [118483] = true, -- For Great Justice
	[117983] = true, -- Ride Like the Wind
	[34090] = true, -- Expert Riding
	[90267] = true, -- Flight Master's License
	[5227] = true, -- Touch of the Grave
	[76290] = true, -- Weapon Skills
	[86101] = true, -- Plate Specialization
	[83950] = true, -- The Quick and the Dead
	[83958] = true, -- Mobile Banking
	[117915] = true, -- Time Off
	[117923] = true, -- Otherworldly Discounts
	[83951] = true, -- Guild Mail
	[20579] = true, -- Shadow Resistance
	[76268] = true, -- Armor Skills
	[12712] = true, -- Seasoned Soldier
	[83944] = true, -- Hasty Hearth
	[118076] = true, -- The Doctor Is In
	[79747] = true, -- Languages
	[118021] = true, -- Working Overtime
	[7744] = true, -- Will of the Forsaken
	[54197] = true, -- Cold Weather Flying
	[20577] = true, -- Cannibalize
	[78633] = true, -- Mount Up
}

function SlashCmdList.ZIGIGETSPELLS(msg, ...)
    if msg ~= "go" then 
        DEFAULT_CHAT_FRAME:AddMessage(
            'ZigiGetSpells: The correct argument to run this function is "go" - Please try again :)',
            1.0, 0.0, 0.0
        )
        return
    end

    local _, class = UnitClass("player")
    ZigiGetSpellsDB = ZigiGetSpellsDB or {}
    ZigiGetSpellsDB[class] = ZigiGetSpellsDB[class] or {}
    local spells = ZigiGetSpellsDB[class]

    -- Collect all spells from spellbook
    local numSpellTabs = GetNumSpellTabs()
    for tab = 1, numSpellTabs do
        local _, _, offset, numSlots = GetSpellTabInfo(tab)
        for slot = 1, numSlots do
            local spellName = GetSpellBookItemName(slot + offset, "spell")
            if spellName then
                local _, _, _, _, _, _, spellID = GetSpellInfo(spellName)
                if spellID and not ignoreSpells[spellID] then
                    spells[spellID] = spellName
                end
            end
        end
    end

    -- Merge hardcoded exceptions, respecting ignore rules
    for id, name in pairs(hardExceptions[class] or {}) do
        if not ignoreSpells[id] then
            spells[id] = name
        end
    end

    -- Remove ignored spells from the database
	local function RemoveIgnoredSpells()
	    for class, spellTable in pairs(ZigiGetSpellsDB or {}) do
	        for spellID in pairs(spellTable) do
	            if ignoreSpells[spellID] then
	                spellTable[spellID] = nil
	            end
	        end
	    end
	    -- DEFAULT_CHAT_FRAME:AddMessage("ZigiGetSpells: Removed ignored spells from the database.", 0.5, 1.0, 0.0)
	end

	RemoveIgnoredSpells()

    -- Count total valid spells
    local count = 0
    for _ in pairs(spells) do count = count + 1 end
    DEFAULT_CHAT_FRAME:AddMessage(
        "ZigiGetSpells: Got "..count.." spells (excluding ignored) for class "..class.."!",
        0.5, 1.0, 0.0
    )
end