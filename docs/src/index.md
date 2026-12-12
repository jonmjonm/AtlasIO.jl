# AtlasIO.jl

Julia tools to read, write and convert Atlas files: JSONL files holding an ensemble of redistricting maps.
Files may be plain (`.jsonl`), gzip (`.jsonl.gz`) or bzip2 (`.jsonl.bz2`).

```julia
using AtlasIO
for m in eachMap("atlas.jsonl.gz")      # m.name, m.districting, m.weight, m.data
    # ...
end
```

See the [API reference](api.md) for every exported function and type. The file format is described in
[`atlas_format.md`](https://github.com/jonmjonm/AtlasIO.jl/blob/main/atlas_format.md), and the Python package
`atlasio` is on [PyPI](https://pypi.org/project/atlasio/).
