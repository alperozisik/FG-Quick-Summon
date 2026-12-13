local primalForms={
  Land={size="Medium",speed="40 ft., climb 40 ft.",ac=13,hp=5,growth=5,hd=8,
    abilities={14,14,15,8,14,11},attack="Maul",die=8,bonus=2,damage="slashing"},
  Sea={size="Medium",speed="5 ft., swim 60 ft.",ac=13,hp=5,growth=5,hd=8,
    abilities={14,14,15,8,14,11},attack="Binding Strike",die=6,bonus=2,damage="piercing or bludgeoning"},
  Sky={size="Small",speed="10 ft., fly 60 ft.",ac=13,hp=4,growth=4,hd=6,
    abilities={6,16,13,8,14,8},attack="Shred",die=4,bonus=3,damage="slashing"},
}
local cleanupKeys={drakecompanion=true,wildfirespirit=true,homunculusservant=true}

local function normalized(name)
  return QuickSummonRules.normalize(name)
end

local function template(catalog,name)
  local base=normalized(name)
  local fallback
  for _,npc in ipairs(catalog) do
    if npc.normalized==base.." template" or npc.normalized==base.." legacy template" then return npc.key end
    if npc.normalized==base or npc.normalized==base.." legacy" then fallback=fallback or npc.key end
  end
  return fallback
end

