module Model = TiptapModel
type t = TiptapRenderer.editor
type view
type transaction
type commands
type chain
type coords = {left: float, right: float, top: float, bottom: float}
type selection = {empty: bool, @as("$anchor") anchor: Model.resolvedPos}
type state = {selection: selection, doc: Model.node, tr: transaction}
type keyEvent = {metaKey: bool, ctrlKey: bool, altKey: bool, code: string}
type bounds = {from: int, to: int}
@get external state: t => state = "state"
@get external viewState: view => state = "state"
@get external view: t => view = "view"
@get external destroyed: t => bool = "isDestroyed"
@get external commands: t => commands = "commands"
@send external chain: t => chain = "chain"
@send external focus: commands => bool = "focus"
@send external deleteRange: (commands, bounds) => bool = "deleteRange"
@send external chainFocus: chain => chain = "focus"
@send external chainBlur: chain => chain = "blur"
@send external insertContent: (chain, string) => chain = "insertContent"
@send external run: chain => bool = "run"
@send external coordsAtPos: (view, int) => coords = "coordsAtPos"
@send external pasteText: (view, string) => bool = "pasteText"
@send external getJSON: t => Model.json = "getJSON"
@send external setMeta: (transaction, string, bool) => transaction = "setMeta"
@send external dispatch: (view, transaction) => unit = "dispatch"
type extensionManager = {extensions: array<Model.extension>}
@get external extensionManager: t => extensionManager = "extensionManager"
type clipboardTextSerializer = {blockSeparator: string}
type coreExtensionOptions = {clipboardTextSerializer: clipboardTextSerializer}
type attributes = {@as("class") className: string}

type editorProps = {
  attributes: attributes,
  clipboardTextParser: (string, Model.resolvedPos) => Model.slice,
  handlePaste: (view, BrowserMedia.clipboardEvent) => option<bool>,
  handleKeyDown: (view, keyEvent) => option<bool>,
}

type updateEvent = {editor: t}

type options = {
  extensions: array<Model.extension>,
  coreExtensionOptions: coreExtensionOptions,
  onFocus: unit => unit,
  editorProps: editorProps,
  content: Model.json,
  autofocus: Null.t<string>,
  editable: bool,
  injectCSS: bool,
  shouldRerenderOnTransaction: bool,
  onUpdate: updateEvent => unit,
}

@module("@tiptap/react") external useEditor: (options, array<string>) => Nullable.t<t> = "useEditor"

module Content = {
  type props = {editor: Nullable.t<t>, style: dict<unknown>}
  @module("@tiptap/react") external make: React.component<props> = "EditorContent"
}
