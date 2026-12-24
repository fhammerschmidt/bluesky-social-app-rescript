let normalizePath: string => string
let safeDelete: string => unit
let getImageDim: string => promise<MediaUtil.dimensions>

let moveToPermanentPath: (
  string,
  string,
  option<Bindings.ExpoFileSystem.directory>,
) => promise<string>

let prepareShareDirectory: unit => Bindings.ExpoFileSystem.directory
let withTempFile: (string, string, string => promise<'a>) => promise<'a>
let extFromMime: Nullable.t<string> => option<string>
