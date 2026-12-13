local rules
local features
local resources={
  faithful={count=1,rest="long"}, undying={count=1,rest="long"}, minions={count=1,rest="long"},
  totem={count=1,rest="short"}, cannon={count=1,rest="long"}, drake={count=1,rest="long"},
  primal={count=1,rest="long"}, tentacle={rest="long"},
  steed24={count=1}, dragon24={count=1}, fey24={count=1}, undead24={count=1},
  familiar24={count=1}, battle24={count=1}, phantasmbeast24={count=1}, phantasmfey24={count=1},
  split24={count=1},
}
local function path(key)
  return "qs_feature_uses."..key
end

function resource(cast)
  local key=cast.resource or (cast.profile and cast.profile.feature)
  return resources[key] and key
end

function freeAvailable(cast,key)
  key=key or resource(cast)
  if not key then return true end
  local count=resources[key].count or ActorManager5E.getAbilityBonus(ActorManager.resolveActor(cast.character),"prf")
  return DB.getValue(cast.character,path(key),0)<count
end

function spendFree(cast,key)
  key=key or resource(cast)
  if not key then return true end
  if not freeAvailable(cast,key) then return false end
  local spent=DB.getValue(cast.character,path(key),0)+1
  DB.setValue(cast.character,path(key),"number",spent)
  return true
end

function rest(character,kind)
  if not character or not DB.findNode(DB.getPath(character,"qs_feature_uses")) then return end
  local long=kind=="long" or kind=="overnight"
  for key,entry in pairs(resources) do
    if long or entry.rest=="short" then
      local count=DB.getValue(character,path(key),0)
      if count~=0 then DB.setValue(character,path(key),"number",0) end
    end
  end
end

local function wildShape(character)
  for _,power in ipairs(DB.getChildList(character,"powers")) do
    if rules.normalize(DB.getValue(power,"name",""))=="wild shape" then return power end
  end
end

function wildAvailable(character,modern)
  local power=wildShape(character)
  if not power then return false end
  local level=features.classLevel(character,"druid",nil,modern and "2024" or nil)
  if modern then
    local max=DB.getValue(power,"prepared",0)
    if max<=0 then max=level>=17 and 4 or level>=6 and 3 or 2 end
    return DB.getValue(power,"cast",0)<max
  end
  return DB.getValue(power,"cast",0)<2 or level>=20
end

function spendWild(character,modern)
  if not wildAvailable(character,modern) then return false end
  if modern or features.classLevel(character,"druid")<20 then
    local power=wildShape(character)
    DB.setValue(power,"cast","number",DB.getValue(power,"cast",0)+1)
  end
  return true
end

function pactAvailable(character,level)
  local node="powermeta.pactmagicslots"..level
  return math.max(0,DB.getValue(character,node..".max",0)-DB.getValue(character,node..".used",0))
end

function spendPact(character,level)
  if pactAvailable(character,level)==0 then return false end
  local field="powermeta.pactmagicslots"..level..".used"
  DB.setValue(character,field,"number",DB.getValue(character,field,0)+1)
  return true
end

function addMightySummoner(node,cast)
  if cast.profile.feature or features.classLevel(cast.character,"druid","mighty summoner")<6 then return false end
  local kind=rules.normalize(DB.getValue(node,"type","")):match("^%w+")
  if kind~="beast" and kind~="fey" then return false end
  local hitDice=tonumber(DB.getValue(node,"hd",""):match("(%d+)%s*[dD]%d+"))
  if hitDice then DB.setValue(node,"hp","number",DB.getValue(node,"hp",0)+2*hitDice) end
  for _,list in ipairs({"actions","bonusactions","reactions","legendaryactions"}) do
    for _,action in ipairs(DB.getChildList(node,list)) do
      local desc=DB.getValue(action,"desc","")
      -- NPC parser accepts the magic qualifier on damage. Apply it only to
      -- weapon attacks from natural weapons (leave manufactured weapons alone).
      local name=rules.normalize(DB.getValue(action,"name",""))
      local natural=false
      for _,word in ipairs({"bite","claw","claws","gore","hoof","hooves","horn","horns","talon","talons",
        "tail","sting","stinger","tentacle","tentacles","pincer","pincers","slam","ram","beak","tusk","tusks",
        "rend","spike","constrict","maul","pseudopod","fist"}) do
        if (" "..name.." "):find(" "..word.." ",1,true) then natural=true; break end
      end
      if natural and desc:find("Weapon Attack:",1,true) then
        desc=desc:gsub("(%a+) damage",function(kind)
          if DB.getValue(action,"qs_mighty",0)==1 or kind=="magic" then return kind.." damage" end
          return kind.." magic damage"
        end)
        DB.setValue(action,"desc","string",desc)
        DB.setValue(action,"qs_mighty","number",1)
      end
    end
  end
  return true
