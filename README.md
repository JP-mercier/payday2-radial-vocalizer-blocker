# Radial Vocalizer Blocker

SuperBLT mod for PAYDAY 2. Mutes the alarms, Bain lines, cop/civilian/goat sounds and music that
other players spam with the [Radial Menu Vocalizer](https://github.com/Buurazu/Radial-Menu-Vocalizer)
mod. Their normal heister callouts still play. Local only: nothing is sent, other players don't
need it, and only what you hear changes.

## Install

Copy the `Radial Vocalizer Blocker` folder into `PAYDAY 2/mods/`. Requires
[SuperBLT](https://superblt.znix.xyz/).

## How it works

Radial Menu Vocalizer makes the player's character "say" any sound in the game. It goes out
through the vanilla `say` unit message, which carries only a sound event id, and vanilla plays
any id a player sends.

In the base game a player's character only ever says heister voice lines. `lua/ids.lua` lists
every sound Radial Menu Vocalizer 2.7 can send (each menu entry, plus every cop and civilian
voice it can select) minus the heister lines: 1706 sound names. At the first `say` from another
player, the mod hashes those names with `SoundDevice:string_to_id` and from then on drops any
`say` from another human player whose id is on the list.

Left alone:

- The 87 heister lines in its menus (`g13`, `v10`, `s05x_sin`...), since vanilla players say
  them too.
- Bots, enemies, civilians and your own character.
- Real heist alarms and Bain, which the game plays locally, not through a player's `say`.

## Log

`mods/Radial Vocalizer Blocker/logs/blocked.log`: a "loaded N blocked sounds" line once per
level, then one line per sound per player per session (sound name and player name).

## Limits

- Only sounds in Radial Menu Vocalizer 2.7's list are blocked. A newer version that adds
  sounds, or another soundboard mod, isn't caught until the list is updated.
- A player who spams heister callouts is not muted.

## License

MIT, see `LICENSE`. The sound names in `lua/ids.lua` are the game's own event names, as used
by Radial Menu Vocalizer (Buurazu).
