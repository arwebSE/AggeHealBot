# Changelog

## 2.2.2 — 2026-12-27

- Batch aura events and refresh only frames representing the affected units.
- Add custom frame visibility rules for solo play, parties, raids, instances, and combat.

## 2.2.1 — 2026-12-27

- Batch repeated HoT updates on custom frames and skip macro attribute checks for bindings that never used a macro.

## 2.2.0 — 2026-12-19

- Show up to three of your own active healing-over-time effects on custom frames. Toggle **Show my HoTs** in Edit Layout.
- Bind saved WoW macros from **Home → Actions** to mouse buttons, wheel directions, or Hovercast keys.
- Fix item bindings on mouse buttons other than plain left-click.
- Fix combat cure alerts so they recognize ranked spells, keyboard and wheel shortcuts, and alternate cures already bound for the same debuff type.

## 2.1.0 — 2026-12-09

- Bind scroll wheel up and down over unit frames, including modifiers, independently of keyboard Hovercast.
- Watch Demon Armor, Demon Skin, and Shadow Ward on your own Warlock by default. Bind Unending Breath for friendly targets.
- Bind consumables discovered in your bags under Home → Items, including scrolls, bandages, elixirs, and food. Toggle bag buff suggestions in Advanced.
- Optionally watch equipped Jumper Cables as an out-of-combat resurrection fallback in Watchers.
- Enable Well Fed and choose preferred food in Watchers. The watcher detects food from bag tooltips. Reorder cures, buffs, and Well Fed with the priority arrows. When Well Fed is next, left-click your own frame outside combat to eat.
- Organize buff recipients by player, assigned role, class, play style, or power type. Skip specific roles per buff, such as tanks for Thorns.
- Align the Home binding columns, improve the Watchers layout, and style wheel shortcuts like the other mouse inputs.

## 2.0.0 — 2026-12-01

- Add **Custom frames** as an alternative to Blizzard frames under **Home → Mode**. Custom frames cover players, groups, pets, Target, ToT, Focus, and ToF and use your existing bindings and watchers.
- Add **Edit custom layout** for dragging, snapping, scaling, and hiding frame groups. Sample data fills empty slots. Party and raid layouts have separate scale, portrait, and spec-icon settings. Choose a health text format and toggle character surnames, pets, or the handle label.
- Add a player tooltip in Blizzard's HUD tooltip area with talent icons, guild chat colors, faction crests, PvP status, and an AggeHealBot user badge for detected group members. **Replace tooltip** and **Target on cast** are in Advanced.
- Improve the fit of the player and target buff glows around the level badges.
- Restore the **Paladin** tab for setting blessings by class.
- Add a brief **What’s New** notification and a permanent settings tab to revisit release highlights.
- Make **Cure pets** opt-in by default. Existing choices are preserved.

## 1.2.4 — 2026-11-29

- Fix a private aura setup error on Blizzard compact party and raid frames, including pet frames. AggeHealBot now tracks combat resurrection alerts on its own frame.

## 1.2.3 — 2026-11-27

- Add **Stop wanding first** in Advanced, off by default. Start with the **Start wanding** binding or use **Copy wand macro** to set up `/click AggeHealBotWandStart` on your action bar. The next AggeHealBot spell click stops Shoot between bolts. Press again to cast when ready.
- Make **Choose blessings by class** easier to find in the Paladin Watchers panel.

## 1.2.2 — 2026-11-26

- Add an opt-in Buff pets setting in Watchers. Thorns is the only buff currently watched on friendly pets.

## 1.2.1 — 2026-11-26

- Choose who each buff watches. Use Everyone, Only me, a saved player checklist, a class, an assigned role, or a resource group. Casters and Melee each offer an Include Druids option.
- Move Paladin blessings into Watchers and preserve existing defaults and saved choices.
- Add Use buff bindings in Watchers. When enabled, reminders stay visible with modifiers held and show existing buff shortcuts. Unbound buffs still use the automatic left-click fallback.
- Clean up Home and add an Add button dropdown for mouse buttons 6–12. Identify buttons still supports extra buttons reported by the client.
- Add Reset everything in Advanced to restore fresh defaults for the current character, including bindings, watcher rules, and minimap icon position.

## 1.2.0 — 2026-11-21

