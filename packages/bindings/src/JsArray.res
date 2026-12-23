// Native slice accepts numeric indices and performs JavaScript truncation.
@send external slice: (array<'a>, float, float) => array<'a> = "slice"
