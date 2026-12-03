# Deep waters (`llamatori-deep-waters`)

> Made for our own play experience. I don't promise to maintain it. Feel free to fork, reuse or rewrite it (license: GPLv3).

Water content for our K2SO co-op run: four Factorio 2.0 mods ported to 2.1 and merged into one mod.

| Folder | Original | Author, license | What it does |
|---|---|---|---|
| `depths/` | [Depths of Nauvis](https://mods.factorio.com/mod/depths_of_nauvis) 0.11.0 | Talandar99, GPLv3 | Nauvis becomes continents and oceans. Uranium only spawns offshore as uranium sludge (oil refinery: 100 sludge + 10 sulfuric acid → 1 uranium ore); K2 mineral water also comes from offshore mineral sludge. Oil and uranium processing become normal research. |
| `spoiled/` | [Spoiled Trenches of Fulgora](https://mods.factorio.com/mod/spoiled_trenches_of_fulgora) 0.4.0 | Talandar99, GPLv3 | Scrap recycling no longer gives holmium. Holmium sludge is pumped from Fulgora's oil sea with oil rigs and purified with sulfur. Rigs on Fulgora get a hidden lightning collector. |
| `water-spitters-fix/` | [Water Spitters Fix](https://mods.factorio.com/mod/water-spitters-fix) 0.0.6 | NotDesync, MIT (its LICENSE file; the portal lists LGPLv3) | Patches Water Spitters: vanilla biter evolution curves (tiers mix instead of one tier per band), vanilla spitter range and pollution, a melee water biter next to each water spitter, acid that lands on water and hits ships, and resistances for water bug spawners (no worms guard them). Only loads with `water_spitters`. |
| `aquilo-trenches/` | [Aquilo Trenches](https://mods.factorio.com/mod/AquiloTrenches) 1.1.0 | StephenB, MIT | Deep trenches between Aquilo's islands that no ice platform, landfill, foundation or rail support can cross: ships only. |

The whole mod is GPLv3 (`LICENSE`), because two of its parts are. Aquilo Trenches is MIT: Copyright (c) 2025 StephenB (`aquilo-trenches/LICENSE-MIT`; the original ships no license file, its portal page lists MIT). Water Spitters Fix is MIT: Copyright (c) 2026 Desync (`water-spitters-fix/LICENSE-MIT`).

## Changes from the originals

- Factorio 2.1: recipe `category` → `categories`; product `probability` → `independent_probability`. Spoiled's `organic-or-chemistry` recipe category no longer exists, so holmium sludge purification uses `{organic, chemistry}`.
- Asset paths point into this mod's folders.
- Oil rigs burn whatever they pump: the rig generator's crude-oil-only filter is removed (as `talandar_cargo_ships_tweaks` did), so rigs on uranium, mineral and holmium sludge burn their sludge (0.15 MJ) instead of stopping once their starting crude runs out. Cargo Ships' generator efficiency stays.
- Water Spitters Fix was written for water_spitters 0.3.0; it works unchanged on 0.4.0 (same unit names).
- With Combat Mechanics Overhaul, water spitters' acid is turned into a projectile that walls stop, the same way CMO does it for every other spitter (ours are made after CMO's pass, so it missed them).
- Dropped the dependency on `lighthouse_radar` (and with it `diesel_engine`): Depths doesn't use it, and `diesel_engine` rewrites the fuel value of every oil fluid, the flamethrower's damage per fluid, K2's oxygen, and removes the surface conditions of every fluid-burning machine when Muluna is installed (Muluna's burner roboport could then be placed anywhere).
- Dropped the dependency on `talandar_cargo_ships_tweaks`: neither mod uses anything from it. It also forced floating poles on Fulgora and Aquilo, bigger rigs and other ship tweaks we don't want.
- Dropped Depths' "deep sea mechanic" setting and its Pelagos settings code. `deepsea_mechanic` only reads that setting when a mod named `depths_of_nauvis` is loaded, so `settings-updates.lua` forces `deepsea_mechanic`'s own `deepsea-on-nauvis` on instead: no landfill or rail supports on Nauvis' deep water.
- Dropped the migrations (they add the sludge to saves made without the mod; our map starts with it).
- Our house rules for these mods live in `llamatori-k2so-coop-tweaks` (T14, T15).

## Needs

`cargo-ships`, `cargo-ships-oil-rig`, `deepsea_mechanic`, `wooden_platform`, optionally `water_spitters`. All on the mod portal.

## Build

The mod zip is this folder as `llamatori-deep-waters_<version>/`, without `build/` and this README.
