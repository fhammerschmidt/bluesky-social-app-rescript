type user = {id: string}
@module("#/logger/sentry/lib") @scope("Sentry") external setUser: user => unit = "setUser"

// Count affected installations with the same device identity as app analytics.
let identifyDevice = async (existingDeviceId, deviceId) => {
  try {
    let id = switch existingDeviceId {
    | Nullable.Value(id) => id
    | _ => await deviceId
    }
    setUser({id: id})
  } catch {
  // Telemetry is optional; the application owns device-ID initialization.
  | _ => ()
  }
}
