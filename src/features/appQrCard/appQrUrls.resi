@tag("type")
type appQrContext =
  | @as("post") Post({name: string, rkey: string})
  | @as("profile") Profile({name: string})

type params = {name: Nullable.t<string>, rkey: Nullable.t<string>}
type openType = [#post | #profile]

let getAppQrContext: (string, Nullable.t<params>) => Null.t<appQrContext>
let getAppQrUrl: appQrContext => string
let getAppQrOpenType: string => Null.t<openType>
let getAppQrInstallType: string => Null.t<openType>
