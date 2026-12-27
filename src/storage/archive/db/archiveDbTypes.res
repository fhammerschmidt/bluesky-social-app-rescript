// The native implementation is synchronous; IndexedDB returns real Promises.
// These unboxed cases preserve both JavaScript representations across the family.
@unboxed
type read =
  Found(string) | @as(undefined) Missing | PendingRead(JsPromise.nativePromise<option<string>>)

@unboxed type write = | @as(undefined) Done | PendingWrite(JsPromise.nativePromise<unit>)

type t = {
  get: string => read,
  set: (string, string) => write,
  delete: string => write,
  clear: unit => write,
}

type input = {id: string}

// Only use these helpers under `await`: the native JS await operation handles
// raw values and Promises identically without a synthetic wrapper.
external awaitRead: read => promise<option<string>> = "%identity"
external awaitWrite: write => promise<unit> = "%identity"
