// Native slice accepts numeric indices and performs JavaScript truncation.
@send external slice: (array<'a>, float, float) => array<'a> = "slice"

type count = {length: float}
@val @scope("Array") external fromLength: count => array<unknown> = "from"
