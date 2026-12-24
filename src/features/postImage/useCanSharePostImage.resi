let useCanSharePostImage: RescriptAtproto.PostView.t => bool
let canSharePostImage: (RescriptAtproto.PostView.t, Bindings.ProfileModeration.options) => bool
let getQuotedPostView: RescriptAtproto.PostView.t => Nullable.t<RescriptAtproto.PostView.t>
let getQuotedRecord: RescriptAtproto.PostView.t => Nullable.t<LexiconBindings.quotedRecord>
