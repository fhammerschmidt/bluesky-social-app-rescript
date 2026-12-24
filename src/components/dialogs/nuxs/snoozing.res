type storage
@module("#/storage") external device: storage = "device"
@send external read: (storage, array<string>) => Nullable.t<string> = "get"
@send external write: (storage, array<string>, option<string>) => unit = "set"
@module("#/env") external isDev: bool = "IS_DEV"
let snoozeSeconds = isDev ? 10. : 10800.
let snooze = () => device->write(["lastNuxDialog"], Some(Date.make()->Date.toISOString))
let unsnooze = () => device->write(["lastNuxDialog"], None)

let isSnoozed = () =>
  switch device->read(["lastNuxDialog"]) {
  | Nullable.Value(lastNuxDialog) if lastNuxDialog != "" =>
    let last = Date.fromString(lastNuxDialog)
    let now = Date.make()
    now->Date.getTime -. last->Date.getTime < snoozeSeconds *. 1000.
  | _ => false
  }
