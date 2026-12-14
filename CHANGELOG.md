# Changelog

## [0.2.2] - 2026-12-13

- Include all ten default map tokens in the Quick Summon Tokens module. The extension and token module are packaged for distribution together.
- Prefer a matching PNG in `tokens/QuickSummon/` and use the bundled token when there is no valid override. Both READMEs list the exact override filenames.
- Install from GitHub by extracting `QuickSummon.zip` into the Fantasy Grounds data folder. The ZIP includes the extension and token module in their respective folders.

## [0.2.1] - 2026-12-13

- Package the MIT license as `LICENSE.txt` so Fantasy Grounds Forge and GitHub can distribute the same extension file.
- Keep the ten map-token PNGs as separate release downloads. After a Forge install, copy them into `tokens/QuickSummon/` in the Fantasy Grounds data folder to use the custom map art.
- Summoning rules, class features, and options are unchanged from v0.2.0.

## [0.2.0] - 2026-12-13

- Added edition-aware spell and class feature selection for D&D 5E (2014) and D&D 5.5E (2024) in the same package.
- Added 5.5E (2024) summon, familiar, mount, undead, and object profiles, including Giant Insect, along with the edition’s Spiritual Weapon concentration and upcast rules.
- Added support for Arcana Unleashed summon spells and relevant Wizard and familiar cast choices, Eberron's Homunculus Servant and revised artificer companions, and Ravenloft's Beasts of Ill Omen.
- Added regression checks for mixed-edition records, generated creature forms, and class resource use.

## [0.1.30] - 2026-12-12

- Moved the Confirm Unsummon buttons inward and increased the gap between them.

## [0.1.29] - 2026-12-12

- Added separate Short Rest Duration and Long Rest Duration settings for summon timers and their linked concentration. Either rest type can skip summon duration handling.
- Fixed blank caster artwork in Confirm Unsummon when the character has a valid portrait asset or map token.
- Refined the README’s first three workflow images and removed cursor overlays from the screenshots.

## [0.1.28] - 2026-12-12

- Added a casting override to choose the spell level, including upcasts, without expending a spell slot.
- Changed Wildfire Spirit’s first-placement damage to a targeted Summoning Burst NPC action.
- Removed the Limited Wish and Arcane Abeyance flows.
- Reworked both READMEs with a visual overview, a player-to-GM example, the unsummon confirmation, and individual artwork galleries. Removed unused source artwork and the combined icon preview.

## [0.1.27] - 2026-12-12

- Added separate 5E (2014) Beast Master actions for the PHB Ranger's Companion and Tasha's Primal Companion.
- Added Drake Companion with Draconic Essence selection, scaling, and five matching token colors.
- Added the Wildfire Spirit and Homunculus Servant template workflows. Wildfire resolves its one-time, caster-excluding burst when placed on the map.
- Added a Show Templates checkbox to NPC selection. Named templates are hidden by default.
- Added 19 class action icons to chat and the selection window.
- Consolidated extension compatibility and documented chat commands, official Fantasy Grounds sources, and the bundled NPC artwork.

## [0.1.26] - 2026-12-11

- Added 5E (2014) Shepherd summons and Guardian Spirit tracking, familiar variants, slot-free summon features, pact-only Minions of Chaos, and Arcane Abeyance beads for supported summon spells.
- Added Eldritch Cannon, Manifest Echo, Tentacle of the Deeps, and Spirit Totem map records and Actions controls. Added original Cannon and Tentacle token artwork.

- Redesigned the GM unsummon warning with creature and caster artwork, group navigation, and concentration rollback with conflict confirmation.
- Added spell-row controls for ending concentration and dismissing eligible summons.
- Added 5E (2014) Focused Conjuration, Durable Summons and Undead Thralls.
- Added Animating Performance and Steel Defender, including an original fallback Steel Defender token.
- Assign player-owned summons through Fantasy Grounds' creature ownership API.

## [0.1.24] - 2026-11-23

