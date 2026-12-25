type accountPreview = {handle: option<string>, profile: unknown}
type state = [#none | #suspended | #takendown]
type accountEnforcement = {state: state, expiresAt: option<string>}
let getHasActiveStrikes: unknown => option<bool>
let getAccountPreview: unknown => option<accountPreview>
let getAccountEnforcement: unknown => option<accountEnforcement>
