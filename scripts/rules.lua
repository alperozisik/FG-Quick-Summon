local profiles

local function register(name, level, rule)
  rule.name, rule.level = name, level
  profiles[normalize(name)] = rule
end

local function spirit(name, level, prefix, creature, forms, ac, hp, growth)
  register(name, level, {
    mode="spirit", chooser="caster", prefix=prefix, creature=creature, forms=forms,
    ac=ac, hp=hp, growth=growth, concentration=60, initiative="after", scales=true,
  })
end

local function registerProfiles()
  local groups = {{1, 2}, {2, 1}, {4, 0.5}, {8, 0.25}}

  for _, spec in ipairs({
    {"Conjure Animals", 3, "Beast", {5, 7, 9}},
    {"Conjure Minor Elementals", 4, "Elemental", {6, 8}},
    {"Conjure Woodland Beings", 4, "Fey", {6, 8}},
  }) do
    register(spec[1], spec[2], {
      mode="catalog", chooser="gm", creature=spec[3], groups=groups,
      thresholds=spec[4], concentration=60, initiative="group",
      fey=spec[1]=="Conjure Animals",
    })
  end

  register("Conjure Elemental", 5, {
    mode="catalog", chooser="gm", creature="Elemental", cap=5, capStep=1,
    forms={"Air","Earth","Fire","Water"}, elementalForms=true, concentration=60, initiative="roll", breaksHostile=true,
    note="GM: choose an elemental appropriate to the selected terrain and confirm placement.",
  })
  register("Conjure Fey", 6, {
    mode="catalog", chooser="gm", creature="Fey/Beast", cap=6, capStep=1,
    concentration=60, initiative="roll", breaksHostile=true, fey=true,
  })
  register("Conjure Celestial", 7, {
    mode="catalog", chooser="gm", creature="Celestial", cap=4, capAt9=5,
    concentration=60, initiative="roll",
  })
  register("Summon Lesser Demons", 3, {
    mode="catalog", chooser="gm", creature="Fiend", subtype="demon",
    randomGroups={{2,1},{4,0.5},{8,0.25}}, thresholds={6,8},
    concentration=60, initiative="group", faction="foe",
  })
  register("Summon Greater Demon", 4, {
    mode="catalog", chooser="caster", creature="Fiend", subtype="demon", cap=5, capStep=1,
    concentration=60, initiative="roll", manualExpiration=true,
    note="GM: resolve control saves and any delayed disappearance if control breaks.",
  })
  register("Infernal Calling", 5, {
    mode="catalog", chooser="caster", creature="Fiend", subtype="devil", cap=6, capStep=1,
    forms={"Standard calling","Named talisman (+1 CR)"}, concentration=60,
    initiative="roll", faction="neutral", manualExpiration=true,
    note="GM: confirm the specific talisman bearer, bargaining and command checks.",
  })

  spirit("Summon Beast", 2, "Bestial Spirit", "Beast", {"Air","Land","Water"}, 11, {20,30,30}, 5)
  spirit("Summon Fey", 3, "Fey Spirit", "Fey", {"Fuming","Mirthful","Tricksy"}, 12, {30,30,30}, 10)
  spirit("Summon Shadowspawn", 3, "Shadow Spirit", "Monstrosity", {"Despair","Fear","Fury"}, 11, {35,35,35}, 15)
  spirit("Summon Undead", 3, "Undead Spirit", "Undead", {"Ghostly","Putrid","Skeletal"}, 11, {30,30,20}, 10)
  spirit("Summon Aberration", 4, "Aberrant Spirit", "Aberration", {"Beholderkin","Slaad","Star Spawn"}, 11, {40,40,40}, 10)
  spirit("Summon Construct", 4, "Construct Spirit", "Construct", {"Clay","Metal","Stone"}, 13, {40,40,40}, 15)
  spirit("Summon Elemental", 4, "Elemental Spirit", "Elemental", {"Air","Earth","Fire","Water"}, 11, {50,50,50,50}, 10)
  spirit("Summon Celestial", 5, "Celestial Spirit", "Celestial", {"Avenger","Defender"}, {11,13}, {40,40}, 10)
  spirit("Summon Draconic Spirit", 5, "Draconic Spirit", "Dragon", {"Chromatic","Gem","Metallic"}, 14, {50,50,50}, 10)
  spirit("Summon Fiend", 6, "Fiendish Spirit", "Fiend", {"Demon","Devil","Yugoloth"}, 12, {50,40,60}, 15)
  spirit("Spirit of Death", 4, "Reaper Spirit", "Undead", {""}, 11, {40}, 10)

  register("Animating Performance", 0, {
    feature="dancing", companion="Dancing Item", class="bard", minimum=6,
    creature="Construct", initiative="after", minutes=60, unique="dancingitem",
  })
  register("Steel Defender", 0, {
    feature="defender", companion="Steel Defender", class="artificer", minimum=3,
    creature="Construct", initiative="after", unique="steeldefender",
  })

  register("Ranger's Companion", 0, {
    feature="rangerbeast", class="ranger", minimum=3,
    mode="catalog", chooser="caster", creature="Beast", cap=0.25, initiative="share",
    unique="beastmaster", companion="Ranger's Companion",
    note="Choose a Medium or smaller beast you can bond with. The GM adjudicates the eight-hour bond for a replacement.",
  })
  register("Primal Companion", 0, {
    feature="primal", class="ranger", minimum=3,
    mode="classcompanion", chooser="caster", creature="Beast", forms={"Land","Sea","Sky"},
    initiative="share", unique="beastmaster", companion="Primal Companion",
    note="Choose the creature's stat block. Its appearance can be set on the resulting NPC.",
  })
  register("Drake Companion", 0, {
    feature="drake", class="ranger", minimum=3, paidRepeat=true,
    mode="classcompanion", chooser="caster", creature="Dragon", forms={"Acid","Cold","Fire","Lightning","Poison"},
    initiative="after", unique="drakecompanion", companion="Drake Companion",
    note="Choose the drake's Draconic Essence. It sets its immunity, damage, and token color.",
  })
  register("Summon Wildfire Spirit", 0, {
    feature="wildfire", class="druid", minimum=2,
    mode="classcompanion", chooser="caster", creature="Elemental", initiative="after",
    unique="wildfirespirit", companion="Wildfire Spirit", minutes=60,
    note="Use Summoning Burst once after placing the spirit.",
  })
  register("Homunculus Servant", 0, {
    feature="homunculus", class="artificer", minimum=2,
    mode="classcompanion", chooser="caster", creature="Construct", initiative="after",
    unique="homunculusservant", companion="Homunculus Servant",
    note="Use after infusing the gem or crystal. The GM tracks the original infusion.",
  })

  register("Eldritch Cannon", 0, {
    feature="cannon", class="artificer", minimum=3, mapEntity=true, unique="cannon",
    mode="map", chooser="caster", dismiss=true, minutes=60, creature="Object",
    forms={"Small Flamethrower","Tiny Flamethrower","Small Force Ballista",
      "Tiny Force Ballista","Small Protector","Tiny Protector"},
    note="Place a walking cannon on the map, or track a handheld cannon with its bearer.",
  })
  register("Manifest Echo", 0, {
    feature="echo", class="fighter", minimum=3, mapEntity=true, unique="echo",
    mode="map", dismiss=true, creature="Magical image",
  })
  register("Tentacle of the Deeps", 0, {
    feature="tentacle", class="warlock", minimum=1, mapEntity=true, unique="tentacle",
    mode="map", minutes=1, expireEnd=true, creature="Magical effect",
  })
  register("Spirit Totem", 0, {
    feature="totem", class="druid", minimum=2, mapEntity=true, unique="spirittotem",
    mode="map", chooser="caster", minutes=1, creature="Spirit",
    forms={"Bear Spirit","Hawk Spirit","Unicorn Spirit"},
  })

  profiles["spirit of death"].school="necromancy"
  profiles["summon undead"].school="necromancy"

  local familiar = {"Bat","Cat","Crab","Frog","Hawk","Lizard","Octopus","Owl",
    "Poisonous Snake","Quipper","Rat","Raven","Sea Horse","Spider","Weasel"}
  local spiritTypes = {"Celestial","Fey","Fiend"}
  register("Find Familiar", 1, {
    dismiss=true,
    mode="fixed", names=familiar, forms=spiritTypes, chooser="caster", unique="familiar",
  })
  register("Flock of Familiars", 2, {
    mode="fixed", names=familiar, forms=spiritTypes, chooser="caster", count=3,
    countStep=1, concentration=60,
  })
  register("Find Steed", 2, {
    dismiss=true,
    mode="fixed", names={"Warhorse","Pony","Camel","Elk","Mastiff"}, forms=spiritTypes,
    chooser="caster", unique="steed",
  })
  register("Find Greater Steed", 4, {
    dismiss=true,
    mode="fixed", names={"Griffon","Pegasus","Peryton","Dire Wolf","Rhinoceros","Saber-Toothed Tiger"},
    forms=spiritTypes, chooser="caster", unique="steed",
  })
  register("Phantom Steed", 3, {
    dismiss=true,
    mode="fixed", names={"Riding Horse"}, nameOverride="Phantom Steed", minutes=61,
    note="GM: end the spell on damage and allow one minute to dismount.",
  })
  register("Planar Ally", 6, {
    mode="catalog", creature="Celestial/Elemental/Fiend", chooser="gm", faction="neutral",
    note="GM: resolve agreement, payment, and service duration.",
  })
  register("Gate", 9, {
    mode="catalog", chooser="gm", faction="neutral", concentration=1, keepOnEnd=true,
    note="Named-creature use only. GM: select the record for the named creature on another plane.",
  })
  register("Animate Dead", 3, {
    createsUndead=true,
    school="necromancy",
    mode="fixed", names={"Skeleton","Zombie"}, chooser="caster", countStep=2, controlHours=24,
    note="New undead only. Confirm the corpses or bones and chosen count with the GM.",
  })
  register("Create Undead", 6, {
    createsUndead=true,
    school="necromancy",
    mode="undead", chooser="caster", upcast=true, controlHours=24,
    note="New undead only. Confirm the corpses and nighttime casting with the GM.",
  })
  register("Danse Macabre", 5, {
    createsUndead=true,
    school="necromancy",
    mode="fixed", names={"Skeleton","Zombie"}, chooser="caster", count=5, countStep=2,
    concentration=60, statBonus=true, note="Select one record per corpse animated.",
  })
  register("Animate Objects", 5, {
    school="transmutation",
    mode="objects", chooser="caster", budget=10, countStep=2, concentration=1,
    note="Choose one row per object. Size costs: Tiny/Small 1, Medium 2, Large 4, Huge 8.",
  })
  register("Tiny Servant", 3, {
    school="transmutation",
    mode="fixed", names={"Tiny Servant"}, chooser="caster", countStep=2, minutes=480,
    note="Confirm there are enough eligible objects.",
  })
  register("Druid Grove", 6, {
    school="abjuration",
    mode="fixed", names={"Awakened Tree"}, chooser="gm", count=4, minutes=1440, manualExpiration=true,
    note="Grove Guardians option only. Confirm eligible trees and track the grove duration.",
  })
  register("Create Homunculus", 6, {
    school="transmutation",
    mode="fixed", names={"Homunculus"}, unique="homunculus", noReplace=true,
  })
  register("Create Magen", 7, {
    school="transmutation",
    mode="fixed", names={"Demos Magen","Galvan Magen","Hypnos Magen"}, chooser="caster",
    note="GM: apply the maximum HP cost to the caster, equal to the Magen CR, minimum 1.",
  })
  register("Spiritual Weapon", 2, {
    school="evocation",
    mode="weapon", upcast=true, initiative="share", unique="spiritualweapon", minutes=1, expireEnd=true,
    note="Place the token using the Combat Tracker. Use its Spiritual Weapon Strike bonus action to roll.",
  })
