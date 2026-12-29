type store
type options = {id: string}
let \"Storage": options => store
let device: store
let account: store
// Legacy dynamic scope-array API, exposed for the existing typed JS callers.
let useStorage: (store, array<string>) => (option<unknown>, unknown => unit)

module Device: {
  let get: StorageKeys.Device.key<'value> => option<'value>
  let getNullable: StorageKeys.Device.key<'value> => Nullable.t<'value>
  let getRaw: StorageKeys.Device.key<'value> => option<string>
  let set: (StorageKeys.Device.key<'value>, 'value) => unit
  let remove: StorageKeys.Device.key<'value> => unit
  let useValue: StorageKeys.Device.key<'value> => (option<'value>, 'value => unit)
}

module Account: {
  let get: (string, StorageKeys.Account.key<'value>) => option<'value>
  let getRaw: (string, StorageKeys.Account.key<'value>) => option<string>
  let set: (string, StorageKeys.Account.key<'value>, 'value) => unit
  let remove: (string, StorageKeys.Account.key<'value>) => unit
  let useValue: (string, StorageKeys.Account.key<'value>) => (option<'value>, 'value => unit)
}
