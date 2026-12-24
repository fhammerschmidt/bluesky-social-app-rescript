module Client = RescriptAtproto.Client
module Value = Bindings.JsValue
module Lingui = Bindings.Lingui

type tokenOptions = {
  client: Client.t,
  dispatchUrl: option<Bindings.Url.input>,
  aud: option<string>,
  lxm: string,
  exp: option<float>,
}

type tokenParams = {aud: string, lxm: string, exp: option<float>}
type tokenResponse = {token: string}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external serviceAuth: Client.method<tokenParams, tokenResponse> = "getServiceAuth"

@module("#/lib/constants") external videoServiceDid: string = "VIDEO_SERVICE_DID"
type limits = {canUpload: bool, message: Nullable.t<string>}
@get external limitMessage: limits => string = "message"

@module("#/lexicons") @scope(("app", "bsky", "video"))
external getUploadLimits: Client.method<unit, limits> = "getUploadLimits"

@module("#/lib/media/video/errors") @instanceOf("UploadLimitError")
type uploadLimitError = private JsError.t

@module("#/lib/media/video/errors") @new
external uploadLimitError: string => uploadLimitError = "UploadLimitError"

let toIntegerExp = exp => {
  if !Value.isFiniteNumber(exp) {
    JsExn.throw(JsError.make(`Invalid service auth exp: ${Value.toString(exp)}`))
  }
  Math.floor(exp)
}

let getServiceAuthToken = async (options: tokenOptions) => {
  let client = options.client
  let dispatchUrl = options.dispatchUrl
  let aud = options.aud
  let lxm = options.lxm
  let exp = options.exp
  let aud = switch aud {
  | Some(aud) if Value.isTruthy(aud) => aud
  | _ =>
    switch dispatchUrl {
    | Some(dispatchUrl) if Value.isTruthy(dispatchUrl) =>
      switch UrlHelpers.getServiceAuthAudFromUrl(dispatchUrl) {
      | Null.Value(aud) if Value.isTruthy(aud) => aud
      | _ => JsExn.throw(JsError.make("Agent does not have a PDS URL"))
      }
    | _ => JsExn.throw(JsError.make("Missing service auth audience: no aud or dispatchUrl"))
    }
  }
  let {token} = await Client.call(
    client,
    serviceAuth,
    {aud, lxm, exp: exp->Option.map(toIntegerExp)},
  )
  token
}

let serviceAuthTtlSec = 60. * 30.
let \"SERVICE_AUTH_TTL_SEC" = serviceAuthTtlSec

let serviceAuthExp = ttlSec =>
  Math.floor(Date.now() / 1000.) + Math.floor(ttlSec->Option.getOr(serviceAuthTtlSec))

let getVideoUploadLimits = async (client, i18n) => {
  let token = await getServiceAuthToken({
    client,
    lxm: "app.bsky.video.getUploadLimits",
    aud: Some(videoServiceDid),
    dispatchUrl: None,
    exp: None,
  })
  let videoClient = VideoUtil.createVideoServiceClient(token)
  let limits = await Client.callWithoutParams(
    videoClient,
    getUploadLimits,
  )->Bindings.JsPromise.catchMap(error =>
    switch error {
    | Bindings.JsPromise.Error(error) => JsExn.throw(uploadLimitError(JsError.message(error)))
    | _ => Bindings.NativeControl.raiseReason(error)
    }
  )
  if !Value.isTruthy(limits.canUpload) {
    let message = Value.isTruthy(limits.message)
      ? limitMessage(limits)
      : Lingui.translate(
          i18n,
          Lingui.msgTag`You have temporarily reached the limit for video uploads. Please try again later.`,
        )
    JsExn.throw(uploadLimitError(message))
  }
}
