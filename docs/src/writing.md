```@meta
DocTestSetup = :(using AtlasIO)
```

# Writing and converting atlases

Write an atlas with [`newAtlas`](@ref) (the three header lines) and then [`addMap`](@ref) or
[`addMaps`](@ref) (one line per map) on a stream from [`smartOpen`](@ref), which compresses by the file
extension. [`convertAtlas`](@ref) copies an atlas between format versions.

```jldoctest writing
julia> dir = mktempdir(); path = joinpath(dir, "out.jsonl.gz");

julia> io = smartOpen(path, "w");

julia> header = AtlasHeader("Example", Dict{String,Any}, Dict{String,Any});

julia> newAtlas(io, header, Dict{String,Any}("seed" => 1));

julia> addMap(io, Districting(("c1", "p1") => 1, ("c1", "p2") => 2), "map1", 1, Dict{String,Any}("trees" => 4));

julia> addMap(io, Districting(("c1", "p1") => 2, ("c1", "p2") => 1), "map2", 1, Dict{String,Any}("trees" => 5));

julia> close(io)

julia> [m.name for m in eachMap(path)]
2-element Vector{String}:
 "map1"
 "map2"
```

## Format versions

Every write function takes a keyword `formatVersion`: `1` (the default) or `2` (`"1"` and `"2"` also work).
v1 output is exactly what earlier versions wrote. Use the **same** `formatVersion` for `newAtlas` and for
every map of that atlas: a file whose maps differ from its header's version is rejected by every reader. See
[File format](atlas_format.md) for the two versions. (New in 0.2.2.)

```julia
newAtlas(io, atlasHeader, atlasParams; formatVersion = 2)
addMap(io, map; formatVersion = 2)
```

The v2 writer writes the tree with names sorted at every level, so the same map always gives the same bytes.
It raises [`AtlasFormatError`](@ref) for a districting v2 cannot hold: a key that is a prefix of another (a
region both whole and split), or the empty key `()`. Such a map can still be written as v1.

[`convertAtlas`](@ref) rewrites a file in the other version:

```jldoctest writing
julia> dst = joinpath(dir, "out2.jsonl");

julia> convertAtlas(path, dst; formatVersion = 2)
2

julia> openAtlas(a -> a.formatVersion, dst)
"2"

julia> collect(eachMap(m -> m.districting[("c1", "p2")], dst))
2-element Vector{Int64}:
 2
 1
```

## Map lines as text

[`mapJSON`](@ref) gives the JSON text of a map as it appears on one line of an atlas file, without the
newline; [`mapBytes`](@ref) gives the whole line as bytes, newline included, exactly what `addMap` writes. Use
them instead of `JSON3.write(m)`, which no longer works since AtlasIO 0.2.

```jldoctest
julia> m = Map{Dict{String,Any}}("m", Districting(("a",) => 1), 1, Dict{String,Any}());

julia> mapJSON(m)
"{\"name\":\"m\",\"weight\":1,\"data\":{},\"districting\":[{\"[\\\"a\\\"]\":1}]}"

julia> mapJSON(m; formatVersion = 2)
"{\"name\":\"m\",\"weight\":1,\"data\":{},\"assignment\":{\"a\":1}}"
```

## How values are written

Output is byte-identical to AtlasIO 0.1.x: `Dict` keys keep their iteration order, and value types whose JSON
form differs between JSON3 and JSON.jl keep the 0.1.x form (`Rational` as a float, `BigFloat` with all its
digits, `DateTime` and `Time` always with a fractional second, arrays of 2 or more dimensions flattened in
column-major order). `NaN` and `Inf` cannot be written.

## Parallel gzip output

For tools that already produce serialized map bytes (such as AtlasUtilities' `add` and `relabel`),
[`openAtlasOutput`](@ref), repeated [`writeMaps!`](@ref), then `close` write a `.gz` atlas as a series of
byte-targeted gzip members compressed in parallel across threads. They concatenate into one valid multi-member
`.gz` (RFC 1952), readable by `gunzip`, `zcat` and `openAtlas`. The output is not byte-identical to a
single-stream `.gz`: it is a different, equally valid encoding of the same content. Start Julia with
`-t auto` to benefit.

```julia
headerBytes = atlasHeaderBytes("in.jsonl.gz")   # or build the 3 header lines yourself
out = openAtlasOutput("out.jsonl.gz", headerBytes)
writeMaps!(out, mapBytes.(maps))   # one complete line per map, newline included, in order
close(out)
```

Each element given to `writeMaps!` must be a complete line **including its trailing newline**, as `mapBytes`
returns; the bytes are written as given. For a path that is not `.gz`, the bytes go straight through a
`smartOpen` stream (plain, or serial `.bz2`).

## Reference

```@docs
newAtlas
addMap
addMaps
mapJSON
mapBytes
convertAtlas
copyAtlasHeader
openAtlasOutput
writeMaps!
writeGzipMembers!
groupByBytes
gzipMember
isGzipOutput
atlasHeaderBytes
GZIP_MEMBER_TARGET
```
