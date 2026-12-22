# ABOUTME: Command-line interface for TigerFetch via Comonicon.jl
# ABOUTME: Provides the tigerfetch CLI command that wraps the tigerdownload Julia function

# -------------------------------------------------------------------------------------------------
"""
  tigerfetch(type, year)

Download TIGER/Line shapefiles of US geographies from the Census Bureau.

# Args

- `type`: Geography type (state, county, cbsa, csa, metrodivision, urbanarea, zipcode,
  primaryroads, rails, cousub, tract, place, consolidatedcity, primarysecondaryroads,
  areawater, linearwater, road)
- `year`: TIGER/Line release (default: 2024)

# Options

- `--state`: State identifier (name, abbreviation, or FIPS)
- `--county`: County identifier (name or FIPS, requires --state)
- `--output`: Output directory (default: current directory)

# Flags

- `--force`: Download files that already exist

# Examples
tigerfetch state
tigerfetch cousub --state IL
tigerfetch areawater --state "Minnesota" # 10,000 lakes
"""
@main function tigerfetch(
    type::String, year::Int=2024;
    state::String="",
    county::String="",
    output::String=pwd(),
    force::Bool=false)

    tigerdownload(type, year; state=state, county=county, output=output, force=force)

end
# -------------------------------------------------------------------------------------------------



