# AggeHealBot

**[Download on CurseForge](https://www.curseforge.com/wow/addons/aggehealbot)** · [GitHub release](https://github.com/arwebSE/AggeHealBot/releases/latest)

Click-to-heal on Blizzard, custom AggeHealBot, and supported X-Perl frames in **WoW Forever**.

<img src="https://media.forgecdn.net/attachments/2170/4/chatgpt-image-nov-8-2026-11_53_36-pm-png.png" width="340" alt="AggeHealBot missing-buff reminder">

- Custom mouse bindings with Shift, Ctrl and Alt.
- Bind a uniquely named WoW macro under **Home → Actions**. Use `/macro` to create or edit it. Macros run as written, so use `/cast [@mouseover,help,nodead] Regrowth` to heal the hovered unit. Renaming a macro requires rebinding it.
- **Edit Layout → Show my HoTs** is on by default for custom frames. Up to three icons show your own active effects such as Rejuvenation, Regrowth and Renew while WoW permits reading them.
- Optional keyboard hovercasting, off by default.
- Healing presets for druid, priest, paladin and shaman.
- Missing-buff reminders outside combat.

Type **`/ahb`** or open **Options → AddOns → AggeHealBot** for settings.

To try wand interruption, enable **Stop wanding first** in **Advanced**. Use **Copy wand macro** and press **Ctrl+C**, then paste the text into a new macro in `/macro` and put it on your action bar. You can also assign **Start wanding** under **Actions** in AggeHealBot. After starting Shoot either way, your next AggeHealBot spell click stops the wand. Click again to cast when ready. If you stop Shoot another way during combat, the next spell click can still be used up clearing wand mode.

For **Forever 1.60.1**. Every cast requires a click.

**Auto Self Cast:** Your game-wide preference stays unchanged. Frame clicks use explicit unit targeting. If an older addon version turned Auto Self Cast off, you can re-enable it in WoW's settings.

[Report an issue](https://github.com/arwebSE/AggeHealBot/issues) · [AggeMinimap](https://www.curseforge.com/wow/addons/aggeminimap)

Enjoying AggeHealBot? Please consider supporting its development. Donations help fund updates and bug fixes. [Donate via PayPal](https://www.paypal.com/donate/?hosted_button_id=UBELHJ4FAKYZC)

<details>
<summary>Manual installation</summary>

Extract the addon ZIP into your Forever client's `Interface/AddOns` folder. The path should be `Interface/AddOns/AggeHealBot/AggeHealBot.toc`. Restart the game after first installation.

</details>

<details>
<summary>Full binding reference, buff behavior and development</summary>

## Druid defaults


| Click | Spell or action |
| --- | --- |
| Left | Regrowth |
| Right | Healing Touch |
| Middle | Rejuvenation |
| Ctrl + Left | Remove Curse |
| Ctrl + Right | Nature's Cure, or Abolish Poison / Cure Poison if learned |
| Ctrl + Middle | Nourish, or Swiftmend if learned |
| Button 4 | Unit menu |
| Button 5 | AggeHealBot settings |
| Shift + Left | Target |
| Shift + Right | Unit context menu |
| Shift + Middle | AggeHealBot settings |
| Shift + Button 4 | Assist |
| Shift + Button 5 | Unassigned |

Spells use the highest learned rank by default. Enable **Show all ranks** beside Show unlearned to choose a specific learned rank instead, or choose **Auto** to keep using the highest. Fixed-rank bindings stay saved when the list is hidden and do not upgrade when you train a newer rank. Automatic buff, cure and resurrection watchers keep using their own spell choices. Unlearned default bindings are marked and inactive. Any binding can be changed or restored in `/ahb`. Select a modifier tab, then click a mouse button or its icon beside the diagram to choose its binding. The five standard assigned icons remain visible around the mouse. Client-reported buttons 6–31 appear in an Extra buttons strip when detected or saved, with pages for larger button sets. The selected control pulses red, and its full spell icon/name appears centered below. Hover text follows the selected modifier.

The spell picker opens on **Suggested**, combining heals, buffs and utility. **All**, at the far right, includes all listed spells and actions. Actions also have their own tab. Unlearned spells are included when Show unlearned is enabled.

**Show unlearned**, at the top right of the spell picker, adds your class's unlearned healing and support spells. It is off by default. These entries are dimmed and explain their status on hover. You can bind them in advance; they remain inactive until learned and stay saved if you hide unlearned spells again. Offensive spells are not added to this optional catalogue.

**Identify buttons** on Home lets you press a physical mouse button over the diagram to see its number and select its binding. Standard buttons highlight on the mouse; extra buttons highlight in the numbered strip below it. Hold Shift, Ctrl or Alt while detecting to select that modifier combination, or choose a modifier tab afterward. Click Stop identifying before continuing normal editing. Detected buttons save per character. **Reset defaults** on Home clears their assignments and the detected button list. If a side button arrives as a keyboard key, the capture area reports it instead of treating it as a mouse click. Check the mapping in your mouse software; this feature does not create keyboard bindings. Identifying buttons never casts a spell, and protected binding changes made during combat wait until combat ends.

## Buff priority and settings

Missing-buff priority is **on by default**. It applies only outside combat and only when plain left click is assigned a spell. Every cast still requires a click.

Use the top **Home**, **Watchers** and **Advanced** tabs in `/ahb`. Home contains bindings and general settings. **Reset defaults** restores the Home options and bindings. **Reset everything** in Advanced restores all addon settings for the character. Advanced contains frame support, right-click behavior and separate party/raid control toggles. Its bottom-left Reset advanced settings button resets only those controls, preserving bindings, Home preferences and watcher settings. Watchers shows buffs and cures side by side: enable or disable individual spells, change their order with up/down arrows, and use the arrows in **Watcher priority** to reorder cures, buffs, and Well Fed when enabled. Choices save for the current character. **Reset watcher settings** restores the original lists and priorities. The default remains cures before buffs, using debuff order until cure priorities are customized. Resurrection stays first. Unlearned spells remain configurable and activate when trained. Paladins can configure blessings by class on the **Paladin** tab. Shaman has no automatic buff list; its buffs remain manually bindable.

- Druid: Mark of the Wild, then Thorns. Gift of the Wild satisfies Mark.
- Priest: Fortitude, Divine Spirit and Shadow Protection, when learned. Their group versions satisfy the corresponding buff.

Paladins use the **Paladin** tab in `/ahb`. Suggested defaults use Might for warriors and rogues, and Wisdom for everyone else, including druids regardless of form. Choose a different blessing for druids with their class override. Auto falls back to Kings if the suggested spell is unlearned and Kings is available. Each class has a dropdown for Auto, Might, Wisdom, Kings or Off, alongside its class icon and colored name. Use Home to return to bindings. Only one selected blessing is watched per class, and equivalent greater blessings satisfy the watch. The watcher casts single-target blessings rather than reagent-consuming group versions. Shaman buffs remain manually bindable without automatic watch rules. Cure and resurrection watching support all four healer classes.

Once the unit has its buffs, left click returns to its assigned spell. The buff icon and outline disappear when buffs are complete, combat begins, a modifier is held or buff priority is turned off. Unreachable buff targets are blocked instead of falling through to another spell.

Below **90% health**, your assigned heal takes priority over missing buffs. Buff watching resumes at 90% or higher. This uses readable health data outside combat; cure and resurrection priority are unchanged. Availability hints explain known range, mana/power, cooldown and unusable-spell conditions in the binding tooltip. Unavailable watcher spells keep a dim icon and stop glowing; the game still validates the cast. The global cooldown does not dim all spells.

The watcher compares your highest learned single-target buff rank with the active buff's spell ID. A weaker known rank gets an upgrade icon, glow and left-click action. An equal or stronger rank satisfies the watcher, including equivalent group buffs such as Gift of the Wild and the priest Prayers. Unknown ranks with a matching buff name are left alone rather than assumed weaker.

If the game rejects an offered buff because a stronger conflicting effect is active, AggeHealBot skips that buff for that player and removes its icon/glow. This also works for conflicts between differently named spells. The next missing buff, or the normal heal, takes over. Suppression is reconsidered when an observed aura disappears or is replaced, or when your spellbook changes. Additions and ordinary refreshes do not immediately reoffer a rejected buff. For conflicts not already recognized, the first click may still be rejected by the game; the addon does not have a general API for predicting every server-side stacking rule.

Target and target-of-target click healing, hover tooltips and player-only watching are **on by default**, with separate Target frame and Target of target toggles in `/ahb` → Advanced. Friendly units use your normal bindings. Enemy frames use stock interactions and support a specifically assigned **Start wanding** action on the target frame. Player names in the binding tooltip use their class color.

**Focus frame** is also on by default, with its own toggle on Advanced. Friendly focus units use the same editable bindings, unit menus and hover details, with casts explicitly directed to focus. Automatic buff, cure and resurrection watching remains players-only. Enemy focus interactions keep their stock behavior.

The tooltip puts class and known spec on one row. Hovering an eligible player can request inspection outside combat; the spec appears when the response arrives and is cached for one hour per player, including across reloads. Cached specs remain visible during combat without talent queries or inspection requests. Forever/classic talent data uses the tree with the most spent points when there is a clear leader. Generic class labels and unknown or tied results are not shown as specs.

**Override rightclick** is on by default. Your player and target frames use their assigned plain right-click bindings. Turn it off in `/ahb` to open the native unit menu instead. Party and raid frames always use their assigned bindings; modifier bindings are unchanged. Existing saved preferences are preserved.

By default, outside combat, plain left-click prioritizes a learned reagent-free resurrection on a dead friendly player, then a learned cure for a removable debuff, then missing buffs, then your assigned heal. The Watchers tab can put buffs before cures; resurrection stays first. Its default-on Resurrection watcher toggle can disable automatic resurrection watching without changing manual spell bindings. The adjacent Combat resurrection option requires Resurrection watcher. Each resurrection spell has its own rank dropdown: Auto uses the highest learned rank, while a selected learned rank stays fixed. Choices save per character and reset to Auto with Reset watcher settings. Rank changes made during combat apply afterward. Reset watcher settings is anchored at the bottom and restores these resurrection options too. Resurrection has a pale-blue glow, and cure watching has a red glow. Cure watching can be disabled in `/ahb`.

Buff watches apply to players by default. Enable **Buff pets** in Watchers to also watch Thorns on friendly pets. The pet option is independent of player recipient filters. Enable **Cure pets** in Watchers to watch removable debuffs on friendly pets. Stock pet, normal party-pet, compact pet and supported X-Perl pet frames accept your healing bindings and show hover tooltips regardless of this setting. Resurrection remains player-only; ordinary NPCs support manual click bindings without automatic watches.

**Combat resurrection** in Watchers is off by default. Enable it to allow learned combat resurrection spells, including those that consume reagents. Combat resurrection uses secure conditions for dead party/raid members. Automatic cure priority runs outside combat, when aura data is readable.

**Jumper Cables** is an optional Resurrection watcher setting. Outside combat, left-click a dead friendly player to use ready, equipped cables when a regular resurrection spell would not be offered on that frame. Both cable versions can also be bound directly under Home → Items.

**Combat cure alerts** in Watchers is on by default. When debuff data is readable, alerts show an assigned mouse, keyboard, or wheel shortcut for a spell that can remove the debuff. In combat, use that shortcut to cast the cure. Automatic left-click cure priority runs outside combat.

**Player frame**, **Hide party controls** and **Hide raid controls** are on by default under Advanced. The two control toggles independently hide Blizzard's shared side panel and tab depending on whether you are in a party or raid. Unit frames remain visible.

**X-Perl:** Automatically detects the Forever build's shared unit-frame registry. Player, party, raid, friendly target, focus and target-of-target frames use the same bindings, hover details and player-only buff/cure/resurrection watchers. Existing Advanced frame toggles apply. X-Perl keeps its own enemy-frame interactions. X-Perl pet frames also use your bindings and the Buff pets and Cure pets settings. Party-target and arena frames are excluded. The adapter stays inactive when X-Perl is absent.

**Replace tooltip** in Advanced is on by default. When you hover a supported frame showing a player, it shows AggeHealBot's tooltip in the HUD tooltip area. It displays click bindings, watcher hints, and available player details. Turn the setting off to see only Blizzard's tooltip. NPCs and pets use Blizzard's tooltip. Click bindings and watchers remain active.

In **Home → Mode**, choose **Blizzard frames** or **Custom frames**, then click **Save** to reload with the selected mode. Custom unit frames have shorter rows for pets, ToT, and ToF. Blizzard and X-Perl frames keep their normal behavior. Drag the dotted grip above the outline's top-left corner to move the live frames together outside combat. **Shift + Ctrl + left-click** on the grip opens the layout editor.

**Edit custom layout** in Advanced starts with **Sample data** on to fill empty slots with examples. Drag any frame to move its group, or use the dotted grip to move every group together. The party defaults to one column with you in the first slot. In party and raid layouts, Target and ToT start to the right of the grid with Focus and ToF below them. Click **Save** to keep your arrangement.

The **Scale** slider saves separate values for party and raid, from 75% to 140%. Party and solo default to 110%. Raids default to 85%. The **ToT** and **ToF** badges identify the targets of your target and focus.

Drag the Target or Focus stack on its own to adjust its placement beside the grid. Nearby groups snap to each other's edges. Dragging the grid carries its attached stacks along. Select a group and check **Hide group** to hide it in the current layout. Hidden groups remain selectable in the dropdown. **Show pets** and **Show last names** are off by default. **Show portraits** and **Show spec icons** default to on for party and off for raid, with separate saved choices. **Health text** defaults to current health. The layout editor also lets you hide the label beside the move handle.

The **What’s New** tab keeps the release highlights available after the login notification fades. Use **Replay notification** to show the notification again.

The **AggeHealBot user** label appears on your own tooltip and on group members who run a version that supports detection. Detection uses short, rate-limited messages over WoW's party, raid, or instance chat.

## Casting behavior

**Minimap icon** on Home adds our spellbook icon for quick access to settings. It uses bundled LibDBIcon and LibDataBroker so standard minimap collectors can recognize it; no separate library installation is needed. It is on by default. Click to open or close settings, and drag around the minimap to save its position.

**Target on cast** in Advanced is off by default. It targets the friendly unit you click when using a spell binding, including watcher casts. Known out-of-range casts blocked by the addon leave your target alone. A cast rejected by the game in combat can still select the unit. Changes made during combat apply after combat.

Clicks execute once on mouse-button press. Spells use an explicit mouseover target without a target/self fallback, followed by secure targeting-cursor cleanup. Known out-of-range heals are blocked before casting outside combat. In combat, the client validates the cast; addon aura and range decisions are not made in combat.

**Auto Self Cast:** AggeHealBot leaves this game-wide preference unchanged. Frame clicks explicitly target the hovered unit or friendly target and do not include a self-cast fallback. This does not change action-bar behavior. If a previous version disabled the setting, re-enable it in WoW's settings if desired.

**Shift + left-click** targets the unit and **Shift + right-click** opens the unit context menu, and **Shift + middle-click** opens AggeHealBot settings by default. These are ordinary bindings you can change in `/ahb`; existing saved overrides are preserved. Holding a modifier while hovering shows its current bindings.

Binding edits made during combat apply after combat ends. Existing Blizzard click-cast spell bindings can take precedence; remove overlapping bindings if a click casts a different spell. Avoid having another addon also manage clicks on these stock frames.

## Commands

| Command | Action |
| --- | --- |
| `/ahb` | Open the binding editor |
| `/ahb buffs on` | Enable missing-buff priority |
| `/ahb buffs off` | Disable missing-buff priority |
| `/ahb status` | Show version and registered frame count |

## Development

From the repository root, run `lua tests/runtime.lua` and `lua tests/indicators.lua` with Lua 5.1 or newer, or with Fengari. The scenarios cover binding and casting, watcher priority, tooltip replacement, settings, addon frame compatibility, custom layout editing, and glow behavior.

These tests use a mocked WoW runtime. Secure execution and appearance must also be checked in the actual client. The druid setup has received in-game testing; other class presets still need class-specific validation.


</details>


[MIT](LICENSE). Binding choices were inspired by HealBot Continued; the implementation is independent. Blizzard UI artwork is referenced from the game client and is not redistributed in this repository. This project is not affiliated with Blizzard Entertainment or HealBot Continued.

**Scroll wheel and keyboard bindings:** On Home, open **Scroll wheel**, click the input field, then scroll up or down to assign a spell, item, or action. Enable **Hovercast** to add keyboard shortcuts under **Keys & wheel**. You can use Shift, Ctrl, and Alt with either input. The shortcut overrides its usual action while hovering a supported frame. Moving away or hiding the frame restores the usual binding. Automatic watcher priority stays on plain left click. Configuration changes made in combat apply afterward.

**Warlock watches:** The default left click offers missing Demon Armor, Demon Skin before you learn Armor, and Shadow Ward on your own frame outside combat. With no watched buff to apply, it targets the unit. Bind **Unending Breath** directly for friendly targets.

**Consumables:** In **Home → Items**, select a mouse button or hover shortcut and click an item to bind it. The picker detects scrolls, bandages, food, drinks, and elixirs from their in-game categories, and supports Jumper Cables. Equip the cables before using the binding on a dead friendly player. The picker marks recognized buff scrolls and elixirs as **Suggested** when their buffs are missing. Turn off **Suggest bag buffs** in Advanced to hide those labels. In **Watchers**, enable **Well Fed watcher** and choose **Preferred food** from the foods whose tooltips describe a Well Fed buff. When food is next in the priority list and Well Fed is missing, left-click your own frame outside combat to eat. **Auto** uses the first qualifying food in bag order and takes over when you run out of your preferred food.

**Buff recipients:** In Watchers, choose who to watch for each buff. Pick **Everyone**, **Only me**, **Specific players…**, **By group role**, **By class**, **By play style**, or **By power type**. Group roles follow WoW’s party or raid assignments. The play style menu lists the classes that count as casters or melee, with options that include Druids. Mana, rage, and energy follow each player’s current power type. Under **Specific players…**, check the players you want and click **Save player list**. The list persists across groups. Self-only spells such as Inner Fire are restricted to you.

Under **Skip these group roles**, check any assigned roles you want to skip within that recipient selection. For example, set **Thorns** to **Everyone** and check **Tanks** to watch it on everyone except assigned tanks. The rule applies to missing-buff reminders and automatic left-click buff choice.

**Use buff bindings:** Enable this in Watchers to keep watcher icons and glows visible while holding Shift, Ctrl or Alt. It is off by default. When enabled, a missing buff with an existing binding shows that shortcut in the tooltip and leaves plain left click available for its assigned spell. Unbound buffs still use the automatic left-click priority.
