let richTextToEditorJson: (SdkRichText.t, array<TiptapModel.extension>) => TiptapModel.json

let editorJsonToText: (TiptapModel.json, option<bool>) => string
let getImageOrVideoFromUri: (BrowserMedia.transferItems, string => unit) => unit
