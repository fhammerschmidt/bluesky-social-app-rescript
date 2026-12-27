@val @scope("Date") external parse: string => float = "parse"

@new external clone: Date.t => Date.t = "Date"
@send external getMinutesFloat: Date.t => float = "getMinutes"
@send external setMinutesFloat: (Date.t, float) => unit = "setMinutes"

@new external makeWithYMDNumeric: (float, float, float) => Date.t = "Date"

@unboxed type value = Text(string) | Date(Date.t)

@new external fromValue: value => Date.t = "Date"
