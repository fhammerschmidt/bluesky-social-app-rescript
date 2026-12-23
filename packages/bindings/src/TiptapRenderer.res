type editor
type element = Dom.element
type renderer<'handle>
type options<'props> = {props: 'props, editor: editor}

@module("@tiptap/react") @new
external make: (React.component<'props>, options<'props>) => renderer<'handle> = "ReactRenderer"

@get external element: renderer<'handle> => element = "element"
@get @return(nullable) external ref: renderer<'handle> => option<'handle> = "ref"
@send external updateProps: (renderer<'handle>, 'props) => unit = "updateProps"
@send external destroy: renderer<'handle> => unit = "destroy"
