// Both basic and full app.bsky.graph.defs.StarterPackView records. Preserve
// the actual open lexicon record and parameterize the profile representation.
type t<'profile>
type sample<'profile> = {uri: string, subject: 'profile}
type list = {uri: string, listItemCount: Nullable.t<float>}
@get external uri: t<'profile> => string = "uri"
@get external creator: t<'profile> => 'profile = "creator"
@get external optionalCreator: t<'profile> => Nullable.t<'profile> = "creator"
@get external record: t<'profile> => unknown = "record"
@get external joinedAllTimeCount: t<'profile> => Nullable.t<float> = "joinedAllTimeCount"

@get
external listItemsSample: t<'profile> => Nullable.t<array<sample<'profile>>> = "listItemsSample"

@get external list: t<'profile> => Nullable.t<list> = "list"

type recordDetails = {name: string, description?: string}
@get external recordDetails: t<'profile> => recordDetails = "record"
@get external listView: t<'profile> => Nullable.t<Graph.listView> = "list"

@get external cid: t<'profile> => string = "cid"

@get external feeds: t<'profile> => Nullable.t<array<FeedView.t>> = "feeds"

@get external requiredFeeds: t<'profile> => array<FeedView.t> = "feeds"
