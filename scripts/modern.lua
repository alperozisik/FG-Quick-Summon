local kinds={"traits","actions","bonusactions","reactions","legendaryactions","lairactions"}
local abilityNames={"strength","dexterity","constitution","intelligence","wisdom","charisma"}
local modernSources={"arcana unleashed","forge of the artificer","heroes of faer","horrors within",
  "5e srd 5 2","wotc50phb","wotc50mm","wotc50dmg"}
local legacySources={"tasha","fizban","xanathar","legacy","lost laboratory","book of many things",
  "icewind dale","wildemount","eberron rising","van richten","curse of strahd","tomb of annihilation"}

local function set(node,field,value)
  DB.setValue(node,field,type(value)=="number" and "number" or "string",value)
end

function recordEdition(node, fallback)
  if not node then return fallback end
  local version=QuickSummonRules.normalize(DB.getValue(node,"version",""))
  if version=="2024" or version=="2025" then return "2024" end
  if version=="2014" or version=="legacy" then return "2014" end
  local module=(DB.getModule and DB.getModule(node)) or ""
  local source=QuickSummonRules.normalize(module.." "..DB.getValue(node,"source",""))
  for _,label in ipairs(legacySources) do
    if source:find(label,1,true) then return "2014" end
  end
  for _,label in ipairs(modernSources) do
    if source:find(label,1,true) then return "2024" end
  end
  if source:find("2024",1,true) or source:find("2025",1,true) then return "2024" end
  -- In 5E, a module record with no version tag uses the 2014 record format.
  if module~="" or DB.getChild and DB.getChild(node,"version") then return "2014" end
  return fallback or (OptionsManager.isOption("GAVE","2024") and "2024" or "2014")
end

local function nameOf(npc)
  return QuickSummonRules.normalize(npc.templateBase or npc.name):gsub(" legacy$","")
end

local function sourceFor(catalog,base,form)
  local generic
  base=QuickSummonRules.normalize(base)
  local exact=QuickSummonRules.normalize(base.." "..form)
  for _,npc in ipairs(catalog) do
    if npc.edition=="2024" then
      local name=nameOf(npc)
      if form~="" and name==exact then return npc.key end
      if name==base then generic=generic or npc.key end
    end
  end
  return generic
end

function candidates(p,catalog)
  local rows={}
  if p.mode=="objects" then
    for _,size in ipairs({"Tiny","Small","Medium","Large","Huge"}) do
      rows[#rows+1]={name="Animated Object ("..size..")",form=size,creature="Construct",crLabel="-",
        key=sourceFor(catalog,"Animated Object",size),modernStat=true,cost=size=="Huge" and 3 or size=="Large" and 2 or 1}
    end
    return rows
  end
  for i,form in ipairs(p.forms or {""}) do
    local name=p.template
    local base=name
    if p.feature=="primal" then name="Beast of the "..form; base=name
    elseif form~="" then name=name.." ("..form..")" end
    rows[i]={name=name,form=form,creature=p.creature,crLabel="-",modernStat=true,
      key=sourceFor(catalog,base,form),index=i}
  end
  return rows
end

local function add(node,list,name,desc)
  local entry=DB.createChild(DB.createChild(node,list))
  set(entry,"name",name)
  set(entry,"desc",desc)
end

local function dice(count,sides,bonus)
  local average=math.floor(count*(sides+1)/2+bonus)
  local mod=bonus==0 and "" or string.format(bonus>0 and " + %d" or " - %d",math.abs(bonus))
  return string.format("%d (%dd%d%s)",average,count,sides,mod)
end

local function actions(node,atk,dc)
  return {
    trait=function(name,text) add(node,"traits",name,text) end,
    bonus=function(name,text) add(node,"bonusactions",name,text) end,
    reaction=function(name,text) add(node,"reactions",name,text) end,
    action=function(name,text) add(node,"actions",name,text) end,
    attack=function(name,reach,count,sides,mod,damage,extra,additionalDamage)
      local kind=reach:find("range ",1,true)==1 and "Ranged" or "Melee"
      add(node,"actions",name,string.format("%s Weapon Attack: %+d to hit, %s, one target. Hit: %s %s damage%s.%s",
        kind,atk,reach,dice(count,sides,mod),damage,additionalDamage and " plus "..additionalDamage or "",
        extra and " "..extra or ""))
    end,
    multi=function(slot,name) add(node,"actions","Multiattack",
      string.format("The creature makes %d %s attack(s).",math.floor(slot/2),name)) end,
    save=function(list,name,ability,text)
      add(node,list,name,string.format("The target must succeed on a DC %d %s saving throw. %s",dc,ability,text))
    end,
  }
end

