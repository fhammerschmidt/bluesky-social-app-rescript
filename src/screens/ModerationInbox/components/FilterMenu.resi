type filter = [#all | #pending | #resolved | #unread]
type tab = [#reports | #account]
type props = {tab: tab, filter: filter, setFilter: filter => unit}
let \"FilterMenu": React.component<props>
let make: React.component<props>