end

function normalize(value)
  return tostring(value or ""):lower():gsub("[^%w]+", " "):match("^%s*(.-)%s*$")
end

local modernProfiles
local modernExcluded={
  ["conjure animals"]=true, ["conjure celestial"]=true, ["conjure elemental"]=true,
  ["conjure fey"]=true, ["conjure minor elementals"]=true, ["conjure woodland beings"]=true,
}

local function registerModernProfiles()
  modernProfiles={}
  local function add(name, changes)
    local rule={}
    for k,v in pairs(profiles[normalize(name)] or {}) do rule[k]=v end
    for k,v in pairs(changes) do rule[k]=v end
    rule.name,rule.edition=name,"2024"
    modernProfiles[normalize(name)]=rule
  end
  for _,name in ipairs({"Summon Beast","Summon Fey","Summon Undead","Summon Aberration",
      "Summon Construct","Summon Elemental","Summon Celestial","Summon Fiend"}) do
    add(name,{mode="modernstat",template=profiles[normalize(name)].prefix})
  end
  modernProfiles["summon aberration"].forms={"Beholderkin","Slaad","Mind Flayer"}
  local function summon(name,level,prefix,creature,forms,minutes)
    add(name,{level=level,mode="modernstat",template=prefix,creature=creature,forms=forms,
      chooser="caster",concentration=minutes,initiative="after",upcast=true})
  end
  summon("Summon Dragon",5,"Draconic Spirit","Dragon",{"Acid","Cold","Fire","Lightning","Poison"},60)
  summon("Giant Insect",4,"Giant Insect","Beast",{"Centipede","Spider","Wasp"},10)
  summon("Summon Dinosaur",6,"Dinosaur Spirit","Beast",{"Ankylosaur","Triceratops","Tyrannosaur"},60)
  summon("Summon Plant",5,"Plant Spirit","Plant",{"Fungus","Tree","Vine"},60)
  summon("Battle Familiar",2,"Battle Familiar","Celestial/Fey/Fiend",{"Brute","Flyer","Stalker"})
  modernProfiles["battle familiar"].types={"Celestial","Fey","Fiend"}
  modernProfiles["battle familiar"].minutes=60
  modernProfiles["battle familiar"].initiative="roll"
  modernProfiles["battle familiar"].unique="familiar"
  modernProfiles["battle familiar"].dismiss=true
  add("Homunculus Servant",{level=2,feature=false,class=false,minimum=false,companion=false,
    mode="modernstat",template="Homunculus Servant",chooser="caster",upcast=true,initiative="after",
    creature="Construct",school="conjuration",note="The new homunculus replaces the previous one."})
  add("Find Steed",{mode="modernstat",template="Otherworldly Steed",upcast=true,initiative="share",
    creature="Celestial/Fey/Fiend",names=false})
  add("Find Familiar",{mode="familiar",creature="Beast",names=false})
  add("Animate Objects",{budget=false,countStep=false,upcast=true,initiative="after"})
  add("Spiritual Weapon",{minutes=false,concentration=1})
  add("Primal Companion",{mode="modernstat",template="Primal Companion",upcast=false})
  add("Steel Defender",{mode="modernstat",template="Steel Defender",chooser="caster",initiative="share"})
  add("Eldritch Cannon",{})
  for _,name in ipairs({"Animate Dead","Create Undead","Gate","Phantom Steed","Planar Ally"}) do add(name,{}) end
