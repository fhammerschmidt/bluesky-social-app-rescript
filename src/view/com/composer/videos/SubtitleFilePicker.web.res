module U = SubtitleUi
module Ui = RescriptUi
module V = Bindings.JsValue
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

type props = U.pickerProps
type input
type files
@module("react") external useInputRef: Nullable.t<input> => JsxDOM.domRef = "useRef"
@get external current: JsxDOM.domRef => Nullable.t<input> = "current"
@send external click: input => unit = "click"
@get external target: JsxEvent.Form.t => input = "target"
@get external files: input => Nullable.t<files> = "files"
@get_index external fileAt: (files, int) => option<U.file> = ""
@module("#/alf") @scope("atoms") external hidden: JsxDOMStyle.t = "hidden"
type logger
@module("#/logger") external logger: logger = "logger"
@send external logError: (logger, string, {"safeMessage": string}) => unit = "error"
@module("#/components/Toast") external toast: string => unit = "show"

let \"SubtitleFilePicker" = ({onSelectFile, ?disabled}: props) => {
  let l = Lingui.useLingui().translate
  let ref = useInputRef(Nullable.null)
  let handleClick = () => ref->current->Nullable.toOption->Option.forEach(click)
  let handlePick = e => {
    let selectedFile =
      e->target->files->Nullable.toOption->Option.flatMap(files => files->fileAt(0))
    switch selectedFile {
    | Some(selectedFile) if V.isTruthy(selectedFile) =>
      // Some browsers omit the MIME type; preserve the original extension fallback.
      if (
        selectedFile->Bindings.ExpoFileSystem.browserMimeType == "text/vtt" ||
          selectedFile->Bindings.ExpoFileSystem.browserName->String.endsWith(".vtt")
      ) {
        onSelectFile(selectedFile)
      } else {
        logger->logError(
          "Invalid subtitle file type",
          {
            "safeMessage": `File: ${selectedFile->Bindings.ExpoFileSystem.browserName} (${selectedFile->Bindings.ExpoFileSystem.browserMimeType})`,
          },
        )
        toast(l(Lingui.msg({message: "Only WebVTT (.vtt) files are supported"})))
      }
    | _ => ()
    }
  }
  <View style={U.gapLg}>
    <input
      type_="file"
      accept=".vtt"
      ref
      style=hidden
      onChange=handlePick
      ?disabled
      ariaDisabled=?disabled
    />
    <View style={Ui.flexRow}>
      <U.Button
        onPress=handleClick
        label={l(Lingui.msg({message: "Select caption file (.vtt)"}))}
        size=#large
        color=#primary
        variant=#solid
        ?disabled
      >
        <U.ButtonIcon icon={SvgIconCC.\"CC_Stroke2_Corner0_Rounded"} />
        <BadgeUi.ButtonText>
          {Lingui.trans(Lingui.msg({message: "Select caption file (.vtt)"}))}
        </BadgeUi.ButtonText>
      </U.Button>
    </View>
  </View>
}

let \"SubtitleFilePicker" = React.component(\"SubtitleFilePicker")
