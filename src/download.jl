# ABOUTME: Download logic for Census TIGER/Line shapefiles
# ABOUTME: Dispatches on geography scope (national, state, county) to construct URLs and manage downloads

# --------------------------------------------------------------------------------------------------
macro conditional_log(verbose, level, message, params...)
    return quote
        if $(esc(verbose))
            @info $(esc(message)) $(map(esc, params)...)
        else
            @debug $(esc(message)) $(map(esc, params)...)
        end
    end
end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
const MAX_RETRIES = 3
const RETRY_BASE_DELAY = 2  # seconds

"""
    download_with_retry(url, output_path; max_retries=MAX_RETRIES)

Download a file with exponential backoff retry on transient failures.
Returns the output path on success, rethrows on persistent failure.
"""
function download_with_retry(url::String, output_path::String; max_retries::Int=MAX_RETRIES)
    for attempt in 1:max_retries
        try
            Downloads.download(url, output_path)
            return output_path
        catch e
            e isa InterruptException && rethrow(e)
            if attempt == max_retries
                rethrow(e)
            end
            delay = RETRY_BASE_DELAY * 2^(attempt - 1)
            @warn "Download attempt $attempt/$max_retries failed, retrying in $(delay)s" url=url
            sleep(delay)
            # Clean up partial download before retry
            isfile(output_path) && rm(output_path; force=true)
        end
    end
end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
# National scope (States, Counties nationally)
function download_shapefile(
    geo::T;
    output_dir::String=pwd(),
    force::Bool=false,
    verbose::Bool=false) where {T <: NationalGeography}

    geo_type = typeof(geo)
    filename = "tl_$(geo.year)_us_$(lowercase(tiger_name(geo_type))).zip"

    url = "https://www2.census.gov/geo/tiger/TIGER$(geo.year)/$(tiger_name(geo_type))/" * filename
    output_path = joinpath(output_dir, filename)

    if isfile(output_path) && !force
        @conditional_log verbose "File exists" path=output_path
        return output_path
    end

    try
        @conditional_log verbose "Downloading $(description(geo_type))" url=url
        mkpath(output_dir)
        download_with_retry(url, output_path)
        return output_path
    catch e
        @error "Download failed" exception=e
        rethrow(e)
    end
end
# --------------------------------------------------------------------------------------------------
#
#
# --------------------------------------------------------------------------------------------------
# State scope (CountySubdivisions, Places)
function download_shapefile(
    geo::T;
    state::Union{String, Integer, Nothing}=nothing,
    output_dir::String=pwd(),
    force::Bool=false,
    verbose::Bool=false) where T<:StateGeography

    # Get states to process
    if !isnothing(state)
        state_info = standardize_state_input(state)
        if isnothing(state_info)
            throw(ArgumentError("Invalid state identifier provided"))
        end
        states_to_process = [state_info]
    else
        @warn "No state specified - downloading all states"
        states_to_process = get_state_list()
        # County subdivisions are not published for the U.S. Minor Outlying Islands (FIPS 74)
        if geo isa CountySubdivision
            states_to_process = filter(s -> s[2] != "74", states_to_process)
        end
    end

    # Use the type of geo to get tiger_name
    geo_type = typeof(geo)
    base_url = "https://www2.census.gov/geo/tiger/TIGER$(geo.year)/$(tiger_name(geo_type))/"

    n_states = length(states_to_process)
    mkpath(output_dir)

    try
        # Process each state with total interrupt by user ...
        for (i, state_info) in enumerate(states_to_process)
            fips = state_info[2]
            state_name = state_info[3]
            n_states > 1 && @info "[$i/$n_states] $(state_name)"
            filename = "tl_$(geo.year)_$(fips)_$(lowercase(tiger_name(T))).zip"
            url = base_url * filename
            output_path = joinpath(output_dir, filename)

            if isfile(output_path) && !force
                @conditional_log verbose "File exists" state=state_name path=output_path
                continue
            end

            try
                @conditional_log verbose "Downloading" state=state_name url=url
                download_with_retry(url, output_path)
            catch e
                if e isa InterruptException
                    # Re-throw interrupt to be caught by outer try block
                    rethrow(e)
                end
                @error "Download failed" state=state_name exception=e
                continue
            end
        end
    catch e
        if e isa InterruptException
            @warn "Download process interrupted by user"
            # Optional: Clean up partially downloaded file
            try
                isfile(output_path) && rm(output_path)
            catch
                # Ignore cleanup errors
            end
            rethrow(e)  # This will exit the function
        end
        rethrow(e)  # Re-throw any other unexpected errors
    end

end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
# County scope (Tracts, WaterAreas)
function download_shapefile(
    geo::T;
    state::Union{String, Integer, Nothing}=nothing,
    county::Union{String, Integer, Nothing}=nothing,
    output_dir::String=pwd(),
    force::Bool=false,
    verbose::Bool=false) where {T <: CountyGeography}


    # Get states to process
    if !isnothing(state)
        state_info = standardize_state_input(state)
        if isnothing(state_info)
            throw(ArgumentError("Invalid state identifier: $state"))
        end
        states_to_process = [state_info]
    else
        @warn "No state specified - downloading all states"
        states_to_process = get_state_list()
    end

    # Track failures
    failed_downloads = String[]

    n_states = length(states_to_process)

    for (si, state_info) in enumerate(states_to_process)
        state_fips = state_info[2]
        state_name = state_info[3]

        # Get counties for this state
        counties = get_county_list(state_fips)

        # Filter for specific county if provided
        if !isnothing(county)
            county_info = standardize_county_input(county, state_fips)
            if isnothing(county_info)
                throw(ArgumentError("Invalid county identifier for $(state_name)"))
            end
            counties = [county_info]
        end

        n_counties = length(counties)
        state_label = n_states > 1 ? "[state $si/$n_states] " : ""

        for (ci, county_info) in enumerate(counties)
            county_fips = county_info[3]  # Assuming similar structure to state_info
            county_name = county_info[4]
            n_counties > 1 && @info "$(state_label)$(state_name): [$ci/$n_counties] $(county_name)"

            filename = "tl_$(geo.year)_$(state_fips)$(county_fips)_$(lowercase(tiger_name(geo))).zip"
            url = "https://www2.census.gov/geo/tiger/TIGER$(geo.year)/$(tiger_name(geo))/" * filename
            output_path = joinpath(output_dir, filename)

            if isfile(output_path) && !force
                @conditional_log verbose "File exists" state=state_name county=county_name path=output_path
                continue
            end

            try
                @conditional_log verbose "Downloading" state=state_name county=county_name url=url
                mkpath(output_dir)
                download_with_retry(url, output_path)
            catch e
                push!(failed_downloads, "$(state_name) - $(county_name)")
                @error "Download failed" state=state_name county=county_name exception=e
                continue
            end
        end
    end

    if !isempty(failed_downloads)
        @warn "Some downloads failed" failed_locations=failed_downloads
    end
end
# --------------------------------------------------------------------------------------------------


