type instance
type rect
type clientRect = unit => Nullable.t<rect>

type options = {
  getReferenceClientRect: clientRect,
  appendTo: unit => TiptapRenderer.element,
  content: TiptapRenderer.element,
  showOnCreate: bool,
  interactive: bool,
  trigger: [#manual],
  placement: [#"bottom-start"],
}

@module("tippy.js") external make: (string, options) => array<instance> = "default"
type update = {getReferenceClientRect: clientRect}
@send external setProps: (instance, update) => unit = "setProps"
@send external destroy: instance => unit = "destroy"
@val @scope("document") external body: TiptapRenderer.element = "body"
@get_index @return(nullable) external at: (array<instance>, int) => option<instance> = ""
