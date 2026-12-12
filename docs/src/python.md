# Python

Two Python readers live in this repository. New code should use the `atlasio` package.

## The `atlasio` package (`python/`)

Reads and writes format v1 and v2, plain, `.gz` or `.bz2`, and converts files between them. Standard library only (uses
`orjson` if it is installed). Install with `pip install atlasio` (PyPI, from 0.2.4), or from a release tag:
`pip install "atlasio @ git+https://github.com/jonmjonm/AtlasIO.jl@v0.2.5#subdirectory=python"`.

```python
import atlasio
with atlasio.open_atlas("atlas.jsonl.gz") as atlas:
    atlas.description, atlas.date, atlas.format_version, atlas.params
    for m in atlas:
        m.name, m.weight, m.data
        m.districting[("MECKLENBURG", "052")]
```

- `open_atlas(source)` — `source` is a path (compression chosen by extension) or an open file object (text or
  binary; left open on `close`). Returns an `Atlas`.
- `Atlas` — attributes `description`, `date`, `atlas_param_type`, `map_param_type`, `weight_type`,
  `format_version` (`"1"` or `"2"`), `header` (dict), `params` (line 3). Iterate over it, or call `next_map()`
  (returns `None` at the end); `close()`; usable in a `with` block.
- `Map` — `name`, `weight`, `data`, `districting` (dict from key tuples to districts). `raw_districting()`
  returns the districting with v1-style string keys, as AtlasIO.jl writes them.
- `parse_map(line)` — parse one map line of either version.
- `parse_district_key(s)` / `district_key_string(key)` — convert between a v1 key string and a key tuple.
- `convert(src, dst, to)` — copy an atlas file converting every map to format version `to` (1 or 2); the same
  rules and the same output bytes as Julia's `convertAtlas`. Returns the number of maps. *(New in 0.2.2.)*
  Command line: `python -m atlasio convert SRC DST --to 2` (or `atlasio convert ...` once installed).
- `new_atlas(dest, description="", params={}, *, date=None, atlas_param_type=None, map_param_type=None,
  weight_type=None, format_version=None, like=None)` — create an atlas file (path, compression chosen by
  extension, or an open text or binary file object, left open on `close`) and write its header. Defaults: the
  current date, `"Dict{String, Any}"` for both parameter types, weight type `"Int64"`, format version 1.
  `like=atlas` copies an open `Atlas`'s header, parameters and format version; explicit arguments override it.
  Returns an `AtlasWriter`. *(New in 0.2.3.)*
- `AtlasWriter` — `add_map(name, districting, weight=1, data=None)` or `add_map(m)` for a `Map`;
  `add_maps(maps)`; `close()`; usable in a `with` block. Attributes `format_version`, `weight_type`, `header`,
  `params`, `count` (maps written). The layout is AtlasIO.jl's: name, weight, data, then the assignment; v2 trees
  sorted at every level, v1 entries in sorted key order. Bad input raises `TypeError`/`ValueError` before
  anything is written (numpy numbers and arrays are converted; NaN and infinity are refused); in v2, a
  districting v2 cannot hold raises `AtlasFormatError`. *(New in 0.2.3.)*
- `map_json(m, format_version=1, weight_type=None)` — one map's line, without the newline, as `add_map` writes
  it. *(New in 0.2.3.)*
- `AtlasFormatError` (a `ValueError`) — raised for invalid files and lines, for a `formatVersion` it does not
  know, and for a map line whose version differs from the header's.

## The read-only `PythonReader/`

Read-only. Import by adding `../PythonReader/` to `sys.path`, or with httpimport pinned to a release tag
(`.../AtlasIO.jl/refs/tags/v0.2.5/PythonReader/`). It is one self-contained file, kept so existing code keeps
working; new code can use the `atlasio` package above.

### `AtlasIO.py`

#### Classes

##### `Atlas`
Holds an open file pointer plus header info: `description`, `date`,
`atlasParamType`, `mapParamType`, `weightType` (defaults to `"Int64"`),
`formatVersion` (defaults to `"1"`), `atlasParam`, and `fp`. Provides `__repr__` / `__str__`.

##### `Map`
A single map: `name`, `weight`, `data`, `districting`. Provides `__repr__` /
`__str__`.

#### Functions

##### `openAtlas(fileName)`
Opens an atlas file (`.gz` and `.bz2` by extension), reads the 3-line
header, and returns an `Atlas`. Missing `weightType` defaults to `"Int64"`. A
`formatVersion` other than `"1"` or `"2"` raises `AtlasFormatError`.

##### `nextMap(atlas)`
Reads and parses the next map line, returning a `Map` (or `None` at EOF). The
`districting` dict has raw string keys such as `'["MECKLENBURG", "052"]'`: in a
v1 file, the key strings exactly as written; in a v2 file, built in the form
AtlasIO.jl writes (`", "` between names, only `"` and `\` escaped).

##### `closeAtlas(atlas)`
Closes the atlas's underlying file pointer.

### `helper_functions.py`

Election-analysis utilities operating on the parsed map/election data.

#### Districting / vote summation

##### `get_node_to_district(districting, nodes)`
Reconstructs the precinct-ID → district mapping from a multiscale districting
description and a list of `nodes`. Accepts either kind of district key: strings
(`AtlasIO.py`) or tuples (`atlasio`).

##### `sumElection(electionName, node_to_dist, data)`
Sums one election's votes per district. Returns `(distVoteR, distVoteD,
distVoteT)` dicts keyed by district.

##### `stateWideVotes(electionName, dataElection)`
Returns a dict with statewide `"Total"`, `"Rep"`, and `"Dem"` vote totals for an
election.

##### `addUniformSwings(targetDemFractions, electionNames, dataElection)`
Adds uniform-swing vote columns (`_USF<frac>_D/_R/_T`) to each precinct, swinging
each named election so the statewide Democratic vote fraction equals each target.

##### `listElections(dataElection, prefix="G", exluded={...}, idx=0)`
Returns the list of election names present in the data (derived from the `_D`
suffixed keys, excluding metadata fields).

##### `addTotalVotes(dataElection)`
Adds the `_T` (total) vote entry for each election where it is missing
(`_T = _D + _R`); does nothing if it already exists.

##### `demWinByPrecicts(elections, node_to_dist, dataElection)`
Returns a NumPy array counting, per precinct, the number of given elections in
which the Democrats won.

#### Histogram statistics

- `histMode(hist)` — key with the maximum value.
- `histNormalize(hist)` — normalized copy summing to 1.
- `histMean(hist)` — mean.
- `histStd(hist, scale=1.0)` — standard deviation (optionally scaled).
- `histMedean(hist)` — (median) interpolated middle of the distribution.
- `histSpread(hist, scale=1.0)` — `(max key − min key)` (optionally scaled).
