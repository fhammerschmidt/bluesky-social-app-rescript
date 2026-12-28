@module("date-fns") external differenceInMinutes: (Date.t, Date.t) => float = "differenceInMinutes"

@module("date-fns") external differenceInSeconds: (float, Date.t) => float = "differenceInSeconds"

@module("date-fns") external isBefore: (Date.t, Date.t) => bool = "isBefore"
@module("date-fns") external subYears: (Date.t, int) => Date.t = "subYears"

@module("date-fns") external isToday: Date.t => bool = "isToday"
