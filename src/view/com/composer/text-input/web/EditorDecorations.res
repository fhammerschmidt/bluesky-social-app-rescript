module Model = Bindings.TiptapModel
module D = Bindings.TiptapDecorations

// Stateless editor highlights are native ProseMirror decorations, never
// stateful formatting in the actual document or outgoing RichText facets.
let createPlugin = iterateRanges => {
  let getDecorations = doc => {
    let decorations = []
    doc->Model.descendants((node, pos) => {
      if node->Model.isText {
        switch node->Model.nodeText {
        | Some(text) if text != "" =>
          iterateRanges(node->Model.textContent, (from, to) => {
            decorations->Array.push(D.inline(pos + from, pos + to, {className: "autolink"}))
          })
        | _ => ()
        }
      }
    })
    D.create(doc, decorations)
  }
  // Both original plugins use this key prefix. ProseMirror assigns unique
  // instance keys, so preserve the prefix and creation lifetime.
  let key = D.key("link-decorator")
  D.makePlugin({
    key,
    state: {
      init: (_, {doc}) => getDecorations(doc),
      apply: (transaction, decorations) =>
        if transaction->D.docChanged {
          getDecorations(transaction->D.doc)
        } else {
          decorations->D.map(transaction->D.mapping, transaction->D.doc)
        },
    },
    props: {
      // PluginKey.getState and Plugin.getState read the same state field.
      decorations: state => key->D.getKeyState(state),
    },
  })
}

let createMark = (name, addProseMirrorPlugins) =>
  D.createMark({
    name,
    priority: 1000,
    keepOnSplit: false,
    inclusive: () => true,
    addProseMirrorPlugins,
  })
