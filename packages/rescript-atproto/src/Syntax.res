@module("@atproto/syntax") external toDatetimeString: Date.t => string = "toDatetimeString"

@module("@atproto/syntax")
external normalizeDatetimeAlways: string => string = "normalizeDatetimeAlways"

type languageTag = {language?: string}

@module("@atproto/syntax") @return(nullable)
external parseLanguageString: string => option<languageTag> = "parseLanguageString"
