type recordView = {uri: string, author: {handle: string}}
let didOrHandleUriMatches: (RescriptAtproto.AtUri.t, recordView) => bool
let matchesPost: (RescriptAtproto.AtUri.t, RescriptAtproto.PostView.t) => bool
let matchesQuote: (RescriptAtproto.AtUri.t, LexiconBindings.quotedRecord) => bool
let getEmbeddedPost: unknown => option<LexiconBindings.quotedRecord>
let embedViewRecordToPostView: LexiconBindings.quotedRecord => RescriptAtproto.PostView.t
