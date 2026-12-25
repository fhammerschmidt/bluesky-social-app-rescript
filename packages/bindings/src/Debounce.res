type indexPair = (int, int) => unit
@module("lodash.debounce") external indexPair: (indexPair, int) => indexPair = "default"
@send external cancelIndexPair: indexPair => unit = "cancel"

@module("lodash.debounce")
external unary: ('input => promise<'result>, int) => 'input => option<promise<'result>> = "default"

@module("lodash.debounce") external effect: ('input => unit, int) => 'input => unknown = "default"
