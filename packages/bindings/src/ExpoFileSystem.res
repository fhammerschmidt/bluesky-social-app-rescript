type file
@module("expo-file-system") @new external make: string => file = "File"
@get external exists: file => bool = "exists"
@send external arrayBuffer: file => promise<Nullable.t<ArrayBuffer.t>> = "arrayBuffer"
@send external delete: file => unit = "delete"

// Browser File uses the DOM Blob API, independent of the Expo native File.
type browserFile
@send external browserArrayBuffer: browserFile => promise<Nullable.t<ArrayBuffer.t>> = "arrayBuffer"