local data={
  ["Bestial Spirit"]={"Small",{18,11,16,4,14,5},12,"30 ft.","darkvision 60 ft."},
  ["Fey Spirit"]={"Small",{13,16,14,14,11,16},10,"30 ft., fly 30 ft.","darkvision 60 ft.","Sylvan","charmed"},
  ["Undead Spirit"]={"Medium",{12,16,15,4,10,9},10,"30 ft.","darkvision 60 ft.",nil,
    "exhaustion, frightened, paralyzed, poisoned","necrotic, poison"},
  ["Aberrant Spirit"]={"Medium",{16,10,15,16,10,6},10,"30 ft.","darkvision 60 ft.","Deep Speech",nil,"psychic"},
  ["Construct Spirit"]={"Medium",{18,10,18,14,11,5},10,"30 ft.","darkvision 60 ft.",nil,
    "charmed, exhaustion, frightened, paralyzed, poisoned",nil,"poison"},
  ["Elemental Spirit"]={"Medium",{18,15,17,4,10,16},10,"40 ft.","darkvision 60 ft.","Primordial",
    "exhaustion, paralyzed, petrified, poisoned","poison"},
  ["Celestial Spirit"]={"Large",{16,14,16,10,14,16},12,"30 ft., fly 40 ft.","darkvision 60 ft.","Celestial",
    "charmed, frightened",nil,"radiant"},
  ["Draconic Spirit"]={"Large",{19,14,17,10,14,14},12,"30 ft., fly 60 ft., swim 30 ft.",
    "blindsight 30 ft., darkvision 60 ft.","Draconic","charmed, frightened, poisoned",nil,"acid, cold, fire, lightning, poison"},
  ["Fiendish Spirit"]={"Large",{13,16,15,10,10,16},10,"40 ft.","darkvision 60 ft.","Abyssal, Infernal, telepathy 60 ft.",
    "poisoned","poison","fire"},
  ["Giant Insect"]={"Large",{17,13,15,4,14,3},12,"40 ft., climb 40 ft.","darkvision 60 ft."},
  ["Otherworldly Steed"]={"Large",{18,12,14,6,12,8},11,"60 ft.",nil,"telepathy 1 mile (caster only)"},
  ["Animated Object"]={"Medium",{16,10,10,3,3,1},6,"30 ft.","blindsight 30 ft.",nil,
    "charmed, exhaustion, frightened, paralyzed, poisoned","poison, psychic"},
  ["Homunculus Servant"]={"Tiny",{4,15,12,10,10,7},10,"20 ft., fly 30 ft.","darkvision 60 ft.","telepathy 1 mile (caster only)",
    "exhaustion, poisoned","poison"},
  ["Steel Defender"]={"Medium",{14,12,14,4,10,6},10,"40 ft.","darkvision 60 ft.",nil,"charmed, exhaustion, poisoned","poison"},
  ["Battle Familiar"]={"Medium",{16,16,12,8,13,10},11,"40 ft., swim 30 ft.","darkvision 60 ft.",nil,"charmed, frightened"},
  ["Dinosaur Spirit"]={"Huge",{21,11,15,4,12,9},11,"40 ft."},
  ["Plant Spirit"]={"Large",{17,13,14,10,13,10},11,"40 ft."},
  ["Beast of the Land"]={"Medium",{14,14,15,8,14,11},12,"40 ft., climb 40 ft.","darkvision 60 ft."},
  ["Beast of the Sea"]={"Medium",{14,14,15,8,14,11},12,"5 ft., swim 60 ft.","darkvision 60 ft."},
  ["Beast of the Sky"]={"Small",{6,16,13,8,14,11},12,"10 ft., fly 60 ft.","darkvision 60 ft."},
}

local function stats(node,spec,creature)
  set(node,"size",spec[1])
  set(node,"type",creature:lower())
  set(node,"alignment",(creature=="Construct" and spec==data["Animated Object"] or spec==data["Giant Insect"]) and "unaligned" or "neutral")
  set(node,"speed",spec[4])
  set(node,"senses",(spec[5] and spec[5]..", " or "").."passive Perception "..spec[3])
  set(node,"languages",spec[6] or "understands the caster's languages")
  set(node,"conditionimmunities",spec[7] or "")
  set(node,"damageimmunities",spec[8] or "")
  set(node,"damageresistances",spec[9] or "")
  set(node,"cr","")
  set(node,"xp",0)
  set(node,"hd","")
  set(node,"summon",0)
  set(node,"savingthrows","")
  set(node,"skills","")
  for i,key in ipairs(abilityNames) do
    set(node,"abilities."..key..".score",spec[2][i])
    set(node,"abilities."..key..".bonus",math.floor((spec[2][i]-10)/2))
  end
  for _,kind in ipairs(kinds) do DB.deleteChildren(node,kind) end
end

local function trainedSaves(node,spec,bonus,ability)
  local saves={}
  for i,key in ipairs(abilityNames) do
    local mod=math.floor((spec[2][i]-10)/2)
    if not ability or ability[key] then mod=mod+bonus end
    saves[i]=string.format("%s %+d",key:sub(1,3):upper(),mod)
  end
  set(node,"savingthrows",table.concat(saves,", "))
