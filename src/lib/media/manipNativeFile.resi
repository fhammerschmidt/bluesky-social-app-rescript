let normalizePath: string => string
let safeDelete: string => unit
let getImageDim: string => promise<MediaUtil.dimensions>

let moveToPermanentPath: (string, string, option<ExpoFileSystem.directory>) => promise<string>

let prepareShareDirectory: unit => ExpoFileSystem.directory
let withTempFile: (string, string, string => promise<'a>) => promise<'a>
let extFromMime: Nullable.t<string> => option<string>
