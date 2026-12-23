@module("unicode-segmenter/grapheme")
external split: string => Iterable.t<string> = "splitGraphemes"

@module("unicode-segmenter/grapheme") external count: string => int = "countGraphemes"
