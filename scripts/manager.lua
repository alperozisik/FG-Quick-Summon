local casts = {}
local pendingViews = {}
local nextCast = 0
local serial = 0
local commandField = "quicksummon_command"
local viewRoot = "quicksummon_views"
local notifyType = "quicksummon_view"
local autoAssignOption = "QUICKSUMMON_AUTO_ASSIGN"
local normalUse, normalAction, normalAddInitiative

local function iconFor(value,window)
  local feature=type(value)=="table" and value.featureIcon
  if feature=="wild24" then feature="wild" end
  if feature and not feature:match("24$") then return (window and "qs_feature_window_" or "qs_feature_")..feature end
  local p=type(value)=="table" and value.profile or (value and QuickSummonRules.match(value))
  if not p then return nil end
  local key=QuickSummonRules.normalize(p.name=="Summon Dragon" and "Summon Draconic Spirit" or p.name):gsub(" ","_")
  if p.edition=="2024" and (p.name=="Giant Insect" or p.name=="Summon Dinosaur" or p.name=="Summon Plant"
      or p.name=="Battle Familiar" or p.name=="Homunculus Servant") then return "qs_extension_icon" end
  return (window and "qs_window_" or "qs_spell_")..key
end

local function say(message, source)
  Comm.deliverChatMessage({font="narratorfont", text="Quick Summon: "..message, icon=iconFor(source)})
end

local function owner(node)
  return DB.getOwner(node) or ""
end

local function profile(node)
  if not node then return end
  local path = DB.getPath(node)
  if not path:match("^charsheet%.[^.]+%.powers%.[^.]+$") then return end
  return QuickSummonRules.actionProfile(DB.getValue(node,"name",""),tonumber(DB.getValue(node,"level",0)),
    QuickSummonModern.recordEdition(node))
end

function isManagedSpell(node)
  return profile(node)~=nil
end

local function canSkipSlot(cast)
  return not cast.split and not cast.noSlot and not cast.resource and not cast.profile.feature
end

local function slotData(cast)
  local p = cast.profile
  local character = cast.character
  if cast.noSlot then
    cast.available,cast.highest={[cast.slot]=1},p.level
    return
  end
  local base=cast.baseSlot or p.level
  local highest, first, available = base, nil, {}
  for level=base,9 do
    local remaining, maximum = 0, 0
    for _,kind in ipairs(cast.resource=="minions" and {"pactmagicslots"} or {"spellslots","pactmagicslots"}) do
      local path = "powermeta."..kind..level
      local cap = DB.getValue(character,path..".max",0)
      maximum = maximum+cap
      remaining = remaining+math.max(0,cap-DB.getValue(character,path..".used",0))
    end
    if maximum>0 or cast.skipSlot then highest=level end
    available[level]=cast.skipSlot and 1 or remaining
    if available[level]>0 and not first then first=level end
  end
  cast.available, cast.highest = available, highest
  if not cast.slot or (cast.slot~=0 and not cast.available[cast.slot]) then
    cast.slot=first or base
  end
end

local function actorRecord(cast)
  return ActorManager.resolveActor(cast.character)
end

local function casterCT(cast)
  local current=ActorManager.getCTNode(actorRecord(cast))
  if current then return current end
  local ownerPath=DB.getPath(cast.character)
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(node,"polymorphism_originator","")==ownerPath then return node end
  end
end

local function hasActiveInitiative(node)
  return node and DB.getChild(node,"initresult") and
    (DB.getValue(node,"initresult",0) ~= 0 or CombatManager.getActiveCT() ~= nil)
end

local function catalog(edition)
  local result, seen = {}, {}
  for _,path in ipairs(RecordDataManager.getDataPaths("npc")) do
    for _,node in pairs(DB.getChildrenGlobal(path)) do
      local key = DB.getPath(node)
      local name = DB.getValue(node,"name","")
      local recordEdition=QuickSummonModern.recordEdition(node,"2014")
      if (DB.getModule(node) or "")~="" and not seen[key] and name~=""
          and (edition=="2024" or recordEdition=="2014") then
        seen[key]=true
        local fullType = DB.getValue(node,"type","")
        local creature = fullType:match("^%s*([%a]+)") or fullType
        local normalized = QuickSummonRules.normalize(name)
        local cr = QuickSummonRules.crValue(DB.getValue(node,"cr",""))
        local templateBase=QuickSummonRules.templateBase(name)
        result[#result+1] = {
          key=key, name=name, normalized=normalized:gsub(" legacy$",""), edition=recordEdition, creature=creature, fullType=fullType,
          cr=cr, crLabel=cr and QuickSummonRules.crText(cr) or "-",
          size=DB.getValue(node,"size",""),
          isSwarm=fullType:lower():find("swarm",1,true) ~= nil or normalized:match("^swarm of ") ~= nil,
          templateBase=templateBase,
          isTemplate=not templateBase and (DB.getValue(node,"summon",0)==1
            or normalized:match(" spell lv[el]+ %d+$")~=nil or normalized:match(" scroll lv[el]+ %d+$")~=nil),
        }
      end
    end
  end
  table.sort(result,function(a,b)
    if a.normalized~=b.normalized then return a.normalized<b.normalized end
    if a.edition~=b.edition then return a.edition=="2024" end
    return a.key<b.key
  end)
  return result
end

local function undeadOptions(slot)
  if slot==9 then return {Ghoul=6,Ghast=3,Wight=3,Mummy=2} end
  if slot==8 then return {Ghoul=5,Ghast=2,Wight=2} end
  return {Ghoul=slot-3}
end

local function objectCost(npc)
  local node = DB.findNode(npc.key)
  local size = DB.getValue(node,"size",""):lower()
  return ({tiny=1,small=1,medium=2,large=4,huge=8})[size]
end

