let richTextToEditorJson: (
  Bindings.RichText.t,
  array<Bindings.TiptapModel.extension>,
) => Bindings.TiptapModel.json

let editorJsonToText: (Bindings.TiptapModel.json, option<bool>) => string
let getImageOrVideoFromUri: (Bindings.BrowserMedia.transferItems, string => unit) => unit