- Preserve summon concentration links across [Polymorphism](https://forge.fantasygrounds.com/shop/items/156/view) CT swaps and recognize the original caster in Wild Shape.
- Identify failed concentration saves, replacement spells, fatal or dropping damage, duration expiry, and unclassified removals in the optional GM confirmation.
- Add the host-only `/undounsummon` command for the last Quick Summon removal group, with session-only snapshots.
- Include [5e Undo Last Damage/Heal](https://forge.fantasygrounds.com/shop/items/719/view) compatibility for damage undo on the current Wild Shape form.

Live check on FG 5.1.16 found two remaining issues in v0.1.24: AFTERTURN disappeared on Wild Shape activation, and 5e Undo reported completion while the form retained its wounds.

## [0.1.23] - 2026-11-18

- Filter Conjure Elemental GM candidates by the caster’s selected element, retaining type, CR/upcast, swarm and template restrictions. Support explicit element tags, element names, and known 5E (2014) elemental families; omit unclassified records.
- Display the chosen element in the GM selection message and empty-list notice. Leave other elemental spells unchanged.
- Fix caster rests dismissing Conjure Elemental/Conjure Fey before control can break. Short and long rests now make these creatures hostile, remove their lifetime timer, and preserve the CT entry, including summon-first party-rest order and player-initiated rests.

## [0.1.22] - 2026-11-18

- Capture duration initiative from the active Combat Tracker actor when a cast starts, preserving it through chooser steps and reaction casts.
- Set Summoned Creature Initiative Adjust to that snapshot; Spiritual Weapon uses a 0.1 offset for turn-end expiration. Align newly created caster concentration effects with the same cast-time initiative. Existing timers retain their prior initiative.
- Correct Spiritual Weapon slot 2/3 notices: both use the base 1d8; damage increases by another d8 at slots 4, 6, and 8. Keep notices short enough for the chooser.

## [0.1.21] - 2026-11-18

- Restore Spiritual Weapon’s Incapacitated effect while retaining NOREACTION.
- Lock summon NPC sheets before sharing, including Pets-linked records. Repair existing managed sheets on reload.
- Add a Summoned Creature duration effect to temporary summons; its expiration removes the CT entry and linked Pets record.
- Apply one-hour short rests and eight-hour long rests to summon timers, including player-initiated caster rests, without double-counting party rests.
- Remove the duration effect without dismissing a summon when concentration loss makes it hostile; retain manual handling for delayed disappearance.
- Preserve remaining rounds when migrating existing duration links. Keep permanent creatures and Gate arrivals outside lifetime expiration; give ordinary Druid Grove guardians a 24-hour timer.

## [0.1.20] - 2026-11-18

- Integrate newly created, auto-assigned friendly summons with the optional [Pets](https://forge.fantasygrounds.com/shop/items/1960/view) extension, using the caster’s cohort record as the Combat Tracker source.
- Remove that Pets record when the summon leaves the tracker; detach hostile summons from Pets while retaining GM control.
- Continue the normal summon and sheet-sharing workflow when Pets is absent.

## [0.1.19] - 2026-11-18

- Fix Auto Assign Summoned NPC granting access without opening the NPC sheet for the caster’s player. The live Combat Tracker sheet is now shared directly with that player using Fantasy Grounds’ standard window sharing.
- Keep manual assignment (Off), hostile summons, and GM-owned casters unchanged.

## [0.1.18] - 2026-11-17

First GitHub release.

- Includes 36 spell profiles for 5E (2014), GM and player selection, slot handling, concentration, and Combat Tracker integration.
- Includes spell-specific chat and chooser icons, the Quick Summon load announcement icon, and the optional Spiritual Weapon map token.
- Includes the full usage guide, Turkish guide, and illustrated spell icon catalogue.

[0.1.18]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.18

[0.1.19]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.19

[0.1.20]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.20

[0.1.21]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.21

[0.1.22]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.22

[0.1.23]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.23

[0.1.27]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.27
[0.1.26]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.26
[0.1.24]: https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.1.24