end

local function reach(feet) return "reach "..(feet or 5).." ft." end
local function range(feet) return "range "..feet.." ft." end
local function fly(node,speed) set(node,"speed",DB.getValue(node,"speed","")..", "..speed) end
local builders={}

builders["Bestial Spirit"]=function(node,a,form,slot)
  if form=="Air" then
    fly(node,"fly 60 ft.")
    a.trait("Flyby","Flying out of an enemy's reach does not provoke opportunity attacks.")
  else
    fly(node,form=="Land" and "climb 30 ft." or "swim 30 ft.")
    a.trait("Pack Tactics","The spirit has advantage when an ally that isn't incapacitated is within 5 feet of the target.")
    if form=="Water" then a.trait("Water Breathing","The spirit breathes only underwater.") end
  end
  a.multi(slot,"Rend")
  a.attack("Rend",reach(),1,8,4+slot,"piercing")
end

builders["Fey Spirit"]=function(_,a,form,slot)
  a.multi(slot,"Fey Blade")
  a.attack("Fey Blade",reach(),2,6,3+slot,"force")
  if form=="Mirthful" then
    a.save("bonusactions","Fey Step (Mirthful)","Wisdom",
      "After the spirit teleports up to 30 feet, choose a visible creature within 10 feet. Failure: it is charmed by the caster and the spirit for 1 minute or until damaged.")
  else
    a.bonus("Fey Step ("..form..")","Teleport up to 30 feet to a visible vacant space. "..(form=="Fuming"
      and "The spirit has advantage on its next attack before this turn ends."
      or "Create a 10-foot cube of magical darkness within 5 feet until the end of the spirit's next turn."))
  end
end

builders["Undead Spirit"]=function(node,a,form,slot)
  if form=="Ghostly" then
    fly(node,"fly 40 ft. (hover)")
    a.trait("Incorporeal Passage","The spirit treats creatures and objects as difficult terrain. If it ends in an object, it is pushed out and takes 1d10 force damage per 5 feet moved.")
    a.multi(slot,"Deathly Touch")
    a.attack("Deathly Touch",reach(),1,8,3+slot,"necrotic","The target is frightened until the end of its next turn.")
  elseif form=="Putrid" then
    a.save("traits","Festering Aura","Constitution",
      "This affects creatures other than the caster starting within 5 feet. Failure: poisoned until the start of their next turn.")
    a.multi(slot,"Rotting Claw")
    a.attack("Rotting Claw",reach(),1,6,3+slot,"slashing","A poisoned target is paralyzed until the end of its next turn.")
  else
    a.multi(slot,"Grave Bolt")
    a.attack("Grave Bolt",range(150),2,4,3+slot,"necrotic")
  end
end

builders["Aberrant Spirit"]=function(node,a,form,slot)
  if form=="Slaad" then
    a.trait("Regeneration","Regain 5 HP at the start of the spirit's turn while it has at least 1 HP.")
    a.multi(slot,"Claw")
    a.attack("Claw",reach(),1,10,3+slot,"slashing","The target cannot regain HP until the start of the spirit's next turn.")
  elseif form=="Mind Flayer" then
    a.save("traits","Whispering Aura","Wisdom",
      "This affects creatures other than the caster within 5 feet at the start of the spirit's turn if it isn't incapacitated. Failure: 7 (2d6) psychic damage.")
    a.multi(slot,"Psychic Slam")
    a.attack("Psychic Slam",reach(),1,8,3+slot,"psychic")
  else
    fly(node,"fly 30 ft. (hover)")
    a.multi(slot,"Eye Ray")
    a.attack("Eye Ray",range(150),1,8,3+slot,"psychic")
  end
end

builders["Construct Spirit"]=function(_,a,form,slot)
  a.multi(slot,"Slam")
  a.attack("Slam",reach(),1,8,4+slot,"bludgeoning")
  if form=="Stone" then
    a.save("traits","Stony Lethargy","Wisdom",
      "The spirit can target a creature it sees starting within 10 feet. Failure: half speed and no opportunity attacks until the start of its next turn.")
  elseif form=="Metal" then
    a.trait("Heated Body","A creature that hits the spirit in melee or starts its turn grappling it takes 5 (1d10) fire damage.")
  else
    a.reaction("Berserk Lashing","When a creature damages the spirit, it slams that creature if possible. Otherwise it moves up to half speed toward it without provoking opportunity attacks.")
  end
end

builders["Elemental Spirit"]=function(node,a,form,slot)
  local resist={Air="lightning, thunder",Earth="piercing, slashing",Water="acid"}
  local travel={Air="fly 40 ft. (hover)",Earth="burrow 40 ft.",Water="swim 40 ft."}
  if travel[form] then fly(node,travel[form]) end
  if form=="Fire" then set(node,"damageimmunities","fire, poison")
  else set(node,"damageresistances",resist[form]) end
  if form~="Earth" then a.trait("Amorphous Form","A 1-inch gap does not count as difficult terrain for this spirit.") end
  a.multi(slot,"Slam")
  a.attack("Slam",reach(),1,10,4+slot,({Earth="bludgeoning",Water="cold",Air="lightning",Fire="fire"})[form])
