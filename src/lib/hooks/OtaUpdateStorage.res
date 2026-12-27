type pendingUpdate = {attemptedAt: unknown, channel: string, updateId: string}
type attempt = {attemptedAt: float, channel: string, updateId: string}
@module("#/storage") @scope("device") external get: array<string> => option<pendingUpdate> = "get"
@module("#/storage") @scope("device") external set: (array<string>, attempt) => unit = "set"
@module("#/storage") @scope("device") external remove: array<string> => unit = "remove"
let recoveryKey = ["pendingOTAUpdate"]

type recoveryLog = {
  channel: string,
  attemptedUpdateId: string,
  currentUpdateId: option<string>,
  isEmergencyLaunch: bool,
  emergencyLaunchReason: Nullable.t<string>,
}

@module("#/logger") @scope("logger") external recoveryError: (string, recoveryLog) => unit = "error"
@module("#/logger") @scope("logger") external error: (string, {"error": string}) => unit = "error"

@module("#/logger") @scope("logger")
external safeError: (string, {"safeMessage": JsPromise.reason}) => unit = "error"

@module("#/logger") @scope("logger") external debug: string => unit = "debug"
