local function characterOf(actor)
  local node=ActorManager.getCTNode(actor)
  local origin=node and DB.getValue(node,"polymorphism_originator","") or ""
  return (origin~="" and DB.findNode(origin)) or ActorManager.getCreatureNode(actor)
end

function hasFeature(character, feature, edition)
  if not character or not feature then return false end
  for _,list in ipairs({"featurelist","featlist","powers"}) do
    for _,record in ipairs(DB.getChildList(character,list)) do
      if QuickSummonRules.normalize(DB.getValue(record,"name","")):gsub(" legacy$","")==feature
          and (not edition or QuickSummonModern.recordEdition(record)==edition) then return true end
    end
  end
  return false
end

local subclasses={["focused conjuration"]={"conjuration","conjurer"},["durable summons"]={"conjuration","conjurer"},
  ["splintered summons"]={"conjurer"},["undead thralls"]={"necromancy","necromancer"},
  ["undead familiar"]={"necromancer"},["animating performance"]={"creation"},["steel defender"]={"battle smith"},
  ["spirit totem"]={"shepherd"},["mighty summoner"]={"shepherd"},["guardian spirit"]={"shepherd"},
  ["faithful summons"]={"shepherd"},["eldritch cannon"]={"artillerist"},["manifest echo"]={"echo knight"},
  ["tentacle of the deeps"]={"fathomless"},["fey reinforcements"]={"fey wanderer"},
  ["dragon companion"]={"draconic"},["phantasmal creatures"]={"illusionist"},["create thrall"]={"great old one"},
  ["beasts of ill omen"]={"shadow sorcery"}}
local core2024={["faithful steed"]="paladin",["wild companion"]="druid"}

function classLevel(character, class, feature, edition)
  if not character then return 0 end
  for _,record in ipairs(DB.getChildList(character,"classes")) do
    if QuickSummonRules.normalize(DB.getValue(record,"name","")):gsub(" legacy$","")==class then
      local spec=QuickSummonRules.normalize(DB.getValue(record,"specialization",""))
      local specVersion=DB.getValue(record,"specializationversion","")
      local classVersion=DB.getValue(record,"version","")
      local candidate=(spec~="" and specVersion~="" and specVersion) or classVersion
      if spec~="" and DB.getChild and DB.getChild(record,"specializationversion") and subclasses[feature] then
        candidate=specVersion~="" and specVersion or "2014"
      elseif candidate=="" then
        candidate=(spec~="" and subclasses[feature]) and "2014"
          or (OptionsManager.isOption("GAVE","2024") and "2024" or "2014")
      end
      local found=feature and hasFeature(character,feature,edition)
      if not edition or candidate==edition or found then
        if not feature or found or (candidate=="2024" and core2024[feature]==class) then
          return DB.getValue(record,"level",0)
        end
        for _,name in ipairs(subclasses[feature] or {}) do
          if (" "..spec.." "):find(" "..name.." ",1,true) then return DB.getValue(record,"level",0) end
        end
      end
    end
  end
  return 0
end

function school(power, profile)
  local school=QuickSummonRules.normalize(DB.getValue(power,"school","")):match("^%w+")
  if school then return school end
  if profile and not profile.feature then return profile.school or "conjuration" end
end

local function effectSchool(effect, character)
  local known=DB.getValue(effect,"qs_school","")
  if known~="" then return known end
  local label=EffectVarManager.getEffectVarFromNode(effect,"sName","")
  local name=QuickSummonRules.normalize(label:match("^(.-)%s*%([cC]%)"))
  if name=="" then return end
  for _,power in ipairs(DB.getChildList(character,"powers")) do
    if QuickSummonRules.normalize(DB.getValue(power,"name",""))==name then
      local result=school(power,QuickSummonRules.match(name,DB.getValue(power,"level",0),QuickSummonModern.recordEdition(power)))
      if result then return result end
    end
  end
  local profile=QuickSummonRules.match(name)
  return profile and (profile.school or "conjuration")
end

function focusedOnDamage(actor)
  local character=characterOf(actor)
  if classLevel(character,"wizard","focused conjuration","2024")<10
      and classLevel(character,"wizard","focused conjuration","2014")<10 then return false end
  local effects=ActionSave.getConcentrationEffects(actor)
  if #effects==0 then return false end
  for _,info in ipairs(effects) do
    if effectSchool(info.nodeEffect,character)~="conjuration" then return false end
  end
  return true
end

function undeadLevel(character,profile)
  if profile and not profile.createsUndead then return 0 end
  local level=classLevel(character,"wizard","undead thralls","2014")
  return level>=6 and level or 0
end

