<img src="GiddyUp-carrot.png" width="96" alt="Gold-framed carrot">

# Giddy Up!

[![CurseForge downloads](https://img.shields.io/curseforge/dt/1884359?logo=curseforge&label=CurseForge%20downloads&color=F16436)](https://www.curseforge.com/wow/addons/giddy-up)
[![Latest version](https://img.shields.io/github/v/tag/Predian/GiddyUp?label=latest%20version&sort=semver&color=007ec6)](https://github.com/Predian/GiddyUp/tags)
[![Build status](https://img.shields.io/github/actions/workflow/status/Predian/GiddyUp/checks.yml?branch=main&event=push&label=build&logo=githubactions)](https://github.com/Predian/GiddyUp/actions/workflows/checks.yml)

[Giddy Up! on CurseForge](https://www.curseforge.com/wow/addons/giddy-up)

A World of Warcraft Forever addon by **Predian**. One character macro equips your riding trinkets and summons your mount. Press it again to dismount and restore your usual gear.

## Install

Copy the `GiddyUp` directory into `_forever_/Interface/AddOns/`. Check that the file path ends in `AddOns/GiddyUp/GiddyUp.toc`, then restart the game. No additional addons are required.

## Configure

1. Equip your regular trinkets and dismount. Click the minimap carrot or type `/giddyup`.
2. Choose the top slot, bottom slot or both. Check the detected regular trinkets.
3. Click each riding field and Shift-click the corresponding item in your bags. Pick a mount from **Collection**.
4. Click **Save & update macro** outside combat. Open `/macro` and drag **Giddy Up!** from the character tab onto your action bar.

If a cast is interrupted or you dismount automatically, **Shift-click the action-bar macro** outside combat to restore your regular gear. The macro cannot change trinkets in combat. After changing equipment, open settings and save again to refresh the macro.

## Development

Run `lua tests.lua` from the repository root with Lua 5.3 or newer. The tests simulate WoW APIs. Use the [in-game checklist](Release-checklist.md) to verify client behaviour.

Run `./package.ps1` in PowerShell to build a versioned ZIP containing the addon and license. The version comes from the TOC. See the [CurseForge listing and changelog](CurseForge.md).

Report bugs in [GitHub Issues](https://github.com/Predian/GiddyUp/issues). Include the addon version, game version and steps to reproduce.

## Contributing

Open a pull request from your fork against `main`. GitHub runs the Lua tests and builds the addon without release credentials. Changes require review by @Predian. New code changes dismiss earlier approvals.

## License

[MIT](LICENSE) © 2026 Predian
