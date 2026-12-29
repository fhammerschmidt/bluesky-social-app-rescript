type store
@module("idb-keyval") external createStore: (string, string) => store = "createStore"

@module("idb-keyval")
external getString: (string, store) => JsPromise.nativePromise<option<string>> = "get"

@module("idb-keyval")
external setString: (string, string, store) => JsPromise.nativePromise<unit> = "set"

@module("idb-keyval") external delete: (string, store) => JsPromise.nativePromise<unit> = "del"
@module("idb-keyval") external clear: store => JsPromise.nativePromise<unit> = "clear"

// Typed structured-clone values in a user-owned IndexedDB store.
@module("idb-keyval") external get: (string, store) => promise<Nullable.t<'value>> = "get"
@module("idb-keyval") external set: (string, 'value, store) => promise<unit> = "set"
@module("idb-keyval") external deleteValue: (string, store) => promise<unit> = "del"
@module("idb-keyval") external keys: store => promise<array<string>> = "keys"