function improveUndead(node,level,pb)
  DB.setValue(node,"hp","number",DB.getValue(node,"hp",0)+level)
  for _,kind in ipairs({"actions","bonusactions","reactions","legendaryactions"}) do
    for _,action in ipairs(DB.getChildList(node,kind)) do
      local text=DB.getValue(action,"desc","")
      if text:find("Weapon Attack:",1,true) then
        local changed
        text,changed=text:gsub("(Hit:%s*)(%d+)(%s*%()(%d+d%d+)%s*([+-]?)%s*(%d*)",function(prefix,average,space,dice,sign,flat)
          local damage=(tonumber(flat) or 0)*(sign=="-" and -1 or 1)+pb
          return prefix..(tonumber(average)+pb)..space..dice..
            (damage==0 and "" or string.format(damage<0 and " - %d" or " + %d",math.abs(damage)))
        end,1)
        if changed==0 then
          text=text:gsub("(Hit:%s*)(%d+)(%s+%a+ damage)",function(prefix,damage,suffix)
            return prefix..(tonumber(damage)+pb)..suffix
          end,1)
        end
        DB.setValue(action,"desc","string",text)
      end
    end
  end
end

local function addAction(node, kind, name, description)
  local entry=DB.createChild(DB.createChild(node,kind))
  DB.setValue(entry,"name","string",name)
  DB.setValue(entry,"desc","string",description)
end

function companion(node, cast, atk, pb)
  local dancing=cast.profile.feature=="dancing"
  local character=cast.character
  local actor=ActorManager.resolveActor(character)
  local level=classLevel(character,dancing and "bard" or "artificer",
    dancing and "animating performance" or "steel defender")
  local intelligence=ActorManager5E.getAbilityBonus(actor,"intelligence") or 0
  local function value(field,kind,v) DB.setValue(node,field,kind,v) end
  local function action(kind,name,desc) addAction(node,kind,name,desc) end
  value("type","string","construct")
  value("size","string",dancing and "Large" or "Medium")
  value("ac","number",dancing and 16 or (level>=15 and 17 or 15))
  value("hp","number",dancing and 10+5*level or math.max(1,2+intelligence+5*level))
  value("hd","string",dancing and "" or level.."d8")
  value("speed","string",dancing and "30 ft., fly 30 ft. (hover)" or "40 ft.")
  value("alignment","string",dancing and "unaligned" or "neutral")
  local abilities=dancing and {18,14,16,4,10,6} or {14,12,14,4,10,6}
  for i,ability in ipairs({"strength","dexterity","constitution","intelligence","wisdom","charisma"}) do
    value("abilities."..ability..".score","number",abilities[i])
    value("abilities."..ability..".bonus","number",math.floor((abilities[i]-10)/2))
  end
  value("senses","string",dancing and "darkvision 60 ft., passive Perception 10" or "darkvision 60 ft., passive Perception "..(10+2*pb))
  value("languages","string","understands the languages of its creator but can't speak")
  value("damageimmunities","string",dancing and "poison, psychic" or "poison")
  value("conditionimmunities","string",dancing and "charmed, exhaustion, frightened, poisoned"
    or "charmed, exhaustion, poisoned")
  for _,kind in ipairs({"traits","actions","bonusactions","reactions"}) do DB.deleteChildren(node,kind) end
  if dancing then
    action("traits","Immutable Form","The item is immune to effects that would alter its form.")
    action("traits","Irrepressible Dance","A creature starting its turn within 10 feet can have its walking speed increased or reduced by 10 feet until the end of that turn (the item's choice).")
    action("actions","Force-Empowered Slam",string.format(
      "Melee Weapon Attack: %+d to hit, reach 5 ft., one target. Hit: %d (1d10 + %d) force damage.",atk,5+pb,pb))
  else
    value("savingthrows","string",string.format("Dex %+d, Con %+d",1+pb,2+pb))
    value("skills","string",string.format("Athletics %+d, Perception %+d",2+pb,2*pb))
    action("traits","Vigilant","The defender can't be surprised.")
    action("actions","Force-Empowered Rend",string.format(
      "Melee Weapon Attack: %+d to hit, reach 5 ft., one target. Hit: %d (1d8 + %d) force damage.",atk,4+pb,pb))
    action("actions","Repair (3/Day)",string.format(
      "The defender or one construct or object within 5 feet regains 2d8+%d hit points.",pb))
    local deflect="The defender imposes disadvantage on an attack against someone else by a creature it sees within 5 feet."
    if level>=15 then deflect=deflect..string.format(" The attacker takes %d (1d4 %+d) force damage.",math.max(0,2+intelligence),intelligence) end
    action("reactions","Deflect Attack",deflect)
    if not Interface.isToken(DB.getValue(node,"token","")) then
      local picture=DB.getValue(node,"picture","")
      value("token","token",Interface.isToken(picture) and picture or "tokens/QuickSummon/Steel_Defender.png")
    end
  end
end