end

function match(name, level, edition)
  if not profiles then
    profiles = {}
    registerProfiles()
    registerModernProfiles()
  end
  local normalized = normalize(name):gsub(" legacy$", "")
  if normalized=="wildfire spirit" then normalized="summon wildfire spirit" end
  if edition=="2024" and modernExcluded[normalized] then return end
  local profile = (edition=="2024" and modernProfiles[normalized]) or profiles[normalized]
  if normalized=="homunculus servant" and level~=nil then
    profile=level==0 and profiles[normalized] or edition=="2024" and modernProfiles[normalized] or nil
  end
  if profile and (not level or level==0 or profile.level==level) then
    return profile
  end
end

local actionProfiles = {
  ["pact of the chain"]={"Find Familiar","chain","warlock",3},
  ["wild companion"]={"Find Familiar","wild","druid",2},
  ["faithful summons"]={"Conjure Animals","faithful","druid",14},
  ["undying servitude"]={"Animate Dead","undying","warlock",5},
  ["minions of chaos"]={"Conjure Elemental","minions","warlock",9},
}

local modernActions={
  ["pact of the chain"]={"Find Familiar","chain","warlock",1},
  ["wild companion"]={"Find Familiar","wild24","druid",2},
  ["faithful steed"]={"Find Steed","steed24","paladin",5},
  ["dragon companion"]={"Summon Dragon","dragon24","sorcerer",18},
  ["fey reinforcements"]={"Summon Fey","fey24","ranger",11},
  ["beasts of ill omen"]={"Summon Beast","beast24","sorcerer",6},
  ["warlike familiar"]={"Battle Familiar","battle24"},
  ["familiar friend"]={"Find Familiar","familiar24"},
}

