Utility to make Skin Packs for Minecraft.

Please read "README.md" as a file, not preview, for better experience.
In files remove >'< so it may work.

Take for an example the "example" folder.
For own ".mcpack" Skin Pack file, there have to be in:

1. Root Directory:
- "manifest.json":
```json
{
	"format_version": 2,
	"header": {
		"name": "%SkinPackName%",
		"uuid": "LongUUIDForHeader-TryToGetIt",
		"version": [1, 0, 0]
	},
	"modules": [{
		"type": "skin_pack",
		"uuid": "LongUUIDForModules-TryToGetIt",
		"version": [1, 0, 0]
	}]
}
```

- "skins.json":
```json
{
	"skins": [{
		"localization_name": "%Skin1Name%",
		"geometry": "geometry.humanoid.%Variation%",
		"texture": "%Skin1FileName%.png",
		"type": "free"
	},{
		"localization_name": "%Skin2Name%",
		"geometry": "geometry.humanoid.%Variation%",
		"texture": "%Skin2FileName%.png",
		"type": "free"
	}],
	
	"serialize_name": "%SkinPackName%",
	"localization_name": "%SkinPackName%"
}
```

%Varation% can be either: "custom", "customSlim"
	
2. "texts/":
- "en_US.lang":
```properties
skinpack.%SkinPackName%=%SkinPackName%

skin.%SkinPackName%.%SkinLocalizationName%=%SkinName%
```

- "languages.json":
```json
["en_US", "es_ES"]
```

To generate UUIDs, use "UUIDs-Generator.sh".
To update ".mcpack", change 'version' and 'uuid' in 'header'. Not change anything in 'modules' unless necessary.
