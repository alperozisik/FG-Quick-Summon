"""Check class gates, damage-only concentration protection and companion actions."""
from pathlib import Path

from lua_runtime import run


root = Path(__file__).resolve().parents[1]
source = b""
for name, filename in (
    ("QuickSummonRules", "rules.lua"),
    ("QuickSummonFeatures", "features.lua"),
    ("QuickSummonLegacy", "legacy.lua"),
):
    script = (root / "scripts" / filename).read_bytes()
    source += (
        f"{name}={{}}\nsetfenv(assert(loadstring([====[".encode()
        + script
        + f"]====])),setmetatable({name},{{__index=_G}}))()\n".encode()
    )

run(
    source
    + br"""
local char={classes={{name="Wizard",level=14,specialization="School of Conjuration"}},powers={}}
local function value(node,path,default) return node and node[path] or default end
DB={
  getValue=value,
  setValue=function(node,path,kind,value) node[path]=value end,
  getChildList=function(node,key) return value(node,key,{}) end,
  findNode=function() return nil end,
  deleteChildren=function(node,key) node[key]=nil end,
  createChild=function(node,key)
    if key then node[key]=node[key] or {}; return node[key] end
    local child={}; node[#node+1]=child; return child
  end,
}
local modern=false
OptionsManager={isOption=function() return modern end}
ActorManager={getCTNode=function() end,getCreatureNode=function() return char end,
  resolveActor=function(actor) return actor end}
ActorManager5E={getAbilityBonus=function() return 3 end}
EffectVarManager={getEffectVarFromNode=value}
local effects={{nodeEffect={qs_school="conjuration"}}}
ActionSave={getConcentrationEffects=function() return effects end}
Interface={isToken=function(token) return token=="existing.png" end}
local f=QuickSummonFeatures
assert(f.focusedOnDamage(char))
assert(f.classLevel(char,"wizard","durable summons")==14)
char.classes[1].level=9
assert(not f.focusedOnDamage(char))
char.classes[1].level=14
effects[1].nodeEffect={sName="Cloudkill (C)"}
char.powers={{name="Cloudkill",school="Conjuration"}}
assert(f.focusedOnDamage(char))
effects[2]={nodeEffect={sName="Bless (C)"}}
assert(not f.focusedOnDamage(char))
effects[2]=nil
modern=true
assert(not f.focusedOnDamage(char))
modern=false
char.classes[1]={name="Wizard",level=6,specialization="School of Necromancy"}
assert(f.undeadLevel(char,QuickSummonRules.match("Animate Dead"))==6)
assert(f.undeadLevel(char,QuickSummonRules.match("Summon Undead"))==0)
local undead={hp=13,actions={{desc="Melee Weapon Attack: +4 to hit. Hit: 5 (1d6 + 2) piercing damage."},
  {desc="Melee Spell Attack: +4 to hit. Hit: 5 (1d6 + 2) necrotic damage."}}}
f.improveUndead(undead,6,3)
assert(undead.hp==19 and undead.actions[1].desc:find("Hit: 8 (1d6 + 5)",1,true))
assert(undead.actions[2].desc:find("Hit: 5",1,true))
char.classes[1]={name="Bard",level=6,specialization="College of Creation"}
local item={}
f.companion(item,{character=char,profile=QuickSummonRules.match("Animating Performance")},6,3)
assert(item.hp==40 and item.ac==16 and item.actions[1].desc:find("+6 to hit",1,true))
char.classes[1]={name="Artificer",level=3,specialization="Battle Smith"}
local defender={}
f.companion(defender,{character=char,profile=QuickSummonRules.match("Steel Defender")},5,2)
assert(defender.hp==20 and defender.ac==15)
assert(defender.token=="tokens/QuickSummon/Steel_Defender.png")
assert(defender.actions[1].desc:find("1d8 + 2",1,true))
assert(defender.actions[2].desc:find("regains 2d8+2 hit points",1,true))
assert(defender.reactions[1].name=="Deflect Attack")
defender={token="existing.png"}
f.companion(defender,{character=char,profile=QuickSummonRules.match("Steel Defender")},5,2)
assert(defender.token=="existing.png")
Session={IsHost=false}
ActionAttack={applyRangeToRollMod=function() end,getRoll=function() end}
local rules=QuickSummonRules
local legacy=QuickSummonLegacy
legacy.onInit()
local faithful=rules.variant(rules.match("Conjure Animals"),"faithful")
local count,cap=rules.options(faithful,3,1)
assert(count==4 and cap==2 and faithful.minutes==60 and not faithful.concentration)
assert(rules.match("Conjure Animals").concentration==60)
assert(rules.actionProfile("Minions of Chaos").resource=="minions")
assert(rules.variant(rules.match("Find Familiar"),"wild").forms[1]=="Fey")
assert(#rules.match("Find Familiar").forms==3)
local spells={}
for _,name in ipairs(rules.limitedWishSpells()) do
  assert(rules.match(name).level<=6)
  spells[name]=true
end
assert(spells["Summon Beast"] and not spells["Conjure Elemental"] and not spells["Find Familiar"])
char.classes={{name="Druid",level=14,specialization="Circle of the Shepherd"}}
local beast={type="Beast",hp=11,hd="2d8+2",actions={
  {name="Bite",desc="Melee Weapon Attack: +4 to hit. Hit: 7 (2d4 + 2) piercing damage."},
  {name="Longsword",desc="Melee Weapon Attack: +4 to hit. Hit: 6 (1d8 + 2) slashing damage."},
}}
assert(legacy.addMightySummoner(beast,{character=char,profile=faithful}))
assert(beast.hp==15 and beast.actions[1].desc:find("piercing magic damage",1,true))
assert(not beast.actions[2].desc:find("magic damage",1,true))
local summonedSpirit={type="Fey",hp=30,hd=""}
assert(legacy.addMightySummoner(summonedSpirit,{character=char,profile=rules.match("Summon Fey")}))
assert(summonedSpirit.hp==30)
char.powers={{name="Wild Shape",cast=1}}
assert(legacy.spendWild(char) and char.powers[1].cast==2 and not legacy.spendWild(char))
char["powermeta.pactmagicslots5.max"]=1
assert(legacy.spendPact(char,5) and not legacy.spendPact(char,5))
char.classes={{name="Artificer",level=15,specialization="Artillerist"}}
local cannon={}
legacy.mapRecord(cannon,{character=char,profile=rules.match("Eldritch Cannon")},{name="Tiny Protector"})
assert(cannon.hp==75 and cannon.ac==18 and cannon.size=="Tiny" and cannon.qs_cannon_type=="Protector")
local cannonCast={character=char, profile=rules.match("Eldritch Cannon")}
assert(legacy.spendFree(cannonCast) and not legacy.spendFree(cannonCast))
local echo={}
legacy.mapRecord(echo,{character=char,profile=rules.match("Manifest Echo")},{name="Echo"})
assert(echo.hp==1 and echo.ac==17)
char.classes={{name="Warlock",level=10,specialization="The Fathomless"}}
local tentacleCast={character=char, profile=rules.match("Tentacle of the Deeps")}
assert(legacy.spendFree(tentacleCast) and legacy.spendFree(tentacleCast) and legacy.spendFree(tentacleCast))
assert(not legacy.spendFree(tentacleCast))
local wish={character=char,resource="wish"}
assert(legacy.spendFree(wish) and not legacy.spendFree(wish))
assert(char["qs_feature_uses.wish"]>=1 and char["qs_feature_uses.wish"]<=4)
""",
    "class_features",
)
print("PASS: class gates, concentration schools, Undead Thralls, Dancing Item, Steel Defender and Legacy profiles/resources")
