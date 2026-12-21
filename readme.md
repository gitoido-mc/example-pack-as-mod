# Pack as Mod

A tiny, no-code template that turns one Minecraft folder into a **mod** which is both a
resource pack *and* a data pack at the same time.

---

## The idea in 30 seconds

Normally you install these in two different places:

- Resource packs: **Options → Resource Packs**
- Data packs: a separate folder inside each individual world

A **hybrid pack** is just one folder that holds *both* halves together an `assets/`
folder (the looks) and a `data/` folder (the behaviour), with one `pack.mcmeta` file
describing the whole thing.

**Packing it "as a mod"** means zipping that folder up with a couple of small text files
that say "I am a Fabric/NeoForge mod". Mod loaders then load it automatically, so
players don't have to fiddle with two different menus. You get one file to download and
one thing to install.

---

## What's in this folder

```
pack-as-mod/
├── assets/                  ← the resource-pack half (textures, models, sounds, lang…)
├── data/                    ← the data-pack half (recipes, loot tables, functions…)
├── pack.mcmeta              ← describes the pack itself (name, version, pack format)
├── pack.png                 ← the little icon shown in the pack/mod list
├── fabric.mod.json          ← Fabric loader file
├── META-INF/
│   └── neoforge.mods.toml   ← Neoforge loader file
└── LICENSE                  ← MIT license (you might want to replace it with yours)
```

The `assets/` and `data/` folders are empty in this example. It's intended. Drop your
own content into them and the rest stays the same.

---

## The meta files

These are the only bits that make a plain pack into a mod. You usually don't need to
change much here.

### 1. `pack.mcmeta` — Pack meta file

```json
{
  "pack": {
    "pack_format": 48,
    "supported_formats": { "min_inclusive": 34, "max_inclusive": 48 },
    "description": "Example pack as mod ${VERSION}"
  }
}
```

- `pack_format` / `supported_formats` tell Minecraft which game versions this pack
  works with. The numbers here target **1.21.1**.
- `description` is the text players see in the pack list.
- `${VERSION}` is a placeholder that gets replaced with a real version number when the
  files are built (see below).

### 2. `fabric.mod.json` - Fabric loader meta file

```json
{
  "id": "example_pack_as_mod",
  "name": "Pack as mod",
  "version": "${VERSION}",
  ...
  "depends": {
    "fabric-resource-loader-v0": "*",
    "cobblemon": ">=1.8.0"
  }
}
```

- `id` is the mod's unique name. **Change this** to something unique for your pack.
- `name`, `description`, `authors` are what players see.
- `depends` lists other mods this needs. `fabric-resource-loader-v0` (part of the Fabric
  API) is what tells Fabric to treat the `assets/` folder as a resource pack.

### 3. `META-INF/neoforge.mods.toml` - NeoForge loader meta file

```toml
modLoader = 'lowcodefml'
loaderVersion = '[1,)'
showAsResourcePack = true
showAsDataPack = true

[[mods]]
modId = 'example_pack_as_mod'
version = '${VERSION}'
displayName = 'Pack as mod'
...
```

- `modLoader = 'lowcodefml'` is the magic bit: it means "this mod has **no code** and it's
  just data files". That's why you don't need to write or compile any Java.
- `showAsResourcePack` and `showAsDataPack` make the pack appear in the normal Resource
  Pack and Data Pack menus, so players can enable/disable it like any other pack.
- `modId`, `displayName`, `version`, etc. are the player-facing details. Again, change
  these to match your pack.

---

## How one folder becomes three files

The GitHub Action in `.github/workflows/build.yml` runs whenever you trigger it with a
version number (for example `1.0.0`). It:

1. Copies your folder into a clean `output/` directory.
2. Replaces every `${VERSION}` in the three ID-card files with the version you typed.
3. Zips that output up **three different ways**:

| File | Contains | Use it for |
| --- | --- | --- |
| `example_pack_as_mod_<version>.jar` | everything — `assets/` **and** `data/` | installing as a mod (Fabric or NeoForge) |
| `example_pack_as_mod_<version>_datapack.zip` | `data/` only (assets removed) | servers or players who only want the data pack |
| `example_pack_as_mod_<version>_resourcepack.zip` | `assets/` only (data removed) | players who only want the resource pack |

So you can publish one mod file for convenience, and still offer the two plain packs for
people who prefer the traditional way (or for servers that don't allow mods).

---

## Using this template for your own pack

1. **Make a copy** of this folder (or of this repository).
2. **Put your content in.** Resource-pack stuff (textures, models, sounds, languages) goes
   in `assets/`; data-pack stuff (recipes, loot tables, functions, tags) goes in `data/`.
3. **Replace `pack.png`** with your own 128×128 icon.
4. **Edit the three ID-card files** from the section above:
   - give your mod a unique `id` / `modId`, a name, author, and description;
   - remove the `cobblemon` example dependency if you don't need it;
   - set the `pack_format` numbers for your Minecraft version.
5. **Run the build.** In GitHub, go to **Actions → Build → Run workflow**, type a version,
   and let it finish.
6. **Download the files** from the release it creates (or from the workflow run's
   artifacts).

You don't need any tools installed on your own computer — GitHub does the zipping for you.

---

## Installing the result

- **Fabric / NeoForge mod JAR:** drop the `.jar` into your game's `mods/` folder and start
  the game. On NeoForge you can also enable/disable the resource and data halves in their
  respective menus.
- **Standalone data pack:** put the `.zip` into `world/datapacks/` for each world that
  should use it (or your server's `world/datapacks/` folder).
- **Standalone resource pack:** put the `.zip` into `.minecraft/resourcepacks/` and enable
  it under **Options → Resource Packs**.

Remember: if your content needs *both* halves, use the `.jar` — splitting it into the two
standalone ZIPs means players must install both.

---

## Common gotchas

- **"My mod shows up but nothing changes."** Double-check the content is actually inside
  `assets/` and `data/`, not in some extra nested folder. The build copies these folders
  straight across.
- **"Minecraft says the pack is for the wrong version."** Update `pack_format` and
  `supported_formats` in `pack.mcmeta` for your game version.
- **"Two mods clash."** Every mod needs a unique `id`/`modId`. If you copied this template,
  change `example_pack_as_mod` to something unique.
- **"I need another mod for it to work."** Add that mod's id to the `depends` list in
  `fabric.mod.json` and a matching `[[dependencies...]]` block in `neoforge.mods.toml`.
- **"Do I need Fabric API?"** On Fabric, yes — `fabric-resource-loader-v0` comes from
  Fabric API, so players need Fabric API installed for the resource-pack half to load.

---

## License

MIT — see [LICENSE](LICENSE). Do whatever you like with this template, just keep the
copyright notice.
