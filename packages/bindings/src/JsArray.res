// Native slice accepts numeric indices and performs JavaScript truncation.
@send external slice: (array<'a>, float, float) => array<'a> = "slice"

type count = {length: float}
@val @scope("Array") external fromLength: count => array<unknown> = "from"

// The JS comparator may return Infinity or NaN; retain native sort semantics.
@send external sort: (array<'a>, ('a, 'a) => float) => array<'a> = "sort"

// Array.from uses the native string iterator (Unicode code points).
@val @scope("Array") external fromString: string => array<string> = "from"