function actionProfile(name,level,edition)
  local base=match(name,level,edition)
  if base then return base end
  local key=normalize(name):gsub(" legacy$","")
  local info=(edition=="2024" and modernActions[key]) or actionProfiles[key]
  if info then
    return {name=info[1], resource=info[2], class=info[3], minimum=info[4], level=0,
      edition=(edition=="2024" and modernActions[key]) and edition or nil}
  end
end

function variant(base,resource)
  local result={}
  for k,v in pairs(base) do result[k]=v end
  if resource=="wild" or resource=="wild24" then
    result.forms={"Fey"}
    if resource=="wild24" then result.longRest=true end
  elseif resource=="faithful" then
    result.groups=nil
    result.chooser="caster"
    result.count,result.cap=4,2
    result.concentration,result.minutes,result.dismiss=nil,60,true
  end
  return result
end

function crValue(value)
  local numeric = tonumber(value)
  if numeric then return numeric end
  local a,b = tostring(value or ""):match("^%s*(%d+)%s*/%s*(%d+)")
  if a and tonumber(b) > 0 then return tonumber(a)/tonumber(b) end
  return tonumber(tostring(value or ""):match("^%s*(%d+)%s*%("))
end

function crText(value)
  return ({[0.125]="1/8",[0.25]="1/4",[0.5]="1/2"})[value] or tostring(value)
