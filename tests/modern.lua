local rules,modern=QuickSummonRules,QuickSummonModern
local features=QuickSummonFeatures
local setting="2024"
OptionsManager={isOption=function(_,v) return v==setting end}
local function getValue(node,key,default)
  if not node then return default end
  if node[key]~=nil then return node[key] end
  return default
end
local function newChild(node,key)
  if key then node[key]=node[key] or {}; return node[key] end
  local record={}
  node[#node+1]=record
  return record
end
local character={powers={},classes={}}
local records={}
local npcs={}
DB={
  getValue=getValue,
  getChildList=function(node,key) return key and getValue(node,key,{}) or node end,
  setValue=function(node,key,_,v) node[key]=v end,
  createChild=newChild,
  getChild=function(node,key) return key=="..." and character or (node and node[key]) end,
  deleteChildren=function(node,key) node[key]=nil end,
  getModule=function(node) return node.module end,
  getChildrenGlobal=function() return records end,
  getPath=function(node) return node.path or "charsheet.pc" end,
  createNode=function() return npcs end,
  findNode=function(path) return records[path] end,
  copyNode=function(source,node) for k,v in pairs(source) do node[k]=v end end,
}
RecordDataManager={getDataPaths=function() return {"npc"} end}
ActorManager={resolveActor=function(node) return node end}
ActorManager5E={getAbilityBonus=function(_,name) return ({intelligence=4,wisdom=3,charisma=5,prf=3})[name] or 0 end}
Interface={isToken=function() return false end}
PowerManager={getPowerGroupRecord=function() return {sStat="intelligence"} end}
ActionAttack={applyRangeToRollMod=function() end,getRoll=function() end}
Session={IsHost=false}
QuickSummonLegacy.onInit()

local function find(fn,name,seen)
  seen=seen or {}
  if seen[fn] then return end
  seen[fn]=true
  for i=1,100 do
    local key,value=debug.getupvalue(fn,i)
    if not key then break end
    if key==name then return value end
    if type(value)=="function" then
      local result=find(value,name,seen)
      if result then return result end
    end
  end
end
local build=find(QuickSummon.onInit,"buildRecord")
local candidates=find(QuickSummon.onInit,"getCandidates")
local profile=find(QuickSummon.onInit,"profile")
assert(build and candidates and profile)
local function power(name,spellLevel,version,source)
  return {name=name,level=spellLevel,version=version,source=source,path="charsheet.pc.powers.spell"}
end
local oldSW=profile(power("Spiritual Weapon",2,""))
local newSW=profile(power("Spiritual Weapon",2,"2024"))
assert(oldSW and oldSW.minutes==1 and not oldSW.concentration)
assert(newSW and newSW.concentration==1 and not newSW.minutes)
assert(not profile(power("Conjure Animals",3,"2024")))
assert(profile(power("Conjure Animals",3,"2014")).groups)
assert(profile(power("Summon Shadowspawn",3,nil,"Tasha's Cauldron of Everything")).mode=="spirit")
assert(profile(power("Homunculus Servant",0)).feature=="homunculus")
assert(profile(power("Homunculus Servant",2,"2024")).upcast)
assert(not profile(power("Finger of Death",7,"2024")) and not profile(power("Simulacrum",7,"2024")))
assert(not profile(power("Negative Energy Flood",5,"2024")))
setting="2014"
assert(profile(power("Summon Dragon",5,"2024")).mode=="modernstat")
assert(profile(power("Primal Companion",0)).mode=="classcompanion")
assert(profile(power("Primal Companion",0,"2024")).mode=="modernstat")
assert(profile(power("Wild Companion",0,"2014")).resource=="wild")
assert(profile(power("Wild Companion",0,"2024")).resource=="wild24")
setting="2024"

local function cast(p,slot)
  return {profile=p,slot=slot or p.level,character=character,option=1,power={school="Conjuration"},available={}}
end
local x=build(cast(oldSW,3),{name=oldSW.name,weapon=true})
local y=build(cast(newSW,3),{name=newSW.name,weapon=true})
assert(x.version=="Legacy" and x.bonusactions[1].desc:find("1d8+4",1,true))
assert(y.version=="2024" and y.bonusactions[1].desc:find("2d8+4",1,true))

local function add(id,name,kind,cr,ed)
  records[id]={path=id,name=name,type=kind,cr=cr,version=ed,module="Test"}
end
add("newCat","Cat","Beast","0","2024")
add("oldCat","Cat","Beast","0","")
add("newOwl","Owl","Beast","0","2024")
add("modernSnake","Venomous Snake","Beast","1/8","2024")
add("newSkeleton","Skeleton","Undead","1/4","2024")
add("oldSkeleton","Skeleton","Undead","1/4","")
add("airArt","Elemental Spirit (Air) (Template)","Elemental","","2024")
local p=rules.match("Find Familiar",1,"2024")
local normal=cast(p)
local rows=candidates(normal)
assert(#rows==2 and rows[1].key=="newCat")
normal.chain=true
assert(#candidates(normal)==4)
normal.chain=false
normal.undeadFamiliar=true
assert(#candidates(normal)==3)
local undead=candidates(cast(rules.match("Animate Dead",3,"2024")))
assert(#undead==1 and undead[1].key=="newSkeleton")
local elemental=cast(rules.match("Summon Elemental",4,"2024"),6)
local forms=candidates(elemental)
assert(forms[1].key=="airArt" and forms[3].name=="Elemental Spirit (Fire)")
local water=build(elemental,forms[4])
assert(water.hp==70 and water.ac==17 and water.damageresistances=="acid")
assert(water.actions[2].desc:find("+7 to hit",1,true) and water.actions[2].desc:find("1d10 + 10",1,true))
assert(water.actions[2].desc:find("cold damage",1,true))
local objects=cast(rules.match("Animate Objects",5,"2024"),6)
local sizes=candidates(objects)
assert(sizes[1].cost==1 and sizes[3].cost==1 and sizes[4].cost==2 and sizes[5].cost==3)
local huge=build(objects,sizes[5])
assert(huge.ac==15 and huge.hp==40 and huge.actions[1].desc:find("3d12 + 7",1,true))
local large=build(objects,sizes[4])
assert(large.hp==20 and large.actions[1].desc:find("3d6 + 7",1,true))

for _,name in ipairs({"Summon Aberration","Summon Beast","Summon Celestial","Summon Construct","Summon Dragon",
  "Summon Elemental","Summon Fey","Summon Fiend","Summon Undead","Giant Insect","Battle Familiar",
  "Summon Plant","Summon Dinosaur","Find Steed","Homunculus Servant","Steel Defender","Primal Companion"}) do
  local p=rules.match(name,nil,"2024")
  assert(p and p.mode=="modernstat",name)
  if name=="Steel Defender" then character.classes={{name="Artificer",level=15,version="2024"}}
  elseif name=="Primal Companion" then character.classes={{name="Ranger",level=11,version="2024"}} end
  local at=cast(p,p.level)
  for _,row in ipairs(candidates(at)) do
    local npc=build(at,row)
    assert(npc.version=="2024" and npc.locked==1 and (npc.ac or 0)>0 and (npc.hp or 0)>0, row.name)
    assert(#npc.actions>0 and npc.actions[#npc.actions].desc~="",row.name)
    if name=="Steel Defender" then
      assert(npc.ac==16 and npc.hp==80 and npc.actions[1].desc:find("1d8 + 6",1,true))
    elseif name=="Primal Companion" then
      assert(npc.ac==16 and npc.hp==(row.form=="Sky" and 48 or 60))
    elseif name=="Find Steed" then
      assert(npc.hp==25 and npc.ac==12 and npc.type==row.form:lower())
    end
  end
end

local function choice(rows,label)
  for _,row in ipairs(rows) do if row.name==label then return row end end
  error("Missing choice: "..label)
end
character.classes={{name="Wizard",level=14,version="2024",specialization="Conjurer",specializationversion="2024"}}
local split=cast(rules.match("Summon Fey",3,"2024"),4)
modern.prepare(split)
modern.selectChoice(split,choice(modern.choices(split),"Splintered Summons · two creatures at half HP"))
assert(split.split and build(split,candidates(split)[1]).hp==20)
assert(not split.noSlot and QuickSummonLegacy.freeAvailable(split,"split24"))
assert(QuickSummonLegacy.spendFree(split,"split24") and not QuickSummonLegacy.freeAvailable(split,"split24"))
QuickSummonLegacy.rest(character,"long")
character.classes={{name="Wizard",level=14,version="2024",specialization="Illusionist",specializationversion="2024"}}
local phantasmal=cast(rules.match("Summon Beast",2,"2024"),2)
modern.prepare(phantasmal)
modern.selectChoice(phantasmal,choice(modern.choices(phantasmal),"Phantasmal Creatures · free cast, half HP"))
assert(phantasmal.noSlot and phantasmal.schoolOverride=="illusion")
assert(build(phantasmal,candidates(phantasmal)[1]).hp==10)
local spend=find(QuickSummon.onInit,"spend")
assert(spend(phantasmal) and not spend(phantasmal))

character.classes={{name="Druid",level=6,version="2024"}}
character.powers={{name="Wild Shape",cast=2,prepared=3,version="2024"}}
local wild=cast(rules.variant(rules.match("Find Familiar",1,"2024"),"wild24"),1)
wild.resource,wild.available[1]="wild24",1
assert(wild.profile.longRest and #wild.profile.forms==1)
modern.selectChoice(wild,choice(modern.choices(wild),"Spend a Wild Shape use"))
assert(spend(wild) and character.powers[1].cast==3 and not spend(wild))

character.classes={{name="Wizard",level=6,version="2024",specialization="Necromancer",specializationversion="2024"}}
local newUndead=cast(rules.match("Animate Dead",3,"2024"),3)
newUndead.power.school="Necromancy"
modern.prepare(newUndead)
modern.selectChoice(newUndead,choice(modern.choices(newUndead),"Undead Thralls · free cast, effective level +1"))
assert(newUndead.noSlot and modern.effectiveSlot(newUndead)==4)
local ghoul={type="Undead",hp=20}
newUndead.holdingSpellbook=true
modern.modifyRecord(ghoul,newUndead,7,15,4,3)
assert(ghoul.hp==27)
assert(features.undeadLevel(character)==0)


local function replace(fn,name,value)
  for i=1,100 do
    local key=debug.getupvalue(fn,i)
    if not key then break end
    if key==name then debug.setupvalue(fn,i,value); return end
  end
  error("Missing upvalue: "..name)
end

-- Resolve both editions through the actual commit path with two actions on one sheet.
local resolve=find(QuickSummon.onInit,"resolve")
local ct={}
local spent,effects,timers,added,upcast={}, {}, {}, {}, {}
replace(resolve,"casterCT",function() return ct end)
replace(resolve,"uniqueRecords",function() return {} end)
replace(resolve,"addCombatant",function(at,row)
  local node=build(at,row)
  added[#added+1]=node
  return node
end)
replace(resolve,"finish",function() end)
replace(resolve,"say",function() end)
QuickSummonUnsummon={withReason=function(_,fn,actor) fn(actor) end}
QuickSummonLifetime={add=function(node,minutes) timers[node]=minutes end}
ActionSave={expireConcentrationEffects=function() end}
EffectManager={addEffectByTable=function(node,effect)
  assert(node==ct)
  effects[#effects+1]=effect
  effect.path="effect."..#effects
  return effect
end}
PowerManager5E={
  consumeSpellSlot=function(_,n) spent[#spent+1]=n; return true end,
  setSpellUpcast=function(node,n) upcast[node]=n end,
}
character.classes={}
local old=cast(oldSW,3)
old.id,old.durationInit,old.power="old",13,power("Spiritual Weapon",2,"2014")
local revised=cast(newSW,3)
revised.id,revised.durationInit,revised.power="new",13,power("Spiritual Weapon",2,"2024")
resolve(old,candidates(old))
assert(#effects==0 and #added==1 and timers[added[1]]==1 and upcast[old.power]==1)
resolve(revised,candidates(revised))
assert(#effects==1 and #added==2 and #spent==2 and spent[1]==3 and spent[2]==3)
assert(effects[1].sName=="Spiritual Weapon (C)" and math.abs(effects[1].nInit-12.9)<0.00001)
assert(added[2].qs_duration==effects[1].path and timers[added[2]]==1 and upcast[revised.power]==1)
