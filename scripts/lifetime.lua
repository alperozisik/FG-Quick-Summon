local deleting = {}
local restSeen
local deferredDeletes
local shortRestOption="QUICKSUMMON_SHORT_REST_DURATION"
local longRestOption="QUICKSUMMON_LONG_REST_DURATION"
local roundsByDuration={["5m"]=50,["1h"]=600,["8h"]=4800,["7d"]=100800,manual=0}

function add(node, minutes, rounds, initiative)
  if not node or (not minutes and not rounds) then return end
  if DB.findNode(DB.getValue(node,"qs_timer","")) then return end
  if initiative==nil then
    initiative=DB.getValue(node,"qs_cast_init",0)
    if DB.getValue(node,"qs_expire_end",0)==1 then initiative=initiative-0.1 end
  end
  local effect=EffectManager.addEffectByTable(node,{
    sName="Summoned Creature", nDuration=rounds or minutes*10, nInit=initiative, bSkipAnnounce=true,
  })
  if effect then
    DB.setValue(effect,"qs_lifetime_timer","number",1)
    DB.setValue(node,"qs_timer","string",DB.getPath(effect))
  end
end

function clear(node)
  local path=DB.getValue(node,"qs_timer","")
  -- Unlink before deleting: removing control must not dismiss a hostile creature.
  DB.setValue(node,"qs_timer","string","")
  local effect=DB.findNode(path)
  if effect then DB.deleteNode(effect) end
end

local function onTimerDeleted(effect)
  local node=DB.getChild(effect,"...")
  if not node or DB.getValue(node,"qs_cast","")=="" then return end
  local path=DB.getPath(node)
  if deleting[path] or DB.getValue(node,"qs_timer","")~=DB.getPath(effect) then return end
  DB.setValue(node,"qs_timer","string","")
  local why=QuickSummonUnsummon.reason(effect)
  QuickSummonUnsummon.forget(DB.getPath(effect))
  QuickSummonUnsummon.dismiss(node,why or "Summon timer removed (reason unknown)")
end

local function restRounds(kind)
  if kind=="short" then return roundsByDuration[OptionsManager.getOption(shortRestOption)] or 600 end
  if kind=="long" or kind=="overnight" then return roundsByDuration[OptionsManager.getOption(longRestOption)] or 4800 end
  return ActionCore.getRestDuration(kind)
end

local function advanceTimer(effect, actor, kind)
  local elapsed=restRounds(kind)
  if elapsed==0 then return end
  local path=DB.getPath(effect)
  if restSeen and restSeen[path] then return end
  if restSeen then restSeen[path]=true end
  local remaining=EffectVarManager.getEffectVarFromNode(effect,"nDuration",0)
  if remaining<=0 then return end
  remaining=remaining-elapsed
  if remaining>0 then
    EffectVarManager.setEffectVarToNode(effect,"nDuration",remaining)
  else
    -- A rest can expire an effect while its pre-rest duration is still stored.
    -- The concentration handler must recognize this as natural expiration.
    QuickSummonUnsummon.mark(effect,"Duration expired")
    EffectVarManager.setEffectVarToNode(effect,"nDuration",1)
    EffectManager.expireEffectByNode(actor,effect)
  end
end

local function isManagedEffect(effect)
  local path=DB.getPath(effect)
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(node,"qs_timer","")==path or DB.getValue(node,"qs_duration","")==path then
      return true
    end
  end
  return false
end

local function casterPath(actor)
  local resolved=ActorManager.resolveActor(actor)
  if not resolved then return "" end
  local caster=ActorManager.getCreatureNode(resolved)
  local ct=ActorManager.getCTNode and ActorManager.getCTNode(resolved)
  local originator=ct and DB.getValue(ct,"polymorphism_originator","") or ""
  if originator:match("^charsheet%.[^.]+$") then return originator end
  return caster and DB.getPath(caster) or ""
end