- Watch Inner Fire by default for priests, only on frames representing the priest. Keep its enable/priority controls in Watchers and label it Self only.
- Add optional keyboard hovercasting in Home, default off, with an independent keyboard binding editor and the existing spell/rank picker. Show keyboard binding controls only while Hovercast is enabled; preserve saved keys when disabled.
- Activate temporary shortcuts only over supported frames and resource bars; restore normal keys on leave/hide, use secure handlers in combat, and defer configuration edits until combat ends.

## 1.1.9 — 2026-11-19

- Fix forbidden-nameplate discovery, X-Perl pet unit/suffix inheritance and combat-safe mouse-button identification.
- Limit pet watchers to cures, enabled by default; never suggest buffs or resurrection on pets.
- Support client-reported mouse buttons 6–31 with the same spells, ranks, modifiers, targeting and secure menus as buttons 1–5. Only create extra binding slots for detected or saved buttons.
- Add Identify buttons to Home. Press a button over the mouse diagram to select and highlight it; detected extra buttons appear in a paged numbered strip with their binding icons. Identify keyboard-mapped side-button input without changing keyboard bindings or casting spells.
- Keep detected buttons per character, stop input capture when leaving Home or closing settings, and defer protected binding changes until after combat.

## 1.1.8 — 2026-11-18

- Add Show tooltip on Home (default on) and Replace Blizzard tooltip in Advanced (default off). Keep the normal tooltip when addon tooltips are disabled, suppress only matching unit/resource tooltips in replacement mode, and apply presentation changes immediately in combat.
- Support stock pet, normal party-pet and compact pet frames, plus X-Perl pet frames. Trace normal pet glows against their native circular portrait/bar artwork and keep compact pet glows aligned to their rectangular frames.
- Add Watch pets in Watchers, default off, to opt pets into buff/cure watching while leaving ordinary NPCs excluded. Pet healing bindings work without this setting; normal and combat resurrection remain player-only.

## 1.1.7 — 2026-11-18

- Detect Forever X-Perl's frame registry and support its player, party, raid, target, focus and target-of-target frames with shared click bindings, hover tooltips and player-only buff/cure/resurrection watchers. Keep X-Perl integration in XPerl.lua, use inherited secure units for header reassignment and retain native enemy interactions. Existing Advanced frame toggles apply.

## 1.1.6

- Bundle the approved front-facing ruby-crystal healing cross and large native cursor, matching the CurseForge project logo and shared satin-gold family frame.
- Update the in-game addon-list, settings and minimap icon texture. No healing or binding behavior changes.

## 1.1.5 — 2026-11-16

- Refine the family icon into an emerald-lit healing hand with stronger classic fantasy character and a clear healing focal point. No healing or binding behavior changes.

## 1.1.4 — 2026-11-16

- Keep resolved spell IDs on default bindings so unlearned spells show their real, dimmed icons in the mouse diagram instead of question marks. Retain the valid fallback spell identity when a preset has multiple candidates.

## 1.1.3 — 2026-11-16

- Replace the icon with a clear healing cross and mouse pointer, using the shared Agge addon satin-gold frame. No healing or binding behavior changes.

## 1.1.2 — 2026-11-16

- Replace the custom minimap button with LibDBIcon and a LibDataBroker launcher. Bundle required libraries, keep the addon icon and visibility setting, migrate the saved drag position and register the button for minimap collectors.

## 1.1.1 — 2026-11-15

- Add separate learned-rank dropdowns for regular and combat resurrection. Default each to Auto (highest learned), save exact ranks per character, reset them with watcher settings and defer protected changes until after combat.
- Grey out and disable cure spell checkboxes and priority arrows while Cure watcher is off, preserving saved choices.
- Tighten Watchers by positioning resurrection below the longer spell list and keeping its help and reset controls near the footer. Align Advanced into two columns with consistent section gaps and add a scoped Reset advanced settings button. Use Reset consistently on watcher, binding and blessing buttons.
- Give Target of target an independent default-on checkbox in Advanced, preserving an existing shared target opt-out when upgrading. Move Cure in combat beside Cures in Watchers.
- Add Resurrection watcher controls to Watchers, including a default-on master toggle, default-off combat resurrection, spell details and reagent notes. Keep resurrection first and restore these options with watcher defaults.
- Anchor Home, Watchers, Paladin and Advanced reset buttons to the bottom beside Done, with status text above the footer.
- Hide Paladin on other classes and close the tab gap. Add a default-off Show Paladin tab (debug) option in Advanced for viewing and editing those settings without enabling paladin watching on another class.

## 1.1.0 — 2026-11-15

