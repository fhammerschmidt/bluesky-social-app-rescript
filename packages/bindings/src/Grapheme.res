@module("unicode-segmenter/grapheme")
external split: string => Iterable.t<string> = "splitGraphemes"