end

builders["Celestial Spirit"]=function(_,a,form,slot)
  local weapon=form=="Avenger" and "Radiant Bow" or "Radiant Mace"
  a.multi(slot,weapon)
  if form=="Avenger" then a.attack(weapon,range(600),2,6,2+slot,"radiant")
  else a.attack(weapon,reach(),1,10,3+slot,"radiant","The spirit or a creature it sees within 10 feet of the target gains 1d10 temporary HP.") end
  a.action("Healing Touch (1/Day)","Another creature the spirit touches regains "..dice(2,8,slot).." hit points.")
end

builders["Draconic Spirit"]=function(node,a,form,slot)
  set(node,"ac",14+slot)
  set(node,"hp",50+10*(slot-5))
  a.trait("Shared Resistances","The caster gains resistance to the damage type chosen for this trait until the spell ends.")
  a.action("Multiattack","Make "..math.floor(slot/2).." Rend attack(s) and use Breath Weapon.")
  a.attack("Rend",reach(10),1,6,4+slot,"piercing")
  a.save("actions","Breath Weapon","Dexterity","30-foot cone. Failure: 7 (2d6) "..form:lower().." damage. Success: half damage.")
end

builders["Fiendish Spirit"]=function(node,a,form,slot)
  a.trait("Magic Resistance","The spirit has advantage on saving throws against spells and other magical effects.")
  if form=="Demon" then
    fly(node,"climb 40 ft.")
    a.save("traits","Death Throes","Dexterity","When the spirit drops to 0 HP or the spell ends, every creature within 10 feet is affected. Failure: "..dice(2,10,slot).." fire damage. Success: half damage.")
    a.multi(slot,"Bite")
    a.attack("Bite",reach(),1,12,3+slot,"necrotic")
  elseif form=="Devil" then
    fly(node,"fly 60 ft.")
    a.trait("Devil's Sight","Magical darkness does not impede this spirit's darkvision.")
    a.multi(slot,"Fiery Strike")
    a.attack("Fiery Strike (Melee)",reach(),2,6,3+slot,"fire")
    a.attack("Fiery Strike (Ranged)",range(150),2,6,3+slot,"fire")
  else
    a.multi(slot,"Claws")
    a.attack("Claws",reach(),1,8,3+slot,"slashing","After the attack, the spirit can teleport up to 30 feet to a visible vacant space.")
  end
end

builders["Giant Insect"]=function(node,a,form,slot)
  if form=="Wasp" then fly(node,"fly 40 ft.") end
  a.trait("Spider Climb","The insect can climb on difficult surfaces and ceilings without a check.")
  a.multi(slot,form=="Spider" and "Poison Jab or Web Bolt" or "Poison Jab")
  a.attack("Poison Jab",reach(10),1,6,3+slot,"piercing",nil,"2 (1d4) poison damage")
  if form=="Spider" then a.attack("Web Bolt",range(60),1,10,3+slot,"bludgeoning",
    "The target's speed is 0 until the start of the insect's next turn.") end
  if form=="Centipede" then a.save("bonusactions","Venomous Spew","Constitution",
    "Target a visible creature within 10 feet. Failure: poisoned until the start of the insect's next turn.") end
end

builders["Otherworldly Steed"]=function(node,a,form,slot)
  set(node,"type",form:lower())
  set(node,"ac",10+slot)
  set(node,"hp",5+10*slot)
  set(node,"hd",slot.."d10")
  if slot>=4 then fly(node,"fly 60 ft.") end
  a.trait("Life Bond","While the steed is within 5 feet, it regains the same HP the caster regains from a level 1+ spell.")
  a.attack("Otherworldly Slam",reach(),1,8,slot,({Celestial="radiant",Fey="psychic",Fiend="necrotic"})[form])
  if form=="Celestial" then a.bonus("Healing Touch (1/Long Rest)",
    "A creature within 5 feet regains "..dice(2,8,slot).." hit points.")
  elseif form=="Fey" then a.bonus("Fey Step (1/Long Rest)","The steed and rider teleport up to 60 feet to a vacant space.")
  else a.save("bonusactions","Fell Glare (1/Long Rest)","Wisdom",
    "Target one creature the steed sees within 60 feet. Failure: frightened until the end of the caster's next turn.") end
end

builders["Animated Object"]=function(node,a,form,slot,ability)
  set(node,"size",form)
  set(node,"ac",15)
  local large,huge=form=="Large",form=="Huge"
  set(node,"hp",huge and 40 or large and 20 or 10)
  a.attack("Slam",reach(),slot-((large or huge) and 3 or 4),huge and 12 or large and 6 or 4,(large or huge) and 3+ability or 3,"force")
end