end

function canScale(p)
  return p.thresholds or p.capStep or p.capAt9 or p.scales or p.countStep or p.upcast
end

function spiritualWeaponDice(slot,edition)
  if edition=="2024" then return 1+math.max(0,slot-2) end
  return 1+math.floor(math.max(0,slot-2)/2)
end

function upcastNotice(p, slot)
  if p.mode=="weapon" then
    local bonus=spiritualWeaponDice(slot,p.edition)-1
    if p.edition=="2024" then
      return bonus==0 and "Level 2: 1d8 + spellcasting modifier."
        or string.format("Upcast damage bonus: +%dd8.",bonus)
    end
    if bonus>0 then
      if (slot-p.level)%2==1 then
        return string.format("Level %d gives the same +%dd8 damage as level %d.",slot,bonus,slot-1),true
      end
      return string.format("Upcast damage bonus: +%dd8.",bonus)
    end
    if slot==3 then
      return "Level 3: 1d8 + spellcasting modifier, same as level 2. Next increase: level 4.",true
    end
    return "Level 2: 1d8 + spellcasting modifier. +1d8 at slot levels 4, 6, and 8."
  end
  if p.feature then return end
  if p.level<9 and not canScale(p) then
    return "Casting with a higher-level slot grants no additional benefit.",slot>p.level
  end
  if slot>p.level and (p.thresholds or p.capAt9) then
    local previous=p.level
    for _,threshold in ipairs(p.thresholds or {9}) do
      if slot==threshold then return end
      if slot<threshold then
        return string.format("Level %d gives the same result as level %d. Next improvement: level %d.",
          slot,previous,threshold),true
      end
      previous=threshold
    end
    return string.format("Level %d gives the same result as level %d.",slot,previous),true
  end
end

