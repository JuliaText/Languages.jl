const LanguageInfo = @NamedTuple{english_name::String, name::String, isocode::String}

# Names and codes of the languages defined in this package, computed when it is precompiled
const LANGUAGE_INFO = Dict{DataType,LanguageInfo}(
    T => (english_name=english_name(T), name=name(T), isocode=isocode(T)) for T in subtypes(Language))

function language_info(@nospecialize(lang::Language))::LanguageInfo
    info = get(LANGUAGE_INFO, typeof(lang)::DataType, nothing)
    isnothing(info) && throw(ArgumentError(
        "$(typeof(lang)) is not defined in Languages.jl: define `english_name`, `name` and `isocode` for its instances"))
    return info
end

# Codes of the languages defined in this package
const LANGUAGE_CODES = String[LANGUAGE_INFO[T].isocode for T in subtypes(Language)]

"""
    list_languages()
This returns information about all the supported languages.
"""
list_languages() = copy(LANGUAGE_CODES)
