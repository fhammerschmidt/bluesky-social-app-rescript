type definition = UseLabelInfo.definition
type preference = [#ignore | #hide | #warn]
let useLabelBehaviorDescription: (definition, preference) => string
let useLabelLongBehaviorDescription: (definition, preference) => string
