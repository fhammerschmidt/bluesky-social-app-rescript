type indexPair = (int, int) => unit
@module("lodash.debounce") external indexPair: (indexPair, int) => indexPair = "default"
@send external cancelIndexPair: indexPair => unit = "cancel"
