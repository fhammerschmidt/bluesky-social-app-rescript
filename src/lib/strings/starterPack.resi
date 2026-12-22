type parsed = {name: string, rkey: string}
type creator = {did: string}
type starterPackView = {uri: string, creator: creator}

@unboxed
type didOrStarterPack = Did(string) | StarterPack(starterPackView)

type uriArgs = {did: string, rkey: string}

let createStarterPackLinkFromAndroidReferrer: string => Null.t<string>
let parseStarterPackUri: Nullable.t<string> => Null.t<parsed>
let createStarterPackGooglePlayUri: (Nullable.t<string>, Nullable.t<string>) => Null.t<string>
let httpStarterPackUriToAtUri: Nullable.t<string> => Null.t<string>
let getStarterPackOgCard: (didOrStarterPack, option<string>) => string
let createStarterPackUri: uriArgs => RescriptAtproto.AtUri.uriString
let startUriToStarterPackUri: string => string
