let fromUri: (string, Nullable.t<string>) => promise<ExpoImagePicker.asset>
let fromFile: ExpoFileSystem.browserFile => promise<ExpoImagePicker.asset>
let hasWebCodecs: unit => bool
