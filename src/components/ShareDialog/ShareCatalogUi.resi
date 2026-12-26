// The catalog is also loaded directly by app.config.js before application compilation.
type id = [
  | #messages
  | #whatsapp
  | #discord
  | #telegram
  | #signal
  | #germ
  | #email
  | #gmail
  | #facebook
  | #messenger
  | #line
  | #snapchat
  | #reddit
  | #x
  | #threads
]

type content = {url: string, title: string}
type associatedField = [#germ]
type associated

type iosConfig = {
  scheme: Nullable.t<string>,
  associated: Nullable.t<associatedField>,
  copyAndOpen: Nullable.t<bool>,
  pasteFallback: Nullable.t<bool>,
  getShareUrl: content => string,
}

type androidConfig = {
  scheme: Nullable.t<string>,
  packages: Nullable.t<array<string>>,
  directShare: Nullable.t<bool>,
  getShareUrl: content => string,
}

type platform = {
  id: id,
  label: string,
  ios: Nullable.t<iosConfig>,
  android: Nullable.t<androidConfig>,
}

@module("#/components/ShareDialog/catalog") external platforms: array<platform> = "SHARE_PLATFORMS"

@module("#/components/ShareDialog/catalog")
external getPlatform: id => platform = "getSharePlatform"

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@get external associated: ProfileModeration.view => Nullable.t<associated> = "associated"
@get_index external associatedValue: (associated, associatedField) => unknown = ""
