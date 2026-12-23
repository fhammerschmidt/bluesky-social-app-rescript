module U = VideoComposerUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

type props = U.previewProps
type mediaError = {code: float, message: string}
type videoElement = {error: Nullable.t<mediaError>}
@get external currentTarget: JsxEvent.Media.t => videoElement = "currentTarget"
type logger
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, {"safeMessage": string}) => unit = "error"
@module("react") external settableBool: bool => (bool, bool => unit) = "useState"
let objectFit: JsxDOMStyle.t = {width: "100%", height: "100%", objectFit: "contain"}

let \"VideoPreview" = ({asset, video, clear}: props) => {
  let autoplayDisabled = U.useAutoplayDisabled()
  let (previewFailed, setPreviewFailed) = settableBool(false)
  <View style={Style.Array([U.ptXs])}>
    <U.ConstrainedImage aspectRatio={U.aspectRatio(asset)} minMobileAspectRatio={14. /. 9.}>
      <View style={U.previewContainer}>
        {video.mimeType == "image/gif"
          ? <img src={video.uri} style=objectFit alt="GIF" />
          : previewFailed
          ? <View style={Style.Array([Ui.flex1, Ui.justifyCenter, Ui.alignCenter, U.pxLg])}>
            <Ui.Text
              style={Style.Array([
                Ui.textSm,
                Ui.leadingSnug,
                U.textCenter,
                Style.Object(dict{"color": V.toUnknown("white")}),
              ])}
            >
              {Lingui.trans(
                Lingui.msg({
                  message: "This video can’t be previewed in your browser. It will still be uploaded.",
                }),
              )}
            </Ui.Text>
          </View>
          : <>
              <video
                src={video.uri}
                style=objectFit
                autoPlay={!autoplayDisabled}
                loop=true
                muted=true
                playsInline=true
                onError={e => {
                  // A preview failure must not remove the video or abort its upload.
                  let safeMessage = switch (e->currentTarget).error {
                  | Nullable.Value(error) => `code ${Float.toString(error.code)}: ${error.message}`
                  | _ => "unknown media error"
                  }
                  logger->logError("Video preview failed to render", {"safeMessage": safeMessage})
                  setPreviewFailed(true)
                }}
              />
              {autoplayDisabled ? U.playOverlay() : React.null}
            </>}
        <U.RemoveBtn onRemove=clear />
      </View>
    </U.ConstrainedImage>
  </View>
}

let \"VideoPreview" = React.component(\"VideoPreview")
