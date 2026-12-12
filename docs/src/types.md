# Types and streams

An Atlas file is a JSONL file with a three-line header (a comment, the [`AtlasHeader`](@ref), the atlas
parameters) followed by one map per line; see [File format](atlas_format.md). It may be plain (`.jsonl`),
gzip (`.jsonl.gz`) or bzip2 (`.jsonl.bz2`). All names below are exported from `module AtlasIO`.

## Types

```@docs
AtlasHeader
Atlas
Districting
Map
MapData
AtlasFormatError
AtlasOutput
```

## Opening and closing streams

```@docs
smartOpen
close
openAtlas
```