builders["Homunculus Servant"]=function(node,a,_,slot,_,_,spec)
  set(node,"ac",13)
  set(node,"hp",5+5*slot)
  set(node,"hd",slot.."d4")
  trainedSaves(node,spec,slot)
  local atkText="When a successful Dexterity save would halve damage, take none instead. On a failure take half. This requires the homunculus to be able to act."
  a.trait("Evasion",atkText)
  a.trait("Magic Bond","The spell level is added to the homunculus's ability checks and saving throws.")
  a.attack("Force Strike (Melee)",reach(),1,6,slot,"force")
  a.attack("Force Strike (Ranged)",range(30),1,6,slot,"force")
  a.reaction("Channel Magic","Deliver the caster's touch spell while within 120 feet of the caster.")
end

builders["Battle Familiar"]=function(node,a,form,slot,_,_,spec,cast)
  set(node,"type",(cast.profile.types[cast.option] or "Fey"):lower())
  set(node,"ac",11+slot+(form=="Brute" and 2 or 0))
  set(node,"hp",(form=="Brute" and 30 or 20)+5*(slot-2))
  trainedSaves(node,spec,math.floor(slot/2))
  a.trait("Talented","Add half the spell level, rounded down, to ability checks and saving throws.")
  if form=="Flyer" then
    fly(node,"fly 30 ft. (hover)")
    a.trait("Flyby","Flying out of an enemy's reach does not provoke opportunity attacks.")
  elseif form=="Stalker" then a.action("Prowl","Move up to half speed without provoking opportunity attacks, then optionally Hide.") end
  a.action("Multiattack","Make "..math.floor(slot/2).." Rend attack(s)."..
    (form=="Stalker" and " The familiar may replace one attack with Prowl." or ""))
  a.attack("Rend",reach(),1,8,3+slot,"force")
end

builders["Dinosaur Spirit"]=function(node,a,form,slot,_,dc,spec)
  set(node,"ac",11+slot+(form=="Ankylosaur" and 2 or 0))
  set(node,"hp",60+10*(slot-6))
  trainedSaves(node,spec,math.floor(slot/2),{strength=true,constitution=true})
  if form=="Ankylosaur" then a.trait("Siege Monster","Deal double damage to objects and structures.")
  elseif form=="Tyrannosaur" then
    a.attack("Bite",reach(10),2,10,5+slot,"piercing","A Large or smaller target is grappled and restrained (escape DC "..dc..").")
  else a.attack("Gore",reach(),1,10,5+slot,"piercing",
    "After moving at least 20 feet straight toward a Huge or smaller target before the hit, add 1d10 piercing damage and knock it prone.") end
  a.multi(slot,({Tyrannosaur="Bite or Slam",Triceratops="Gore or Slam"})[form] or "Slam")
  a.attack("Slam",reach(10),1,10,5+slot,"bludgeoning")
end

builders["Plant Spirit"]=function(node,a,form,slot)
  set(node,"ac",11+slot+(form=="Tree" and 2 or 0))
  set(node,"hp",50+10*(slot-5))
  if form=="Fungus" then
    a.multi(slot,"Spore Spray")
    local extra="A target is poisoned until the end of its next turn. If already poisoned, it instead takes 3d4 extra poison damage."
    a.attack("Spore Spray (Melee)",reach(),1,4,slot,"poison",extra)
    a.attack("Spore Spray (Ranged)",range(30),1,4,slot,"poison",extra)
  else
    a.multi(slot,"Slam")
    a.attack("Slam",reach(),1,10,3+slot,"bludgeoning")
    if form=="Vine" then
      fly(node,"climb 40 ft.")
      a.bonus("Twist Away","Take the Dash or Disengage action.")
    else a.trait("Siege Monster","Deal double damage to objects and structures.") end
  end
end

