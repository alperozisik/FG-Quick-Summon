# Quick Summon

<img src="art/branding/quick_summon.png" alt="Quick Summon" width="112" />

Summon creatures in seconds with **Quick Summon**, a free Fantasy Grounds Unity extension for **D&D 5E (2014)** and **D&D 5.5E (2024)**. Finding eligible NPCs, calculating stats, and setting up the Combat Tracker can take more than ten minutes for a complex summon. Quick Summon handles that prep from the character sheet and puts each decision in front of the player or GM who makes it.

| 1 · Find the action | 2 · Cast in Combat mode | 3 · Follow the prompts | 4 · Use the ready NPC | 5 · Decide when it leaves |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/assets/flow-actions.png" alt="Summon powers listed in Actions" width="170" /> | <img src="docs/assets/flow-cast.png" alt="Use Power button" width="54" /> | <img src="docs/assets/flow-options.png" alt="Invisible Stalker in the GM’s list" width="170" /> | <img src="docs/assets/flow-tracker.png" alt="Summon in the Combat Tracker" width="145" /> | <img src="docs/assets/flow-unsummon.png" alt="Unsummon controls" width="145" /> |
| Open the spell or class feature in **Actions**. | Click **Use Power / Cast**. | The player and GM get the choices their spell or feature calls for. | The NPC enters the tracker with stats calculated for the caster and spell level, including upcasting. | With confirmation on, the GM chooses **Unsummon** or **Ignore**. |

