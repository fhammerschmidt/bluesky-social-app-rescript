@val @scope("Date") external parse: string => float = "parse"

@new external clone: Date.t => Date.t = "Date"
@send external getMinutesFloat: Date.t => float = "getMinutes"
@send external setMinutesFloat: (Date.t, float) => unit = "setMinutes"

@new external makeWithYMDNumeric: (float, float, float) => Date.t = "Date"

@unboxed type value = Text(string) | Date(Date.t)

@new external fromValue: value => Date.t = "Date"

// Intl and the Date constructor accept both timestamp and string/Date inputs.
@unboxed
type timeInput = Timestamp(float) | DateString(string) | DateObject(Date.t)

@new external fromTimeInput: timeInput => Date.t = "Date"

// Preserve the native NaN result for an invalid Date, rather than integer
// arithmetic coercing it to a valid-looking calendar part.
@send external getFullYearFloat: Date.t => float = "getFullYear"
@send external getMonthFloat: Date.t => float = "getMonth"
@send external getDateFloat: Date.t => float = "getDate"
@send external setFullYearFloat: (Date.t, float) => float = "setFullYear"
