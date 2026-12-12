using Documenter, AtlasIO

DocMeta.setdocmeta!(AtlasIO, :DocTestSetup, :(using AtlasIO); recursive = true)

makedocs(;
    modules = [AtlasIO],
    sitename = "AtlasIO.jl",
    authors = "Jonathan Mattingly, Gregory Herschlag",
    format = Documenter.HTML(;
        canonical = "https://jonmjonm.github.io/AtlasIO.jl",
        edit_link = "main",
        prettyurls = get(ENV, "CI", nothing) == "true",
    ),
    pages = [
        "Home" => "index.md",
        "File format" => "atlas_format.md",
        "Types and streams" => "types.md",
        "Reading atlases" => "reading.md",
        "Writing and converting" => "writing.md",
        "Python" => "python.md",
        "API reference" => "api.md",
    ],
    checkdocs = :exports,
)

deploydocs(; repo = "github.com/jonmjonm/AtlasIO.jl.git", devbranch = "main")
