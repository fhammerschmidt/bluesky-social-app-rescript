@module("date-fns") external differenceInMinutes: (Date.t, Date.t) => float = "differenceInMinutes"

@module("date-fns") external differenceInSeconds: (float, Date.t) => float = "differenceInSeconds"

@module("date-fns") external isBefore: (Date.t, Date.t) => bool = "isBefore"
@module("date-fns") external subYears: (Date.t, int) => Date.t = "subYears"

@module("date-fns") external isToday: Date.t => bool = "isToday"

type locale
type formatDistanceOptions = {addSuffix?: bool, includeSeconds?: bool, locale?: locale}

@module("date-fns")
external formatDistance: (Date.t, Date.t, formatDistanceOptions) => string = "formatDistance"

// Match the existing date-fns/format direct subpath for numeric timestamps.
@module("date-fns/format") external formatTimestamp: (float, string) => string = "format"

@module("date-fns") external subMinutes: (Date.t, int) => Date.t = "subMinutes"
@module("date-fns") external subDays: (Date.t, int) => Date.t = "subDays"
