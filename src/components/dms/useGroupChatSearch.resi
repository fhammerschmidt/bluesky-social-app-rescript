type input = {searchText: string, enabled: bool, isPeopleLoading: bool}
type result = {groups: array<Util.convoWithDetails>, isLoading: bool}
let useGroupChatSearch: input => result
