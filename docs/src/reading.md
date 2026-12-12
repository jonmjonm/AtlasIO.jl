# Reading atlases

[`eachMap`](@ref) and [`eachMapData`](@ref) are the usual way to read an atlas: they iterate over the maps in
file order and parse them in parallel when Julia has several threads (`julia -t auto`). The lower-level
calls ([`openAtlas`](@ref), [`nextMap`](@ref), [`nextMaps`](@ref), [`skipMap`](@ref), [`parseMap`](@ref))
read one map, or a batch, at a time, and compose with each other: each reads from wherever the atlas is.

```julia
using AtlasIO
for m in eachMap("atlas.jsonl.gz")                    # each Map: m.name, m.districting, m.weight, m.data
    # ...
end
for d in eachMapData("atlas.jsonl.gz"; skip = 1000)   # name, weight and data only (much faster), after a burn-in
    # ...
end
areas = eachMap("atlas.jsonl.gz") do m                # f(m) for each map, with f run in parallel
    computeArea(m)
end
```

To stop early and close the file at once, use the do-block form of `openAtlas`:

```julia
openAtlas("atlas.jsonl.gz") do atlas
    for m in eachMap(atlas)
        m.name == "step1000" && break
    end
end
```

## Values read from JSON

Every reader (`openAtlas` for the atlas parameters, `nextMap` and `parseMap`, `nextMapData` and
`parseMapData`) returns JSON values as plain Julia values: objects as `Dict{String,Any}` and arrays as
`Vector{Any}` at every level, strings as `String`, `null` as `nothing`. Numbers are exact: `0.0` and `1.0`
read as `Float64`, integers as `Int64` (or `BigInt` beyond the `Int64` range), and `-0.0` keeps its sign.
(Changed in 0.2: AtlasIO 0.1.x read whole-number floats as `Int` and lost precision on integers beyond 2^53 in
`Map` data and atlas parameters.)

## Performance

Measured with `benchmark/bench_eachmap.jl` on whole files (decompression included), in µs per map, with the
speedup over the `nextMap` loop:

| Atlas | Threads | `nextMap` loop | `eachMap` | `eachMapData` | Reading lines only |
|---|---|---|---|---|---|
| NC multiscale, 79,997 maps, 28 KB per line | 8 | 942 | 356 (2.6×) | 133 (7.1×) | 129 |
| CycleWalk NC precincts, 10,001 maps, 66 KB per line | 8 | 2459 | 1083 (2.3×) | 404 (6.1×) | 394 |
| NC multiscale | 1 | 894 | 946 (0.95×) | 152 (5.9×) | 125 |
| CycleWalk NC precincts | 1 | 2203 | 2205 (1.0×) | 381 (5.8×) | 380 |

- The cost per map grows with the size of the map line; the speedups barely change between a 2,000-map and an
  80,000-map file.
- Parsing the district assignment is most of the cost. `eachMap` parses it in parallel, and the limit is then
  parsing and garbage collection (30–36% of its time); batch sizes from 16 to 1024 were within about 20% of
  each other.
- `eachMapData` skips the district assignment and runs as fast as the compressed stream can be read, which is
  serial, so more threads don't help it.
- On one thread `eachMap` takes about the same time as the loop.

With work on each map, measured with `benchmark/bench_eachmap_f.jl` on 8 threads (µs per map; "heavy" is a
synthetic 1–4 ms of CPU per map), against the pattern AtlasUtilities uses (read a batch serially, then parse
and compute in parallel):

| Atlas | Work | AtlasUtilities pattern | `eachMap`, `f` in the loop | `eachMap(f)` |
|---|---|---|---|---|
| CycleWalk NC precincts, 66 KB per line | light | 1114 | 1378 | 1067 |
| CycleWalk NC precincts | heavy | 1597 | 5358 | 1610 |
| NC multiscale, 28 KB per line | light | 385 | 450 | 371 |
| NC multiscale | heavy | 690 | 2642 | 680 |

These numbers are from one machine and are not checked by the docs build.

## Reference

```@docs
eachMap
eachMapData
openAtlas(::IO)
nextMap
nextMaps
nextMapData
skipMap
eof
parseMap
parseMapData
parseBufferToMap
parseBufferToMapData
```
