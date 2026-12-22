type profileLink = {
  url: string,
  mutable title?: string,
  mutable icon?: RescriptAtproto.BlobRef.t,
  mutable iconUrl?: string,
  uri?: string,
  cid?: string,
}

let maxProfileLinks = 10
let maxTitleLength = 30
