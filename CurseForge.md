# Giddy Up!

## Summary

Equip one or two riding trinkets and summon your mount with one button in WoW Forever. Press again to dismount and restore your regular trinkets.

## Description

Giddy Up! creates a character-specific WoW macro that swaps the top slot, bottom slot or both. Each selected slot has its own riding and regular trinket.

### Getting started

1. Click the carrot on your minimap or type `/giddyup` outside combat. Drag the button around the minimap to reposition it for your character.
2. Equip your usual trinkets while dismounted and choose **Top (13)**, **Bottom (14)** or **Both slots**. Giddy Up! fills the regular fields from the selected slots.
3. For each active row, click the riding field and Shift-click your riding trinket. Check the regular fields and choose your mount from **Collection**. You can also type or Shift-click to override a detected item.
4. Click **Save & update macro**. Open `/macro` and drag **Giddy Up!** from your character macros onto an action bar.
5. Press the button while standing still outdoors to mount. Press it again to dismount and restore your regular trinkets.

### When to use Shift

If you cancel a mount cast or get dismounted automatically, hold Shift and click the macro to restore your regular trinkets outside combat.

### Limitations

- Keep all configured trinkets available in your bags or equipped in the correct slots. Use four different names for dual swaps. The addon does not check whether bonuses stack.
- Equipment changes require you to be out of combat. The macro can still dismount you in combat.
- A collected mount may have riding, faction or location restrictions. The dropdown includes mounts even when you cannot currently summon them.
- You need one free character macro slot for first setup. Edit your settings through `/giddyup`. If you manually edit the macro, rename it before saving again.
- The generated macro must fit within 255 bytes. The default names are English. Use names from your own game client.

Created by **Predian**. [Source code and MIT license](https://github.com/Predian/GiddyUp) · [Report a bug](https://github.com/Predian/GiddyUp/issues)

## Changelog for 1.4.3

Added author credits, the source repository and the MIT license to the distribution.

## Changelog for 1.4.2

The action-bar tooltip now shows your selected mount. Save once after updating to refresh an existing macro. Long macros keep the mount tooltip even when using compact equipment commands.

## Changelog for 1.4.1

Saving now recognises existing Giddy Up! macros across line-ending changes and earlier addon versions. Updates keep the same action-bar button.

## Changelog for 1.4.0

Regular trinkets are detected when settings open, when you change slots and when you change equipped gear with the window open. Detection skips mounted characters, empty slots, Carrot on a Stick and configured riding items. Manual edits take priority until you reopen the window. Review and save to update your macro.

## Changelog for 1.3.0

Both slots can now swap together. Existing single-slot settings are preserved. Long macros use item IDs where possible and may omit the automatic tooltip.

## Changelog for 1.2.2

The settings window and AddOns list now feature a gold-framed carrot emblem inspired by the minimap button.

## Changelog for 1.2.1

The minimap button now shows Carrot on a Stick in a round gold frame. The full logo remains in the AddOns list and settings window.

## Changelog for 1.2.0

Shift-click trinkets to fill the selected field. Choose a mount from an alphabetical, scrollable list of collected mounts. Manual entry remains available.

## Changelog for 1.1.0

Click the new minimap button to open or close settings. Drag it to choose a position for each character. The Giddy Up! logo also appears in the AddOns list and settings window.

## Changelog for 1.0.1

Renamed RideKit to Giddy Up! The configuration command is now `/giddyup`. Anyone using the earlier private build should save the new macro and replace the old action-bar button once.
