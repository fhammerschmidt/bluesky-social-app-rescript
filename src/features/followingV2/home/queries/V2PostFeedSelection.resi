module Types = V2PostFeedTypes
type tunedPage = {page: Types.rawPage, selected: Types.page}
type run = {args: FeedPostSelection.args, tuned: array<tunedPage>}
let select: (React.ref<option<run>>, FeedPostSelection.args, Types.rawData) => option<Types.data>
let itemCount: option<Types.data> => float