function candidates(profile,catalog)
  local result={}
  if profile.feature=="primal" then
    for _,form in ipairs(profile.forms) do
      local name="Beast of the "..form
      result[#result+1]={key=template(catalog,name),name=name,form=form,
        creature=profile.creature,crLabel="-",classCompanion=true}
    end
    return result
  end
  local key=template(catalog,profile.companion)
  if not key then return result end
  for _,form in ipairs(profile.forms or {""}) do
    local name=profile.companion
    if form~="" then name=name.." ("..form..")" end
    result[#result+1]={key=key,name=name,form=form,creature=profile.creature,crLabel="-",classCompanion=true}
  end
  return result
end

local function value(node,field,v)
  DB.setValue(node,field,type(v)=="number" and "number" or "string",v)
end

local function action(node,list,name,desc)
  local entry
  for _,record in ipairs(DB.getChildList(node,list)) do
    local old=normalized(DB.getValue(record,"name",""))
    if old==normalized(name) then entry=record; break end
  end
  if not entry then entry=DB.createChild(DB.createChild(node,list)) end
  value(entry,"name",name)
  value(entry,"desc",desc)
end

local function attack(kind,bonus,reach,die,mod,damage)
  return string.format("%s Weapon Attack: %+d to hit, %s, one target. Hit: %d (1d%d + %d) %s damage.",
    kind,bonus,reach,math.floor((die+1)/2+mod),die,mod,damage)
end

local function updateProficiencyList(node,field,pb)
  local text=DB.getValue(node,field,"")
  text=text:gsub("([+-])%s*(%d+)",function(sign,number)
    return string.format("%+d",pb+(sign=="-" and -1 or 1)*tonumber(number))
  end)
  value(node,field,text)
end

local function improveRangerBeast(node,level,pb)
  value(node,"ac",DB.getValue(node,"ac",10)+pb)
  value(node,"hp",math.max(DB.getValue(node,"hp",1),4*level))
  updateProficiencyList(node,"savingthrows",pb)
  updateProficiencyList(node,"skills",pb)
  for _,list in ipairs({"actions","bonusactions","reactions","legendaryactions"}) do
    for _,entry in ipairs(DB.getChildList(node,list)) do
      local desc=DB.getValue(entry,"desc","")
      local changed
      desc,changed=desc:gsub("(Weapon Attack:%s*)([+-])%s*(%d+)(%s+to hit)",function(prefix,sign,number,suffix)
        return prefix..string.format("%+d",pb+(sign=="-" and -1 or 1)*tonumber(number))..suffix
      end)
      if changed>0 then
        local diceHit
        desc,diceHit=desc:gsub("(Hit:%s*)(%d+)(%s*%()(%d+d%d+)%s*([+-]?)%s*(%d*)(%)%s*)([%a ]+)( damage)",
          function(prefix,avg,open,dice,sign,flat,close,kind,last)
            local modifier=pb+(tonumber(flat) or 0)*(sign=="-" and -1 or 1)
            local formatted=modifier==0 and "" or string.format(modifier<0 and " - %d" or " + %d",math.abs(modifier))
            return prefix..(tonumber(avg)+pb)..open..dice..formatted..close..kind..
              (level>=7 and not kind:find("magic",1,true) and " magic" or "")..last
          end,1)
        if diceHit==0 then
          desc=desc:gsub("(Hit:%s*)(%d+)(%s+)([%a ]+)( damage)",function(prefix,amount,space,kind,last)
            return prefix..(tonumber(amount)+pb)..space..kind..
              (level>=7 and not kind:find("magic",1,true) and " magic" or "")..last
          end,1)
        end
        value(entry,"desc",desc)
      end
    end
  end
  local perception=DB.getValue(node,"skills",""):lower():match("perception%s*([+-]%d+)")
  if perception then
    local senses=DB.getValue(node,"senses","")
    value(node,"senses",(senses:gsub("([Pp]assive%s+[Pp]erception%s+)%d+","%1"..(10+tonumber(perception)))))
  end
end

local function buildPrimal(node,form,level,pb,atk,dc)
  local spec=primalForms[form]
  value(node,"type","beast")
  value(node,"size",spec.size)
  value(node,"speed",spec.speed)
  value(node,"ac",spec.ac+pb)
  value(node,"hp",spec.hp+spec.growth*level)
  value(node,"hd",level.."d"..spec.hd)
  value(node,"senses","darkvision 60 ft., passive Perception "..(12+pb))
  value(node,"languages","understands the languages of the ranger")
  local saves={}
  for i,name in ipairs({"strength","dexterity","constitution","intelligence","wisdom","charisma"}) do
    local score=spec.abilities[i]
    local mod=math.floor((score-10)/2)
    value(node,"abilities."..name..".score",score)
    value(node,"abilities."..name..".bonus",mod)
    saves[#saves+1]=string.format("%s %+d",name:sub(1,1):upper()..name:sub(2,3),mod+pb)
  end
  value(node,"savingthrows",table.concat(saves,", "))
  action(node,"traits","Primal Bond","The beast adds the ranger’s proficiency bonus to its ability checks and saving throws.")
  local magical=level>=7 and " magic" or ""
  local desc=attack("Melee",atk,"reach 5 ft.",spec.die,spec.bonus+pb,spec.damage..magical)
  if form=="Land" then
    action(node,"traits","Charge",string.format("After a 20-foot straight charge followed by a Maul hit, the target takes 3 (1d6) slashing%s damage and must succeed on a DC %d Strength saving throw or fall prone.",magical,dc))
  elseif form=="Sea" then
    action(node,"traits","Amphibious","The beast can breathe air and water.")
    desc=desc..string.format(" The target is grappled (escape DC %d).",dc)
  else
    action(node,"traits","Flyby","Leaving an enemy’s reach while flying does not provoke opportunity attacks.")
  end
  action(node,"actions",spec.attack,desc)
  if level>=11 then
    action(node,"traits","Bestial Fury","The beast can attack twice when the ranger commands it to take the Attack action.")
  end
end

local function buildDrake(node,form,level,pb)
  local damage=form:lower()
  value(node,"size",level>=15 and "Large" or level>=7 and "Medium" or "Small")
  value(node,"speed",level>=7 and "40 ft., fly 40 ft." or "40 ft.")
  value(node,"ac",14+pb)
  value(node,"hp",5+5*level)
  value(node,"hd",level.."d10")
  value(node,"savingthrows",string.format("Dex %+d, Wis %+d",1+pb,2+pb))
  value(node,"damageimmunities",damage)
  value(node,"summon",0)
  local extra=level>=15 and 2 or level>=7 and 1 or 0
  local desc=attack("Melee",3+pb,"reach 5 ft.",6,pb,"piercing")
  if extra>0 then
    desc=desc:sub(1,-2)..string.format(" plus %d (%dd6) %s damage.",math.floor(3.5*extra),extra,damage)
  end
  action(node,"actions","Bite",desc)
  action(node,"traits","Draconic Essence","The drake is immune to "..damage.." damage. Infused Strikes deals "..damage.." damage.")
  action(node,"reactions","Infused Strikes","When another creature the drake can see within 30 feet hits with a weapon attack, the target takes 3 (1d6) additional "..damage.." damage.")
  local token=QuickSummonTokens.resolve("Drake_"..form..".png")
  if token then
    DB.setValue(node,"token","token",token)
    DB.setValue(node,"picture","token",token)
  end
end

local function addSummoningBurst(node,dc)
  for _,trait in ipairs(DB.getChildList(node,"traits")) do
    local desc=DB.getValue(trait,"desc",""):lower()
    if normalized(DB.getValue(trait,"name",""))=="appearance" and desc:find("2d6 fire damage",1,true) then
      DB.deleteNode(trait)
    end
  end
  action(node,"actions","Summoning Burst",string.format(
    "When the spirit appears, each creature within 10 feet of it other than the summoning druid must succeed on a DC %d Dexterity saving throw or take 7 (2d6) fire damage.",dc))
end

local function buildWildfire(node,level,pb,atk,dc)
  value(node,"hp",5+5*level)
  value(node,"summon",0)
  action(node,"actions","Flame Seed",attack("Ranged",atk,"range 60 ft.",6,pb,"fire"))
  addSummoningBurst(node,dc)
  action(node,"actions","Fiery Teleportation",string.format(
    "The spirit and willing creatures within 5 feet of it teleport up to 15 feet to unoccupied spaces the druid can see. Each creature within 5 feet of the departure point must succeed on a DC %d Dexterity saving throw or take %d (1d6 + %d) fire damage.",dc,3+pb,pb))
  local token=QuickSummonTokens.resolve("Wildfire_Spirit.png")
  if token then
    DB.setValue(node,"token","token",token)
    DB.setValue(node,"picture","token",token)
  end
end

local function buildHomunculus(node,level,pb,atk,int)
  value(node,"hp",math.max(1,1+int+level))
  value(node,"hd",level.."d4")
  value(node,"savingthrows",string.format("Dex %+d",2+pb))
  value(node,"skills",string.format("Perception %+d, Stealth %+d",2*pb,2+pb))
  value(node,"senses","darkvision 60 ft., passive Perception "..(10+2*pb))
  value(node,"summon",0)
  action(node,"actions","Force Strike",attack("Ranged",atk,"range 30 ft.",4,pb,"force"))
  action(node,"reactions","Channel Magic","While within 120 feet of the artificer, the homunculus can deliver a touch spell the artificer casts.")
end

function build(node,cast,row)
  local profile=cast.profile
  local level=QuickSummonFeatures.classLevel(cast.character,profile.class)
  local actor=ActorManager.resolveActor(cast.character)
  local pb=ActorManager5E.getAbilityBonus(actor,"prf") or 0
  local ability=ActorManager5E.getAbilityBonus(actor,profile.class=="artificer" and "intelligence" or "wisdom") or 0
  local atk,dc=pb+ability,8+pb+ability
  if profile.feature=="rangerbeast" then
    improveRangerBeast(node,level,pb)
  elseif profile.feature=="primal" then
    buildPrimal(node,row.form,level,pb,atk,dc)
  elseif profile.feature=="drake" then
    buildDrake(node,row.form,level,pb)
  elseif profile.feature=="wildfire" then
    buildWildfire(node,level,pb,atk,dc)
  elseif profile.feature=="homunculus" then
    buildHomunculus(node,level,pb,atk,ability)
  end
end

function addOwnerEffect(node,cast,row,source)
  if not source or cast.profile.feature~="drake" or
      QuickSummonFeatures.classLevel(cast.character,"ranger")<7 then return end
  local effect=EffectManager.addEffectByTable(source,{
    sName="Drake Companion; RESIST: "..row.form:lower(), nDuration=0,bSkipAnnounce=true,
  })
  if effect then value(node,"qs_companion_owner_effect",DB.getPath(effect)) end
end

function clearOwnerEffect(node)
  local path=DB.getValue(node,"qs_companion_owner_effect","")
  local effect=path~="" and DB.findNode(path)
  if effect then DB.deleteNode(effect) end
end

function migrateWildfire(node)
  local dc=DB.getValue(node,"qs_wildfire_dc",0)
  if dc==0 or DB.getValue(node,"qs_unique","")~="wildfirespirit" then return end
  local aura=DB.findNode(DB.getValue(node,"qs_wildfire_aura",""))
  if aura and DB.getChild(aura,"...")==node then DB.deleteNode(aura) end
  local record=DB.findNode(DB.getValue(node,"qs_record",""))
  if record then
    addSummoningBurst(record,dc)
    DB.deleteChild(record,"qs_wildfire_dc")
  end
  addSummoningBurst(node,dc)
  for _,field in ipairs({"qs_wildfire_aura","qs_wildfire_pending","qs_wildfire_dc"}) do DB.deleteChild(node,field) end
end

local function cleanupDefeated(_,target)
  local node=ActorManager.getCTNode(target)
  if not node then return end
  local modern=DB.getValue(node,"qs_edition","")=="2024"
  if DB.getValue(node,"wounds",0)>=DB.getValue(node,"hptotal",1) then
    if modern and DB.getValue(node,"qs_disappear_zero",0)==1 then
      QuickSummonUnsummon.dismiss(node,"Summon reduced to 0 HP")
      return
    elseif not modern and cleanupKeys[DB.getValue(node,"qs_unique","")] then
      CombatManager.deleteCombatant(node)
      return
    end
  end
  if not ActorManager.isPC(target) or (ActorHealthManager.getHealthStatus(target) or ""):lower()~="dead" then return end
  local character=ActorManager.getCreatureNode(target)
  if not character then return end
  local path=DB.getPath(character)
  QuickSummonUnsummon.batch(function()
    for _,entry in pairs(CombatManager.getCombatantNodes()) do
      if DB.getValue(entry,"qs_owner","")==path then
        local key=DB.getValue(entry,"qs_unique","")
        local power=DB.findNode(DB.getValue(entry,"qs_power",""))
        if DB.getValue(entry,"qs_owner_death",0)==1 then
          QuickSummonUnsummon.dismiss(entry,"Caster died")
        elseif DB.getValue(entry,"qs_edition","")~="2024" and (cleanupKeys[key]
            or (power and normalized(DB.getValue(power,"name",""))=="primal companion")) then
          CombatManager.deleteCombatant(entry)
        end
      end
    end
  end)
end

function onInit()
  if not Session.IsHost then return end
  GameManager.addEventFunction("onDamagePostResolve",cleanupDefeated)
end
