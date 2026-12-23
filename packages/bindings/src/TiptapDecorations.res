module Model = TiptapModel
module Editor = TiptapEditor
type decoration
type decorationSet
type mapping
type plugin
type pluginKey
type attributes = {@as("class") className: string}

@module("@tiptap/pm/view") @scope("Decoration")
external inline: (int, int, attributes) => decoration = "inline"

@module("@tiptap/pm/view") @scope("DecorationSet")
external create: (Model.node, array<decoration>) => decorationSet = "create"

@send external map: (decorationSet, mapping, Model.node) => decorationSet = "map"
@module("@tiptap/pm/state") @new external key: string => pluginKey = "PluginKey"
@get external docChanged: Editor.transaction => bool = "docChanged"
@get external doc: Editor.transaction => Model.node = "doc"
@get external mapping: Editor.transaction => mapping = "mapping"
type pluginState = {doc: Model.node}

type stateSpec = {
  init: (unknown, pluginState) => decorationSet,
  apply: (Editor.transaction, decorationSet) => decorationSet,
}

type props = {decorations: Editor.state => option<decorationSet>}
type pluginSpec = {key: pluginKey, state: stateSpec, props: props}
@module("@tiptap/pm/state") @new external makePlugin: pluginSpec => plugin = "Plugin"
@send external getKeyState: (pluginKey, Editor.state) => option<decorationSet> = "getState"

type markSpec = {
  name: string,
  priority: int,
  keepOnSplit: bool,
  inclusive: unit => bool,
  addProseMirrorPlugins: unit => array<plugin>,
}

@module("@tiptap/core") @scope("Mark") external createMark: markSpec => Model.extension = "create"
