type t<'item>
type options = {keys: array<string>, threshold: float}
type result<'item> = {item: 'item}
type searchOptions = {limit: float}
@module("fuse.js") @new external make: (array<'item>, options) => t<'item> = "default"
@send external search: (t<'item>, string, searchOptions) => array<result<'item>> = "search"
