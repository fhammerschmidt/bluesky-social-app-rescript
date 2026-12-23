// Boolean children are valid React nodes, but are not React.element values.
@unboxed
type child = Element(React.element) | @as(false) False

type fragmentProps = {children: array<child>}
@module("react/jsx-runtime") external fragment: React.component<fragmentProps> = "Fragment"

let fragmentChildren = (children: array<child>) => React.jsxs(fragment, {children: children})

// A loader returning the actual module namespace, without wrapping and
// adding an additional Promise turn to React's lazy initialization.
@module("react")
external lazyModule: (unit => promise<React.dynamicallyImportedModule<'props>>) => React.component<
  'props,
> = "lazy"
