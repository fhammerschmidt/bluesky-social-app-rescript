// JS slice coerces a numeric endpoint at the native boundary.
@send external sliceFrom: (string, float) => string = "slice"
@send external slice: (string, float, float) => string = "slice"
