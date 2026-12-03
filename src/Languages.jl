module Languages
using InteractiveUtils

	export Language
	export english_name, isocode, name, detect
	export articles, definite_articles, indefinite_articles
	export prepositions
	export pronouns
	export stopwords
	export LanguageDetector
	export list_languages

	include("types.jl")
	include("utils.jl")
	include("word_lists.jl")
	include("trigram_models.jl")
	include("whatlang.jl")

	# Trigram profiles of the supported languages, by script name and language ISO code.
	# Built when the package is precompiled: nothing is read or parsed at load time.
	const trigram_models = let
		models = Dict{String, Dict{String, Vector{String}}}()
		for (script, lang, trigrams) in TRIGRAM_DATA
			isnothing(from_code(lang)) && continue  # store only supported languages
			get!(Dict{String, Vector{String}}, models, script)[lang] = String.(split(trigrams, '|'))
		end
		models
	end

	## Deprecations
	@Base.deprecate_binding EnglishLanguage English
	@Base.deprecate_binding GermanLanguage German

end
