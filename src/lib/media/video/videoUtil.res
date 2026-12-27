@module("#/lib/constants") external videoService: string = "VIDEO_SERVICE"

let createVideoEndpointUrl = (route, params) => {
  let url = Url.make(videoService)
  Url.setPathname(url, route)
  switch params {
  | Nullable.Value(params) if JsValue.isTruthy(params) =>
    NativeControl.forInKeys(params, key =>
      Url.set(Url.searchParams(url), key, Dict.getUnsafe(params, key))
    )
  | _ => ()
  }
  Url.href(url)
}

// A non-refreshing single-use client scoped to the video service.
let createVideoServiceClient = token =>
  LexClient.createLexClient(
    RescriptAtproto.Client.Factory.fromAgentConfig({
      service: videoService,
      headers: Fetch.HeaderRecord(dict{"authorization": `Bearer ${token}`}),
    }),
    None,
  )

let createTokenlessVideoServiceClient = () =>
  LexClient.createLexClient(
    RescriptAtproto.Client.Factory.fromAgentConfig({service: videoService}),
    None,
  )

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
