type dimensions = {width: float, height: float}

type imgproxyPreset = [
  | #default
  | #avatar_thumbnail
  | #avatar
  | #banner
  | #feed_fullsize
  | #feed_thumbnail
  | #download
]

let extractDataUriMime: string => string
let getResizedDimensions: (dimensions, float) => dimensions
let getDataUriSize: string => float
let isUriImage: string => bool
let blobToDataUri: Bindings.BrowserMedia.blob => promise<string>
let convertCdnPreset: (string, imgproxyPreset) => string
