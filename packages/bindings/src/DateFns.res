@module("date-fns") external differenceInMinutes: (Date.t, Date.t) => float = "differenceInMinutes"

@module("date-fns") external differenceInSeconds: (float, Date.t) => float = "differenceInSeconds"
