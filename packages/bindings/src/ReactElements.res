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

@val external undefined: React.element = "undefined"

// An open React node may be a primitive, element, array or nullish value.
// Function children are called only after the same native typeof guard used
// by the render-prop APIs. Keep unchecked representation projections private.
module RenderChild: {
  type t<'props>
  external node: React.element => t<'props> = "%identity"
  external renderer: ('props => React.element) => t<'props> = "%identity"
  let render: (t<'props>, 'props) => React.element
  let isRenderer: t<'props> => bool

  let fold: (
    t<'props>,
    ~node: React.element => 'result,
    ~renderer: ('props => React.element) => 'result,
  ) => 'result

  let wrap: (t<'props>, React.element => React.element) => t<'props>
} = {
  type t<'props>
  // These typed injections preserve the two original JS child forms.
  external node: React.element => t<'props> = "%identity"
  external renderer: ('props => React.element) => t<'props> = "%identity"
  external asNode: t<'props> => React.element = "%identity"
  external asFunction: t<'props> => 'props => React.element = "%identity"

  let isRenderer = child => typeof(child) == #function

  let fold = (child, ~node, ~renderer) =>
    if isRenderer(child) {
      renderer(asFunction(child))
    } else {
      node(asNode(child))
    }

  let wrap = (child, wrapper) =>
    if isRenderer(child) {
      renderer(args => wrapper(asFunction(child)(args)))
    } else {
      node(wrapper(asNode(child)))
    }

  let render = (child, props) =>
    if isRenderer(child) {
      asFunction(child)(props)
    } else {
      asNode(child)
    }
}

// An explicit false React child is equivalent to the original JSX && case.
@val external falseNode: React.element = "false"

@module("react")
external createElement: (React.component<'props>, 'props) => React.element = "createElement"

@set external setContextDisplayName: (React.Context.t<'a>, string) => unit = "displayName"

@set external setComponentDisplayName: (React.component<'a>, string) => unit = "displayName"

// A native JSX && expression retains the original falsy primitive (including
// numeric zero/NaN). Narrow only after checking JavaScript truthiness.
module FalsyChild: {
  let make: unknown => React.element
} = {
  external asNode: unknown => React.element = "%identity"
  let make = value => !JsValue.isTruthy(value) ? asNode(value) : React.null
}

@module("react-keyed-flatten-children")
external flattenChildren: option<React.element> => array<React.element> = "default"

@get external key: React.element => unknown = "key"
@get external elementType: React.element => unknown = "type"

@val external trueNode: React.element = "true"

// React's JSX runtime accepts numeric keys and performs its own coercion.
@module("react/jsx-runtime")
external jsxNumericKey: (React.component<'props>, 'props, float) => React.element = "jsx"

// An optional JSX prop may also carry explicit null. Do not box undefined
// as Some(undefined), or collapse null and undefined with Nullable.toOption.
let optionalNullProp = value =>
  switch value {
  | Nullable.Undefined => None
  | Null => Some(Null.null)
  | Value(value) => Some(Null.make(value))
  }

// Inspect an actual React element's open props at a foreign ref-cloning boundary.
@get external props: React.element => dict<unknown> = "props"

@module("react-keyed-flatten-children")
external flattenRequiredChildren: React.element => array<React.element> = "default"
