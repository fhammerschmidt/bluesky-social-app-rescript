type blob
@get external blobType: blob => string = "type"
type transferItem
type transferItems
@get external length: transferItems => int = "length"
@get_index external at: (transferItems, int) => transferItem = ""
@get external itemType: transferItem => string = "type"
@send external getAsString: (transferItem, string => promise<unit>) => unit = "getAsString"
@send external getAsFile: transferItem => Nullable.t<blob> = "getAsFile"

// Native Promise.then preserves the raw JS rejection argument and the exact
// callback scheduling used by browser Blob data reads.
@send
external thenWithRejection: (promise<'a>, 'a => unit, unknown => unit) => promise<unknown> = "then"

@val @scope("console") external logError: unknown => unit = "error"

type domParser
type document = Dom.document
@new external makeDomParser: unit => domParser = "DOMParser"
@send external parseFromString: (domParser, string, string) => document = "parseFromString"
@get external body: document => Dom.element = "body"