local function advanceOwned(actor,kind,includeSource)
  local ownerPath=casterPath(actor)
  local timers,sources={},{}
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if ownerPath~="" and DB.getValue(node,"qs_owner","")==ownerPath then
      local effect=DB.findNode(DB.getValue(node,"qs_timer",""))
      if effect then timers[#timers+1]={effect,ActorManager.resolveActor(node)} end
      if includeSource then
        local source=DB.findNode(DB.getValue(node,"qs_duration",""))
        if source then sources[DB.getPath(source)]=source end
      end
    end
  end
  for _,timer in ipairs(timers) do advanceTimer(timer[1],timer[2],kind) end
  for _,source in pairs(sources) do advanceTimer(source,actor,kind) end
end

local function breakRestConcentration(actor,kind)
  if restRounds(kind)==0 then return end
  local ownerPath=casterPath(actor)
  local sources={}
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if ownerPath~="" and DB.getValue(node,"qs_owner","")==ownerPath
        and DB.getValue(node,"qs_break_hostile",0)==1 then
      local source=DB.findNode(DB.getValue(node,"qs_duration",""))
      if source then sources[DB.getPath(source)]=source end
    end
  end
  for _,source in pairs(sources) do
    -- Rest ends control before elapsed-time expiration. The creature stays hostile.
    QuickSummonUnsummon.mark(source,"Concentration ended during rest")
    EffectManager.expireEffectByNode(DB.getChild(source,"..."),source)
  end
end

local function onTemporaryHPChanged(field)
  local node=DB.getChild(field,"..")
  local path=node and DB.getValue(node,"qs_durable_resist","") or ""
  if path=="" then return end
  local hp=DB.getValue(node,"hptemp",0)
  local before=DB.getValue(node,"qs_durable_hp",0)
  if hp<=0 or hp>before then
    DB.setValue(node,"qs_durable_hp","number",0)
    DB.setValue(node,"qs_durable_resist","string","")
    for _,effect in ipairs(DB.getChildList(node,"effects")) do
      if DB.getValue(effect,"qs_durable",0)==1 then DB.deleteNode(effect); break end
    end
  else
    DB.setValue(node,"qs_durable_hp","number",hp)
  end
end

local function restClassFeatures(actor,kind)
  local ownerPath=casterPath(actor)
  if ownerPath=="" or restSeen[ownerPath] then return end
  restSeen[ownerPath]=true
  local character=DB.findNode(ownerPath)
  QuickSummonLegacy.rest(character,kind)
  if kind=="long" or kind=="overnight" then
    for _,summon in pairs(CombatManager.getCombatantNodes()) do
      if DB.getValue(summon,"qs_owner","")==ownerPath and DB.getValue(summon,"qs_long_rest",0)==1 then
        QuickSummonUnsummon.dismiss(summon,"Caster finished a long rest")
      end
    end
  end
end

function restCaster(character,kind)
  if not Session.IsHost then return end
  local outer=restSeen
  restSeen=restSeen or {}
  QuickSummonUnsummon.batch(function()
    restClassFeatures(character,kind)
    breakRestConcentration(character,kind)
    advanceOwned(character,kind,true)
  end)
  restSeen=outer
end

function onInit()
  if not Session.IsHost then
    -- Player-sheet rest runs on the client. Ask the host to advance managed
    -- effects, including summons the player does not control, exactly once.
    local normalEffectRest=EffectManagerD20.clearRestExpiringEffect
    EffectManagerD20.clearRestExpiringEffect=function(effect,actor,kind)
      if isManagedEffect(effect) then return end
      return normalEffectRest(effect,actor,kind)
    end
    local normalActorRest=EffectManagerD20.clearRestExpiringEffectsByActor
    EffectManagerD20.clearRestExpiringEffectsByActor=function(actor,kind)
      local character=ActorManager.getCreatureNode(ActorManager.resolveActor(actor))
      QuickSummon.notifySummonRest(character,kind)
      return normalActorRest(actor,kind)
    end
    return
  end
  OptionsManager.registerOption(shortRestOption,false,"Quick Summon","Short Rest Duration",
    "option_entry_cycler",{baselabel="5 minutes",baseval="5m",labels="1 hour|8 hours|Not managed",
      values="1h|8h|manual",default="1h"})
  OptionsManager.registerOption(longRestOption,false,"Quick Summon","Long Rest Duration",
    "option_entry_cycler",{baselabel="1 hour",baseval="1h",labels="8 hours|7 days|Not managed",
      values="8h|7d|manual",default="8h"})
  DB.addHandler("combattracker.list.*.effects.*","onDelete",onTimerDeleted)
  DB.addHandler("combattracker.list.*.hptemp","onUpdate",onTemporaryHPChanged)

  local normalDelete=CombatManager.deleteCombatant
  CombatManager.deleteCombatant=function(node)
    local path=DB.getPath(node)
    if deleting[path] then return end
    if deferredDeletes then deferredDeletes[path]=node; return end
    deleting[path]=true
    local ok,result=pcall(normalDelete,node)
    deleting[path]=nil
    if not ok then error(result) end
    return result
  end

  local normalEffectRest=EffectManagerD20.clearRestExpiringEffect
  EffectManagerD20.clearRestExpiringEffect=function(effect,actor,kind)
    local node=DB.getChild(effect,"...")
    if node and DB.getValue(node,"qs_timer","")==DB.getPath(effect) then
      -- A party rest can visit the summon before its caster. Let the caster's
      -- rest break concentration before this timer can dismiss the creature.
      if deferredDeletes and DB.getValue(node,"qs_break_hostile",0)==1
          and DB.findNode(DB.getValue(node,"qs_duration","")) then return end
      return advanceTimer(effect,actor,kind)
    end
    -- Keep the caster's linked concentration timer on the same rest clock.
    local path=DB.getPath(effect)
    for _,summon in pairs(CombatManager.getCombatantNodes()) do
      if DB.getValue(summon,"qs_duration","")==path then
        return advanceTimer(effect,actor,kind)
      end
    end
    return normalEffectRest(effect,actor,kind)
  end

  local normalActorRest=EffectManagerD20.clearRestExpiringEffectsByActor
  EffectManagerD20.clearRestExpiringEffectsByActor=function(actor,kind)
    local outer=restSeen
    restSeen=restSeen or {}
    -- Apply the same elapsed time to owned summons when only their caster rests.
    -- Process first: caster concentration expiry can delete summons during rest.
    local ok,result=pcall(QuickSummonUnsummon.batch,function()
      restClassFeatures(actor,kind)
      breakRestConcentration(actor,kind)
      advanceOwned(actor,kind,false)
      return normalActorRest(actor,kind)
    end)
    restSeen=outer
    if not ok then error(result) end
    return result
  end

  local normalPartyRest=CombatManager.rest
  CombatManager.rest=function(...)
    local outer=restSeen
    local outerDeletes=deferredDeletes
    restSeen=restSeen or {}
    deferredDeletes=deferredDeletes or {}
    local ok,result=pcall(QuickSummonUnsummon.batch,normalPartyRest,...)
    local pending=deferredDeletes
    deferredDeletes=outerDeletes
    restSeen=outer
    -- The ruleset iterates a snapshot during party rest. Remove NPCs afterwards.
    if not outerDeletes then
      for _,node in pairs(pending) do CombatManager.deleteCombatant(node) end
    end
    if not ok then error(result) end
    return result
  end
end

function onTabletopInit()
  if not Session.IsHost then return end
  for _,node in pairs(CombatManager.getCombatantNodes()) do
    if DB.getValue(node,"qs_cast","")~="" then
      DB.setValue(node,"locked","number",1)
      local record=DB.findNode(DB.getValue(node,"qs_record",""))
      if record then DB.setValue(record,"locked","number",1) end
      if DB.getValue(node,"qs_unique","")=="spiritualweapon" then
        local found=false
        for _,effect in ipairs(DB.getChildList(node,"effects")) do
          local label=EffectVarManager.getEffectVarFromNode(effect,"sName","")
          for component in label:gmatch("[^;]+") do
            if component:lower():match("^%s*incapacitated%s*$") then found=true end
          end
        end
        if not found then
          EffectManager.addEffectByTable(node,{sName="Incapacitated",nDuration=0,bSkipAnnounce=true})
        end
      end
      local timer=DB.findNode(DB.getValue(node,"qs_timer",""))
      if timer then DB.setValue(timer,"qs_lifetime_timer","number",1) end
      -- Migrate existing summons using the remaining rounds, never a fresh duration.
      if DB.getValue(node,"qs_timer","")=="" then
        local source=DB.findNode(DB.getValue(node,"qs_duration",""))
        if source then
          local rounds=EffectVarManager.getEffectVarFromNode(source,"nDuration",0)
          if rounds>0 then
            QuickSummonLifetime.add(node,nil,rounds,EffectVarManager.getEffectVarFromNode(source,"nInit",0))
          end
        end
      end
    end
  end
end
