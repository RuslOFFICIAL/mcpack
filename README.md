# mcpack

Bash scripts and a template for making Minecraft: Bedrock Edition skin packs (`.mcpack` files).

## Requirements

- Bash 4 or newer (the Bash that ships with macOS is older)
- Python 3, to read the manifest and build the archive
- Git, only for `Sync-Fork.sh`

## Quick start

1. Clone the repository:
	```bash
	git clone https://github.com/RuslOFFICIAL/mcpack.git
	cd mcpack
	```
2. Copy the template to a new folder in the repository root:
	```bash
	cp -r example MySkins
	```
3. Replace the sample skins and edit the files as described in [Pack files](#pack-files).
4. Generate two new UUIDs and put them in `MySkins/manifest.json`:
	```bash
	bash scripts/UUIDs-Generator.sh
	```
5. Build the pack and pick your folder from the list:
	```bash
	bash scripts/Make-MCPACK.sh
	```
6. Open the resulting file from `mcpack/` with Minecraft to import it.

The `example` folder itself is not offered for packing, so always work on a copy.

## Pack files

```
MySkins/
- manifest.json
- skins.json
- herobrine.png
- notch.png
- texts/
	- en_US.lang
	- languages.json
```

### `manifest.json`

```json
{
	"format_version": 2,
	"header": {
		"name": "MyPack",
		"uuid": "PUT-HEADER-UUID-HERE",
		"version": [1, 0, 0]
	},
	"modules": [{
		"type": "skin_pack",
		"uuid": "PUT-MODULES-UUID-HERE",
		"version": [1, 0, 0]
	}]
}
```

### `skins.json`

```json
{
	"serialize_name": "MyPack",
	"localization_name": "MyPack",
	"skins": [{
		"localization_name": "Herobrine",
		"geometry": "geometry.humanoid.custom",
		"texture": "herobrine.png",
		"type": "free"
	}, {
		"localization_name": "Notch",
		"geometry": "geometry.humanoid.customSlim",
		"texture": "notch.png",
		"type": "free"
	}]
}
```

`geometry` sets the arm model:

| Value | Model |
| --- | --- |
| `geometry.humanoid.custom` | Classic (wide arms) |
| `geometry.humanoid.customSlim` | Slim arms |

### `texts/en_US.lang`

These are the names shown in the game.
The keys must match the `localization_name` values in `skins.json`.

```properties
skinpack.MyPack=My Skin Pack

skin.MyPack.Herobrine=Herobrine
skin.MyPack.Notch=Notch
```

### `texts/languages.json`

List only the languages that have a `.lang` file in `texts/`.

```json
["en_US"]
```

## Scripts

| Script | What it does |
| --- | --- |
| `Make-MCPACK.sh` | Packs a folder into `mcpack/<name>_<version>.mcpack`, using the header of `manifest.json`. Spaces in the name become `_`. A file with the same name is overwritten. |
| `UUIDs-Generator.sh` | Appends a header UUID and a modules UUID to `configs/UUIDs-Generated.md`. |
| `Sync-Fork.sh` | Merges `upstream/main` into your fork's `main` and pushes it to `origin`. |

Script versions are stored in `configs/Variables.conf`.

## Updating a pack

Keep both UUIDs, increase `version` in both `header` and `modules`, then build again.

If Minecraft says there is a duplicate pack, change the `header` UUID in `manifest.json`.

## Syncing a fork

Add the original repository as `upstream` once:

```bash
git remote add upstream https://github.com/RuslOFFICIAL/mcpack.git
```

Then run:

```bash
bash scripts/Sync-Fork.sh
```

Commit or stash changes to tracked files first.

> **Warning:** where your changes and upstream changes conflict, the upstream lines win.

## Git and your packs

`.gitignore` excludes every folder except `example/`, `scripts/` and `configs/`, so your own packs are not committed. Back them up separately. Built `.mcpack` files and `UUIDs-Generated.md` are ignored too.

To commit a pack folder (for example `server-lore`), add it to `.gitignore` as an exception:

```gitignore
!/server-lore/
!/server-lore/**
```

## Contributing

See the [contributing guide](CONTRIBUTING.md), the [Code of Conduct](CODE_OF_CONDUCT.md) and the [list of contributors](CONTRIBUTORS.md).

Report security problems as described in the [security policy](SECURITY.md).

Changes are listed in the [changelog](CHANGELOG.md).

## License

See the [license](LICENSE.md). By contributing, you agree that your contributions will be licensed under the project's [license](LICENSE.md).
