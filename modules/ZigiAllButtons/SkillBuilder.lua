ZigiGetSpellsDB = ZigiGetSpellsDB or {}  -- create if nil
local _, class = UnitClass("player")
ZigiGetSpellsDB[class] = ZigiGetSpellsDB[class] or {}

-- bind to function, has two override subroutines for arrays and nested array types
function Get_Spell(spellName, macroCond, semiCol)
	-- Skriv om så att jag inte behöver sätta overrides innan anropen, lägg till stöd för parameter-overriding för arrays och strängar, vill kunna skicka in arrayer med spells.
	if InCombatLockdown() then return nil end

	local skillList = ZigiGetSpellsDB[class] 
		-- if string
	if type(spellName) == "string" then 
		for k,v in pairs(skillList) do
			if v == spellName then
				-- print("k = ",k)
				if IsPlayerSpell(k) or IsSpellKnown(k) then
					-- spellName = (select(1,GetSpellInfo(k)))
					spellName = C_Spell.GetSpellInfo(k).name
					if (macroCond == "" or macroCond == nil) and (semiCol == "" or semiCol == nil) then
						return spellName
					else
						return (macroCond or "")..(spellName or "")..(semiCol or "")
					end
				end
			end
		end
	elseif type(spellName) == "table" then
	-- Method overrides
		local tmpSpellObject = {}
		local nestedTableFound = false
		for i,v in pairs(spellName) do
			if type(v) == "table" then
				nestedTableFound = true
			end
		end
		-- if nested table
		if nestedTableFound == true then
		-- call signature should look like (b({{spellName,macroCond,semiCol},{...},}) or "")
			local tmpSpellObjectArray = {{}}
			for i,tbl in ipairs(spellName) do
				table.insert(tmpSpellObjectArray,i,tbl)
				for i,str in ipairs(tbl) do
					table.insert(tmpSpellObject,i,str)
				end
				spellName = tmpSpellObject[1]
				macroCond = tmpSpellObject[2]
				semiCol = tmpSpellObject[3]
				for k,v in pairs(skillList) do
					if v == spellName then
						if IsPlayerSpell(k) or IsSpellKnown(k) then
							-- spellName = (select(1,GetSpellInfo(k)))
							spellName = C_Spell.GetSpellInfo(k).name
							-- print(spellName)
							return macroCond..spellName..semiCol
						end
					end
				end
			end
		end
	end
end