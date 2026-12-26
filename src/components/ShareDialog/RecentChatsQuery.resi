type layout = [#row | #grid]
type options = {layout?: layout, enabled?: bool}
type item = {convo: Util.convoWithDetails, primaryMember: ProfileModeration.view}
let gridColumns: int
@obj external recentLayoutOptions: (~layout: Nullable.t<layout>) => options = ""
let useRecentChats: Nullable.t<options> => Nullable.t<array<item>>
