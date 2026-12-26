type layout = RecentChatsQuery.layout
let useRecentChats: Nullable.t<RecentChatsQuery.options> => Nullable.t<array<RecentChatsQuery.item>>
type props = {onSelectChat: (string, float) => unit, layout?: layout}
let \"RecentChats": React.component<props>
let make: React.component<props>
