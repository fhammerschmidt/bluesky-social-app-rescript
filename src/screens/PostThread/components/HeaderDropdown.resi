type sort = [#top | #oldest | #newest]
type view = [#linear | #tree]
type props = {sort: sort, view: view, setSort: sort => unknown, setView: view => unknown}
let \"HeaderDropdown": React.component<props>
let make: React.component<props>
