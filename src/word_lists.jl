const WORD_LIST_KINDS = ("articles", "indefinite_articles", "definite_articles", "prepositions", "pronouns", "stopwords")

# All word lists, keyed by "kind/EnglishName", e.g. "stopwords/English".
# The files are read when the package is precompiled, so the lists are stored in the package
# image: nothing is read at run time and compiled applications don't need the data directory.
const WORD_LISTS = let
  lists = Dict{String,Vector{String}}()
  for kind in WORD_LIST_KINDS
    dir = joinpath(@__DIR__, "..", "data", kind)
    include_dependency(dir)
    for file in readdir(dir)
      endswith(file, ".txt") || continue
      path = joinpath(dir, file)
      include_dependency(path)
      lists[kind * "/" * chopsuffix(file, ".txt")] = String[chomp(line) for line in readlines(path)]
    end
  end
  lists
end

function word_list(kind::String, @nospecialize(l::Language))
  key = kind * "/" * english_name(l)
  words = get(WORD_LISTS, key, nothing)
  isnothing(words) && error("No $kind list for $(english_name(l)): data/$key.txt does not exist")
  return words
end

for f in WORD_LIST_KINDS
  @eval begin
    function $(Symbol(f))(@nospecialize(l::Language))
      return word_list($f, l)
    end
  end

  # Deprecations
  @eval begin
    function $(Symbol(f))(l::Type{T}) where T <: Language
      Base.depwarn("Use of Languages as types is deprecated. Use instances.", Symbol(T))
      $(Symbol(f))(l())
    end
  end
end