local function getCandidates(cast)
  local p, rows, seen = cast.profile, {}, {}
  if p.mode=="weapon" then return {{name=p.name, creature="Spell effect", crLabel="-", weapon=true}} end
  if p.mode=="map" then
    local name=p.forms and p.forms[cast.option] or (p.feature=="echo" and DB.getValue(cast.character,"name","").."'s Echo" or p.name)
    return {{name=name,creature=p.creature,crLabel="-",mapEntity=true}}
  end
  local all = catalog(p.edition)
  if p.mode=="modernstat" or (p.edition=="2024" and p.mode=="objects") then
    return QuickSummonModern.candidates(p,all)
  end
  if p.mode=="classcompanion" then return QuickSummonCompanions.candidates(p,all) end
  if p.feature and p.mode~="catalog" then
    for _,npc in ipairs(all) do
      if npc.normalized==QuickSummonRules.normalize(p.companion) then
        npc.companion=true
        return {npc}
      end
    end
    return {{name=p.companion, creature="Construct", crLabel="-", companion=true}}
  end
  if p.mode=="spirit" then
    for form, label in ipairs(p.forms) do
      local prefix=QuickSummonRules.normalize(p.prefix.." "..label)
      local alternate=QuickSummonRules.normalize(p.prefix.." "..label:gsub("Star Spawn","Starspawn"))
      local best, priority
      for _,npc in ipairs(all) do
        local name=npc.normalized
        local exact=name==prefix or name==alternate
        local typed=label~="" and (name:find(prefix.." ",1,true)==1 or name:find(alternate.." ",1,true)==1)
        local generic=name==QuickSummonRules.normalize(p.prefix)
        local spellSlot=tonumber(name:match("spell lv[el]+ (%d+)$"))
        local score=(typed and spellSlot==cast.slot and 40)
          or (exact and 30) or (typed and spellSlot and 20- math.abs(cast.slot-spellSlot))
          or (typed and not name:find("scroll",1,true) and 10)
        if generic and #p.forms==1 then score=30 end
        if score and (not priority or score>priority) then
          best,priority=npc,score
        end
      end
      if best then
        rows[#rows+1]={key=best.key, name=label~="" and p.prefix.." ("..label..")" or p.prefix,
          creature=p.creature, crLabel="-", form=form,
          sourceSlot=tonumber(best.normalized:match("spell lv[el]+ (%d+)$"))}
      end
    end
    return rows
  end

  local names, undead = {}, p.mode=="undead" and undeadOptions(cast.slot)
  for _,name in ipairs(p.names or {}) do names[QuickSummonRules.normalize(name)]=true end
  if p.unique=="familiar" and cast.chain then
    for _,name in ipairs({"imp","pseudodragon","quasit","sprite"}) do names[name]=true end
    if p.edition=="2024" then
      for _,name in ipairs({"skeleton","slaad tadpole","sphinx of wonder","venomous snake"}) do names[name]=true end
    end
  end
  if cast.undeadFamiliar then names.skeleton,names.zombie=true,true end
  local modernNames={}
  if p.edition=="2024" then
    for _,npc in ipairs(all) do
      if npc.edition=="2024" and not npc.templateBase and not npc.isTemplate then modernNames[npc.normalized]=true end
    end
  end
  for _,npc in ipairs(all) do
    local preferred=npc.edition=="2024" or not modernNames[npc.normalized]
    local accepted = false
    if p.mode=="catalog" then
      accepted=QuickSummonRules.eligibility(p,npc,cast.cap,cast.option)
    elseif p.mode=="familiar" then
      local beast=npc.creature:lower()=="beast" and npc.cr==0 and not npc.isSwarm
      local name=QuickSummonRules.normalize(npc.templateBase or npc.name):gsub(" legacy$","")
      accepted=not npc.isTemplate and (beast or names[name])
    elseif p.mode=="fixed" then
      local name=QuickSummonRules.normalize(npc.templateBase or npc.name):gsub(" legacy$","")
      accepted=names[name] and not npc.isTemplate
    elseif p.mode=="undead" then
      npc.limit=undead[(npc.templateBase or npc.name):gsub(" [Ll]egacy$","")]
      accepted=npc.limit~=nil
    elseif p.mode=="objects" then
      local cost=objectCost(npc)
      accepted=cost and (npc.normalized:find("animate objects",1,true)==1 or
        npc.normalized:find("animated object",1,true)==1)
      npc.cost=cost
    end
    local identifier=npc.normalized.."|"..npc.creature:lower().."|"..npc.crLabel
    if accepted and preferred and not seen[identifier] then
      rows[#rows+1]=npc
      seen[identifier]=true
    end
  end
  return rows
end

local function closeView(cast)
  if not cast.view then return end
  local previous=cast.view
  cast.view=nil
  DB.setValue(previous,"state","string","closed")
  DB.deleteNode(previous)
end

local function finish(cast)
  casts[DB.getPath(cast.character)]=nil
  closeView(cast)
end

local function notifyView(cast, node, role)
  local path=DB.getPath(node)
  if role=="gm" or cast.localCaster or cast.user=="" then
    Interface.openWindow("quicksummon_dialog",path)
  else
    DB.addHolder(node,cast.user,false)
    Comm.deliverOOBMessage({type=notifyType,path=path},cast.user)
  end
end

local function allowsPartialSelection(profile)
  return profile.mode=="objects" or (profile.countStep and profile.mode~="catalog" and profile.mode~="spirit")
    or profile.mode=="undead" or profile.name=="Druid Grove"
end

local function catalogChooser(p)
  return p.mode=="catalog" or p.mode=="fixed" or p.mode=="familiar" or p.mode=="undead" or p.mode=="objects"
end

local function publish(cast, stage, role, rows, message)
  if cast.stage~=stage or cast.role~=role then
    say(cast.profile.name.." · "..(role=="gm" and "GM" or "Caster").." selection pending.",cast)
  end
  local node=cast.role==role and cast.view or nil
  local existing=node~=nil
  local previousRevision=cast.revision
  if not node then
    closeView(cast)
    node=DB.createChild(DB.createNode(viewRoot))
    cast.view=node
  end
  cast.stage,cast.role,cast.rows=stage,role,rows
  cast.revision=(cast.revision or 0)+1
  DB.setValue(node,"castid","string",cast.id)
  DB.setValue(node,"character","string",DB.getPath(cast.character))
  DB.setValue(node,"title","string",cast.profile.name.." — "..DB.getValue(cast.character,"name",""))
  DB.setValue(node,"spellIcon","string",iconFor(cast,true) or "qs_extension_icon")
  local upcastNotice=role=="caster" and not cast.noSlot and not cast.profile.mapEntity
    and QuickSummonRules.upcastNotice(cast.profile,cast.slot)
  DB.setValue(node,"upcastNotice","string",upcastNotice or "")
  DB.setValue(node,"message","string",message)
  DB.setValue(node,"note","string",cast.profile.note or "")
  DB.setValue(node,"role","string",role)
  DB.setValue(node,"stage","string",stage)
  DB.setValue(node,"templateToggle","number",stage=="pick" and catalogChooser(cast.profile) and 1 or 0)
  DB.setValue(node,"showTemplates","number",cast.showTemplates and 1 or 0)
  DB.setValue(node,"slot","number",cast.slot)
  local baseSlot=cast.baseSlot or cast.profile.level
  local slotStage=stage=="setup" or stage=="pick" or stage=="movement"
  local skipSlotToggle=slotStage and role=="caster" and canSkipSlot(cast)
  local showSlots=slotStage and not cast.noSlot and role=="caster" and (skipSlotToggle or QuickSummonRules.canScale(cast.profile)
    or cast.slot~=baseSlot or (cast.available[baseSlot] or 0)==0 or cast.ritual or cast.baseSlot)
  DB.setValue(node,"skipSlotToggle","number",skipSlotToggle and 1 or 0)
  DB.setValue(node,"skipSlot","number",cast.skipSlot and 1 or 0)
  DB.setValue(node,"showSlots","number",showSlots and 1 or 0)
  DB.setValue(node,"ritual","number",(slotStage and role=="caster" and cast.ritual) and 1 or 0)
  DB.setValue(node,"baseSlot","number",baseSlot)
  DB.setValue(node,"highestSlot","number",cast.highest)
  for level=baseSlot,cast.highest do
    DB.setValue(node,"slot"..level,"number",cast.available[level] or 0)
  end
  DB.setValue(node,"multiple","number",(stage=="pick" and (cast.quantity>1 or cast.profile.mode=="undead")) and 1 or 0)
  DB.setValue(node,"quantity","number",cast.quantity or 1)
  DB.setValue(node,"budget","number",cast.budget or 0)
  local minimum=stage=="pick" and not allowsPartialSelection(cast.profile) and cast.quantity or 1
  DB.setValue(node,"minimum","number",minimum)
  local hostView=role=="gm" or cast.localCaster or cast.user==""
  local list=DB.createChild(node,"rows"..cast.revision)
  for i,row in ipairs(rows) do
    local item=DB.createChild(list,string.format("r%05d",i))
    DB.setValue(item,"index","number",i)
    DB.setValue(item,"display","string",row.name)
    local kind=cast.stage=="pick" and (cast.profile.mode=="fixed" or cast.profile.mode=="familiar")
      and cast.profile.forms and cast.profile.forms[cast.option]
    DB.setValue(item,"creature","string",kind or row.creature or "-")
    DB.setValue(item,"rating","string",row.crLabel or "-")
    DB.setValue(item,"limit","number",row.limit or cast.quantity or 1)
    DB.setValue(item,"cost","number",row.cost or 1)
    if row.limit then DB.setValue(item,"exclusive","number",1) end
    if hostView and row.key then
      DB.setValue(item,"reference","string",row.key)
    end
  end
  -- Commit the revision after its rows and slot data are available to the dialog.
  DB.setValue(node,"revision","number",cast.revision)
  DB.setValue(node,"state","string","open")
  if existing then
    local previous=DB.getChild(node,"rows"..previousRevision)
    if previous then DB.deleteNode(previous) end
  else
    notifyView(cast,node,role)
  end
end

local function uniqueRecords(cast, key)
  local result={}
  if not key then return result end
  local path=DB.getPath(cast.character)
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(node,"qs_owner","")==path and DB.getValue(node,"qs_unique","")==key then
      result[#result+1]=node
    end
  end
  return result
end

local function casterStats(cast)

  local actor = actorRecord(cast)
  local group = PowerManager.getPowerGroupRecord(actor,cast.power) or {}
  local function mod(stat)
    return ActorManager5E.getAbilityBonus(actor,stat or "") or 0
  end
  local pb = mod("prf")
  local ability = mod(group.sStat)
  local atk = mod(group.sAtkStat or group.sStat)+(group.nAtkProf or 1)*pb+(group.nAtkMod or 0)
  local dc = 8+mod(group.sSaveDCStat or group.sStat)+(group.nSaveDCProf or 1)*pb+(group.nSaveDCMod or 0)
  local spellStat=cast.castingStat or ({minions="charisma",undying="charisma",faithful="wisdom",wild="wisdom",wild24="wisdom",chain="charisma",steed24="charisma",dragon24="charisma",fey24="wisdom",beast24="charisma",undead24="intelligence"})[cast.resource or ""]
  if spellStat then
    ability=mod(spellStat)
    atk,dc=ability+pb,8+ability+pb
  end
  return atk,dc,ability,pb
end

local npcPowerFields = {"traits","actions","bonusactions","reactions","legendaryactions","lairactions"}

local function mentionsSpellStat(comment, stat)
  local text=comment:lower()
  if stat=="attack" then
    return text:find("spell attack modifier",1,true) or text:find("spell attack bonus",1,true)
  end
  return text:find("spell save dc",1,true)
end

local function replaceSpiritText(text, slot, sourceSlot, atk, dc, bonus, pb)
  local attack=string.format("%+d",atk)
  local attacks=math.floor(slot/2)
  local attackCount=attacks==1 and "1 attack" or attacks.." attacks"

  text=text:gsub("[+-]%s*%d+ to hit%.?%s*(%b())",function(comment)
    if mentionsSpellStat(comment,"attack") then return attack.." to hit" end
  end)
  text=text:gsub("DC %d+(%s+%a+%s+saving throw)%s*(%b())",function(save,comment)
    if mentionsSpellStat(comment,"dc") then return "DC "..dc..save end
  end)
  text=text:gsub("DC %d+%s*(%b())",function(comment)
    if mentionsSpellStat(comment,"dc") then return "DC "..dc end
  end)
  text=text:gsub("[Yy]our spell attack modifier to hit",attack.." to hit")
  text=text:gsub("[Yy]our spell attack bonus to hit",attack.." to hit")
  text=text:gsub("DC equal to [Yy]our spell save DC","DC "..dc)
  text=text:gsub("[Yy]our spell save DC","DC "..dc)
  local variables={summonatk=attack,summondc=dc,summonlvl=slot,summonmod=bonus,summonpb=pb}
  text=text:gsub("[+-]?%[([%a]+)%]",function(key) return variables[key:lower()] end)

  if text:lower():find("rounded down",1,true) then
    text=text:gsub("(makes )%d+ attacks?%.?%s*(%b())%.?",function(prefix,comment)
      local formula=comment:lower()
      if formula:find("half",1,true) and formula:find("spell",1,true) then
        return prefix..attackCount.."."
      end
    end)
    text=text:gsub("a number of attacks equal to half this spell.s level %(rounded down%)",attackCount)
    text=text:gsub("a number of attacks equal to half the spell.s level %(rounded down%)",attackCount)
    text=text:gsub("half the level of the spell %(rounded down%)",tostring(attacks))
    text=text:gsub("half the spell.s level %(rounded down%)",tostring(attacks))
  end

  if sourceSlot then
    if sourceSlot~=slot then
      local formula=text:lower():find("%(%d+d%d+%s*%+%s*%d+%s*%+%s*[^()]*spell[^()]*l[e]?v")
      if formula then
        local dice,base=text:sub(formula):match("^%((%d+d%d+)%s*%+%s*(%d+)")
        if dice then
          local original=tonumber(base)+sourceSlot
          local prefix=text:sub(1,formula-1):gsub("("..dice.."%s*%+%s*)"..original.."%f[%D]",function(leading)
            return leading..(tonumber(base)+slot)
          end,1)
          text=prefix..text:sub(formula)
        end
      end
    end
  else
    text=text:gsub("[Tt]his spell.s level",tostring(slot))
    text=text:gsub("[Tt]he spell.s level",tostring(slot))
    text=text:gsub("(%d+d%d+%s*%+%s*)(%d+)%s*%+%s*(%d+)",function(prefix,base,level)
      return prefix..(tonumber(base)+tonumber(level))
    end)
  end
  return text
end

local function syncCombatAction(entry, description)
  local original=DB.getValue(entry,"value","")
  if original=="" then return end

  local value=original
  local attack=description:match("([+-]%d+) to hit")
  if attack then
    value=value:gsub("(%[ATK:%s*)[+-]?%d+",function(prefix)
      return prefix..attack
    end,1)
  end

  local saves={}
  for dc,ability in description:gmatch("DC (%d+) (%a+) saving throw") do
    saves[ability:lower()]=dc
  end
  value=value:gsub("(%[SAVEVS:%s*)(%a+)(%s+)%d+",function(prefix,ability,space)
    local dc=saves[ability:lower()]
    if dc then return prefix..ability..space..dc end
  end)
  if value~=original then DB.setValue(entry,"value","string",value) end
end

local function isScaledSummon(node)
  return node and DB.getValue(node,"summon_level",0)>0 and DB.getValue(node,"qs_cast","")~=""
end

local function syncSummonActions(node)
  for _,field in ipairs(npcPowerFields) do
    for _,entry in ipairs(DB.getChildList(node,field)) do
      syncCombatAction(entry,DB.getValue(entry,"desc",""))
    end
  end
end

local function onCombatActionValueChanged(field)
  local entry=DB.getChild(field,"..")
  local node=entry and DB.getChild(entry,"...")
  if isScaledSummon(node) then
    syncCombatAction(entry,DB.getValue(entry,"desc",""))
  end
end

local function replaceScaledText(node, cast, npc, atk, dc, bonus, pb, actor)
  local slot=cast.slot>0 and cast.slot or cast.profile.level
  for _,field in ipairs(npcPowerFields) do
    for _,entry in ipairs(DB.getChildList(node,field)) do
      local original=DB.getValue(entry,"desc","")
      local text=original
      if cast.profile.scales then
        text=replaceSpiritText(text,slot,npc.sourceSlot,atk,dc,bonus,pb)
      end
      if cast.profile.statBonus then
        text=text:gsub("([+-]%d+) to hit",function(n) return string.format("%+d to hit",tonumber(n)+bonus) end)
        text=text:gsub("(%d+d%d+)%s*%+%s*(%d+)",function(d,n) return d.." + "..math.max(0,tonumber(n)+bonus) end)
      end
      if text~=original then
        DB.setValue(entry,"desc","string",text)
        if actor then CombatManager2.parseNPCPowerBuildValue(entry,actor) end
      end
      if actor and cast.profile.scales then syncCombatAction(entry,text) end
    end
  end
end

local function repairScaledSummons()
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    local slot=DB.getValue(node,"summon_level",0)
    if isScaledSummon(node) and DB.getValue(node,"qs_scaling_revision",0)<2 then
      local atk=DB.getValue(node,"summon_attack",0)
      local dc=DB.getValue(node,"summon_dc",0)
      local bonus=DB.getValue(node,"summon_mod",0)
      local pb=DB.getValue(node,"summon_pb",0)
      local cast={slot=slot,profile={scales=true}}
      local source={sourceSlot=slot}
      local sourcePath=DB.getValue(node,"qs_record","")
      local clone=sourcePath~="" and DB.findNode(sourcePath)
      if clone and DB.getValue(clone,"summon_level",0)==slot
          and DB.getValue(clone,"name","")==DB.getValue(node,"name","") then
        replaceScaledText(clone,cast,source,atk,dc,bonus,pb)
        DB.setValue(clone,"qs_scaling_revision","number",2)
      end
      replaceScaledText(node,cast,source,atk,dc,bonus,pb,ActorManager.resolveActor(node))
      DB.setValue(node,"qs_scaling_revision","number",2)
    end
  end
end

local function hookSummonProficiency()
  local getAbilityScore=ActorManager5E.getAbilityScore
  ActorManager5E.getAbilityScore=function(actor,ability,effect)
    if ability and ability:sub(1,3):lower()=="prf" then
      local node=ActorManager.getCreatureNode(actor)
      if node and DB.getValue(node,"qs_scaling_revision",0)>0 then
        return DB.getValue(node,"summon_pb",0)
      end
    end
    return getAbilityScore(actor,ability,effect)
  end
end

local function buildRecord(cast,npc)
  local clone=DB.createChild(DB.createNode("npc"))
  local p=cast.profile
  if npc.weapon then
    DB.setValue(clone,"name","string",p.name)
    DB.setValue(clone,"type","string","spell effect")
    DB.setValue(clone,"size","string","Tiny")
    DB.setValue(clone,"speed","string","fly 20 ft.")
    local token=QuickSummonTokens.resolve("Spiritual_Weapon.png")
    if token then DB.setValue(clone,"token","token",token) end
    DB.setValue(clone,"hp","number",1)
    local atk,_,ability=casterStats(cast)
    local dice=QuickSummonRules.spiritualWeaponDice(cast.slot,p.edition)
    local damage=string.format("%dd8",dice)
    if ability~=0 then damage=damage..string.format("%+d",ability) end
    local average=math.max(1,math.floor(dice*4.5+ability))
    local action=DB.createChild(DB.createChild(clone,"bonusactions"))
    DB.setValue(action,"name","string","Spiritual Weapon Strike")
    DB.setValue(action,"desc","string",string.format(
      "Melee Spell Attack: %+d to hit, reach 5 ft., one target. Hit: %d (%s) force damage. "
        .."On the caster's turn, they can move the weapon up to 20 feet and repeat the attack as a bonus action.",
      atk,average,damage))
  elseif npc.key then
    local source=DB.findNode(npc.key)
    if not source then DB.deleteNode(clone); return nil end
    DB.copyNode(source,clone)
  end
  DB.setValue(clone,"name","string",p.nameOverride or npc.name)
  DB.setValue(clone,"version","string",(npc.modernStat or (npc.edition or p.edition)=="2024") and "2024" or "Legacy")
  DB.setValue(clone,"locked","number",1)
  if npc.modernStat then
    QuickSummonModern.build(clone,cast,npc,casterStats(cast))
  elseif p.scales or p.statBonus then
    local atk, dc, ability, pb=casterStats(cast)
    if p.scales then
      local slot=cast.slot
      local ac=type(p.ac)=="table" and p.ac[npc.form] or p.ac
      DB.setValue(clone,"ac","number",ac+slot)
      DB.setValue(clone,"hp","number",p.hp[npc.form]+(slot-p.level)*p.growth)
      DB.setValue(clone,"hd","string","")
      DB.setValue(clone,"summon_level","number",slot)
      DB.setValue(clone,"summon_attack","number",atk)
      DB.setValue(clone,"summon_dc","number",dc)
      DB.setValue(clone,"summon_mod","number",ability)
      DB.setValue(clone,"summon_pb","number",pb)
      DB.setValue(clone,"summon","number",0)
      DB.setValue(clone,"qs_scaling_revision","number",2)
    end
    replaceScaledText(clone,cast,npc,atk,dc,ability,pb)
  end
  if npc.classCompanion or p.feature=="rangerbeast" then
    QuickSummonCompanions.build(clone,cast,npc)
  elseif npc.companion then
    local actor=actorRecord(cast)
    local stat=p.feature=="dancing" and "charisma" or "intelligence"
    local pb=ActorManager5E.getAbilityBonus(actor,"prf") or 0
    local atk=(ActorManager5E.getAbilityBonus(actor,stat) or 0)+pb
    QuickSummonFeatures.companion(clone,cast,atk,pb)
  end
  local undeadLevel=QuickSummonFeatures.undeadLevel(cast.character,p)
  if undeadLevel>0 and QuickSummonRules.normalize(DB.getValue(clone,"type","")):match("^undead") then
    QuickSummonFeatures.improveUndead(clone,undeadLevel,ActorManager5E.getAbilityBonus(actorRecord(cast),"prf") or 0)
  end
  if npc.mapEntity then QuickSummonLegacy.mapRecord(clone,cast,npc) end
  if p.mode=="familiar" or p.mode=="fixed" and p.unique=="familiar" or p.name=="Flock of Familiars" then
    QuickSummonLegacy.familiar(clone,cast)
  end
  if (p.mode=="fixed" or p.mode=="familiar") and p.forms then
    DB.setValue(clone,"type","string",p.forms[cast.option])
  end
  if p.edition=="2024" then QuickSummonModern.modifyRecord(clone,cast,casterStats(cast)) end
  if p.fey then
    local typeName=p.name=="Conjure Animals" and "beast (also fey)" or "fey"
    DB.setValue(clone,"type","string",typeName)
  end
  if QuickSummonLegacy.addMightySummoner(clone,cast) then
    DB.setValue(clone,"qs_shepherd","number",1)
  end
  if p.name=="Phantom Steed" then DB.setValue(clone,"speed","string","100 ft.") end
  return clone
end

local function applyInitiative(cast,node,source)
  local mode=cast.profile.initiative or "roll"
  local linked=mode=="after" or mode=="share"
  if linked and source then
    local path=DB.getPath(source)
    local effect=EffectManager.addEffectByTable(node,{
      sName=mode=="share" and "SHARETURN" or "AFTERTURN", sSource=path, nDuration=0, bSkipAnnounce=true,
    })
    if effect and mode=="after" then EffectManager.addEffectTarget(effect,path) end
  end
  if cast.profile.mapEntity or not hasActiveInitiative(source) then
    local init=DB.getChild(node,"initresult")
    if init then DB.deleteNode(init) end
    return
  end
  local initiative
  if linked then
    initiative=DB.getValue(source,"initresult",0)
  elseif mode=="group" then
    cast.groupInit=cast.groupInit or CombatManager.helperRollRandomInit({nodeEntry=node,nMod=DB.getValue(node,"init",0)})
    initiative=cast.groupInit
  else
    initiative=CombatManager.helperRollRandomInit({nodeEntry=node,nMod=DB.getValue(node,"init",0)})
  end
  DB.setValue(node,"initresult","number",initiative)
end

local function addCombatant(cast,npc,source)
  local record=buildRecord(cast,npc)
  if not record then return end
  local p=cast.profile
  local faction=p.faction or (source and DB.getValue(source,"friendfoe","friend")) or "friend"
  -- Pets owns cohorts under the caster; use that record as the actual CT source.
  local pet
  if not p.mapEntity and Pets and type(Pets.addCohort)=="function" and faction=="friend"
      and OptionsManager.isOption(autoAssignOption,"on") then
    pet=Pets.addCohort(cast.character,record)
    if pet then DB.deleteNode(record); record=pet end
  end
  local data={nodeRecord=record,sClass="npc",sRecordType="npc",sFaction=faction,bQuickSummon=true}
  CombatRecordManager.onRecordTypeEvent("npc",data)
  local node=data.nodeCT
  if not node then DB.deleteNode(record); return end
  if npc.classCompanion or npc.modernStat or p.feature=="rangerbeast" then
    DB.setValue(node,"hptotal","number",DB.getValue(record,"hp",0))
  end
  DB.setValue(node,"qs_record","string",DB.getPath(record))
  DB.setValue(node,"qs_pet","number",pet and 1 or 0)
  DB.setValue(node,"qs_owner","string",DB.getPath(cast.character))
  DB.setValue(node,"qs_unique","string",p.unique or "")
  DB.setValue(node,"qs_cast","string",cast.id)
  DB.setValue(node,"qs_spell","string",p.name)
  if p.edition=="2024" then
    DB.setValue(node,"qs_edition","string","2024")
    DB.setValue(node,"qs_long_rest","number",p.longRest and 1 or 0)
    if cast.omen and not p.concentration then DB.setValue(node,"qs_omen","number",1) end
    local zero=p.mode=="modernstat" and not p.feature or p.mode=="familiar" or p.mode=="objects" or p.feature=="cannon"
    DB.setValue(node,"qs_disappear_zero","number",zero and 1 or 0)
    local death=p.name=="Find Steed" or p.name=="Battle Familiar" or p.feature=="primal" or p.feature=="defender"
    DB.setValue(node,"qs_owner_death","number",death and 1 or 0)
  end
  DB.setValue(node,"qs_power","string",cast.power and DB.getPath(cast.power) or "")
  DB.setValue(node,"qs_cast_init","number",cast.durationInit or 0)
  DB.setValue(node,"qs_expire_end","number",p.expireEnd and 1 or 0)
  for _,field in ipairs({"qs_shepherd","qs_chainsense","qs_cannon_level"}) do
    DB.setValue(node,field,"number",DB.getValue(record,field,0))
  end
  for _,field in ipairs({"qs_map_entity","qs_cannon_type"}) do
    DB.setValue(node,field,"string",DB.getValue(record,field,""))
  end
  DB.setValue(node,"locked","number",1)
  if p.scales or npc.modernStat then syncSummonActions(node) end
  DB.setValue(node,"qs_break_hostile","number",p.breaksHostile and 1 or 0)
  DB.setValue(node,"qs_manual_expiration","number",p.manualExpiration and 1 or 0)
  DB.setValue(node,"tokenvis","number",1)
  DB.setValue(node,"friendfoe","string",faction)
  applyInitiative(cast,node,source)
  if npc.weapon or p.mapEntity then
    EffectManager.addEffectByTable(node,{sName="Incapacitated",nDuration=0,bSkipAnnounce=true})
    EffectManager.addEffectByTable(node,{sName="NOREACTION",nDuration=0,bSkipAnnounce=true})
  elseif p.unique=="familiar" then
    EffectManager.addEffectByTable(node,{sName="Familiar",nDuration=0,bSkipAnnounce=true})
  end
  if not npc.weapon and QuickSummonFeatures.school(cast.power,p)=="conjuration"
      and QuickSummonFeatures.classLevel and QuickSummonFeatures.classLevel(cast.character,"wizard","durable summons","2014")>=14 then
    DB.setValue(node,"hptemp","number",math.max(30,DB.getValue(node,"hptemp",0)))
  end
  if p.edition=="2024" then QuickSummonModern.modifyCombatant(node,cast,npc) end
  local user=owner(cast.character)
  if user~="" and faction=="friend" and OptionsManager.isOption(autoAssignOption,"on") then
    DB.setValue(node,"qs_assigned_user","string",user)
    DB.setValue(node,"NPCowner","string",user)
    local creature=ActorManager.getCreatureNode(node) or node
    DB.setOwner(creature,user)
    if record~=creature then DB.addHolder(record,user,false) end
    -- Share the live CT sheet, as when the GM drops its link onto a player portrait.
    if not p.mapEntity then
      local window=Interface.openWindow("npc",pet or node)
      if window then window.share(user) end
    end
  end
  return node
end

local function spend(cast)
  if cast.freeResource then return QuickSummonLegacy.spendFree(cast,cast.freeResource) end
  if cast.useWild then return QuickSummonLegacy.spendWild(cast.character,true) end
  if cast.sorcery then return QuickSummonModern.spendSorcery(cast.character,cast.sorcery) end
  if cast.resource=="wild" or cast.profile.feature=="wildfire" then return QuickSummonLegacy.spendWild(cast.character) end
  if cast.resource=="chain" then return true end
  if cast.resource=="minions" then
    if not QuickSummonLegacy.freeAvailable(cast) or not QuickSummonLegacy.spendPact(cast.character,cast.slot) then return false end
    return QuickSummonLegacy.spendFree(cast)
  end
  if cast.noSlot and (cast.resource or cast.profile.feature) then return QuickSummonLegacy.spendFree(cast) end
  return cast.skipSlot or cast.slot==0 or PowerManager5E.consumeSpellSlot(actorRecord(cast),cast.slot)
end

local function resolve(cast, selected)
  local p=cast.profile
  local source=casterCT(cast)
  if (p.concentration or p.initiative=="share" or p.mapEntity or p.mode=="classcompanion") and not source then
    say("Put the caster on the Combat Tracker before casting "..p.name..".",cast)
    finish(cast)
    return
  end
  for _,npc in ipairs(selected) do
    local canGenerate=npc.weapon or npc.companion or npc.mapEntity or (npc.modernStat or npc.classCompanion) and not npc.key
    if not canGenerate and not DB.findNode(npc.key) then
      say("A selected module record is no longer loaded. Cast cancelled.",cast)
      finish(cast)
      return
    end
  end
  local prior=uniqueRecords(cast,p.unique)
  if p.name=="Summon Beast" and p.edition=="2024" then
    for _,node in pairs(CombatManager.getCombatantNodes()) do
      if DB.getValue(node,"qs_omen",0)==1 and DB.getValue(node,"qs_owner","")==DB.getPath(cast.character) then
        prior[#prior+1]=node
      end
    end
  end
  if p.name=="Battle Familiar" then
    for _,node in ipairs(prior) do
      if DB.getValue(node,"qs_spell","")~="Battle Familiar" then
        say("Battle Familiar empowers an existing familiar. Apply that change to the existing familiar manually.",cast)
        finish(cast)
        return
      end
    end
  end
  if p.edition=="2024" and p.name=="Find Steed" and #prior>0 then
    say("The caster already has an active steed. Dismiss it first.",cast)
    finish(cast)
    return
  end
  if p.feature=="cannon" or p.feature=="echo" then
    local double=p.feature=="cannon" and 15 or 18
    local cap=QuickSummonFeatures.classLevel(cast.character,p.class,QuickSummonRules.normalize(p.name),p.edition)>=double and 2 or 1
    if #prior>=cap then
      if p.feature=="cannon" or cap==2 then
        say("Dismiss an existing "..p.name.." first.",cast)
        finish(cast)
        return
      end
    else
      prior={}
    end
  end
  if #prior>0 and (p.feature=="homunculus" or p.feature=="rangerbeast") then
    for _,existing in ipairs(prior) do
      if DB.getValue(existing,"hptotal",1)>DB.getValue(existing,"wounds",0) then
        say("An active companion is already on the Combat Tracker.",cast)
        finish(cast)
        return
      end
    end
  end
  if p.noReplace and #prior>0 then
    say("The caster already has a homunculus on the Combat Tracker.",cast)
    finish(cast)
    return
  end
  if cast.split then
    if not QuickSummonLegacy.freeAvailable(cast,"split24") or cast.skipSlot or cast.slot==0 then
      say("Splintered Summons requires a spell slot and an available use.",cast)
      finish(cast)
      return
    end
    selected={selected[1],selected[1]}
  end
  local added={}
  local function rollback(message)
    for _,node in ipairs(added) do CombatManager.deleteCombatant(node) end
    say(message,cast)
    finish(cast)
  end
  for _,npc in ipairs(selected) do
    local node=addCombatant(cast,npc,source)
    if not node then
      rollback("NPC creation failed. Cast cancelled.")
      return
    end
    added[#added+1]=node
  end
  if not spend(cast) then
    rollback("The selected resource is no longer available.")
    return
  end
  if cast.split then QuickSummonLegacy.spendFree(cast,"split24") end
  local effect
  if p.concentration then
    QuickSummonUnsummon.withReason("Started another concentration spell",
      ActionSave.expireConcentrationEffects,ActorManager.resolveActor(source))
    effect=EffectManager.addEffectByTable(source,{
      sName=p.name.." (C)"..(cast.dragonResist and "; RESIST: "..cast.dragonResist or ""), nDuration=p.concentration, sUnits="minute", nInit=(cast.durationInit or 0)-(p.expireEnd and 0.1 or 0), bSkipAnnounce=true,
    })
  end
  if effect then
    DB.setValue(effect,"qs_concentration_cast","string",cast.id)
    DB.setValue(effect,"qs_power","string",DB.getPath(cast.power))
    DB.setValue(effect,"qs_school","string",(cast.schoolOverride or QuickSummonFeatures.school(cast.power,p)) or "")
  end
  if effect and not p.keepOnEnd then
    local duration=DB.getPath(effect)
    for _,node in ipairs(added) do DB.setValue(node,"qs_duration","string",duration) end
  elseif not effect and p.concentration then
    say(p.name..": track duration manually.",cast)
  elseif cast.dragonResist and source then
    local resistance=EffectManager.addEffectByTable(source,{
      sName="Summon Dragon; RESIST: "..cast.dragonResist, nDuration=p.minutes or 1,
      sUnits="minute", nInit=cast.durationInit or 0, bSkipAnnounce=true,
    })
    if resistance then DB.setValue(added[1],"qs_owner_resist","string",DB.getPath(resistance)) end
  end
  if not p.keepOnEnd then
    for _,node in ipairs(added) do
      QuickSummonLifetime.add(node,p.concentration or p.minutes)
    end
  end
  if #prior>0 then
    QuickSummonUnsummon.batch(function()
      for _,node in ipairs(prior) do
        if p.feature and p.edition~="2024" then CombatManager.deleteCombatant(node)
        else QuickSummonUnsummon.dismiss(node,"Replaced by a new casting") end
      end
    end)
  end
  for i,node in ipairs(added) do
    if p.feature=="drake" then QuickSummonCompanions.addOwnerEffect(node,cast,selected[i],source) end
  end
  if p.mapEntity or p.unique=="familiar" then
    DB.setValue(cast.power,"qs_controls","number",DB.getValue(cast.power,"qs_controls",0)+1)
  end
  if effect or p.dismiss then
    DB.setValue(cast.power,"qs_endmode","string",effect and "concentration" or "dismiss")
    DB.setValue(cast.power,"qs_endcast","string",cast.id)
  end
  if p.feature then
    say((p.companion or p.name).." added to the Combat Tracker. The GM can place the token.",cast)
    finish(cast)
    return
  end
  if not cast.resource then PowerManager5E.setSpellUpcast(cast.power,cast.slot==0 and -1 or QuickSummonModern.effectiveSlot(cast)-p.level) end
  local slotMessage=cast.freeResource and "Used a free casting."
    or cast.useWild and "Used Wild Shape."
    or cast.sorcery and "Expended "..cast.sorcery.." Sorcery Points."
    or cast.skipSlot and string.format("Cast at level %d. No spell slot spent.",cast.slot)
    or cast.noSlot and "Used the class feature."
    or cast.slot==0 and "Cast as a ritual. No spell slot spent."
    or string.format("Level %d spell slot automatically expended.",cast.slot)
  say(string.format("%s: %d added to the Combat Tracker. %s The GM can place the tokens.",
    p.name,#added,slotMessage),cast)
  finish(cast)
end

local function pickStage(cast,force)
  local p=cast.profile
  local effective=QuickSummonModern.effectiveSlot(cast)
  cast.quantity,cast.cap,cast.budget=QuickSummonRules.options(p,effective,cast.option,cast.die,
    #uniqueRecords(cast,"familiar")>0)
  if p.mode=="undead" then cast.quantity=effective-3 end
  if p.name=="Animate Dead" and QuickSummonFeatures.undeadLevel(cast.character)>0 then
    cast.quantity=cast.quantity+1
  end
  if p.mode=="objects" then
    if p.edition=="2024" then
      local _,_,ability=casterStats(cast)
      cast.budget=math.max(0,ability)
    end
    cast.quantity=cast.budget
    if cast.quantity==0 then
      publish(cast,"pick","caster",{},"Animate Objects requires a positive spellcasting ability modifier.")
      return
    end
  end
  local candidates=getCandidates(cast)
  local rows={}
  for _,row in ipairs(candidates) do
    if not catalogChooser(p) or cast.showTemplates or not row.templateBase then rows[#rows+1]=row end
  end
  if #rows==0 then
    local wanted=p.mode=="classcompanion" and (p.companion.." templates")
      or p.elementalForms and (p.forms[cast.option].." elementals") or "NPCs"
    local message=#candidates>0 and "Only template records match. Turn on Show Templates to see them."
      or "No eligible "..wanted.." in the currently loaded modules. Load a matching module and use Refresh."
    publish(cast,"pick",p.chooser=="gm" and "gm" or "caster",{},message)
    return
  end
  local variable=allowsPartialSelection(p)
  if #rows==1 and #candidates==1 and not variable and not force and (cast.available[cast.slot] or 0)>0
      and (p.chooser=="gm" or not canSkipSlot(cast)) then
    local selection={}
    for _=1,cast.quantity do selection[#selection+1]=rows[1] end
    if p.edition=="2024" and QuickSummonModern.details(cast,selection,publish) then return end
    resolve(cast,selection)
    return
  end
  local message=""
  if not cast.noSlot and (cast.slot~=0 or not cast.ritual) and (cast.available[cast.slot] or 0)<=0 then
    message="No usable spell slot is available."
  elseif cast.budget then
    message="Select objects up to size budget "..cast.budget.."."
  elseif variable or cast.quantity>1 then
    message="Choose "..(variable and "up to " or "")..cast.quantity..
      (cast.cap and " · CR ≤ "..QuickSummonRules.crText(cast.cap) or "").."."
  elseif cast.cap then
    message="CR ≤ "..QuickSummonRules.crText(cast.cap)
  end
  if p.elementalForms then message=p.forms[cast.option].." elementals · "..message end
  local role=p.chooser=="gm" and "gm" or "caster"
  publish(cast,"pick",role,rows,message)
end

local function setupStage(cast,force)
  local p, rows = cast.profile,{}
  cast.option=cast.option or 1
  if cast.pendingChoice then
    local choices=QuickSummonModern.choices(cast)
    if #choices>1 then publish(cast,"casting","caster",choices,"Choose how to cast."); return end
    if #choices==0 then say("The feature has no available uses.",cast); finish(cast); return end
    if choices[1] then QuickSummonModern.selectChoice(cast,choices[1]) end
    cast.pendingChoice=false
    slotData(cast)
  end
  if cast.familiarMovementPending then
    publish(cast,"movement","caster",{{name="Fly 40 ft."},{name="Swim 40 ft."}},"Choose the familiar’s movement.")
    return
  end
  local effective=cast.slot>0 and cast.slot or p.level
  if p.groups then
    for index=1,#p.groups do
      local count, cap=QuickSummonRules.options(p,effective,index)
      rows[index]={name=count.." creatures",creature=p.creature,crLabel="≤ "..QuickSummonRules.crText(cap)}
    end
  elseif p.mode~="spirit" and p.mode~="classcompanion" then
    local options=p.mode=="modernstat" and p.types or (p.mode~="modernstat" and p.forms or nil)
    for index,form in ipairs(options or {}) do rows[index]={name=form} end
  end
  local slots=0
  for _,count in pairs(cast.available) do if count>0 then slots=slots+1 end end
  local needsSlotChoice=slots>1 and (QuickSummonRules.canScale(p) or (cast.available[p.level] or 0)==0)
  local _,noUpcastBenefit=QuickSummonRules.upcastNotice(p,cast.slot)
  local slotSetup=slots==0 or needsSlotChoice or cast.ritual or noUpcastBenefit
  if #rows>1 or force or (p.chooser=="gm" and (slotSetup or canSkipSlot(cast))) then
    local message=#rows>1 and "Select a casting option." or ""
    if slots==0 and not cast.ritual then message="No usable spell slot is available." end
    publish(cast,"setup","caster",rows,message)
  else
    pickStage(cast,slotSetup and not cast.noSlot)
  end
end

local function begin(character,node,host)
  local p=profile(node)
  local parent=p and DB.getChild(node,"...")
  if not parent or DB.getPath(parent)~=DB.getPath(character) then return end
  local path=DB.getPath(character)
  if casts[path] then finish(casts[path]) end
  nextCast=nextCast+1
  local cast={id=tostring(os.time()).."-"..nextCast, character=character,
    power=node, profile=p, featureIcon=p.resource or p.feature, user=owner(character), option=1, localCaster=host}
  -- Capture before chooser windows open: reactions can be cast on another actor's turn.
  local active=CombatManager.getActiveCT()
  cast.durationInit=active and DB.getValue(active,"initresult",0) or 0
  cast.ritual=DB.getValue(node,"ritual",0)==1
  cast.resource=p.resource
  local edition=p.edition or "2014"
  cast.chain=(p.unique=="familiar" or cast.resource=="chain") and QuickSummonFeatures.classLevel(character,"warlock","pact of the chain",edition)>=(p.edition=="2024" and 1 or 3)
  cast.familiarMovementPending=cast.chain and QuickSummonFeatures.hasFeature(character,"investment of the chain master",edition)
  local requirement
  if p.resource or p.feature then requirement=QuickSummonRules.normalize(DB.getValue(node,"name","")) end
  if p.feature=="rangerbeast" or p.feature=="primal" then requirement=nil end
  if p.edition=="2024" and p.resource then
    cast.profile=QuickSummonRules.variant(QuickSummonRules.match(p.name,nil,p.edition),cast.resource)
    cast.alias=true
  end
  if p.class and QuickSummonFeatures.classLevel(character,p.class,requirement,p.edition)<p.minimum then
    say(DB.getValue(node,"name","").." requires "..p.class.." level "..p.minimum..".",cast)
    return
  end
  cast.die=p.randomGroups and math.random(6)
  casts[path]=cast
  if p.edition=="2024" and not p.feature then
    QuickSummonModern.prepare(cast)
    p=cast.profile
    if cast.resource=="chain" then cast.slot,cast.noSlot=p.level,true end
  elseif p.edition=="2024" and p.mode=="modernstat" then
    cast.slot,cast.noSlot=0,true
    if p.feature=="primal" and not QuickSummonLegacy.freeAvailable(cast) then
      say(p.name.." has no uses left.",cast); finish(cast); return
    end
  elseif cast.resource then
    local available=cast.resource~="wild" or QuickSummonLegacy.wildAvailable(character)
    if not available or not QuickSummonLegacy.freeAvailable(cast) then
      say("The feature has no available uses.",cast); finish(cast); return
    end
    local base=QuickSummonRules.match(p.name)
    p=QuickSummonRules.variant(base,cast.resource)
    cast.profile=p
    cast.ritual=false
    if cast.resource~="minions" then cast.slot,cast.noSlot=p.level,true end
    if cast.resource=="wild" then
      p.minutes=60*math.floor(QuickSummonFeatures.classLevel(character,"druid")/2)
    elseif cast.resource=="faithful" then
      local source=casterCT(cast)
      local actor=source and ActorManager.resolveActor(source)
      local eligible=source and DB.getValue(source,"wounds",0)>=DB.getValue(source,"hptotal",1)
      for _,condition in ipairs({"incapacitated","paralyzed","petrified","stunned","unconscious"}) do
        eligible=eligible or (actor and EffectManager5E.hasEffectCondition(actor,condition))
      end
      if not eligible then
        say("Faithful Summons requires 0 HP or involuntary incapacitation.",cast)
        finish(cast); return
      end
    end
  elseif p.mapEntity or p.mode=="classcompanion" or p.feature=="rangerbeast" then
    if p.feature=="wildfire" and not QuickSummonLegacy.wildAvailable(character) then
      say("Summon Wildfire Spirit requires an available Wild Shape use.",cast)
      finish(cast)
      return
    elseif (p.feature=="cannon" or p.paidRepeat) and not QuickSummonLegacy.freeAvailable(cast) then
      cast.baseSlot=1
    elseif QuickSummonLegacy.freeAvailable(cast) then
      cast.slot,cast.noSlot=0,true
    else
      say(p.name.." has no uses left.",cast); finish(cast); return
    end
  elseif p.feature then
    cast.slot,cast.noSlot=0,true
    resolve(cast,getCandidates(cast))
    return
  end
  slotData(cast)
  say(DB.getValue(character,"name","Caster").." started "..p.name..".",cast)
  if cast.die then say(p.name.." · demon group roll: "..cast.die..".",cast) end
  setupStage(cast)
end

local function selectedRows(cast, indices)
  local selected,cost,limit={},0,cast.quantity
  local selectedLimit
  local indexCount=0
  for index in tostring(indices or ""):gmatch("%d+") do
    indexCount=indexCount+1
    if indexCount>40 then return end
    local row=cast.rows[tonumber(index)]
    if not row then return end
    if row.limit then
      if selectedLimit and selectedLimit~=row.name then return end
      selectedLimit=row.name
      limit=row.limit
    end
    cost=cost+(row.cost or 1)
    selected[#selected+1]=row
  end
  if #selected==0 or #selected>limit or (cast.budget and cost>cast.budget) then return end
  if not allowsPartialSelection(cast.profile) and #selected~=cast.quantity then return end
  return selected
end

local function clearEndAction(powerPath,cast)
  local power=DB.findNode(powerPath)
  if power and DB.getValue(power,"qs_endcast","")==cast then
    DB.setValue(power,"qs_endcast","string","")
  end
end

local function endCast(character,power,cast)
  if not power or DB.getPath(DB.getChild(power,"..."))~=DB.getPath(character)
      or cast=="" or DB.getValue(power,"qs_endcast","")~=cast then return end
  local mode=DB.getValue(power,"qs_endmode","")
  local p=profile(power)
  if mode=="dismiss" and p and p.mapEntity then
    local nodes=QuickSummonLegacy.mapNodes(character,p.feature)
    if #nodes>1 then
      local target=TargetingManager.getFullTargets(ActorManager.resolveActor(character))[1]
      local chosen=target and ActorManager.getCTNode(target)
      if not chosen or not (chosen==nodes[1] or chosen==nodes[2]) then
        say("Target the "..p.name.." you want to dismiss."); return
      end
      CombatManager.deleteCombatant(chosen)
      return
    elseif nodes[1] then
      CombatManager.deleteCombatant(nodes[1])
      clearEndAction(DB.getPath(power),cast)
      return
    end
  end
  QuickSummonUnsummon.batch(function()
    for _,node in pairs(CombatManager.getCombatantNodes()) do
      if mode=="concentration" then
        for _,effect in ipairs(DB.getChildList(node,"effects")) do
          if DB.getValue(effect,"qs_concentration_cast","")==cast
              and DB.getValue(effect,"qs_power","")==DB.getPath(power) then
            QuickSummonUnsummon.mark(effect,"Caster ended concentration")
            EffectManager.expireEffectByNode(node,effect)
          end
        end
      elseif DB.getValue(node,"qs_cast","")==cast
          and DB.getValue(node,"qs_owner","")==DB.getPath(character) then
        QuickSummonUnsummon.dismiss(node,"Caster dismissed the summon")
      end
    end
  end)
end

local function dispatch(character,command,host)
  if not Session.IsHost or not character then return end
  local fields={}
  for value in (command.."|"):gmatch("(.-)|") do fields[#fields+1]=value end
  local op=fields[1]
  if op=="rest" then
    if fields[2]=="short" or fields[2]=="long" then
      QuickSummonLifetime.restCaster(character,fields[2])
    end
    return
  end
  if op=="map" then
    local power=DB.findNode(fields[2])
    local p=power and profile(power)
    if not p or not p.mapEntity or DB.getPath(DB.getChild(power,"..."))~=DB.getPath(character) then return end
    if not host and owner(character)=="" then return end
    local mode=fields[4]
    if mode=="swap" or mode=="origin" or mode=="damage" then
      QuickSummonLegacy.mapAction(character,power,p.feature,tonumber(fields[3]) or 1,mode)
    end
    return
  end
  if op=="endcast" then
    if host or owner(character)~="" then endCast(character,DB.findNode(fields[2]),fields[3] or "") end
    return
  end
  if op=="start" then
    if not host and owner(character)=="" then return end
    if fields[2] and fields[2]~="" then begin(character,DB.findNode(fields[2]),host) end
    return
  end
  local cast=casts[DB.getPath(character)]
  if not cast or cast.id~=fields[2] or cast.revision~=tonumber(fields[3]) then return end
  if not host and (cast.role~="caster" or cast.localCaster or owner(character)~=cast.user) then return end
  if not profile(cast.power) then finish(cast); return end
  if op=="cancel" then
    say(cast.profile.name.." cancelled.",cast)
    finish(cast)
    return
  end
  slotData(cast)
  local requested=tonumber(fields[4])
  if op=="skipSlot" and cast.stage~="casting" and cast.stage~="details" and cast.role=="caster" and canSkipSlot(cast) then
    cast.skipSlot=fields[5]=="1"
    if cast.slot==0 then cast.slot=nil end
    slotData(cast)
    if not cast.skipSlot and (cast.available[cast.slot] or 0)<=0 then
      cast.slot=nil
      slotData(cast)
    end
    if cast.stage=="setup" then setupStage(cast,true) else pickStage(cast,true) end
    return
  end
  if op=="slot" and cast.stage~="casting" and cast.stage~="details" and cast.role=="caster" and not cast.noSlot then
    if requested==0 and cast.ritual then
      cast.slot,cast.skipSlot=0,false
      slotData(cast)
    elseif requested and (cast.available[requested] or 0)>0 then
      cast.slot=requested
    end
    if cast.stage=="setup" then setupStage(cast,true) else pickStage(cast,true) end
    return
  end
  if op=="templates" and cast.stage=="pick" and catalogChooser(cast.profile) then
    cast.showTemplates=fields[5]=="1"
    pickStage(cast,true)
    return
  end
  if op=="refresh" then
    if cast.stage=="movement" or cast.stage=="casting" or cast.stage=="details" then
      publish(cast,cast.stage,cast.role,cast.rows,"Select an option.")
    elseif cast.stage=="setup" then setupStage(cast,true) else pickStage(cast,true) end
    return
  end
  if op~="submit" then return end
  if cast.stage=="casting" then
    local row=cast.rows[tonumber(fields[5]) or 0]
    if not row then return end
    QuickSummonModern.selectChoice(cast,row)
    cast.pendingChoice=false
    slotData(cast)
    setupStage(cast)
    return
  end
  if cast.stage=="details" then
    local row=cast.rows[tonumber(fields[5]) or 0]
    if not row then return end
    cast[row.attribute]=row.value
    if not QuickSummonModern.details(cast,cast.selected,publish) then resolve(cast,cast.selected) end
    return
  end
  if not cast.noSlot and (cast.slot~=0 or not cast.ritual) and (cast.available[cast.slot] or 0)<=0 then
    publish(cast,cast.stage,cast.role,cast.rows,"No available slot selected. Choose a slot or cancel.")
    return
  end
  if cast.stage=="movement" then
    local row=cast.rows[tonumber(fields[5]) or 0]
    if not row then return end
    cast.familiarMovementPending=false
    cast.familiarMovement=row.name:find("Swim",1,true) and "swim" or "fly"
    slotData(cast)
    setupStage(cast)
    return
  end
  if cast.stage=="setup" then
    local index=tonumber(fields[5]) or 1
    if #cast.rows>0 and not cast.rows[index] then return end
    cast.option=index
    pickStage(cast)
  elseif cast.stage=="pick" then
    local rows=selectedRows(cast,fields[5])
    if not rows then
      publish(cast,"pick",cast.role,cast.rows,"Selection is outside the spell's count, size or type limits.")
      return
    end
    if cast.profile.edition=="2024" and QuickSummonModern.details(cast,rows,publish) then return end
    resolve(cast,rows)
  end
end

local function onCommand(node)
  local character=DB.getChild(node,"..")
  if not character or owner(character)=="" then return end
  local payload=DB.getValue(DB.getPath(node),"")
  local command=payload:match("^[^|]+%|(.*)$")
  if command then dispatch(character,command,false) end
end

local function send(character,command)
  if Session.IsHost then
    dispatch(character,command,true)
  else
    serial=serial+1
    DB.setValue(character,commandField,"string",os.time().."-"..serial.."|"..command)
  end
end

local function useMapEntity(power,index,op)
  local character=DB.getChild(power,"...")
  if character then send(character,table.concat({"map",DB.getPath(power),index,op},"|")) end
end

function isMapPower(power)
  local p=profile(power)
  return p and p.mapEntity
end

function mapPowerLabel(power,secondary)
  if not profile(power) then return end
  return QuickSummonLegacy.powerControl(power,secondary,1)
end

function clickMapPower(power,secondary)
  if not profile(power) then return end
  local index=Input.isShiftPressed() and 2 or 1
  local _,op=QuickSummonLegacy.powerControl(power,secondary,index)
  if op=="sense" then QuickSummonLegacy.focusFamiliar(power)
  elseif op then useMapEntity(power,index,op) end
end

function endPower(power)
  if not profile(power) then return end
  local character=DB.getChild(power,"...")
  local cast=DB.getValue(power,"qs_endcast","")
  if character and cast~="" then send(character,"endcast|"..DB.getPath(power).."|"..cast) end
end

function notifySummonRest(character,kind)
  if character and (kind=="short" or kind=="long") then
    send(character,"rest|"..kind)
  end
end

function submit(node,op,slot,indices)
  if not node or DB.getValue(node,"state","")~="open" then return end
  local character=DB.findNode(DB.getValue(node,"character",""))
  if character then
    send(character,table.concat({op,DB.getValue(node,"castid",""),DB.getValue(node,"revision",0),
      slot or DB.getValue(node,"slot",0),indices or ""},"|"))
  end
end

local function start(node)
  if not profile(node) then return false end
  local character=DB.getChild(node,"...")
  if not character then return false end
  send(character,"start|"..DB.getPath(node))
  return true
end

local function openPending()
  for path in pairs(pendingViews) do
    local node=DB.findNode(path)
    if node and DB.getValue(node,"state","")=="open" then
      pendingViews[path]=nil
      Interface.openWindow("quicksummon_dialog",path)
    end
  end
end

local function onView(msg)
  if Session.IsHost or type(msg.path)~="string" or not msg.path:match("^quicksummon_views%.[^.]+$") then return end
  pendingViews[msg.path]=true
  openPending()
end

local function detachPet(node)
  if DB.getValue(node,"qs_pet",0)~=1 then return end
  local pet=DB.findNode(DB.getValue(node,"qs_record",""))
  if pet then
    -- A hostile summon must no longer inherit access from the player character.
    local record=DB.createChild(DB.createNode("npc"))
    DB.copyNode(pet,record)
    DB.setValue(node,"qs_record","string",DB.getPath(record))
    DB.setValue(node,"link","windowreference","npc","")
    DB.setValue(node,"sourcelink","windowreference","npc",DB.getPath(record))
    DB.deleteNode(pet)
  end
  DB.setValue(node,"qs_pet","number",0)
end

local function transferredEffect(entry, deleted)
  local cast=DB.getValue(entry,"qs_cast","")
  local ownerPath=DB.getValue(entry,"qs_owner","")
  if cast=="" or ownerPath=="" then return end
  local oldPath=DB.getPath(deleted):match("^(.-)%.effects%.[^.]+$")
  for _,actor in pairs(CombatManager.getCombatantNodes()) do
    if DB.getPath(actor)~=oldPath then
      local class,link=DB.getValue(actor,"link","","")
      if (class=="charsheet" and link==ownerPath)
          or DB.getValue(actor,"polymorphism_originator","")==ownerPath then
        for _,effect in ipairs(DB.getChildList(actor,"effects")) do
          if DB.getValue(effect,"qs_concentration_cast","")==cast then return effect end
        end
      end
    end
  end
end

local function onEffectDeleted(node)
  local path=DB.getPath(node)
  local why=QuickSummonUnsummon.reason(node)
  local early=why~="Duration expired"
  local spell=EffectVarManager.getEffectVarFromNode(node,"sName",""):match("^(.-) %(")
  local linked={}
  for _,entry in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(entry,"qs_duration","")==path then linked[#linked+1]=entry end
  end
  local cast=DB.getValue(node,"qs_concentration_cast","")
  local power=DB.getValue(node,"qs_power","")
  if #linked==0 then
    if cast~="" then clearEndAction(power,cast) end
    QuickSummonUnsummon.forget(path)
    return
  end
  QuickSummonUnsummon.forget(path)
  local snapshot
  local transferred=false
  QuickSummonUnsummon.batch(function()
    for _,entry in ipairs(linked) do
      local replacement=not why and transferredEffect(entry,node)
      if replacement then
        transferred=true
        DB.setValue(entry,"qs_duration","string",DB.getPath(replacement))
      elseif early and DB.getValue(entry,"qs_manual_expiration",0)==1 then
        DB.setValue(entry,"qs_duration","string","")
        QuickSummonLifetime.clear(entry)
        say("The GM resolves any delayed disappearance for "..DB.getValue(entry,"name","the summon")..".",spell)
      elseif early and DB.getValue(entry,"qs_break_hostile",0)==1 then
        detachPet(entry)
        DB.setValue(entry,"friendfoe","string","foe")
        QuickSummonLifetime.clear(entry)
        DB.setValue(entry,"qs_duration","string","")
        local character=DB.findNode(DB.getValue(entry,"qs_owner",""))
        local user=DB.getValue(entry,"qs_assigned_user",character and owner(character) or "")
        if user~="" then
          local creature=ActorManager.getCreatureNode(entry) or entry
          if owner(creature)==user then DB.setOwner(creature,"") end
          DB.removeHolder(entry,user)
          local clone=DB.findNode(DB.getValue(entry,"qs_record",""))
          if clone then DB.removeHolder(clone,user) end
          if DB.getValue(entry,"NPCowner","")==user then DB.setValue(entry,"NPCowner","string","") end
          DB.setValue(entry,"qs_assigned_user","string","")
          local token=CombatManager.getTokenFromCT(entry)
          if token then TokenManager.updateOwnerHelper(token,entry) end
        end
        say("Concentration ended. The GM takes control of "..DB.getValue(entry,"name","the summon")
          .." and tracks its remaining duration.",spell)
      else
        snapshot=snapshot or QuickSummonUnsummon.captureEffect(node)
        QuickSummonUnsummon.dismiss(entry,why or "Concentration effect removed (reason unknown)",snapshot)
      end
    end
  end)
  if cast~="" and not transferred then clearEndAction(power,cast) end
end

local function onCombatantDeleted(node)
  local power=DB.getValue(node,"qs_power","")
  local cast=DB.getValue(node,"qs_cast","")
  if power~="" and cast~="" then
    local exists=false
    for _,other in pairs(CombatManager.getCombatantNodes()) do
      if DB.getPath(other)~=DB.getPath(node) and DB.getValue(other,"qs_cast","")==cast then
        exists=true
        break
      end
    end
    if not exists then
      local record=DB.findNode(power)
      if record and DB.getValue(record,"qs_endmode","")=="dismiss" then clearEndAction(power,cast) end
    end
  end
  local saved=power~="" and DB.findNode(power)
  if saved and DB.getValue(node,"qs_map_entity","")~="" then
    for _,other in pairs(CombatManager.getCombatantNodes()) do
      if DB.getPath(other)~=DB.getPath(node) and DB.getValue(other,"qs_power","")==power then
        if DB.getValue(saved,"qs_endmode","")=="dismiss" then
          DB.setValue(saved,"qs_endcast","string",DB.getValue(other,"qs_cast",""))
        end
        break
      end
    end
  end
  if saved and (DB.getValue(node,"qs_map_entity","")~="" or DB.getValue(node,"qs_chainsense",0)==1) then
    DB.setValue(saved,"qs_controls","number",DB.getValue(saved,"qs_controls",0)+1)
  end
  local resistance=DB.findNode(DB.getValue(node,"qs_owner_resist",""))
  if resistance then DB.deleteNode(resistance) end
  local clone=DB.findNode(DB.getValue(node,"qs_record",""))
  if DB.getValue(node,"qs_companion_owner_effect","")~="" then QuickSummonCompanions.clearOwnerEffect(node) end
  if clone then DB.deleteNode(clone) end
end

local function initCommandField(_,character)
  if character and not DB.getChild(character,commandField) then
    DB.setValue(character,commandField,"string","")
  end
end

function onInit()
  OptionsManager.registerOption(autoAssignOption,false,"Quick Summon","Auto Assign Summoned NPC",
    "option_entry_cycler",{labels="On",values="on",baselabel="Off",baseval="off",default="on"})
  hookSummonProficiency()
  OOBManager.registerOOBMsgHandler(notifyType,onView)
  DB.addHandler("quicksummon_views.*","onChildUpdate",openPending)
  DB.addHandler("quicksummon_views.*","onChildAdded",openPending)
  if Session.IsHost then
    if DB.findNode(viewRoot) then DB.deleteChildren(viewRoot) end
    for _,character in ipairs(DB.getChildList("charsheet")) do initCommandField(nil,character) end
    DB.addHandler("charsheet","onChildAdded",initCommandField)
    DB.addHandler("charsheet.*."..commandField,"onUpdate",onCommand)
    normalAddInitiative=CombatRecordManager.handleCombatAddInitDnD
    CombatRecordManager.handleCombatAddInitDnD=function(data)
      if not data.bQuickSummon then return normalAddInitiative(data) end
    end
    DB.addHandler("combattracker.list.*.effects.*","onDelete",onEffectDeleted)
    DB.addHandler("combattracker.list.*","onDelete",onCombatantDeleted)
    for _,field in ipairs(npcPowerFields) do
      DB.addHandler("combattracker.list.*."..field..".*.value","onUpdate",onCombatActionValueChanged)
    end
    repairScaledSummons()
  end
  normalUse=PowerManagerCore.usePower
  PowerManagerCore.usePower=function(node)
    if not start(node) then return normalUse(node) end
  end
  normalAction=PowerManager5E.performPowerAction
  PowerManager5E.performPowerAction=function(node)
    if node and DB.getValue(node,"type","")=="cast" and start(DB.getChild(node,"...")) then return end
    return normalAction(node)
  end
end


function onTabletopInit()
  if not Session.IsHost then return end
  -- The ruleset and extensions can rebuild CT summaries during campaign startup.
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    local concentration=DB.findNode(DB.getValue(node,"qs_duration",""))
    local cast=DB.getValue(node,"qs_cast","")
    if cast~="" then
      QuickSummonTokens.repairLegacySummon(node)
      local power=DB.findNode(DB.getValue(node,"qs_power",""))
      local summon=QuickSummonRules.normalize(DB.getValue(node,"qs_spell",""))
      local character=DB.findNode(DB.getValue(node,"qs_owner",""))
      if not power and character and summon~="" then
        for _,entry in ipairs(DB.getChildList(character,"powers")) do
          local candidate=profile(entry)
          if candidate and (candidate.edition or "2014")==DB.getValue(node,"qs_edition","2014")
              and QuickSummonRules.normalize(candidate.name)==summon then
            power=entry
            DB.setValue(node,"qs_power","string",DB.getPath(power))
            break
          end
        end
      end
      if concentration then DB.setValue(concentration,"qs_concentration_cast","string",cast) end
      local p=power and profile(power)
      if p and (concentration or p.dismiss) then
        if concentration then
          DB.setValue(concentration,"qs_power","string",DB.getPath(power))
          if DB.getValue(concentration,"qs_school","")=="" then
          DB.setValue(concentration,"qs_school","string",QuickSummonFeatures.school(power,p) or "")
        end
        end
        DB.setValue(power,"qs_endmode","string",concentration and "concentration" or "dismiss")
        DB.setValue(power,"qs_endcast","string",cast)
      end
    end
    QuickSummonCompanions.migrateWildfire(node)
    if isScaledSummon(node) then syncSummonActions(node) end
  end
end
