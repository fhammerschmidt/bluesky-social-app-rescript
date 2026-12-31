// Count affected installations with the same device identity as app analytics.
let identifyDevice = async (existingDeviceId, deviceId) => {
  try {
    let id = switch existingDeviceId {
    | Nullable.Value(id) => id
    | _ => await deviceId
    }
    SentryRuntime.\"Sentry".setUser({id: id})->ignore
  } catch {
  // Telemetry is optional; the application owns device-ID initialization.
  | _ => ()
  }
}
