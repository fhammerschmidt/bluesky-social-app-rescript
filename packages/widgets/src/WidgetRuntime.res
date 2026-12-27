// The separately evaluated Expo widget runtime provides these globals. The
// generic JSX transform keeps them as direct typed calls instead of capturing
// module namespaces which are unavailable after layout serialization.
// The per-file jsxConfig also keeps this runtime when a root build inherits React mode.
type element
type component<'props> = 'props => element
@val external jsx: (component<'props>, 'props) => element = "jsx"
@val external jsxs: (component<'props>, 'props) => element = "jsxs"
@val external jsxKeyed: (component<'props>, 'props, ~key: string=?, @ignore unit) => element = "jsx"

@val
external jsxsKeyed: (component<'props>, 'props, ~key: string=?, @ignore unit) => element = "jsxs"

@val external null: element = "null"
external string: string => element = "%identity"
external float: float => element = "%identity"
external array: array<element> => element = "%identity"
