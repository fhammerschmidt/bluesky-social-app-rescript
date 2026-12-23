module RichText = Bindings.RichText
module Model = Bindings.TiptapModel
module Browser = Bindings.BrowserMedia
module V = Bindings.JsValue

let escapeHTML = value =>
  value
  ->String.replaceRegExp(/&/g, "&amp;")
  ->String.replaceRegExp(/</g, "&lt;")
  ->String.replaceRegExp(/>/g, "&gt;")
  ->String.replaceRegExp(/"/g, "&quot;")

let richTextToHTML = richtext => {
  let html = ref("")
  // SDK rich-text segments preserve mention DID and the text's Unicode shape.
  let segments = richtext->RichText.segmentsIterator
  while true {
    switch segments->Iterator.next {
    | Iterator.Yield({value: segment}) =>
      html :=
        html.contents ++
        switch segment->RichText.segmentMention {
        | Nullable.Value(mention) =>
          `<span data-type="mention" data-id="${escapeHTML(mention.did)}"></span>`
        | _ => escapeHTML(segment->RichText.segmentText)
        }
    | Iterator.Return(_) => break
    }
  }
  // The body wrapper preserves leading whitespace as in the original parser.
  `<body>${html.contents}</body>`
}

// Equivalent to @tiptap/html's generateJSON using the browser DOMParser, so
// the existing browser bundle does not gain an SSR parser dependency.
let richTextToEditorJson = (richtext, extensions) => {
  let schema = Model.getSchema(extensions)
  let dom =
    Browser.makeDomParser()
    ->Browser.parseFromString(richTextToHTML(richtext), "text/html")
    ->Browser.body
  Model.fromSchema(schema)->Model.parse(dom, {preserveWhitespace: #full})->Model.toJSON
}

@get external kind: Model.json => Nullable.t<string> = "type"
@get external content: Model.json => Nullable.t<array<Model.json>> = "content"
@get external text: Model.json => Nullable.t<unknown> = "text"
type attrs
@get external attrs: Model.json => Nullable.t<attrs> = "attrs"
@get external id: attrs => Nullable.t<unknown> = "id"
let truthyString = value => V.isTruthy(value) ? String.make(value) : ""

let rec editorJsonToText = (json, isLastDocumentChild) => {
  let result = ref("")
  switch json->kind {
  | Nullable.Value("doc") =>
    switch json->content {
    | Nullable.Value(nodes) =>
      let i = ref(0)
      while i.contents < Array.length(nodes) {
        let node = nodes->Array.getUnsafe(i.contents)
        result :=
          result.contents ++ editorJsonToText(node, Some(i.contents == Array.length(nodes) - 1))
        i := i.contents + 1
      }
    | _ => ()
    }
  | Nullable.Value("paragraph") =>
    switch json->content {
    | Nullable.Value(nodes) =>
      let i = ref(0)
      while i.contents < Array.length(nodes) {
        result := result.contents ++ editorJsonToText(nodes->Array.getUnsafe(i.contents), None)
        i := i.contents + 1
      }
    | _ => ()
    }
    if !(isLastDocumentChild->Option.getOr(false)) {
      result := result.contents ++ "\n"
    }
  | Nullable.Value("hardBreak") => result := "\n"
  | Nullable.Value("text") => result := truthyString(json->text)
  | Nullable.Value("mention") =>
    let id = switch json->attrs {
    | Nullable.Value(attrs) => truthyString(attrs->id)
    | _ => ""
    }
    result := "@" ++ id
  | _ => ()
  }
  result.contents
}

@module("#/lib/media/util") external isUriImage: string => bool = "isUriImage"

@module("#/lib/media/util")
external blobToDataUri: Browser.blob => promise<string> = "blobToDataUri"

let convert = (blob, callback) =>
  blobToDataUri(blob)->Browser.thenWithRejection(callback, Browser.logError)->ignore

let getImageOrVideoFromUri = (items, callback) => {
  let index = ref(0)
  while index.contents < items->Browser.length {
    let item = items->Browser.at(index.contents)
    let kind = item->Browser.itemType
    if kind == "text/plain" {
      item->Browser.getAsString(async value => {
        if isUriImage(value) {
          let response = await Bindings.Fetch.fetchUrl(value)
          let blob = await response->Bindings.Fetch.blob
          if blob->Browser.blobType->String.startsWith("image/") {
            convert(blob, callback)
          }
          if blob->Browser.blobType->String.startsWith("video/") {
            convert(blob, callback)
          }
        }
      })
    } else if kind->String.startsWith("image/") || kind->String.startsWith("video/") {
      switch item->Browser.getAsFile {
      | Nullable.Value(file) => convert(file, callback)
      | _ => ()
      }
    }
    index := index.contents + 1
  }
}