end

function familiar(node,cast)
  local chain=cast.chain
  local modern=cast.profile.edition=="2024"
  local invested=chain and features.hasFeature(cast.character,"investment of the chain master",modern and "2024" or "2014")
  if not chain and not cast.undeadFamiliar then
    if modern then
      for _,action in ipairs(DB.getChildList(node,"actions")) do
        local desc=DB.getValue(action,"desc",""):lower()
        if desc:find("attack roll",1,true) or desc:find(" attack:",1,true) or desc:find("to hit",1,true) then
          DB.deleteNode(action)
        end
      end
    else DB.deleteChildren(node,"actions") end
    return
  end
  if invested then
    local travel=cast.familiarMovement or "fly"
    local speed=DB.getValue(node,"speed",""):lower()
    if not speed:find(travel.." ",1,true) then
      DB.setValue(node,"speed","string",speed..(speed~="" and ", " or "")..travel.." 40 ft.")
    else
      DB.setValue(node,"speed","string",(speed:gsub(travel.." (%d+) ft%.",function(value)
        return travel.." "..math.max(40,tonumber(value)).." ft."
      end)))
    end
    local actor=ActorManager.resolveActor(cast.character)
    local dc=8+ActorManager5E.getAbilityBonus(actor,"charisma")+ActorManager5E.getAbilityBonus(actor,"prf")
    for _,action in ipairs(DB.getChildList(node,"actions")) do
      local desc=DB.getValue(action,"desc","")
      if not modern and desc:find("Weapon Attack:",1,true) then
        desc=desc:gsub("(%a+) damage","%1 magic damage")
      end
      DB.setValue(action,"desc","string",(desc:gsub("DC %d+","DC "..dc)))
    end
  end
  DB.setValue(node,"qs_chainsense","number",features.hasFeature(cast.character,"voice of the chain master","2014") and 1 or 0)
end

local function set(node,field,value)
  DB.setValue(node,field,type(value)=="number" and "number" or "string",value)
end

function mapRecord(node,cast,row)
  local p=cast.profile
  local actor=ActorManager.resolveActor(cast.character)
  local size,speed,hp,ac,token="Medium","0 ft.",1,10
  if p.feature=="cannon" then
    local level=features.classLevel(cast.character,p.class,"eldritch cannon",p.edition)
    size=row.name:match("^%w+")
    speed="15 ft., climb 15 ft."
    hp,ac=5*level,18
    token=QuickSummonTokens.resolve("Eldritch_Cannon.png")
    set(node,"damageimmunities","poison, psychic")
    set(node,"qs_cannon_type",row.name:match("^%w+ (.+)$"))
    set(node,"qs_cannon_level",level)
  elseif p.feature=="echo" then
    size=DB.getValue(cast.character,"size","Medium")
    ac=14+ActorManager5E.getAbilityBonus(actor,"prf")
    speed="fly 30 ft. (hover)"
    token=DB.getValue(cast.character,"token","")
    set(node,"conditionimmunities","all conditions")
  elseif p.feature=="tentacle" then
    size="Small"
    speed="20 ft."
    token=QuickSummonTokens.resolve("Tentacle_of_the_Deeps.png")
  end
  set(node,"size",size)
  set(node,"speed",speed)
  set(node,"ac",ac)
  set(node,"hp",hp)
  set(node,"type",p.creature:lower())
  if token and token~="" then DB.setValue(node,"token","token",token) end
  set(node,"qs_map_entity",p.feature)
end

local function distance(left,right)
  local a,b=CombatManager.getTokenFromCT(left),CombatManager.getTokenFromCT(right)
  if a and b then return Token.getDistanceBetween(a,b) end
end

local function ownerCT(node)
  local char=DB.findNode(DB.getValue(node,"qs_owner",""))
  return char and ActorManager.getCTNode(ActorManager.resolveActor(char))
end

