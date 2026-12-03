d = LanguageDetector()
opts(; whitelist=Language[], blacklist=Language[]) =
    Languages.LangDetectOptions(Languages.Trigram, whitelist, blacklist)
text = "Hello there my good friend, how are you doing today?"

@testset "white and black lists" begin
    @test d(text)[1] == Languages.English()
    @test d(text, opts(whitelist=Language[Languages.German()]))[1] == Languages.German()
    @test d(text, opts(blacklist=Language[Languages.English()]))[1] != Languages.English()
    @test d(text, Languages.LangDetectOptions(Languages.Trigram, nothing, nothing))[1] == Languages.English()
    # no allowed language for the script
    @test d(text, opts(whitelist=Language[Languages.Russian()])) == (nothing, Languages.LatinScript(), 0.0)
end

@testset "detector input and output" begin
    @test d(SubString("xx " * text, 4))[1] == Languages.English()
    @test_throws ArgumentError d("")
    @test d("12345 !?") == (nothing, nothing, 0)
    # Japanese with few kana characters: the script is returned alone, with its probability as confidence
    t = "の我们都是好朋友我们一起学"
    @test Languages.detect_script(t) == (Languages.HiraganaScript(), 0.5)
    @test d(t) == (Languages.Japanese(), Languages.HiraganaScript(), 0.5)
    @test_logs d(t)  # no log messages
end

@testset "names and codes of abstract Language values" begin
    for T in subtypes(Language)
        lang::Language = T()
        @test english_name(lang) == english_name(T)
        @test name(lang) == name(T)
        @test isocode(lang) == isocode(T)
    end
    struct UnknownLanguage <: Language end
    @test_throws ArgumentError isocode(UnknownLanguage())
end

@testset "word lists" begin
    lang::Language = Languages.German()
    @test stopwords(lang) === stopwords(Languages.German())
    @test stopwords(Languages.German) == stopwords(Languages.German())  # deprecated type argument
    @test_throws ErrorException articles(Languages.Mandarin())
end

@testset "trigram models" begin
    @test Languages.trigram_models isa Dict{String,Dict{String,Vector{String}}}
    @test sort!(collect(keys(Languages.trigram_models))) == ["Arabic", "Cyrillic", "Devanagari", "Ethiopic", "Hebrew", "Latin"]
    @test all(length(t) == 300 for m in values(Languages.trigram_models) for t in values(m))
end
