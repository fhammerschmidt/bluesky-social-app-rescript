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

type iosConfig = {
  scheme?: string,
  associated?: associatedField,
  getShareUrl?: content => string,
  copyAndOpen?: bool,
  pasteFallback?: bool,
}

type androidConfig = {
  scheme?: string,
  packages?: array<string>,
  getShareUrl?: content => string,
  directShare?: bool,
}

type platform = {id: id, label: string, ios?: iosConfig, android?: androidConfig}
let \"SHARE_PLATFORMS": array<platform>
let getSharePlatform: id => platform

type nativeQueries = {
  iosSchemes: array<string>,
  androidPackages: array<string>,
  androidSchemes: array<string>,
}

let getNativeQueries: unit => nativeQueries
