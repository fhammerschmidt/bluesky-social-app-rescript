module U = VideoComposerUi
module V = Bindings.JsValue
module Style = Bindings.NativeStyle

type props = U.backdropProps
let \"RQKEY" = "video-thumbnail"
let clearThumbnailCache = (_: U.queryClient) => ()
@module("#/alf") external flattenToCSS: array<Style.t> => JsxDOMStyle.t = "flattenToCSS"

let \"VideoTranscodeBackdrop" = ({uri}: props) =>
  <video
    src=uri
    style={flattenToCSS([
      U.absolute,
      U.inset0,
      U.hFull,
      U.wFull,
      Style.Object(
        dict{
          "objectFit": V.toUnknown("cover"),
          "filter": V.toUnknown("blur(15px)"),
          "transform": V.toUnknown("scale(1.1)"),
        },
      ),
    ])}
    muted=true
    playsInline=true
  />

let \"VideoTranscodeBackdrop" = React.component(\"VideoTranscodeBackdrop")
