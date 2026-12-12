# API reference

The types and the opening and closing of streams are on [Types and streams](types.md), and reading on
[Reading atlases](reading.md). All other exported
names are below.

```@autodocs
Modules = [AtlasIO]
Filter = t -> !(t in (AtlasIO.AtlasHeader, AtlasIO.Atlas, AtlasIO.Districting, AtlasIO.Map, AtlasIO.MapData,
                      AtlasIO.AtlasFormatError, AtlasIO.AtlasOutput, AtlasIO.smartOpen, Base.close, AtlasIO.openAtlas,
                      AtlasIO.eachMap, AtlasIO.eachMapData, AtlasIO.nextMap, AtlasIO.nextMaps, AtlasIO.nextMapData,
                      AtlasIO.skipMap, Base.eof, AtlasIO.parseMap, AtlasIO.parseMapData,
                      AtlasIO.parseBufferToMap, AtlasIO.parseBufferToMapData))
```
