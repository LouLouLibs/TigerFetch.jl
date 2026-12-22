# ABOUTME: Main user-facing tigerdownload function and geography type registry
# ABOUTME: Validates inputs, creates geography instances, and dispatches to download methods

# --------------------------------------------------------------------------------------------------
const GEOGRAPHY_TYPES = Dict(
    "state" => State,
    "county" => County,
    "zipcode" => ZipCode,
    "urbanarea" => UrbanArea,
    "primaryroads" => PrimaryRoads,
    "cbsa" => CBSA,
    "csa" => CSA,
    "metrodivision" => METDIV,
    "rails" => Rails,

    "cousub" => CountySubdivision,
    "tract" => Tract,
    "place" => Place,
    "consolidatedcity" => ConCity,
    "primarysecondaryroads" => PrimarySecondaryRoads,

    "areawater" => AreaWater,
    "linearwater" => LinearWater,
    "road" => Roads,

)
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
"""
    tigerdownload(type::String, year::Int=2024;
                  state::String="", county::String="",
                  output::String=pwd(), force::Bool=false,
                  verbose::Bool=false)

Download TIGER/Line shapefiles from the U.S. Census Bureau.

# Arguments
- `type::String`: Geography type, in any case. One of $(join(sort(collect(keys(GEOGRAPHY_TYPES))), ", ")).
- `year::Int=2024`: TIGER/Line release.

# Keyword Arguments
- `state::String=""`: State name, USPS abbreviation or two-digit FIPS code.
- `county::String=""`: County name or three-digit FIPS code. Requires `state`.
- `output::String=pwd()`: Directory where the ZIP archives are saved.
- `force::Bool=false`: If `true`, download files that already exist in `output`.
- `verbose::Bool=false`: If `true`, log each file checked or downloaded (county-level geographies only).

# Returns
- For national geographies, the path of the downloaded file.
- For state- and county-level geographies, `nothing`; the files are in `output`.

# Examples
```julia
# State boundaries for the entire US
tigerdownload("state")

# County subdivisions for California
tigerdownload("cousub", state="CA")

# Roads for Hennepin County, Minnesota
tigerdownload("road", state="MN", county="Hennepin")

# Custom output directory, downloading again files that exist
tigerdownload("county", output="/path/to/data", force=true)
```

# Notes
- Geography types have a scope: national (e.g. state, county), state-level (e.g. cousub, tract,
  place) or county-level (e.g. areawater, road).
- For national geographies, the `state` and `county` arguments are ignored.
- For state-level geographies, the `county` argument is ignored.
- For county-level geographies, both `state` and `county` are used when provided.
- If no state is specified for a state- or county-level geography, all states are downloaded.
- TIGER/Line shapefiles are downloaded as ZIP archives containing several files (.shp, .dbf, .prj, etc.).

# See Also
- [Census TIGER/Line Documentation](https://www.census.gov/geographies/mapping-files/time-series/geo/tiger-line-file.html)
"""
function tigerdownload(
    type::String, year::Int=2024;
    state::String="",
    county::String="",
    output::String=pwd(),
    force::Bool=false,
    verbose::Bool=false)

    type_lower = lowercase(type)
    if !haskey(GEOGRAPHY_TYPES, type_lower)
        throw(ArgumentError("Invalid type. Choose from: $(join(keys(GEOGRAPHY_TYPES), ", "))"))
    end

    # Get the type and create instance
    geo_type = GEOGRAPHY_TYPES[type_lower]
    geo = geo_type(year)  # No need to pass scope anymore, it's inherent in the type

    # Dispatch based on the type's hierarchy
    if geo isa NationalGeography
        if !isempty(state) || !isempty(county)
            @warn "State/county options ignored for national-level data"
        end
        download_shapefile(geo; output_dir=output, force=force)

    elseif geo isa StateGeography
        if !isempty(county)
            @warn "County option ignored for state-level data"
        end
        if isempty(state)
            @warn "No state specified - downloading all states"
        end
        state_arg = isempty(state) ? nothing : state
        download_shapefile(geo; state=state_arg, output_dir=output, force=force)

    elseif geo isa CountyGeography
        if isempty(state)
            @warn "No state specified - downloading all states"
        end
        if !isempty(county) && isempty(state)
            throw(ArgumentError("--county option requires --state to be specified"))
        end
        state_arg = isempty(state) ? nothing : state
        county_arg = isempty(county) ? nothing : county
        download_shapefile(geo; state=state_arg, county=county_arg, output_dir=output, 
            force=force, verbose=verbose)
    end
end
# --------------------------------------------------------------------------------------------------