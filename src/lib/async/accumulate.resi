type response<'a> = {cursor?: string, items: array<'a>}
type fetchFn<'a> = option<string> => promise<response<'a>>
let accumulate: (fetchFn<'a>, option<float>) => promise<array<'a>>
