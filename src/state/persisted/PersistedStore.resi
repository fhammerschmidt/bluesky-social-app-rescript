let defaults: PersistedSchema.t
let init: unit => promise<unit>
let get: PersistedSchema.Key.t<'a> => 'a
let readLatest: PersistedSchema.Key.t<'a> => 'a
let write: (PersistedSchema.Key.t<'a>, 'a) => promise<unit>
let onUpdate: (PersistedSchema.Key.t<'a>, 'a => unit) => unit => unit
let clearStorage: unit => promise<unit>
