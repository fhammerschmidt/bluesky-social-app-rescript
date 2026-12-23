// Boolean children are valid React nodes, but are not React.element values.
@unboxed
type child = Element(React.element) | @as(false) False

type fragmentProps = {children: array<child>}
@module("react/jsx-runtime") external fragment: React.component<fragmentProps> = "Fragment"

let fragmentChildren = (children: array<child>) => React.jsxs(fragment, {children: children})
