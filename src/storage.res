type options = {id: string}

// The legacy TS consumers still call these methods with the original scope
// arrays. Keep unchecked JSON deserialization private to the storage boundary;
// the typed Device/Account API below constrains keys and values together.
type store = {
  sep: string,
  store: MmkvStorage.t,
  set: 'value. (array<string>, 'value) => unit,
  getRaw: array<string> => option<string>,
  get: 'value. array<string> => option<'value>,
  remove: array<string> => unit,
  removeMany: (array<string>, array<string>) => unit,
  removeAll: unit => unit,
  addOnValueChangedListener: (array<string>, unit => unit) => MmkvStorage.subscription,
}

type envelope<'value> = {data: 'value}
@get external data: unknown => option<'value> = "data"

let create = ({id}: options) => {
  let store = MmkvStorage.make({id: id})
  let sep = ":"
  let rec instance: store = {
    sep,
    store,
    set: (scopes, value) =>
      MmkvStorage.set(
        store,
        scopes->Array.join(sep),
        JsObject.stringify(JsValue.toUnknown({data: value})),
      ),
    getRaw: scopes => MmkvStorage.getString(store, scopes->Array.join(sep)),
    get: scopes =>
      switch instance.getRaw(scopes) {
      | Some(raw) if raw !== "" => JsObject.parseUnknown(raw)->data
      | _ => None
      },
    remove: scopes => MmkvStorage.delete(store, scopes->Array.join(sep)),
    removeMany: (scopes, keys) =>
      keys->Array.forEach(key => instance.remove(Array.concat(scopes, [key]))),
    removeAll: () => MmkvStorage.clearAll(store),
    addOnValueChangedListener: (scopes, callback) =>
      MmkvStorage.addOnValueChangedListener(store, key => {
        if key == scopes->Array.join(sep) {
          callback()
        }
      }),
  }
  instance
}

let \"Storage" = create

let device = create({id: "bsky_device"})
let account = create({id: "bsky_account"})

let useStorage = (storage, scopes) => {
  let (value, dispatch) = ReactState.useLazyDataDispatchState(() => storage.get(scopes))
  let setValue = ReactState.dispatchValue(dispatch)
  React.useEffect2(() => {
    let sub = storage.addOnValueChangedListener(scopes, () => setValue(storage.get(scopes)))
    Some(() => MmkvStorage.removeListener(sub))
  }, (storage, scopes))
  let setter = React.useCallback2(value => {
    ReactState.dispatchOptionalData(dispatch)(value)
    storage.set(scopes, value)
  }, (storage, scopes))
  (value, setter)
}

module Device = {
  let get = key => device.get([StorageKeys.Device.name(key)])
  let getNullable = key => Nullable.fromOption(get(key))
  let getRaw = key => device.getRaw([StorageKeys.Device.name(key)])
  let set = (key, value) => device.set([StorageKeys.Device.name(key)], value)
  let remove = key => device.remove([StorageKeys.Device.name(key)])

  let useValue = key => {
    let scopes = React.useMemo1(() => [StorageKeys.Device.name(key)], [key])
    useStorage(device, scopes)
  }
}

module Account = {
  let get = (did, key) => account.get([did, StorageKeys.Account.name(key)])
  let getRaw = (did, key) => account.getRaw([did, StorageKeys.Account.name(key)])
  let set = (did, key, value) => account.set([did, StorageKeys.Account.name(key)], value)
  let remove = (did, key) => account.remove([did, StorageKeys.Account.name(key)])

  let useValue = (did, key) => {
    let scopes = React.useMemo2(() => [did, StorageKeys.Account.name(key)], (did, key))
    useStorage(account, scopes)
  }
}

@val external dev: bool = "__DEV__"
type window
@val external window: window = "window"
type debugStores = {device: store, account: store}
@set external setDebugStores: (window, debugStores) => unit = "bsky_storage"

if dev && typeof(window) != #undefined {
  setDebugStores(window, {device, account})
}
