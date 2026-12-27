type store
@module("idb-keyval") external createStore: (string, string) => store = "createStore"

@module("idb-keyval")
external getString: (string, store) => JsPromise.nativePromise<option<string>> = "get"

@module("idb-keyval")
external setString: (string, string, store) => JsPromise.nativePromise<unit> = "set"

@module("idb-keyval") external delete: (string, store) => JsPromise.nativePromise<unit> = "del"
@module("idb-keyval") external clear: store => JsPromise.nativePromise<unit> = "clear"