function options(p, level, index, die, existingFamiliar)
  local group = p.groups and p.groups[index] or p.randomGroups and p.randomGroups[math.ceil((die or 1)/2)]
  local count, cap = (p.count or 1), p.cap
  if group then
    count, cap = group[1], group[2]
    local multiplier = 1
    for _,threshold in ipairs(p.thresholds) do
      if level >= threshold then multiplier = multiplier + 1 end
    end
    count = count * multiplier
  end
  local extra = level - p.level
  if cap then cap = cap + extra*(p.capStep or 0) end
  if p.capAt9 and level == 9 then cap = p.capAt9 end
  if p.name=="Infernal Calling" and index==2 then cap = cap+1 end
  if p.mode~="objects" then count = count+extra*(p.countStep or 0) end
  if p.name=="Flock of Familiars" and existingFamiliar then count = count-1 end
  return count, cap, p.budget and p.budget+extra*p.countStep
end

local elementalFamilies={
  ["invisible stalker"]="air", djinni="air", djinn="air",
  ["galeb duhr"]="earth", gargoyle="earth", xorn="earth", dao="earth", ["flail snail"]="earth",
  azer="fire", salamander="fire", efreeti="fire", efreet="fire",
  ["water weird"]="water", marid="water",
  ["dust mephit"]="air earth", ["ice mephit"]="air water", ["smoke mephit"]="air fire",
  ["magma mephit"]="earth fire", ["mud mephit"]="earth water", ["steam mephit"]="fire water",
}

local function containsWords(text,words)
  return (" "..text.." "):find(" "..words.." ",1,true)~=nil
end

function matchesElement(npc,element)
  element=normalize(element)
  -- Explicit type tags take priority over a creature's display name.
  local typed=normalize(npc.fullType)
  local name=npc.normalized or normalize(npc.name)
  for _,text in ipairs({typed,name}) do
    local tagged=false
    for _,tag in ipairs({"air","earth","fire","water"}) do
      if containsWords(text,tag) then tagged=true end
    end
    if tagged then return containsWords(text,element) end
  end
  -- Family aliases are exact: a Frost Salamander is not an ordinary Salamander.
  local elements=elementalFamilies[name:gsub(" legacy$","")]
  return elements and containsWords(elements,element) or false
end

function templateBase(name)
  local first,last=name:lower():find("(template)",1,true)
  if first then
    return (name:sub(1,first-1)..name:sub(last+1)):gsub("%s+"," "):match("^%s*(.-)%s*$")
  end
end

function rangerBeast(npc)
  local size=normalize(npc.size):match("^%w+")
  return normalize(npc.creature)=="beast" and not npc.isSwarm and not npc.isTemplate and npc.cr and npc.cr<=0.25
    and (size=="tiny" or size=="small" or size=="medium")
end

function eligibility(p, npc, cap, option)
  if p.feature=="rangerbeast" then return rangerBeast(npc) end
  if npc.isTemplate or npc.isSwarm then return false end
  if cap and (not npc.cr or npc.cr > cap) then return false end
  if p.creature and not ("/"..p.creature:lower().."/"):find("/"..npc.creature:lower().."/",1,true) then
    return false
  end
  if p.elementalForms and not matchesElement(npc,p.forms[option or 1]) then return false end
  return not p.subtype or npc.fullType:lower():match("%f[%a]"..p.subtype.."%f[%A]") ~= nil
end

function randomBudgetSelection(options, budget)
  -- Each table records the totals attainable from this row through the end of the list.
  local reachable={[#options+1]={[0]=true}}
  for i=#options,1,-1 do
    local option=options[i]
    local totals={}
    for spent in pairs(reachable[i+1]) do
      local limit=math.min(option.limit,math.floor((budget-spent)/option.cost))
      for count=0,limit do
        totals[spent+count*option.cost]=true
      end
    end
    reachable[i]=totals
  end

  local remaining=budget
  while not reachable[1][remaining] do remaining=remaining-1 end
  local selected={}
  for i,option in ipairs(options) do
    local counts={}
    local limit=math.min(option.limit,math.floor(remaining/option.cost))
    for count=0,limit do
      if reachable[i+1][remaining-count*option.cost] then
        counts[#counts+1]=count
      end
    end
    local count=counts[math.random(#counts)]
    if count>0 then selected[option.index]=count end
    remaining=remaining-count*option.cost
  end
  return selected
end
