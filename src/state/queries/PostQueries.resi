let \"RQKEY": string => array<string>
let usePostQuery: option<string> => ReactQuery.fullQueryResult<RescriptAtproto.PostView.t>
let precachePost: (ReactQuery.client, string, RescriptAtproto.PostView.t) => unit
type postInput = {uri: string}
type postsInput = {uris: array<string>}
let useGetPost: unit => postInput => promise<RescriptAtproto.PostView.t>
let useGetPosts: unit => postsInput => promise<array<RescriptAtproto.PostView.t>>