local function endTurn(node,skipped)
  if skipped then return end
  local character=ActorManager.getCreatureNode(ActorManager.resolveActor(node))
  local path=character and DB.getPath(character) or ""
  local caster=DB.findNode(DB.getValue(node,"qs_owner",""))
  if DB.getValue(node,"qs_shepherd",0)==1 and caster then
    local level=features.classLevel(caster,"druid","guardian spirit")
    if level>=10 then
      for _,marker in pairs(CombatManager.getCombatantNodes()) do
        if DB.getValue(marker,"qs_unique","")=="spirittotem" and
            DB.getValue(marker,"qs_owner","")==DB.getPath(caster) then
          local d=distance(node,marker)
          local wounds=DB.getValue(node,"wounds",0)
          if d and d<=30 and wounds>0 and wounds<DB.getValue(node,"hptotal",0) then
            local amount=math.min(wounds,math.floor(level/2))
            set(node,"wounds",wounds-amount)
            Comm.deliverChatMessage({text="Quick Summon: Guardian Spirit healed "..
              DB.getValue(node,"name","").." for "..amount.." HP.",font="narratorfont"})
          end
          break
        end
      end
    end
  end
  if path=="" then return end
  for _,echo in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(echo,"qs_map_entity","")=="echo" and DB.getValue(echo,"qs_owner","")==path then
      local d=distance(node,echo)
      if d and d>30 then CombatManager.deleteCombatant(echo) end
    end
  end
end

local function removeSpentMapEntities(field)
  local node=DB.getChild(field,"..")
  if not node then return end
  local kind=DB.getValue(node,"qs_map_entity","")
  if (kind=="echo" or kind=="cannon") and DB.getValue(node,"wounds",0)>=DB.getValue(node,"hptotal",1) then
    CombatManager.deleteCombatant(node)
  end
end

local function removeIncapacitatedEchoes(effect)
  local node=DB.getChild(effect,"...")
  if not node then return end
  local actor=ActorManager.resolveActor(node)
  if not actor or not ActorManager.isPC(actor) then return end
  for _,condition in ipairs({"incapacitated","paralyzed","petrified","stunned","unconscious"}) do
    if EffectManager5E.hasEffectCondition(actor,condition) then
      for _,echo in pairs(CombatManager.getCombatantNodes()) do
        if DB.getValue(echo,"qs_map_entity","")=="echo" and ownerCT(echo)==node then
          CombatManager.deleteCombatant(echo)
        end
      end
      return
    end
  end
end

