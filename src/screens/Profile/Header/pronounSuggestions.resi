let parsePronouns: (string, array<string>) => Null.t<array<int>>
let composePronouns: (array<int>, array<string>) => string
let togglePronoun: (string, int, array<string>) => string
type change = {action: [#remove | #add | #edit], source?: [#preset | #combined | #custom]}
let describePronounsChange: (string, string, array<string>) => option<change>
