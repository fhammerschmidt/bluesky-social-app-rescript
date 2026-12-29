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

@notUndefined
type directory

type directoryOptions = {idempotent?: bool, intermediates?: bool, overwrite?: bool}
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

// Native file-path and directory operations used by image/file lifecycles.
type pathInfo = {exists: bool, isDirectory: Null.t<bool>}
@module("expo-file-system") @scope("Paths") external info: string => pathInfo = "info"
@module("expo-file-system") @new external directoryFromUri: string => directory = "Directory"
@send external deleteDirectory: directory => unit = "delete"
@get external itemUri: directoryItem => string = "uri"
@send external copy: (file, file) => promise<unit> = "copy"

type fileWriteOptions = {encoding?: [#utf8 | #base64], append?: bool}

@module("expo-file-system") @scope("EncodingType")
external base64Encoding: [#utf8 | #base64] = "Base64"

@send external writeString: (file, string, fileWriteOptions) => promise<unit> = "write"

@get external fileMimeType: file => Nullable.t<string> = "type"
type downloadOptions = {idempotent: bool, signal: Abort.signal}

@module("expo-file-system") @scope("File")
external download: (string, directory, downloadOptions) => promise<file> = "downloadFileAsync"

@module("expo-file-system") @scope("Directory")
external pickDirectory: unit => promise<directory> = "pickDirectoryAsync"

@send external createFile: (directory, string, string) => file = "createFile"

@send external createEmptyDirectory: directory => unit = "create"
@send external createEmptyFile: file => unit = "create"
@send external writeDefault: (file, string) => unknown = "write"

@get external itemName: directoryItem => string = "name"
@send external browserText: browserFile => promise<string> = "text"