- Let standalone settings come to the front when opened or clicked, so focus can switch naturally between AggeHealBot and AggeMinimap without interleaving their controls.
- Add Advanced for player/target/focus frame support, Override rightclick and independent party/raid control hiding. Both hide settings default on; preserve saved raid preferences.
- Hide watcher entries whose spell IDs cannot be resolved by the client instead of showing raw IDs and question marks. Keep valid unlearned spells configurable and retry missing spell data on later refreshes.
- Add Show all ranks to bind specific learned spell ranks, alongside the highest-rank Auto entry. Keep fixed ranks saved when the picker is hidden or newer ranks are trained.
- Add an optional draggable minimap button using AggeHealBot's spellbook icon. On by default; toggle it on Home.
- Add Target on cast on Home, off by default, to select the friendly unit receiving a click-cast. Include buff, cure and resurrection casts and defer protected changes until after combat.

## 1.0.11 — 2026-11-15

- Add default-on focus-frame support with its own Home toggle: shared click bindings, explicit focus targeting, hover details, secure unit menus and player-only buff/cure/resurrection watchers. Preserve hostile focus interactions, defer protected setting changes until after combat and fit the mirrored glow to the focus portrait and bars.

## 1.0.10 — 2026-11-14

- Add Home, Watchers and Paladin tabs using the talent window's native artwork. Keep tab sizing and fonts consistent, show a checkmark on the selected tab, and lock Paladin for other classes.
- Combine buffs and cures in Watchers. Enable or disable individual watched spells, reorder them, and choose Cures first (default) or Buffs first. Save choices per character and offer a restore-defaults button. Existing defaults are unchanged; resurrection remains first.
- Support friendly target-of-target frames with hover tooltips, healing bindings, targeting, secure unit menus and player-only watchers. The Target frame toggle controls both target frames.
- Show class-colored names, a white separator dot and a gold level with a smaller Lv label. Put a known spec beside the slightly larger class name, with a clean class-only row when the spec is unknown.
- Read Forever's native talent-group data, request inspection for eligible players with throttling, and cache confirmed specs by player GUID for one hour across reloads. Show cached specs during combat without talent queries or inspection requests.
- Bring the binding tooltip closer to visible frame edges and keep Blizzard's native unit tooltip in its separate default position. Shorten availability hints to Not enough mana and Too far.
- Replace blocky party/raid glow corners with softly rounded matching masks. Fit target-of-target glow to its actual Blizzard border artwork.
- Allow X, Done and the settings toggle to close the editor during combat. Keep raid controls hidden through stock combat refreshes and restore their parent safely when the setting is disabled.
- Fix secret-value errors in tooltip text layout and unit identity, existence, connection and range checks. Use native anchors instead of arithmetic on restricted measurements and defer protected binding edits until combat ends.

## 1.0.9 — 2026-11-14

- Explain unavailable spells with Mounted, Dead, Ghost or In a vehicle when the player's state is safely readable. Keep the generic fallback for unknown causes and retain range, resource and cooldown hints.

## 1.0.8 — 2026-11-13

- Correct the secure menu delegate's button/modifier wildcard so every Unit menu binding executes its native action.
- Target party and raid members using their frame's unit token instead of mouseover so targeting is independent of healing range.
- Open unit menus through Blizzard's secure menu action instead of addon Lua callbacks or ExecuteAttribute wrappers, preventing taint from reaching protected menu options such as PvP and interaction-distance checks. Keep side-button toggling and tooltip suppression.

## 1.0.7 — 2026-11-12

- Rename Right-click menu to Override rightclick and invert its checkbox: checked uses the assigned binding, unchecked opens the native player/target unit menu. Preserve existing saved behavior and defaults.

## 1.0.6 — 2026-11-11

