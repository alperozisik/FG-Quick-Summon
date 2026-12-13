"""Check class gates, damage-only concentration protection and companion actions."""
from pathlib import Path

from lua_runtime import run


root = Path(__file__).resolve().parents[1]
source = b""
for name, filename in (
    ("QuickSummonTokens", "tokens.lua"),
    ("QuickSummonRules", "rules.lua"),
    ("QuickSummonModern", "modern.lua"),
    ("QuickSummonFeatures", "features.lua"),
    ("QuickSummonLegacy", "legacy.lua"),
    ("QuickSummonCompanions", "companions.lua"),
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
local recognized={["existing.png"]=true}
Interface={isToken=function(token) return recognized[token] end}
local path="tokens/QuickSummon/Steel_Defender.png"
local bundled=path.."@Quick Summon Tokens"
recognized[bundled]=true
assert(QuickSummonTokens.resolve("Steel_Defender.png")==bundled)
recognized[path]=true
assert(QuickSummonTokens.resolve("Steel_Defender.png")==path)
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
assert(f.focusedOnDamage(char)) -- An old subclass still works in a modern campaign.
char.classes[1].specializationversion="2024"
char.classes[1].specialization="Conjurer"
assert(f.focusedOnDamage(char))
char.classes[1].specializationversion=nil
char.classes[1].specialization="School of Conjuration"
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
recognized[path]=nil
f.companion(defender,{character=char,profile=QuickSummonRules.match("Steel Defender")},5,2)
assert(defender.token==bundled)
defender={token="existing.png"}
recognized[bundled]=nil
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
assert(not rules.actionProfile("Limited Wish",0))
assert(not rules.actionProfile("Arcane Abeyance",0))
assert(not rules.actionProfile("Release Arcane Abeyance",0))
recognized["tokens/QuickSummon/Drake_Lightning.png@Quick Summon Tokens"]=true
recognized["tokens/QuickSummon/Eldritch_Cannon.png@Quick Summon Tokens"]=true
recognized["tokens/QuickSummon/Tentacle_of_the_Deeps.png@Quick Summon Tokens"]=true
local companions=QuickSummonCompanions
assert(rules.match("Ranger's Companion").feature=="rangerbeast")
assert(rules.match("Primal Companion").feature=="primal")
assert(rules.match("Wildfire Spirit").feature=="wildfire")
assert(rules.rangerBeast({size="Medium",creature="Beast",cr=0.25}))
assert(rules.templateBase("Beast of the Land (Template)")=="Beast of the Land")
assert(rules.templateBase("Beast (TEMPLATE) of the Sea")=="Beast of the Sea")
assert(not rules.templateBase("Template Guardian"))
assert(not rules.rangerBeast({size="Large",creature="Beast",cr=0.25}))
assert(not rules.rangerBeast({size="Small",creature="Beast",cr=0.25,isSwarm=true}))
assert(not rules.rangerBeast({size="Small",creature="Fey",cr=0.25}))
assert(not rules.rangerBeast({size="Medium",creature="Beast",cr=0.5}))
local drakeProfile=rules.match("Drake Companion")
assert(#companions.candidates(drakeProfile,{})==0)
local rows=companions.candidates(drakeProfile,{{normalized="drake companion",key="base"},
  {normalized="drake companion template",key="template"}})
assert(#rows==5 and rows[4].key=="template" and rows[4].form=="Lightning")
char.classes={{name="Ranger",level=15}}
local drake={}
companions.build(drake,{character=char,profile=drakeProfile},rows[4])
assert(drake.hp==80 and drake.ac==17 and drake.size=="Large")
assert(drake.speed:find("fly 40",1,true) and drake.damageimmunities=="lightning")
assert(drake.token=="tokens/QuickSummon/Drake_Lightning.png@Quick Summon Tokens")
assert(drake.actions[1].desc:find("+6 to hit",1,true) and drake.actions[1].desc:find("(2d6) lightning",1,true))
assert(drake.reactions[1].desc:find("lightning",1,true))
local beasts=companions.candidates(rules.match("Primal Companion"),{})
local primal={}
companions.build(primal,{character=char,profile=rules.match("Primal Companion")},beasts[3])
assert(#beasts==3 and primal.hp==64 and primal.ac==16 and primal.hd=="15d6")
assert(primal.actions[1].name=="Shred" and primal.actions[1].desc:find("(1d4 + 6)",1,true))
local panther={hp=13,ac=12,skills="Perception +4, Stealth +6",senses="passive Perception 14",
  actions={{name="Bite",desc="Melee Weapon Attack: +4 to hit, reach 5 ft., one target. Hit: 5 (1d6 + 2) piercing damage."}}}
companions.build(panther,{character=char,profile=rules.match("Ranger's Companion")},{})
assert(panther.hp==60 and panther.ac==15 and panther.skills=="Perception +7, Stealth +9")
assert(panther.senses=="passive Perception 17" and panther.actions[1].desc:find("8 (1d6 + 5) piercing magic damage",1,true))
char.classes={{name="Druid",level=6}}
local appearance={name="Appearance",desc="On appearance, take 2d6 fire damage."}
local spirit={traits={appearance,{name="Other Trait"}}}
DB.deleteNode=function(node) assert(node==appearance); table.remove(spirit.traits,1) end
companions.build(spirit,{character=char,profile=rules.match("Summon Wildfire Spirit")},{})
assert(spirit.hp==35 and spirit.actions[1].name=="Flame Seed")
assert(#spirit.traits==1 and spirit.traits[1].name=="Other Trait")
assert(spirit.actions[2].name=="Summoning Burst")
assert(spirit.actions[2].desc:find("DC 14 Dexterity saving throw",1,true))
assert(spirit.actions[2].desc:find("7 (2d6) fire damage",1,true))
char.classes={{name="Artificer",level=6}}
local homunculus={}
companions.build(homunculus,{character=char,profile=rules.match("Homunculus Servant")},{})
assert(homunculus.hp==10 and homunculus.hd=="6d4" and homunculus.skills=="Perception +6, Stealth +5")
assert(homunculus.actions[1].name=="Force Strike" and homunculus.reactions[1].name=="Channel Magic")
""",
    "class_features",
)
print("PASS: class gates, concentration schools, Undead Thralls, Dancing Item, Steel Defender and Legacy profiles/resources")
