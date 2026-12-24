@module("#/lib/constants") external videoService: string = "VIDEO_SERVICE"
type clientOptions = {service: string, headers?: dict<string>}

@module("#/lib/lexClient")
external createLexClient: clientOptions => RescriptAtproto.Client.t = "createLexClient"

let createVideoEndpointUrl = (route, params) => {
  let url = Bindings.Url.make(videoService)
  Bindings.Url.setPathname(url, route)
  switch params {
  | Nullable.Value(params) if Bindings.JsValue.isTruthy(params) =>
    Bindings.NativeControl.forInKeys(params, key =>
      Bindings.Url.set(Bindings.Url.searchParams(url), key, Dict.getUnsafe(params, key))
    )
  | _ => ()
  }
  Bindings.Url.href(url)
}

// A non-refreshing single-use client scoped to the video service.
let createVideoServiceClient = token =>
  createLexClient({service: videoService, headers: dict{"authorization": `Bearer ${token}`}})

let createTokenlessVideoServiceClient = () => createLexClient({service: videoService})

let mimeToExt = mimeType =>
  switch mimeType {
  | "video/mp4" => "mp4"
  | "video/webm" => "webm"
  | "video/mpeg" => "mpeg"
  | "video/quicktime" => "mov"
  | "image/gif" => "gif"
  | _ => JsExn.throw(JsError.make(`Unsupported mime type: ${mimeType}`))
  }

let extToMime = ext =>
  switch String.toLowerCase(ext) {
  | "mp4" => "video/mp4"
  | "webm" => "video/webm"
  | "mpeg" => "video/mpeg"
  | "mov" => "video/quicktime"
  | "gif" => "image/gif"
  | _ => JsExn.throw(JsError.make(`Unsupported file extension: ${ext}`))
  }
