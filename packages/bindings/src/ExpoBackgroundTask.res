type result = | @as(1) Success | @as(2) Failed
type options = {minimumInterval: float}

@module("expo-task-manager")
external defineTask: (string, unit => promise<result>) => unit = "defineTask"

@module("expo-background-task")
external register: (string, options) => promise<unit> = "registerTaskAsync"

@module("expo-background-task") external unregister: string => promise<unit> = "unregisterTaskAsync"
