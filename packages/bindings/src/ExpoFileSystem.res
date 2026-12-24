type file
@module("expo-file-system") @new external make: string => file = "File"
@get external exists: file => bool = "exists"
@send external arrayBuffer: file => promise<Nullable.t<ArrayBuffer.t>> = "arrayBuffer"
@send external delete: file => unit = "delete"

// Browser File uses the DOM Blob API, independent of the Expo native File.
@notUndefined
type browserFile

@send external browserArrayBuffer: browserFile => promise<Nullable.t<ArrayBuffer.t>> = "arrayBuffer"

@get external uri: file => string = "uri"
@get external size: file => float = "size"
type handle
@send external openHandle: file => handle = "open"
@set external setOffset: (handle, float) => unit = "offset"
@send external readBytesSync: (handle, float) => Uint8Array.t = "readBytesSync"
@send external closeHandle: handle => unit = "close"
type directory
type directoryOptions = {idempotent: bool, intermediates: bool}
@module("expo-file-system") @scope("Paths") external cache: directory = "cache"

@module("expo-file-system") @new
external makeDirectory: (directory, string) => directory = "Directory"

@module("expo-file-system") @new external makeChildFile: (directory, string) => file = "File"
@get external directoryUri: directory => string = "uri"
@send external createDirectory: (directory, directoryOptions) => unit = "create"
@send external move: (file, file) => promise<unit> = "move"

@get external browserName: browserFile => string = "name"
@get external browserMimeType: browserFile => string = "type"

@module("expo-file-system") @scope("Paths")
external availableDiskSpace: float = "availableDiskSpace"

@module("expo-file-system") @instanceOf("File") type listedFile = private file
@module("expo-file-system") @instanceOf("Directory") type listedDirectory = private directory
@unboxed type directoryItem = ListedFile(listedFile) | ListedDirectory(listedDirectory)
@module("expo-file-system") @scope("Paths") external document: directory = "document"

@module("expo-file-system") @new
external makeDirectory3: (directory, string, string) => directory = "Directory"

@get external directoryExists: directory => bool = "exists"
@send external list: directory => array<directoryItem> = "list"
@get external name: file => string = "name"