- Add smooth mouse texture scaling, a wheel-sized red highlight and a compact editor layout with clean spell icons around the mouse.
- Tighten mouse-editor spacing and add clickable spell/action icon callouts on both sides. Keep the selected icon and full spell name centered below the mouse.
- Default Shift + right-click to the unit context menu and Shift + middle-click to AggeHealBot settings; custom bindings still override both.
- Replace the binding list with Blizzard's classic tutorial mouse sprites and 0.8-second fading click animation, including a red wheel state. Draw numbered side buttons on the shell and show the selected spell icon/name below the graphic, preserving all modifier bindings and spell-picker behavior.
- Remove the priest right-click Lesser Heal fallback so low-level default left and right bindings do not duplicate the same heal. Right-click activates when Heal or Greater Heal is learned.
- List every learned spell before unlearned spells, preserving category priority within each group. All also places available actions before unlearned spells.
- Include Target, Assist, menus and Disabled in All alongside every spell, while respecting Show unlearned.
- Remove the Other category tab; its spells remain available under All. Widen the remaining tab labels.
- Default Shift + Button 4 to Assist and leave Shift + Button 5 unassigned, removing the redundant side-button Target shortcut.
- Resolve alternative preset spell IDs before labeling an unlearned binding; show Disabled when no spell identity exists instead of the generic Spell placeholder.
- Default the spell picker to Suggested (heals, buffs and utility), and move All to the rightmost category tab.
- Add an optional Show unlearned checkbox to the spell picker, off by default. Unlearned support spells are dimmed with hover explanations and can be bound in advance; saved bindings activate when the spell is learned.
- Replace cycling blessing buttons with native dropdowns, padded class-colored names and class icons. Separate footer controls and let Paladin blessings toggle back to the binding picker.
- Execute Target unit bindings through explicit secure targeting macros so Blizzard's click-binding interaction filter cannot discard Shift + left-click, including on the player frame.
- Add paladin blessing watching with class-specific suggestions and editable Auto, Might, Wisdom, Kings or Off rules. Druids default to Wisdom regardless of form; users can choose another blessing for their class. Greater blessings satisfy equal or weaker single-target ranks without automatically casting reagent-consuming group buffs.
- Prefer the assigned heal over missing buffs below 90% health when health data is readable, preserving cure and resurrection priority.
- Show out-of-combat range, mana/power, cooldown and availability hints. Dim unavailable watcher icons and pause their glow without changing protected combat casts.
- Keep Blizzard's global Auto Self Cast preference unchanged; frame clicks retain explicit targeting and cursor cleanup.
- Default Shift + left-click to target on supported frames. Modifier shortcuts are ordinary editable bindings, and modifier hover shows the saved assignments.
- Use AggeHealBot's spellbook-and-cursor artwork in the addon list instead of the default healing spell icon.

## 1.0.5 — 2026-11-11

- Offer watched buff upgrades when the target has a weaker known rank; suppress equal or stronger ranks, including equivalent group buffs. Leave unknown matching ranks alone and retain stronger-conflict rejection handling.
- Recognize Forever's Penance, Light's Vigil, and additional Wild Growth, Prayer of Mending and Riptide ranks as healing spells.
- Prefer current Forever Prayer of Mending, Holy Shock and Riptide IDs in class binding presets, retaining older fallback IDs.
- Recognize every current single-target resurrection and Rebirth rank explicitly, including when an older base-ID lookup is unavailable.
- Fix priest cure watching incorrectly offering Dispel Magic for diseases; use Cure Disease or Abolish Disease instead.
- Categorize greater paladin blessings as buffs and document the current automatic buff-watch coverage.

## 1.0.4 — 2026-11-11

- Add an optional Right-click menu override for player and target frames, off by default. Party and raid frames use their assigned right-click bindings. Modifier-click bindings are independent.
- Recognize Forever's ranked Revive spell IDs in Utility and resurrection watching.
- Disable and dim Cure in combat when Cure watcher is off, preserving its saved preference.
- Hide the custom tooltip while unit menus are open and show it when hovering health or mana bars as well as the rest of a supported unit frame.
- Add a Reset settings button that restores toggle defaults while preserving spell bindings.
- Shorten setting labels and explain each toggle in a hover tooltip, available over both the checkbox and its label.
- Arrange setting toggles in two columns and restore the compact editor height.
- Limit automatic buff, cure and resurrection watches to players while retaining normal click bindings on friendly NPCs.
- Add a default-on combat cure-alert toggle beside Cure watcher. Alerts use readable debuff data and show the assigned cure binding without changing protected combat bindings.
- Enable Player frame and Hide raid controls by default, including when resetting settings.
- Prioritize learned reagent-free resurrection spells on dead friendly players outside combat, with a pale blue resurrection glow and spell icon.
- Add optional combat resurrection priority and a secure dead-unit watcher, disabled by default. Enabling it permits reagent-consuming combat resurrection spells.
- Prioritize learned cures for removable debuffs outside combat, with a red cure glow, spell icon and debuff tooltip. Cure watching is enabled by default and can be disabled.
- Show Blizzard's original unit tooltip while hovering your own portrait, alongside the persistent AggeHealBot binding or Shift shortcut tooltip.

