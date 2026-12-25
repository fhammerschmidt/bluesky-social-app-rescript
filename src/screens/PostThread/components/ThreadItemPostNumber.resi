type numbering = {opThreadPostIndex?: float, opThreadPostCount?: float}
type props = {value: Nullable.t<numbering>, inline?: bool}
let \"POST_NUMBER_INLINE_OFFSET": float
let useHasThreadItemPostNumber: Nullable.t<numbering> => bool
let \"ThreadItemPostNumber": React.component<props>
let make: React.component<props>
