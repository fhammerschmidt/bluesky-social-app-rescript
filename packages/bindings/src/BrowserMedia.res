@instanceOf("Blob")
type blob

@get external blobType: blob => string = "type"
type transferItem
type transferItems
@get external length: transferItems => int = "length"
@get_index external at: (transferItems, int) => transferItem = ""
@get external itemType: transferItem => string = "type"
@send external getAsString: (transferItem, string => promise<unit>) => unit = "getAsString"
@send @return(nullable) external getAsFile: transferItem => option<blob> = "getAsFile"

// Native Promise.then preserves the raw JS rejection argument and the exact
// callback scheduling used by browser Blob data reads.
@send
external thenWithRejection: (promise<'a>, 'a => unit, unknown => unit) => promise<unknown> = "then"

@val @scope("console") external logError: unknown => unit = "error"

type domParser
type document = Dom.document
@new external makeDomParser: unit => domParser = "DOMParser"
@send external parseFromString: (domParser, string, string) => document = "parseFromString"
@get external body: document => Dom.element = "body"

type transfer = {items: transferItems, types: array<string>}
type dragEvent
@get @return(nullable) external dataTransfer: dragEvent => option<transfer> = "dataTransfer"
type clipboardEvent
@get @return(nullable) external clipboardData: clipboardEvent => option<transfer> = "clipboardData"
@send external getData: (transfer, string) => string = "getData"
@send external preventDefault: dragEvent => unit = "preventDefault"
@val @scope("document") external documentBody: Dom.element = "body"

@send
external addDragListener: (Dom.element, string, dragEvent => unit) => unit = "addEventListener"

@send
external removeDragListener: (Dom.element, string, dragEvent => unit) => unit =
  "removeEventListener"

type currentEvent = {@as("type") kind: string}
@val @scope("window") external currentEvent: Nullable.t<currentEvent> = "event"

@get external blobSize: blob => float = "size"

type fileOptions = {@as("type") mime: string}

@new
external fileFromBlobs: (array<blob>, string, fileOptions) => ExpoFileSystem.browserFile = "File"

// Native Promise.then assimilates a plain browser File without adding an await.
@send
external thenFile: (
  promise<blob>,
  blob => ExpoFileSystem.browserFile,
) => promise<ExpoFileSystem.browserFile> = "then"

type wheelEvent = {deltaX: float, deltaY: float}
type wheelOptions = {passive: bool}
@send external preventWheelDefault: wheelEvent => unit = "preventDefault"

@send
external addWheelListener: (Dom.element, string, wheelEvent => unit, wheelOptions) => unit =
  "addEventListener"

@send
external removeWheelListener: (Dom.element, string, wheelEvent => unit) => unit =
  "removeEventListener"

@new
external fileFromText: (array<string>, string, fileOptions) => ExpoFileSystem.browserFile = "File"

@val @scope("window")
external addWindowListener: (string, unit => unit, bool) => unit = "addEventListener"

@val @scope("window")
external removeWindowListener: (string, unit => unit, bool) => unit = "removeEventListener"

@val @scope("window") external scrollTo: (float, float) => unit = "scrollTo"

type downloadAnchor
@val @scope("document") external createAnchor: [#a] => downloadAnchor = "createElement"
@send external setAnchorAttribute: (downloadAnchor, string, string) => unit = "setAttribute"
@send external clickAnchor: downloadAnchor => unit = "click"

type clipboardItem
@new external makeClipboardItem: dict<Nullable.t<blob>> => clipboardItem = "ClipboardItem"

@val @scope(("navigator", "clipboard"))
external writeClipboard: array<clipboardItem> => promise<unit> = "write"

@send external blobArrayBuffer: blob => promise<ArrayBuffer.t> = "arrayBuffer"

type fileReader
@new external fileReader: unit => fileReader = "FileReader"
@get external readerResult: fileReader => unknown = "result"
@get external readerStringResult: fileReader => string = "result"
@set external setReaderLoadEnd: (fileReader, unit => unit) => unit = "onloadend"
@set external setReaderError: (fileReader, unknown => unit) => unit = "onerror"
@send external readAsDataUrl: (fileReader, blob) => unit = "readAsDataURL"

@new external blobFromBytes: (array<Uint8Array.t>, fileOptions) => blob = "Blob"
@set external setAnchorHref: (downloadAnchor, string) => unit = "href"
@set external setAnchorDownload: (downloadAnchor, string) => unit = "download"
type anchorStyle
@get external anchorStyle: downloadAnchor => anchorStyle = "style"
@set external setAnchorDisplay: (anchorStyle, string) => unit = "display"
@send external appendAnchor: (Dom.element, downloadAnchor) => downloadAnchor = "appendChild"
@send external removeAnchor: (Dom.element, downloadAnchor) => downloadAnchor = "removeChild"

@new external blobFromString: (array<string>, fileOptions) => blob = "Blob"

// A File is natively a Blob; this safe foreign upcast preserves its identity.
external blobOfFile: ExpoFileSystem.browserFile => blob = "%identity"

@get external readerError: fileReader => JsPromise.reason = "error"