## 1.0.3 — 2026-11-10

- Add a target click-healing and buff-watch toggle, enabled by default for new and existing characters.
- Turning target support off hides the click surface and buff indicator and restores normal target interaction. Changes made in combat apply after combat ends.
- Use Blizzard's default position for the original target tooltip so it does not overlap the frame-relative AggeHealBot tooltip.

## 1.0.2 — 2026-11-10

- Support click healing and buff watching on the stock friendly target frame, including a mirrored portrait/level outline, external buff icon and Shift + left-click settings shortcut.
- Keep enemy target interactions untouched through a secure friendly-only click surface, including target changes during combat.
- Check aura secrecy before scanning and safely handle aura API calls that are denied while addon code is tainted.
- Discard incomplete or restricted aura scans, clear buff prompts and retain the normal healing binding until auras are readable again.
- Detect aura-secrecy changes outside combat so buff reminders recover without requiring a reload or another aura event.
- Preserve Blizzard's original teammate tooltip while keeping the persistent AggeHealBot binding tooltip beside the hovered unit frame.
- Make the hovered player's name the large tooltip heading and place a smaller AggeHealBot label at the top right.

## 1.0.1 — 2026-11-09

- Remove the mage utility preset and Arcane Intellect buff reminders; advertised presets now focus on druid, priest, paladin and shaman healers.
- Fix repeated secret-number errors in the player-frame buff glow by using native anchors instead of calculating with restricted screen coordinates.
- Preserve the last valid glow layout if portrait dimensions become restricted.
- Position the player-frame buff icon just outside the visible panel's top-right corner instead of the stock frame's padded bounds.
- Add a Shift + left-click menu shortcut on the player portrait when portrait support is enabled, with a tooltip hint while holding Shift.
- Keep portrait, party and raid binding information and the portrait Shift shortcut hint in an addon-owned tooltip so Blizzard's unit-tooltip refreshes cannot overwrite or fade them.

## 1.0.0 — 2026-11-09

- Show the next-buff icon and colored animated outline on the player portrait when portrait click-healing is enabled.
- Shape the player-frame glow around the circular portrait, level badge and rounded name/health/mana panel.
- Use a soft, blurred buff glow with a synchronized pulse across the player-frame outline.
- Register Forever's pooled standard party frames so buff reminders work with the regular party layout as well as raid-style frames.

## 0.4.5 — 2026-11-08

- Move the next-buff icon outside each unit frame's top-right corner, leaving Blizzard's own buff icons unobstructed.

## 0.4.4 — 2026-11-08

- Add the full binding editor to Options → AddOns → AggeHealBot, reusing the same controls as `/ahb` and fitting them to the native Options area.
- Include the installed version in the login message and `/ahb status`, read from addon metadata.
- Add a built-in healing icon to the game's addon list.

## 0.4.3 — 2026-11-08

- Recognize higher-rank buffs by their canonical spell name when the aura's displayed name differs.
- Stop offering an out-of-combat buff after WoW reports that a more powerful conflicting effect is active, including differently named spells.
- Remove the rejected buff's icon, glow and left-click priority for the affected player; proceed to the next buff or the assigned heal.
- Reconsider rejected buffs when an observed aura disappears/is replaced or the spellbook changes, without treating added buffs as a reason to retry.
- Associate rejection feedback with a recent plain-left-click buff attempt and the target's GUID, ignoring stale and unrelated errors.

## 0.4.2 — 2026-11-08

Initial public release for WoW: Forever 1.60.1.

- Click healing on Blizzard party and raid frames, with class presets and per-character rebinding.
- Mouse buttons 1–5 and Shift, Ctrl and Alt modifier combinations.
- Out-of-combat missing-buff priority enabled by default, with buff icons and animated colored frame outlines.
- A single-window binding editor with spell icons, search and Heals, Buffs, Utility, Other and Actions filters.
- Passive spells excluded from the spell picker; resurrection spells and dispels listed ahead of other abilities.
- Blizzard-style controls with animated gold selection outlines and colored category labels.
- Optional player portrait support and hiding of Blizzard's raid-control panel, both off by default.
- Menu bindings that toggle once on mouse press.
- Explicit mouseover casting, out-of-combat range guards and targeting-cursor cleanup.

AggeHealBot disables the game's Auto Self Cast setting to prevent failed targeted spells from falling back to the player. This affects action-bar spells too.