function build(node,cast,row,atk,dc,ability,pb)
  local p=cast.profile
  local key=p.feature=="primal" and row.name or p.template or "Animated Object"
  local spec=data[key]
  local slot=effectiveSlot(cast)
  if p.feature=="primal" or p.feature=="defender" then
    ability=ActorManager5E.getAbilityBonus(ActorManager.resolveActor(cast.character),
      p.feature=="primal" and "wisdom" or "intelligence") or 0
    atk,dc=pb+ability,8+pb+ability
  end
  stats(node,spec,row.creature)
  local a=actions(node,atk,dc)
  if p.feature=="primal" then
    local level=QuickSummonFeatures.classLevel(cast.character,"ranger")
    local sky=row.form=="Sky"
    set(node,"ac",13+ability)
    set(node,"hp",sky and 4+4*level or 5+5*level)
    set(node,"hd",level..(sky and "d6" or "d8"))
    set(node,"senses",(row.form=="Sea" and "darkvision 90 ft." or "darkvision 60 ft.")..", passive Perception "..(12+pb))
    trainedSaves(node,spec,pb)
    a.trait("Primal Bond","Add the ranger's proficiency bonus to the beast's ability checks and saving throws.")
    local damage=cast.primalDamage or (row.form=="Sea" and "piercing" or "slashing")
    local extra
    if row.form=="Land" then extra="After moving 20 feet straight toward the target before the hit, add 1d6 "..damage.." damage and knock a Large or smaller target prone."
    elseif row.form=="Sea" then
      a.trait("Amphibious","The beast breathes air and water.")
      extra="The target is grappled (escape DC "..dc..")."
    else a.trait("Flyby","Flying out of enemy reach does not provoke opportunity attacks.") end
    a.attack("Beast's Strike",reach(),1,sky and 4 or row.form=="Sea" and 6 or 8,(sky and 3 or 2)+ability,damage,extra)
    if level>=7 then a.bonus("Exceptional Training","When commanded, the beast can also Dash, Disengage, Dodge, or Help as a bonus action.") end
    if level>=11 then a.trait("Bestial Fury","The beast can strike twice when commanded to attack and can share Hunter's Mark damage once per turn.") end
  elseif p.feature=="defender" then
    local level=QuickSummonFeatures.classLevel(cast.character,"artificer")
    set(node,"ac",12+ability)
    set(node,"hp",5+5*level)
    set(node,"hd",level.."d8")
    trainedSaves(node,spec,pb)
    a.trait("Steel Bond","Add the artificer's proficiency bonus to the defender's ability checks and saves.")
    a.attack("Force-Empowered Rend",reach(),1,8,2+ability,"force")
    a.action("Repair (3/Day)","The defender or a visible construct or object within 5 feet regains "..dice(2,8,ability).." hit points.")
    a.reaction("Deflect Attack","A creature the defender sees within 5 feet has disadvantage on an attack against someone else."..
      (level>=15 and " It takes "..dice(1,4,ability).." force damage." or ""))
    if not Interface.isToken(DB.getValue(node,"token","")) then
      DB.setValue(node,"token","token","tokens/QuickSummon/Steel_Defender.png")
    end
  else
    if p.scales then
      local index=row.index
      local ac=type(p.ac)=="table" and p.ac[index] or p.ac
      set(node,"ac",ac+slot)
      set(node,"hp",p.hp[index]+(slot-p.level)*p.growth)
    elseif key=="Giant Insect" then
      set(node,"ac",11+slot)
      set(node,"hp",30+10*(slot-4))
    end
    builders[key](node,a,row.form,slot,ability,dc,spec,cast)
  end
  set(node,"qs_scaling_revision",2)
  set(node,"summon_level",slot)
  set(node,"summon_pb",pb)
end

function effectiveSlot(cast)
  local base=cast.slot and cast.slot>0 and cast.slot or cast.profile.level
  return base+(cast.extraLevel or 0)
end

local function level(cast,class,feature)
  return QuickSummonFeatures.classLevel(cast.character,class,feature,"2024")
end

local function has(cast,feature)
  return QuickSummonFeatures.hasFeature(cast.character,feature,"2024")
end

local function findPower(character,name)
  for _,power in ipairs(DB.getChildList(character,"powers")) do
    if QuickSummonRules.normalize(DB.getValue(power,"name",""))==name then return power end
  end
end

local function sorceryPool(character)
  return findPower(character,"sorcery points") or findPower(character,"font of magic")
end

function sorceryAvailable(character,amount)
  local pool=sorceryPool(character)
  if not pool then return false end
  local max=DB.getValue(pool,"prepared",0)
  if max<amount then return false end
  return DB.getValue(pool,"cast",0)+amount<=max
end

function spendSorcery(character,amount)
  if not sorceryAvailable(character,amount) then return false end
  local pool=sorceryPool(character)
  set(pool,"cast",DB.getValue(pool,"cast",0)+amount)
  return true
end

