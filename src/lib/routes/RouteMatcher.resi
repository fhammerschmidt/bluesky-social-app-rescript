type params = dict<string>
type matchResult = {params: params}

type route = {
  @as("match") match_: string => option<matchResult>,
  build: 'a. option<dict<'a>> => string,
}

@unboxed type pattern = Single(string) | Many(array<string>)
type t
let make: dict<pattern> => t
let matchName: (t, string) => option<route>
let matchPath: (t, string) => (string, params)
