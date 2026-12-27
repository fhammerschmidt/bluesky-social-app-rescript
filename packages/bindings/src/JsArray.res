// Native slice accepts numeric indices and performs JavaScript truncation.
@send external slice: (array<'a>, float, float) => array<'a> = "slice"

type count = {length: float}
@val @scope("Array") external fromLength: count => array<unknown> = "from"

// The JS comparator may return Infinity or NaN; retain native sort semantics.
@send external sort: (array<'a>, ('a, 'a) => float) => array<'a> = "sort"

// Array.from uses the native string iterator (Unicode code points).
@val @scope("Array") external fromString: string => array<string> = "from"

// Native Array.from materializes iterable elements, including sparse holes.
@val @scope("Array") external fromArray: array<'a> => array<'a> = "from"

@send external sortDefault: array<string> => array<string> = "sort"

@val @scope("Array") external fromLengthWith: (count, unit => 'a) => array<'a> = "from"
@new external newSparse: int => array<'a> = "Array"

@send external at: (array<'a>, int) => option<'a> = "at"
@send external atNullable: (array<'a>, float) => Nullable.t<'a> = "at"

// Native map retains sparse holes and the source array's own method behavior.
@send external map: (array<'a>, 'a => 'b) => array<'b> = "map"

@send external sliceAll: array<'a> => array<'a> = "slice"

@send external mapWithIndex: (array<'a>, ('a, int) => 'b) => array<'b> = "map"

// Native direct index with nullish absence; no bounds check or extra read.
@get_index @return(nullable) external getOptional: (array<'a>, int) => option<'a> = ""
@get_index external getNumberIndex: (array<'a>, float) => 'a = ""
@send external forEachWithIndex: (array<'a>, ('a, int) => unit) => unit = "forEach"

// Native numeric indices preserve the arithmetic/result of JavaScript pointer and animation calculations.
@get_index external getAtNumber: (array<'a>, float) => 'a = ""
@set_index external setAtNumber: (array<'a>, float, 'a) => unit = ""
@send external spliceRemoveAt: (array<'a>, float, float) => array<'a> = "splice"
@send external spliceInsertAt: (array<'a>, float, float, 'a) => array<'a> = "splice"
@get_index external getNullable: (array<'a>, int) => Nullable.t<'a> = ""
@get_index external getNullableNumber: (array<'a>, float) => Nullable.t<'a> = ""
@send external indexOfNullable: (array<'a>, Nullable.t<'a>) => int = "indexOf"
@send external filter: (array<'a>, 'a => bool) => array<'a> = "filter"
@send external join: (array<string>, string) => string = "join"
// Native find returns the original raw value, without option boxing or normalization.
@send external findRaw: (array<'a>, 'a => bool) => Nullable.t<'a> = "find"

@send external some: (array<'a>, 'a => bool) => bool = "some"

@val @scope("Array")
external fromLengthWithIndex: (count, (unknown, int) => 'a) => array<'a> = "from"

// Native filter forwards the index and original array to the predicate.
@send external filterWithSource: (array<'a>, ('a, int, array<'a>) => bool) => array<'a> = "filter"

@get external rawLength: array<'a> => float = "length"

// The production Babel generator tuple destructuring checks arrays and closes
// non-array iterators after the two requested values.
@module("@babel/runtime/helpers/slicedToArray")
external babelPair: (('a, 'b), @as(json`2`) _) => ('a, 'b) = "default"

// Read the Babel pair in source order without reversing its element getters.
@get_index external pairFirst: (('a, 'b), @as(json`0`) _) => 'a = ""
@get_index external pairSecond: (('a, 'b), @as(json`1`) _) => 'b = ""

module BabelHead = {
  type t<'a>

  @module("@babel/runtime/helpers/slicedToArray")
  external fromPair: (('a, 'b), @as(json`1`) _) => t<'a> = "default"

  @module("@babel/runtime/helpers/slicedToArray")
  external fromArray: (array<'a>, @as(json`1`) _) => t<'a> = "default"

  @get_index external read: (t<'a>, @as(json`0`) _) => 'a = ""
  @get_index external readNullable: (t<'a>, @as(json`0`) _) => Nullable.t<'a> = ""
}

@send external forEach: (array<'a>, 'a => 'b) => unit = "forEach"

@send @variadic external pushSpread: (array<'a>, array<'a>) => int = "push"

@send external flatMap: (array<'a>, 'a => array<'b>) => array<'b> = "flatMap"
@send external someWithIndex: (array<'a>, ('a, int) => bool) => bool = "some"

@module("@babel/runtime/helpers/slicedToArray")
external babelTriple: (('a, 'b, 'c), @as(json`3`) _) => ('a, 'b, 'c) = "default"

@get_index external tripleFirst: (('a, 'b, 'c), @as(json`0`) _) => 'a = ""
@get_index external tripleSecond: (('a, 'b, 'c), @as(json`1`) _) => 'b = ""
@get_index external tripleThird: (('a, 'b, 'c), @as(json`2`) _) => 'c = ""

// Native Array(length) accepts a JS number and throws for invalid lengths.
@val external sparseWithLength: float => array<'a> = "Array"

// Native iterator destructuring of a typed pair consumes the first value,
// then closes after the second. Keep the positional conversion private.
module IterablePair: {
  let second: (('first, Nullable.t<'second>)) => Nullable.t<'second>
} = {
  type value<'second>
  external asIterable: (('first, Nullable.t<'second>)) => Iterable.t<value<'second>> = "%identity"
  external secondValue: value<'second> => Nullable.t<'second> = "%identity"

  let second = pair => {
    let readFirst = ref(false)
    let result = ref(Nullable.undefined)
    for value of asIterable(pair) {
      if readFirst.contents {
        result := secondValue(value)
        break
      }
      readFirst := true
    }
    result.contents
  }
}

let readIterablePairSecond = IterablePair.second

@send @variadic
external spliceInsertSpread: (array<'a>, float, float, array<'a>) => array<'a> = "splice"

// Native concat receives one scalar value rather than a synthesized array.
@send external concatValue: (array<'a>, 'a) => array<'a> = "concat"

// Production Babel's rest destructuring converts the iterable, reads the
// first item and copies the converted array before slicing the rest.
@module("@babel/runtime/helpers/toArray")
external babelToArray: array<'a> => array<'a> = "default"

@module("@babel/runtime/helpers/arrayLikeToArray")
external babelArrayLikeToArray: array<'a> => array<'a> = "default"

@send external sliceFrom: (array<'a>, float) => array<'a> = "slice"

@send external every: (array<'a>, 'a => bool) => bool = "every"

@send external reduce: (array<'item>, ('acc, 'item) => 'acc, 'acc) => 'acc = "reduce"

// Native filter(Boolean) narrows absent object options while preserving the original callback identity.
type truthinessPredicate
@val external booleanPredicate: truthinessPredicate = "Boolean"
@send external filterPresent: (array<option<'a>>, truthinessPredicate) => array<'a> = "filter"

@send external flatMapWithIndex: (array<'a>, ('a, int) => array<'b>) => array<'b> = "flatMap"

// The caller checks Array.isArray on a foreign value before invoking includes.
@send external includesUnknown: (unknown, 'a) => bool = "includes"