local function push(rows,name,options)
  options=options or {}
  options.name=name
  rows[#rows+1]=options
end

local function option(rows,cast,label,resource,entries)
  if resource and not QuickSummonLegacy.freeAvailable(cast,resource) then return end
  entries=entries or {}
  entries.resource=resource
  push(rows,label,entries)
end

function choices(cast)
  local p=cast.profile
  local rows={}
  if cast.resource=="wild24" then
    if (cast.available[cast.slot] or 0)>0 then push(rows,"Use a spell slot",{castingStat="wisdom"}) end
    if QuickSummonLegacy.wildAvailable(cast.character,true) then push(rows,"Spend a Wild Shape use",{useWild=true,castingStat="wisdom"}) end
    return rows
  end
  if cast.resource=="beast24" then
    if sorceryAvailable(cast.character,3) then
      push(rows,"Spend 3 Sorcery Points",{sorcery=3,omen=true,castingStat="charisma"})
      push(rows,"Spend 3 Sorcery Points · no concentration",{sorcery=3,omen=true,short=true,castingStat="charisma"})
    end
    return rows
  end
  if not cast.alias then push(rows,"Cast normally") end
  local function free(key,label,ability,short)
    if cast.alias and cast.resource~=key then return end
    if short then option(rows,cast,label.." · spell slot, no concentration",nil,{short=true,castingStat=ability}) end
    option(rows,cast,label.." · free cast",key,{castingStat=ability})
    if short then option(rows,cast,label.." · free cast, no concentration",key,{short=true,castingStat=ability}) end
  end
  if p.name=="Find Steed" and level(cast,"paladin","faithful steed")>=5 then
    free("steed24","Faithful Steed","charisma")
  elseif p.name=="Summon Dragon" and level(cast,"sorcerer","dragon companion")>=18 then
    free("dragon24","Dragon Companion","charisma",true)
  elseif p.name=="Summon Fey" and level(cast,"ranger","fey reinforcements")>=11 then
    free("fey24","Fey Reinforcements","wisdom",true)
  elseif p.name=="Battle Familiar" and (has(cast,"warlike familiar") or cast.resource=="battle24") then
    free("battle24","Warlike Familiar",nil)
  elseif p.name=="Find Familiar" and (has(cast,"familiar friend") or cast.resource=="familiar24") then
    free("familiar24","Familiar Friend",nil)
  elseif p.name=="Summon Aberration" and level(cast,"warlock","create thrall")>=14 then
    push(rows,"Create Thrall · no concentration",{short=true,thrall=true,castingStat="charisma"})
  elseif p.name=="Animate Dead" and level(cast,"wizard","undead thralls")>=6 then
    push(rows,"Undead Thralls · effective level +1",{extraLevel=1,castingStat="intelligence"})
    option(rows,cast,"Undead Thralls · free cast, effective level +1","undead24",{extraLevel=1,castingStat="intelligence"})
  end
  if (p.name=="Summon Beast" or p.name=="Summon Fey")
      and level(cast,"wizard","phantasmal creatures")>=6 then
    push(rows,"Phantasmal Creatures · Illusion",{school="illusion",castingStat="intelligence"})
    option(rows,cast,"Phantasmal Creatures · free cast, half HP",
      p.name=="Summon Beast" and "phantasmbeast24" or "phantasmfey24",{school="illusion",halfHP=true,castingStat="intelligence"})
  end
  if p.mode=="modernstat" and p.name:match("^Summon ") and p.concentration
      and level(cast,"wizard","splintered summons")>=14 then
    option(rows,cast,"Splintered Summons · two creatures at half HP",nil,{split=true})
  end
  if p.name=="Summon Beast" and not cast.alias and level(cast,"sorcerer","beasts of ill omen")>=6
      and sorceryAvailable(cast.character,3) then
    push(rows,"Beasts of Ill Omen · 3 Sorcery Points",{sorcery=3,omen=true,castingStat="charisma"})
    push(rows,"Beasts of Ill Omen · no concentration",{sorcery=3,omen=true,short=true,castingStat="charisma"})
  end
  if #rows==0 then push(rows,"Cast using a spell slot") end
  return rows
end

function prepare(cast)
  local p={}
  for k,v in pairs(cast.profile) do p[k]=v end
  cast.profile=p
  if cast.alias and cast.resource~="chain" then cast.ritual=false end
  cast.pendingChoice=cast.resource~="chain"
  if p.mode=="familiar" and not p.longRest and level(cast,"wizard","undead familiar")>=3 then
    cast.undeadFamiliar=true
    p.forms={"Celestial","Fey","Fiend","Undead"}
  end
end

function selectChoice(cast,row)
  cast.useWild,cast.sorcery,cast.freeResource=row.useWild,row.sorcery,row.resource
  cast.castingStat,cast.schoolOverride,cast.extraLevel=row.castingStat,row.school,row.extraLevel
  cast.halfHP,cast.split,cast.thrall,cast.omen=row.halfHP,row.split,row.thrall,row.omen
  if row.short then
    cast.profile.concentration=nil
    cast.profile.minutes=1
    cast.profile.dismiss=true
  end
  if row.useWild or row.sorcery or row.resource then
    cast.noSlot=true
    cast.slot=cast.profile.level
  end
end

local function ask(cast,publish,attribute,label,values,allowNone)
  if cast[attribute]~=nil then return false end
  local rows={}
  if allowNone then rows[1]={name="No additional benefit",attribute=attribute,value=false} end
  for _,v in ipairs(values) do rows[#rows+1]={name=v,attribute=attribute,value=v:lower()} end
  publish(cast,"details","caster",rows,label)
  return true
end

function details(cast,selected,publish)
  local p,row=cast.profile,selected[1]
  cast.selected=selected
  if p.name=="Summon Dragon" then
    return ask(cast,publish,"dragonResist","Choose the caster's shared resistance.",p.forms)
  end
  if p.feature=="primal" and row.form~="Sky" then
    return ask(cast,publish,"primalDamage","Choose the beast's damage type.",
      row.form=="Land" and {"Bludgeoning","Piercing","Slashing"} or {"Bludgeoning","Piercing"})
  end
  if p.mode=="familiar" then
    if has(cast,"elemental familiar") and ask(cast,publish,"familiarElement",
      "Choose the familiar's elemental power.",{"Acid","Cold","Fire","Lightning","Thunder"}) then return true end
    if has(cast,"otherworldly familiar") then
      return ask(cast,publish,"familiarResist","Choose an otherworldly resistance.",
        {"Necrotic","Poison","Psychic","Radiant","Thunder"},true)
    end
  end
  if level(cast,"wizard","undead thralls")>=6
      and (cast.schoolOverride or QuickSummonFeatures.school(cast.power,p))=="necromancy"
      and row.creature:lower()=="undead" then
    return ask(cast,publish,"holdingSpellbook","Is the necromancer holding their spellbook?",
      {"Holding the spellbook"},true)
  end
  return false
end

local function addResistance(node,kind)
  if not kind then return end
  local previous=DB.getValue(node,"damageresistances","")
  if not (", "..previous:lower()..", "):find(", "..kind..", ",1,true) then
    set(node,"damageresistances",previous=="" and kind or previous..", "..kind)
  end
end

function modifyRecord(node,cast,atk,dc,_,pb)
  if cast.omen then
    add(node,"traits","Beasts of Ill Omen","Enemies within 5 feet have disadvantage on saves against the caster's spells.")
  end
  if cast.thrall then
    add(node,"traits","Create Thrall","Once per turn, the first hit against a target under the caster's Hex adds the Hex bonus as psychic damage.")
  end
  if cast.halfHP or cast.split then
    set(node,"hp",math.max(1,math.floor(DB.getValue(node,"hp",1)/2)))
  end
  if cast.profile.mode=="familiar" then
    if cast.chain and has(cast,"investment of the chain master") then
      local a=actions(node,atk,dc)
      a.reaction("Resistance","When the familiar takes damage, the warlock can use a reaction to give it resistance to that damage.")
      a.trait("Necrotic or Radiant Damage","When the familiar would deal bludgeoning, piercing, or slashing damage, choose necrotic or radiant instead.")
    end
    if cast.undeadFamiliar then
      local name=QuickSummonRules.normalize(DB.getValue(node,"name","")):gsub(" legacy$","")
      if name=="skeleton" or name=="zombie" then set(node,"type","undead") end
    end
    addResistance(node,cast.familiarElement)
    addResistance(node,cast.familiarResist)
    local a=actions(node,atk,dc)
    if cast.familiarElement then a.save("reactions","Energy Pulse","Dexterity",
      "When commanded while within 120 feet of the caster, creatures within 5 feet are affected. Failure: 5 (2d4) "..
      cast.familiarElement.." damage and prone for Medium or smaller targets.") end
    if cast.familiarResist then a.trait("Phase Walk","Treat creatures and objects as difficult terrain. If ending inside an object, return to the last vacant space.") end
    if has(cast,"warlike familiar") then a.reaction("Intercept Attack",
      "When a creature within 5 feet is hit, add +"..pb.." to its AC against that attack.") end
  end
  local wizard=level(cast,"wizard","undead thralls")
  local school=cast.schoolOverride or QuickSummonFeatures.school(cast.power,cast.profile)
  if cast.holdingSpellbook and wizard>=6 and school=="necromancy" and DB.getValue(node,"type",""):lower():match("^undead") then
    local int=ActorManager5E.getAbilityBonus(ActorManager.resolveActor(cast.character),"intelligence") or 0
    set(node,"hp",DB.getValue(node,"hp",1)+int+math.floor(wizard/2))
    add(node,"traits","Withering Strike","While the necromancer holds their spellbook and is within 60 feet, add "..math.max(1,int).." necrotic damage on a hit.")
  end
end

function modifyCombatant(node,cast,row)
  local p=cast.profile
  local school=cast.schoolOverride or QuickSummonFeatures.school(cast.power,p)
  local level=level(cast,"wizard","durable summons")
  if level>=6 and school=="conjuration" and not p.mapEntity and not row.weapon
      and not cast.noSlot and not cast.skipSlot and cast.slot>0 then
    set(node,"hptemp",2*level)
    local effect=EffectManager.addEffectByTable(node,{sName="Durable Summons; RESIST: acid, bludgeoning, cold, fire, lightning, piercing, poison, slashing, thunder",
      nDuration=0,bSkipAnnounce=true})
    if effect then
      set(effect,"qs_durable",1)
      set(node,"qs_durable_hp",2*level)
      set(node,"qs_durable_resist",DB.getPath(effect))
    end
  end
  if cast.thrall then
    local actor=ActorManager.resolveActor(cast.character)
    local charisma=ActorManager5E.getAbilityBonus(actor,"charisma") or 0
    set(node,"hptemp",math.max(0,QuickSummonFeatures.classLevel(cast.character,"warlock")+charisma))
  end
end
