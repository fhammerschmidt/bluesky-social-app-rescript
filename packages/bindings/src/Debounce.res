type indexPair = (int, int) => unit
@module("lodash.debounce") external indexPair: (indexPair, int) => indexPair = "default"
@send external cancelIndexPair: indexPair => unit = "cancel"

@module("lodash.debounce")
external unary: ('input => promise<'result>, int) => 'input => option<promise<'result>> = "default"

@module("lodash.debounce") external effect: ('input => unit, int) => 'input => unknown = "default"

type options = {leading: bool, trailing: bool}
type callback<'input> = 'input => unknown

@module("lodash.debounce")
external effectWithOptions: ('input => unit, float, options) => callback<'input> = "default"

@send external flushEffect: callback<'input> => unknown = "flush"

@module("lodash.debounce")
external noArgs: (unit => promise<'result>, int) => unit => option<promise<'result>> = "default"

@send
external cancelUnary: ('input => option<promise<'result>>) => unit = "cancel"
