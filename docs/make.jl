# Build the documentation locally:
#   julia --project=docs docs/make.jl
# then preview it with LiveServer (installed separately):
#   julia -e 'using LiveServer; serve(dir="docs/build/1")'

using TigerFetch
using Documenter
using DocumenterVitepress

makedocs(;
    format = MarkdownVitepress(
        repo = "github.com/LouLouLibs/TigerFetch.jl",
        devbranch = "main",
        devurl = "dev",
    ),
    repo = Remotes.GitHub("LouLouLibs", "TigerFetch.jl"),
    sitename = "TigerFetch.jl",
    modules = [TigerFetch],
    authors = "Erik Loualiche",
    pages = [
        "Home" => "index.md",
        "Manual" => [
            "Julia" => "man/julia.md",
            "Command line" => "man/cli.md",
        ],
        "Example: a map of Minnesota" => "demo/simple_map.md",
        "Reference" => [
            "Public API" => "lib/public.md",
            "Internals" => "lib/internals.md",
        ],
    ],
)

DocumenterVitepress.deploydocs(;
    repo = "github.com/LouLouLibs/TigerFetch.jl",
    target = "build",
    branch = "gh-pages",
    devbranch = "main",
    push_preview = true,
)