[Get Quick Summon free on Forge](https://forge.fantasygrounds.com/shop/items/3895/view) · [GitHub Releases](https://github.com/alperozisik/FG-Quick-Summon/releases) · [Türkçe](README.tr.md) · [Changelog](CHANGELOG.md)

## Playtest status

**v0.2.2 is an early public release.** Spell-based summoning in D&D 5E (2014) has received sufficient live playtesting for this release. Core removal workflows have also been tested. D&D 5.5E (2024) has automated regression checks and is awaiting its first live playtest. Class feature automation and playtesting are limited in scope. Expect some manual steps, early bugs, and potentially unclear interactions in those workflows.

Please share both working and failing scenarios in the Quick Summon forum thread. Include the extension and FG versions, the rules edition, the spell or feature, its source, and what happened. For a problem, include what you expected and whether you were on the GM or player client. [Quick Summon forum thread](https://www.fantasygrounds.com/forums/showthread.php?88748)

## Installation

### Fantasy Grounds Forge

**Available now on Forge.** Forge currently delivers v0.2.1. For v0.2.2 with all ten map tokens included, use the [GitHub installation](#manual-installation-from-github) below.

1. Add the free extension to the Fantasy Grounds account you use in the launcher. [Quick Summon on Forge](https://forge.fantasygrounds.com/shop/items/3895/view)
2. Run **Update** in the Fantasy Grounds launcher to install the extension. [Fantasy Grounds Launcher guide](https://fantasygroundsunity.atlassian.net/wiki/spaces/FGCP/pages/4065984513/Fantasy%2BGrounds%2BVTT%2BLauncher#The-Account-Menu)
3. Enable **Quick Summon** in your 5E campaign’s **Extensions** list.

### Manual installation from GitHub

Download the v0.2.2 `QuickSummon.zip` and extract it directly into your Fantasy Grounds data folder. The ZIP puts `QuickSummon.ext` in `extensions/` and `QuickSummonTokens.mod` in `modules/`. Enable **Quick Summon** in your campaign. [Download v0.2.2](https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.2.2)

Choose the campaign's **Game Version** and load the NPC source modules you intend to use on the GM side. The chat displays the installed version with the Quick Summon icon.

### Optional map-token overrides

The v0.2.2 installation ZIP includes all ten default map tokens. Fantasy Grounds makes the artwork in **Quick Summon Tokens** available automatically.

To replace a token, put your PNG in `tokens/QuickSummon/` inside the **GM’s Fantasy Grounds data folder**. Create the folder if needed and use the exact filename and capitalization from the table. Each new summon checks for its own file. If Fantasy Grounds recognizes it as a token, Quick Summon uses it. Otherwise that summon uses its bundled token. Previous installations of these PNGs in the same folder automatically take precedence.

| Summon or selected form | Exact filename in `tokens/QuickSummon/` |
| --- | --- |
| Spiritual Weapon | `Spiritual_Weapon.png` |
| Steel Defender | `Steel_Defender.png` |
| Eldritch Cannon | `Eldritch_Cannon.png` |
| Tentacle of the Deeps | `Tentacle_of_the_Deeps.png` |
| Wildfire Spirit | `Wildfire_Spirit.png` |
| Drake Companion · Acid | `Drake_Acid.png` |
| Drake Companion · Cold | `Drake_Cold.png` |
| Drake Companion · Fire | `Drake_Fire.png` |
| Drake Companion · Lightning | `Drake_Lightning.png` |
| Drake Companion · Poison | `Drake_Poison.png` |

## Campaign settings

The GM manages these campaign-wide settings under **Options → Quick Summon**.

| Option | Choices | Scope |
| --- | --- | --- |
| Auto Assign Summoned NPC | **On** (default), Off | On assigns eligible friendly summons to the player controlling the caster and opens the locked NPC sheet. If Pets is installed, an eligible summon also appears there. Off leaves assignment and sharing to the GM. |
| Warn before auto unsummon | **Yes** (default), No | Yes asks the GM to confirm automatic removals handled by Quick Summon. No removes them immediately. |
| Short Rest Duration | 5 minutes, **1 hour** (default), 8 hours, Not managed | Elapsed time applied to managed summon timers and their linked concentration on a short rest. |
| Long Rest Duration | 1 hour, **8 hours** (default), 7 days, Not managed | Elapsed time applied to managed summon timers and their linked concentration on a long rest. |

**Not managed** skips elapsed-time handling for that rest type. Feature-use resets and explicit rest triggers, such as Wild Companion in 5.5E (2024) ending on the caster's long rest, still apply. The summon dialog's **Show Templates** and **Do not expend a spell slot** are per-cast choices and start unchecked.

## Compatible extensions

Quick Summon can run on its own. These integrations apply wherever the relevant combat tracker, ownership, or effect workflow is used.

| Extension | What it handles |
| --- | --- |
| [Initiative Nanny](https://forge.fantasygrounds.com/shop/items/2089/view) | Applies Quick Summon’s linked turn order. `AFTERTURN` acts immediately after the owner. `SHARETURN` is used for shared-turn companions. |
| [Pets](https://forge.fantasygrounds.com/shop/items/1960/view) | With auto assignment on, new friendly summons and companions are added to the owner’s Pets list as CT-linked records. Removing the summon removes that entry. A hostile summon loses its linked companion record and remains under GM control. Session undo can restore an available link. |
| [Polymorphism](https://forge.fantasygrounds.com/shop/items/156/view) | Keeps a summon’s concentration linked to the same cast across Wild Shape CT swaps. |
| [5e Undo Last Damage/Heal](https://forge.fantasygrounds.com/shop/items/719/view) | Preserves the Wild Shape effect when undoing damage on the current form. |

## Casting a spell

1. Open the caster’s character sheet and use **Actions → Cast** on a supported spell. Quick Summon matches the spell name and checks the recorded base level when available.
2. Choose a slot or a ritual if offered. The lowest usable slot is selected by default. Empty slots stay visible and disabled where the slot picker applies. The upcast note shows changes at the chosen level. Check **Do not expend a spell slot** to choose the effective spell level, including a higher level, without spending a slot.
3. Choose any parameters the caster controls, such as the number and CR combination or a spirit’s form. When the GM chooses the creature, the GM receives a separate selection step. A step with a single valid outcome can resolve automatically.
4. **Confirm** adds the summon to the Combat Tracker. Quick Summon reports the casting level and whether a slot was spent in chat, and adds any supported concentration or duration effect. The GM can then drag the token from the tracker onto the map.

**Cancel** or the close button stops a pending summon before confirmation. Counterspell follows the table’s normal procedure. Close the pending summon if the spell is countered and apply slot use as part of that procedure.

### In-game example · Conjure Elemental in 5E (2014)

**1. Player chooses the casting level and element.** In **Combat** mode, use **Cast** on Conjure Elemental. In this example the player chooses **Air** and casts at **6th level** using **Do not expend a spell slot**. Confirm passes the creature choice to the GM.

![Player view of the Conjure Elemental chooser with Air and 6th level selected](docs/assets/conjure-elemental-player.png)

**2. GM chooses the creature.** The list contains eligible air elementals from the loaded modules. This 6th-level casting allows CR 6 or lower. The GM selects **Invisible Stalker** and confirms.

![GM view showing eligible air elementals and Invisible Stalker selected](docs/assets/conjure-elemental-gm.png)

**3. The summon enters play.** Quick Summon adds the selected creature to the Combat Tracker, links concentration to the caster, and reports the slot choice in chat. The GM can place the token on the map.

![Combat Tracker with Mira and Invisible Stalker](docs/assets/conjure-elemental-tracker.png)

### Choosing creatures

- **Refresh** rescans the host’s loaded NPC modules and updates slot availability. It clears the current creature selection.
- **Select randomly** appears when at least two eligible choices are available. The result stays editable and waits for **Confirm**. For **Animate Objects**, it finds a combination that spends the entire size budget when possible and otherwise uses the highest reachable amount.
- **Conjure Elemental** filters the GM’s list by the caster’s selected Air/Earth/Fire/Water option as well as creature type and slot-based CR. Explicit element tags and whole-word names are supported, along with known elemental families from D&D 5E (2014) (including mixed mephits). Records whose element cannot be established are excluded; custom creatures should include an element tag such as `Elemental (air)`. This filter does not restrict Conjure Minor Elementals.
- The GM can open an NPC’s source sheet using the shortcut to the left of its name. The player’s list shows creature names, types, and CRs where available. It contains no links to the source sheets.
- The catalogue includes modules loaded by the GM, including modules the player cannot open. Eligible creature names from those modules can appear in a player’s chooser.
- Spell summons generally require matching NPC records from a loaded module. Dancing Item and Steel Defender can be built from their class features without a module record. Some spirit forms use named templates supplied by the corresponding rules module or an automation module. The extension contains the rules and artwork used to run the flow.

**Show Templates** reveals eligible NPC records whose names contain **(Template)**. It starts off for each summon. Random selection uses the currently visible choices.

## Combat Tracker and ownership

- Auto assignment shares the Combat Tracker-linked NPC sheet with the player in its locked state. See [Campaign settings](#campaign-settings).
- If the caster already has initiative, the summon uses the spell’s initiative behavior. Spells can roll individually, roll once for the summoned group, or use the caster’s value. Quick Summon supplies the caster link for `AFTERTURN` and `SHARETURN` effects.
- **Find Familiar** adds a persistent `Familiar` effect to the new CT entry.
- **Spiritual Weapon** shares the caster’s turn through `SHARETURN`. Its **Spiritual Weapon Strike** bonus action appears in the NPC sheet and CT with the caster’s spell attack bonus, force damage, and D&D 5E (2014) upcast scaling. Slot 2 and 3 notices show the same base 1d8 damage; another d8 is gained at slots 4, 6, and 8. Its movement is 20 ft. and the CT entry carries `Incapacitated` and `NOREACTION`. The caster must be on the tracker. `Incapacitated` prevents Fantasy Grounds from counting the weapon as a nearby enemy that imposes disadvantage on ranged attacks.
- Scaled spirits use the selected slot for AC and hit points and take their spell attack bonus, save DC, and proficiency from the caster. How much action text can be scaled depends on the module’s stat block wording.

## Unsummon and undo

![GM confirmation showing the first summoned creature, its caster, and the Unsummon and Ignore buttons](docs/assets/confirm-unsummon.png)

- The GM confirmation dialog shows the summon, caster, and reason. Artwork prefers a portrait, then the 2D token, then FG’s letter token. For a group, use the arrows to review each creature. **Unsummon** removes the group. **Ignore** keeps it and restores removed concentration and its linked timer with the saved rounds, initiative, source, and targets. If another concentration effect would be ended, the dialog names it and waits for **Restore**.
- See [Chat commands](#chat-commands) for undo. Manual tracker deletions are outside that history. Expired concentration and summon timers are skipped.

## Chat commands

| Name | Command | Access | What it does |
| --- | --- | --- | --- |
| Undo Unsummon | `/undounsummon` | GM | Restores the most recent removal performed by Quick Summon, including all creatures removed together, their HP, conditions, initiative, and available map and companion links. The undo lasts for the current host session. |

## Ending a spell from Actions

A successful managed cast adds **End concentration** to the spell row while its concentration effect is active. The action ends that cast and applies the spell's normal end behavior. **Dismiss summon** is available for Find Familiar, Find Steed, Find Greater Steed, and Phantom Steed. Use it for ending or dismissing the summon. Handle Find Familiar's temporary pocket-dimension movement at the table.

## D&D 5E (2014) subclass features

The source links below open the books and rules in the [Fantasy Grounds Online Library](https://www.fantasygrounds.com/library/).

- **Wizard · Focused Conjuration (10).** Damage skips the automatic concentration save when FG identifies the current spell as Conjuration. Quick Summon records the school on its effects and recognizes other spells by matching the effect name to the caster's Actions entry. Unidentified or mixed-school effects use the normal save. Dropping to 0 HP, becoming incapacitated, ending concentration voluntarily, and starting a replacement spell still follow their usual rules.
- **Wizard · Durable Summons (14).** Every creature summoned by a Conjuration spell starts with 30 temporary HP in the Combat Tracker.
- **Wizard · Undead Thralls (6).** Animate Dead offers one additional creature. Undead created by Animate Dead, Create Undead, or Danse Macabre gain maximum HP equal to Wizard level. Their weapon-action damage adds the caster's proficiency bonus. The Wizard's spellbook entry for Animate Dead is managed on the character sheet.
- **Creation Bard · Animating Performance (6).** Use **Animating Performance** in Actions to add a Dancing Item. Its HP scales with Bard level and its slam uses the Bard's spell attack and proficiency. It acts after the Bard and has a one-hour timer. A second item replaces the first. Track feature use and any 3rd-level or higher slot spent to use it again on the character sheet.
- **Battle Smith Artificer · Steel Defender (3).** Use **Steel Defender** in Actions to create the companion. HP uses Artificer level and Intelligence. Its attack, saves, skills, damage, and Repair scale with proficiency or the spell attack bonus as appropriate. Rend and Repair are rollable. Resolve Deflect Attack against the triggering attack at the table. The defender acts after the Artificer. Creating another replaces the previous one. Handle permission to build or revive it and track Repair's daily uses at the table. Uses the bundled Steel Defender map token or your optional override. [Steel Defender in Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/chapter-1-character-options#steel-defender)

### Additional class actions

Create an Actions entry with the feature’s name and use its Cast button or the power’s use button. Class levels refer to the named class. Characters should have their class feature or subclass recorded. Put the relevant actors on the Combat Tracker first.

- **Shepherd Druid.** *Mighty Summoner* adds 2 max HP per listed Hit Die to creatures summoned or created by spells as beasts or fey, and marks recognized natural weapon damage magical. A spirit with no listed Hit Dice gets no HP bonus. Use **Spirit Totem** and place its marker to enable *Guardian Spirit* healing when a qualifying summon ends its turn within 30 feet. Bear/Hawk/Unicorn benefits apart from Guardian Spirit are resolved at the table. Use **Faithful Summons** when reduced to 0 HP or involuntarily incapacitated. Select four beasts of CR 2 or lower. It uses no slot or concentration, lasts one hour and can be dismissed. Once per long rest. [Xanathar’s Guide to Everything](https://www.fantasygrounds.com/library/dnd5e/dd-xanathars-guide-to-everything/)
- **Druid — Wild Companion.** Use **Wild Companion** with a **Wild Shape** power on the sheet. It consumes one use on successful creation and adds a fey familiar for half the Druid level in hours. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Warlock — Pact of the Chain.** Use **Find Familiar** or **Pact of the Chain**. The module list can include Imp, Pseudodragon, Quasit, and Sprite. *Investment of the Chain Master* offers a 40-foot fly or swim speed, applies the Warlock spell save DC and tags weapon damage magical. Resolve attack commands and the resistance reaction at the table. *Voice of the Chain Master* adds the **Familiar** map-focus/selection button to **Find Familiar**. Map vision follows Fantasy Grounds token permissions. [Player’s Handbook (2014)](https://www.fantasygrounds.com/library/dnd5e/dd-players-handbook-legacy/) · [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Warlock — Undying Servitude, Minions of Chaos.** **Undying Servitude** casts *Animate Dead* at base level without a slot. **Minions of Chaos** uses a Pact Magic slot for *Conjure Elemental*. Both reset on a long rest. [Player’s Handbook (2014)](https://www.fantasygrounds.com/library/dnd5e/dd-players-handbook-legacy/) · [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Artillerist — Eldritch Cannon.** Choose size and Flamethrower, Force Ballista, or Protector. The first creation after a long rest is free. Further creations use an available slot. At 15th level you can place up to two, one creation click per cannon. On the power row, **Fire** makes the attack or prompts saves for selected targets, or grants Protector temporary HP to nearby allies. Use **DMG** to resolve damage. Mark the cannon's movement, handheld position, cone, Ballista push, Detonation and Fortified Position at the table. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Echo Knight — Manifest Echo.** Creates an image with 1 HP and AC 14 + proficiency bonus using the Fighter's token. **Swap** exchanges token positions on the same map. **Origin** makes the next weapon attack use the image's position for range while keeping the Fighter as the attacker. At 18th level a second echo is possible. Use the existing movement, attack and reaction controls to handle class-specific costs and rules. [Explorer’s Guide to Wildemount](https://www.fantasygrounds.com/library/dnd5e/dd-explorers-guide-to-wildemount/)
- **Fathomless — Tentacle of the Deeps.** Uses proficiency-bonus uses per long rest and lasts one minute. After placing it, select a target within its reach and use **Attack** then **DMG** on the Warlock power row. The Warlock makes the spell attack, using the tentacle for distance. A hit applies the speed effect. Move the marker manually when using the bonus action. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)

Cannon, Echo, Tentacle and Spirit Totem use Combat Tracker entries for placement and have no independent turns. The GM handles initial placement and class-feature action economy. With two active cannons or echoes, hold Shift to use the second one. Target one to dismiss it.

### Beast Master, Drakewarden, Wildfire and Homunculus

Use an Actions entry with the indicated name. Put the owner on the Combat Tracker first.

- **Ranger's Companion** opens the 5E (2014) Player’s Handbook list of eligible beasts from loaded NPC modules. Medium or smaller, CR ¼ or lower. Quick Summon applies the Ranger’s proficiency bonus to the record and uses the greater of its original HP and four times Ranger level. The GM adjudicates the original bond and the eight-hour replacement bond. [Player’s Handbook (2014)](https://www.fantasygrounds.com/library/dnd5e/dd-players-handbook-legacy/)
- **Primal Companion** opens **Land / Sea / Sky** directly. A matching module record supplies the starting sheet when available. Quick Summon can build the three stock forms with no module loaded. HP, AC, attacks, and saves scale with the Ranger. A fresh summon is available after a long rest. The GM resolves the slot and the one-minute revival of a dead beast. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Drake Companion** offers Acid, Cold, Fire, Lightning, and Poison on every cast. It starts from **Drake Companion Template** in the loaded source. Essence controls immunity, damage, and the token’s color. Level 7 and 15 adjust size, movement, and Bite. Level 7 also grants the Ranger the matching resistance while the summon is active. The first call is free per long rest and further calls spend a selected slot. Resolve mounting, Infused Strikes timing, and the separate breath feature at the table. [Fizban’s Treasury of Dragons](https://www.fantasygrounds.com/library/dnd5e/dd-fizbans-treasury-of-dragons/)
- **Summon Wildfire Spirit** or **Wildfire Spirit** builds the spirit from its loaded template, spends a Wild Shape use, and adds a one-hour summon to the tracker. On first placement, target the creatures within 10 feet that the burst affects. Use **Summoning Burst** on the NPC sheet or in its CT actions to roll Dexterity saves against the Druid’s spell save DC and apply 2d6 fire damage on a failure. The GM resolves placement and Fiery Teleportation movement. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Homunculus Servant** starts from the loaded **Homunculus Servant** template and scales HP, Force Strike and proficiencies from the Artificer. Its reaction entry describes Channel Magic. Infusion materials and delivery of a particular touch spell are resolved at the table. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)

## Summon duration and rests

- A temporary summon carries a **Summoned Creature** effect with its remaining duration in rounds. Expiring or removing this effect dismisses the summon from the Combat Tracker and removes its linked companion record. Duration advances through FG turns and rest commands, rather than real-world elapsed time.
- Timer initiative is captured from the **active CT actor when casting starts**, including reaction casts on another actor’s turn. Later chooser steps retain that value. Spiritual Weapon expires at turn end: its Initiative Adjust is the captured value minus **0.1** (for example, 13 becomes 12.9). This applies to newly started casts; existing timers retain their initiative.
- The [rest duration settings](#campaign-settings) apply to party rests and individual rests, including rests started from a player’s character sheet. A party rest subtracts the selected time once from each timer.
- For **Conjure Elemental** and **Conjure Fey**, a caster’s managed short or long rest breaks concentration **before** elapsed time is applied: the creature remains on the CT as hostile, loses its Summoned Creature timer, and loses its linked companion record. This also works if party rest visits the summon before the caster.
- Concentration remains linked to the caster. If concentration loss turns a creature hostile, its Summoned Creature effect is removed **without dismissing it**, and the GM takes over. Special delayed disappearance remains a GM ruling.
- Permanent creations, familiars, and steeds do not receive a temporary lifetime timer. A creature brought through Gate stays when the portal ends. Animate Dead/Create Undead control limits are distinct from creature lifetimes and remain manual. Druid Grove guardians receive the ordinary 24-hour grove duration; the GM handles permanent groves separately.
- When the campaign opens, existing managed summon sheets are locked, Spiritual Weapon regains a missing Incapacitated effect, and any existing linked duration is transferred to a Summoned Creature timer using its remaining rounds.

## D&D 5E (2014) spells

| Group | Profiles |
| --- | --- |
| Conjuration and calling | Conjure Animals, Conjure Celestial, Conjure Elemental, Conjure Fey, Conjure Minor Elementals, Conjure Woodland Beings, Gate, Infernal Calling, Planar Ally, Summon Greater Demon, Summon Lesser Demons |
| Scaling spirits | Spirit of Death, Summon Aberration, Summon Beast, Summon Celestial, Summon Construct, Summon Draconic Spirit, Summon Elemental, Summon Fey, Summon Fiend, Summon Shadowspawn, Summon Undead |
| Familiars and mounts | Find Familiar, Find Greater Steed, Find Steed, Flock of Familiars, Phantom Steed |
| Animation and creation | Animate Dead, Animate Objects, Create Homunculus, Create Magen, Create Undead, Danse Macabre, Druid Grove, Tiny Servant |
| Spell effect | Spiritual Weapon |

### Scope and manual rulings

- Polymorph-style transformations use their normal workflow.
- Animate Dead and Create Undead automate new creatures. Resolve renewal of control manually.
- Gate covers its named-creature use, and Druid Grove covers Grove Guardians.
- Awaken, Simulacrum, Finger of Death, and Negative Energy Flood do not have a Quick Summon flow.
- Concentration spells require the caster to be on the tracker. The GM handles targeting and map placement, material requirements, terrain, special command or control checks, and other case-specific rulings.

## D&D 5.5E (2024)

Quick Summon uses one package for both editions. Cast the spell or feature from the character sheet. Its edition comes from the action record or source. When neither is available, the campaign's **Game Version** is the default. Older supplements can still use their 5E (2014) profiles in a 5.5E (2024) campaign. For 5.5E (2024) creature choices, the list prefers the NPC record published in 2024 or 2025 when the same name is present in both editions. Load the relevant monster module for catalogue spells. Generated stat blocks use loaded artwork when a matching template is available. [Fantasy Grounds D&D Library](https://www.fantasygrounds.com/library/dnd5e/)

| 5.5E (2024) workflows | What Quick Summon handles |
| --- | --- |
| Summon Aberration, Beast, Celestial, Construct, Dragon, Elemental, Fey, Fiend, and Undead | Form selection, spell slot, attack bonus, save DC, scaled HP and AC, and concentration. Summon Dragon has separate breath damage and shared resistance choices. |
| Giant Insect, Summon Dinosaur, and Summon Plant | Choose a form and slot. The NPC's actions, movement, and stats follow that form. |
| Find Familiar, Find Steed, and Battle Familiar | CR 0 Beast catalogue and class-specific familiar choices, the three Otherworldly Steed types, and the three Battle Familiar forms. An existing familiar's temporary transformation for Battle Familiar is resolved at the table. |
| Animate Dead, Create Undead, Animate Objects, Planar Ally, Gate, and Phantom Steed | The matching edition's creature choices. Animate Objects uses the caster's modifier as the size budget and scales Slam damage with the slot. Gate covers its named-creature use. |
| Spiritual Weapon | The weapon token shares the caster's turn. The cast requires concentration and gains 1d8 per slot level above 2. |
| Homunculus Servant | The Eberron spell uses the chosen slot or its base level when cast as a ritual. The Tasha infusion keeps its own profile. |

- **PHB class options.** Wild Companion offers an available Wild Shape use or a spell slot. Its familiar disappears after the caster's long rest. Pact of the Chain expands the familiar list and Investment offers a fly or swim speed. Primal Companion uses Wisdom for AC and damage, with Land, Sea, and Sky forms. Faithful Steed, Fey Reinforcements, Dragon Companion, Phantasmal Creatures, and Create Thrall offer their available casting choices, including relevant resource, spell school, HP, and duration changes.
- **Arcana Unleashed.** Focused Conjuration protects against damage-triggered concentration checks. Durable Summons tracks the temporary HP and resistance. Splintered Summons creates two creatures at half HP with a shared concentration effect. Its spend-a-slot recharge can be tracked at the table. Necromancer gets Undead Familiar choices, the Undead Thralls cast options, and the HP adjustment for undead it creates while using the spellbook. Manage spellbook possession and situational attack riders at the table. Familiar Friend and Warlike Familiar offer free casts. Elemental Familiar and Otherworldly Familiar add resistance choices and related NPC actions or traits.
- **Eberron.** Steel Defender uses the revised Intelligence-based AC, hit points, rend and repair formulae, and shared turn. Eldritch Cannon uses the caster's selected targets for Protector in 5.5E (2024). Build, repair, revival, detonation, and cover rulings are handled at the table.
- **Ravenloft.** Beasts of Ill Omen offers the 3-point cast and short duration without concentration. Give the caster an Actions power named **Sorcery Points** or **Font of Magic** with a use count to track spending. The NPC describes the spell save rider for the table to apply.

In 5.5E (2024), **Conjure Animals, Conjure Celestial, Conjure Elemental, Conjure Fey, Conjure Minor Elementals, and Conjure Woodland Beings** use FG's normal casting workflow for magical effects. Simulacrum, Finger of Death, and Negative Energy Flood are outside Quick Summon's automation.

## Icons Preview

Chat shows 40 × 40 px icons. The chooser uses 96 × 96 px.

### Spells

| | | | | | |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="graphics/window_icons/animate_dead.png" alt="Animate Dead" width="64" /><br />Animate Dead | <img src="graphics/window_icons/animate_objects.png" alt="Animate Objects" width="64" /><br />Animate Objects | <img src="graphics/window_icons/conjure_animals.png" alt="Conjure Animals" width="64" /><br />Conjure Animals | <img src="graphics/window_icons/conjure_celestial.png" alt="Conjure Celestial" width="64" /><br />Conjure Celestial | <img src="graphics/window_icons/conjure_elemental.png" alt="Conjure Elemental" width="64" /><br />Conjure Elemental | <img src="graphics/window_icons/conjure_fey.png" alt="Conjure Fey" width="64" /><br />Conjure Fey |
| <img src="graphics/window_icons/conjure_minor_elementals.png" alt="Conjure Minor Elementals" width="64" /><br />Conjure Minor Elementals | <img src="graphics/window_icons/conjure_woodland_beings.png" alt="Conjure Woodland Beings" width="64" /><br />Conjure Woodland Beings | <img src="graphics/window_icons/create_homunculus.png" alt="Create Homunculus" width="64" /><br />Create Homunculus | <img src="graphics/window_icons/create_magen.png" alt="Create Magen" width="64" /><br />Create Magen | <img src="graphics/window_icons/create_undead.png" alt="Create Undead" width="64" /><br />Create Undead | <img src="graphics/window_icons/danse_macabre.png" alt="Danse Macabre" width="64" /><br />Danse Macabre |
| <img src="graphics/window_icons/druid_grove.png" alt="Druid Grove" width="64" /><br />Druid Grove | <img src="graphics/window_icons/find_familiar.png" alt="Find Familiar" width="64" /><br />Find Familiar | <img src="graphics/window_icons/find_greater_steed.png" alt="Find Greater Steed" width="64" /><br />Find Greater Steed | <img src="graphics/window_icons/find_steed.png" alt="Find Steed" width="64" /><br />Find Steed | <img src="graphics/window_icons/flock_of_familiars.png" alt="Flock of Familiars" width="64" /><br />Flock of Familiars | <img src="graphics/window_icons/gate.png" alt="Gate" width="64" /><br />Gate |
| <img src="graphics/window_icons/infernal_calling.png" alt="Infernal Calling" width="64" /><br />Infernal Calling | <img src="graphics/window_icons/phantom_steed.png" alt="Phantom Steed" width="64" /><br />Phantom Steed | <img src="graphics/window_icons/planar_ally.png" alt="Planar Ally" width="64" /><br />Planar Ally | <img src="graphics/window_icons/spirit_of_death.png" alt="Spirit of Death" width="64" /><br />Spirit of Death | <img src="graphics/window_icons/spiritual_weapon.png" alt="Spiritual Weapon" width="64" /><br />Spiritual Weapon | <img src="graphics/window_icons/summon_aberration.png" alt="Summon Aberration" width="64" /><br />Summon Aberration |
| <img src="graphics/window_icons/summon_beast.png" alt="Summon Beast" width="64" /><br />Summon Beast | <img src="graphics/window_icons/summon_celestial.png" alt="Summon Celestial" width="64" /><br />Summon Celestial | <img src="graphics/window_icons/summon_construct.png" alt="Summon Construct" width="64" /><br />Summon Construct | <img src="graphics/window_icons/summon_draconic_spirit.png" alt="Summon Draconic Spirit" width="64" /><br />Summon Draconic Spirit | <img src="graphics/window_icons/summon_elemental.png" alt="Summon Elemental" width="64" /><br />Summon Elemental | <img src="graphics/window_icons/summon_fey.png" alt="Summon Fey" width="64" /><br />Summon Fey |
| <img src="graphics/window_icons/summon_fiend.png" alt="Summon Fiend" width="64" /><br />Summon Fiend | <img src="graphics/window_icons/summon_greater_demon.png" alt="Summon Greater Demon" width="64" /><br />Summon Greater Demon | <img src="graphics/window_icons/summon_lesser_demons.png" alt="Summon Lesser Demons" width="64" /><br />Summon Lesser Demons | <img src="graphics/window_icons/summon_shadowspawn.png" alt="Summon Shadowspawn" width="64" /><br />Summon Shadowspawn | <img src="graphics/window_icons/summon_undead.png" alt="Summon Undead" width="64" /><br />Summon Undead | <img src="graphics/window_icons/tiny_servant.png" alt="Tiny Servant" width="64" /><br />Tiny Servant |

### Class Features

| | | | | | |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="graphics/window_icons/animating_performance.png" alt="Animating Performance" width="64" /><br />Animating Performance | <img src="graphics/window_icons/steel_defender.png" alt="Steel Defender" width="64" /><br />Steel Defender | <img src="graphics/window_icons/ranger_s_companion.png" alt="Ranger’s Companion" width="64" /><br />Ranger’s Companion | <img src="graphics/window_icons/primal_companion.png" alt="Primal Companion" width="64" /><br />Primal Companion | <img src="graphics/window_icons/drake_companion.png" alt="Drake Companion" width="64" /><br />Drake Companion | <img src="graphics/window_icons/summon_wildfire_spirit.png" alt="Summon Wildfire Spirit" width="64" /><br />Summon Wildfire Spirit |
| <img src="graphics/window_icons/homunculus_servant.png" alt="Homunculus Servant" width="64" /><br />Homunculus Servant | <img src="graphics/window_icons/eldritch_cannon.png" alt="Eldritch Cannon" width="64" /><br />Eldritch Cannon | <img src="graphics/window_icons/manifest_echo.png" alt="Manifest Echo" width="64" /><br />Manifest Echo | <img src="graphics/window_icons/tentacle_of_the_deeps.png" alt="Tentacle of the Deeps" width="64" /><br />Tentacle of the Deeps | <img src="graphics/window_icons/spirit_totem.png" alt="Spirit Totem" width="64" /><br />Spirit Totem | <img src="graphics/window_icons/pact_of_the_chain.png" alt="Pact of the Chain" width="64" /><br />Pact of the Chain |
| <img src="graphics/window_icons/wild_companion.png" alt="Wild Companion" width="64" /><br />Wild Companion | <img src="graphics/window_icons/faithful_summons.png" alt="Faithful Summons" width="64" /><br />Faithful Summons | <img src="graphics/window_icons/undying_servitude.png" alt="Undying Servitude" width="64" /><br />Undying Servitude | <img src="graphics/window_icons/minions_of_chaos.png" alt="Minions of Chaos" width="64" /><br />Minions of Chaos |  |  |

### NPCs

These are the default map tokens included with Quick Summon. The [override table](#optional-map-token-overrides) lists their exact filenames.

| Spiritual Weapon | Steel Defender | Eldritch Cannon | Tentacle of the Deeps | Wildfire Spirit |
| :---: | :---: | :---: | :---: | :---: |
| <img src="art/spiritual_weapon.png" alt="Spiritual Weapon" width="88" /> | <img src="art/steel_defender.png" alt="Steel Defender" width="88" /> | <img src="art/eldritch_cannon.png" alt="Eldritch Cannon" width="88" /> | <img src="art/tentacle_of_the_deeps.png" alt="Tentacle of the Deeps" width="88" /> | <img src="art/wildfire_spirit.png" alt="Wildfire Spirit" width="88" /> |

**Drake Companion**

| Acid | Cold | Fire | Lightning | Poison |
| :---: | :---: | :---: | :---: | :---: |
| <img src="art/drake_acid.png" alt="Acid" width="88" /> | <img src="art/drake_cold.png" alt="Cold" width="88" /> | <img src="art/drake_fire.png" alt="Fire" width="88" /> | <img src="art/drake_lightning.png" alt="Lightning" width="88" /> | <img src="art/drake_poison.png" alt="Poison" width="88" /> |

## Build and contribute

Run `python build_release.py` from the repository root. The `release/` directory receives the installation ZIP, the extension, the token module, and their SHA-256 checksums. The build uses Python’s standard library.

To contribute, fork the repository, make your changes in the fork, and open a pull request against `main`. The maintainer publishes releases.

## License

[MIT](LICENSE). Fantasy Grounds, D&D, and third-party modules are separate products.