function mapNodes(character,kind)
  local result={}
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(node,"qs_owner","")==DB.getPath(character) and DB.getValue(node,"qs_map_entity","")==kind then
      result[#result+1]=node
    end
  end
  table.sort(result,function(a,b) return DB.getPath(a)<DB.getPath(b) end)
  return result
end

function mapInfo(power)
  local char=DB.getChild(power,"...")
  local p=rules.match(DB.getValue(power,"name",""))
  if not p or not p.mapEntity or not char then return end
  return mapNodes(char,p.feature),p.feature
end

local function notice(message)
  Comm.deliverChatMessage({text="Quick Summon: "..message,font="narratorfont"})
end

local function targetActors(actor,marker,range)
  local result={}
  for _,target in ipairs(TargetingManager.getFullTargets(actor)) do
    local ct=ActorManager.getCTNode(target)
    local d=ct and distance(marker,ct)
    if d and d<=range then result[#result+1]={target} end
  end
  return result
end

local function diceRoll(actor,label,count,die,kind,targets,range,half)
  local dice={}
  for i=1,count do dice[i]="d"..die end
  local action={label=label,dice=dice,dmgtype=kind,bSpell=true,range=range,tAddText=half and {"[HALF ON SAVE]"} or nil}
  local roll=ActionDamageD20.getRoll(actor,action)
  ActionsManager.actionDirect(actor,"damage",{roll},targets)
end

function mapAction(character,power,kind,index,op)
  local nodes,powerKind=mapInfo(power)
  if powerKind~=kind or not nodes then return end
  local marker=nodes[index]
  local actor=ActorManager.resolveActor(character)
  local source=ActorManager.getCTNode(actor)
  if not marker or not source or not CombatManager.getTokenFromCT(marker) then
    notice("Place the token on the map first."); return
  end
  if kind=="echo" then
    local a,b=CombatManager.getTokenFromCT(source),CombatManager.getTokenFromCT(marker)
    if not a or not b or not distance(source,marker) then
      notice("The Echo and fighter must be on the same map to swap."); return
    end
    if op=="origin" then
      set(character,"qs_echo_origin",DB.getPath(marker))
      notice("The next attack roll uses the Echo’s position for range.")
      return
    end
    local x,y=a.getPosition()
    local i,j=b.getPosition()
    a.setPosition(i,j)
    b.setPosition(x,y)
    return
  end
  local ability=kind=="tentacle" and "charisma" or "intelligence"
  local mod=ActorManager5E.getAbilityBonus(actor,ability)
  local pb=ActorManager5E.getAbilityBonus(actor,"prf")
  local level=kind=="tentacle" and features.classLevel(character,"warlock","tentacle of the deeps")
    or DB.getValue(marker,"qs_cannon_level",3)
  local cannonType=DB.getValue(marker,"qs_cannon_type","")
  if kind=="cannon" then
    local d=distance(marker,source)
    if not d or d>60 then notice("Be within 60 feet of the cannon to activate it."); return end
  end
  if cannonType=="Protector" then
    if op=="damage" then return end
    local modern=DB.getValue(marker,"qs_edition","")=="2024"
    local value=math.random(8)+mod
    if modern then value=math.max(value,1) end
    local chosen={}
    if modern then
      for _,t in ipairs(TargetingManager.getFullTargets(actor)) do
        local ct=ActorManager.getCTNode(t)
        if ct then chosen[DB.getPath(ct)]=true end
      end
    end
    local count=0
    for _,other in pairs(CombatManager.getCombatantNodes()) do
      local d=distance(marker,other)
      if d and d<=10 and other~=marker and DB.getValue(other,"qs_map_entity","")=="" and
          DB.getValue(other,"friendfoe","")=="friend" then
        local v=ActorManager.resolveActor(other)
        local old=GameManager.getRecordFieldValue(v,"hptemp",0)
        if value>old then GameManager.setRecordFieldValue(v,"hptemp","number",value) end
        count=count+1
      end
    end
    GameManager.setRecordFieldValue(ActorManager.resolveActor(marker),"hptemp","number",
      math.max(value,DB.getValue(marker,"hptemp",0)))
    notice("Protector rolled "..math.max(0,value).." temporary HP for the cannon and "..count.." nearby creatures.")
    return
  end
  local label,range,maxDistance="Tentacle of the Deeps","M",10
  local damage,count,die="cold",level>=10 and 2 or 1,8
  if cannonType=="Force Ballista" then
    label,range,maxDistance,damage,count="Force Ballista","R",120,"force",level>=9 and 3 or 2
  elseif cannonType=="Flamethrower" then
    label,range,maxDistance,damage,count="Flamethrower","",15,"fire",level>=9 and 3 or 2
  end
  local targets=targetActors(actor,marker,maxDistance)
  if #targets==0 then notice("Select a target in range of the "..DB.getValue(marker,"name","token").."."); return end
  if label~="Flamethrower" then targets={targets[1]} end
  if op=="damage" then diceRoll(actor,label,count,die,damage,targets,range,label=="Flamethrower"); return end
  if label=="Flamethrower" then
    local roll=ActionPowerSave.getRoll(actor,{label=label,save="dexterity",savemod=8+mod+pb,
      savestat=ability,magic=true,onmissdamage="half"})
    ActionsManager.actionDirect(actor,"powersave",{roll},targets)
    return
  end
  local roll=ActionAttack.getRoll(actor,{label=label,range=range,modifier=mod+pb,stat=ability,bSpell=true})
  roll.sDesc=roll.sDesc.." [QS ORIGIN:"..DB.getPath(marker).."]"
  ActionsManager.actionDirect(actor,"attack",{roll},targets)
end

function powerControl(power,secondary,index)
  local nodes,kind=mapInfo(power)
  if not nodes then
    local character=DB.getChild(power,"...")
    local ability=rules.normalize(DB.getValue(power,"name",""))
    if character and not secondary and (ability=="find familiar" or ability=="pact of the chain") then
      for _,node in pairs(CombatManager.getCombatantNodes()) do
        if DB.getValue(node,"qs_owner","")==DB.getPath(character) and DB.getValue(node,"qs_chainsense",0)==1 then
          return "Familiar","sense"
        end
      end
    end
    return
  end
  if not nodes[index] or kind=="totem" then return end
  if kind=="echo" then
    if secondary then return "Origin","origin" end
    return "Swap","swap"
  end
  if secondary then
    if DB.getValue(nodes[index],"qs_cannon_type","")~="Protector" or
        (nodes[2] and DB.getValue(nodes[2],"qs_cannon_type","")~="Protector") then
      return "DMG","damage"
    end
    return
  end
  return kind=="tentacle" and "Attack" or "Fire","swap"
end

function focusFamiliar(power)
  local char=DB.getChild(power,"...")
  if not char then return end
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(node,"qs_owner","")==DB.getPath(char) and DB.getValue(node,"qs_chainsense",0)==1 then
      CombatManager.centerOnToken(node,true)
      CombatManager.selectToken(node)
      return
    end
  end
end

local function attackOrigin(roll,source)
  if not source or not roll then return end
  local path=(roll.sDesc or ""):match("%[QS ORIGIN:([^]]+)%]")
  local char=ActorManager.getCreatureNode(source)
  if not path or not char then return end
  local marker=DB.findNode(path)
  if marker and DB.getValue(marker,"qs_owner","")==DB.getPath(char) then return ActorManager.resolveActor(marker) end
end

function onInit()
  rules,features=QuickSummonRules,QuickSummonFeatures
  local normalRange=ActionAttack.applyRangeToRollMod
  ActionAttack.applyRangeToRollMod=function(roll,source,target,data)
    return normalRange(roll,attackOrigin(roll,source) or source,target,data)
  end
  local normalAttack=ActionAttack.getRoll
  ActionAttack.getRoll=function(source,action)
    local roll=normalAttack(source,action)
    local char=source and ActorManager.getCreatureNode(source)
    local pending=char and DB.getValue(char,"qs_echo_origin","") or ""
    if pending~="" and roll and action and action.bWeapon then
      roll.sDesc=roll.sDesc.." [QS ORIGIN:"..pending.."]"
      DB.setValue(char,"qs_echo_origin","string","")
    end
    return roll
  end
  if not Session.IsHost then return end
  local normalAttackApply=ActionAttack.applyAttack
  ActionAttack.applyAttack=function(source,target,roll)
    local result=normalAttackApply(source,target,roll)
    if target and (roll.sLabel or ""):lower()=="tentacle of the deeps" and attackOrigin(roll,source)
        and (roll.sResult=="hit" or roll.sResult=="crit") then
      local node=ActorManager.getCTNode(target)
      local caster=ActorManager.getCTNode(source)
      if node and caster then
        local duration=DB.getValue(caster,"initresult",0)-0.1
        EffectManager.addEffectByTable(node,{sName="Tentacle of the Deeps; SPEED: -10",
          nDuration=2,nInit=duration,sSource=DB.getPath(caster)})
      end
    end
    return result
  end
  -- Preserve the ruleset skip checks for all ordinary combatants.
  local normalSkip=CombatManager.isActorToSkipTurn
  CombatManager.isActorToSkipTurn=function(node)
    return DB.getValue(node,"qs_map_entity","")~="" or normalSkip(node)
  end
  CombatManager.setCustomTurnEnd(endTurn)
  DB.addHandler("combattracker.list.*.wounds","onUpdate",function(field)
    local node=DB.getChild(field,"..")
    if node and DB.getValue(node,"wounds",0)>=DB.getValue(node,"hptotal",1) then
      local actor=ActorManager.resolveActor(node)
      if actor and ActorManager.isPC(actor) then
        local character=ActorManager.getCreatureNode(actor)
        for _,echo in ipairs(mapNodes(character,"echo")) do CombatManager.deleteCombatant(echo) end
      else
        removeSpentMapEntities(field)
      end
    end
  end)
  DB.addHandler("combattracker.list.*.tokenrefid","onUpdate",function(field)
    local ct=DB.getChild(field,"..")
    local kind=DB.getValue(ct,"qs_map_entity","")
    if kind=="tentacle" or kind=="totem" then
      local token=CombatManager.getTokenFromCT(ct)
      if token then token.setTargetable(false) end
    end
  end)
  DB.addHandler("combattracker.list.*.effects.*.label","onUpdate",removeIncapacitatedEchoes)
  DB.addHandler("combattracker.list.*.effects.*.isactive","onUpdate",removeIncapacitatedEchoes)
end
