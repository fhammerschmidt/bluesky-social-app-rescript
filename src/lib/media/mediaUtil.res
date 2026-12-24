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

let extractDataUriMime = uri =>
  uri->String.substring(~start=uri->String.indexOf(":") + 1, ~end=uri->String.indexOf(";"))

let getResizedDimensions = (originalDims, maxDimension) => {
  if originalDims.width <= maxDimension && originalDims.height <= maxDimension {
    originalDims
  } else {
    let ratio = Math.min(maxDimension / originalDims.width, maxDimension / originalDims.height)
    {width: Math.round(originalDims.width * ratio), height: Math.round(originalDims.height * ratio)}
  }
}

// Fairly accurate estimate without decoding the URI.
let getDataUriSize = uri => Math.round(Int.toFloat(String.length(uri)) * 3. / 4.)
let isUriImage = uri => /\.(jpg|jpeg|png|webp).*$/->RegExp.test(uri)

let blobToDataUri = blob =>
  Promise.make((resolve, reject) => {
    let reader = Bindings.BrowserMedia.fileReader()
    Bindings.BrowserMedia.setReaderLoadEnd(reader, () => {
      if typeof(Bindings.BrowserMedia.readerResult(reader)) == #string {
        resolve(Bindings.BrowserMedia.readerStringResult(reader))
      } else {
        reject(Bindings.JsValue.toUnknown(JsError.make("Failed to read blob")))
      }
    })
    Bindings.BrowserMedia.setReaderError(reader, reject)
    Bindings.BrowserMedia.readAsDataUrl(reader, blob)
  })

// Capture groups rather than lookbehinds for older Safari.
// https://bugs.webkit.org/show_bug.cgi?id=174931
let imgproxyPresetRegex = /(\/img\/)(default|avatar_thumbnail|avatar|banner|feed_fullsize|feed_thumbnail|download)(\/)/

let convertCdnPreset = (uri, preset: imgproxyPreset) =>
  uri->String.replaceRegExp(imgproxyPresetRegex, `$1${(preset :> string)}$3`)
