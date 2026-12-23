type strings = {lang?: string, mutable name: string, description: string}
type globalLabelStrings = dict<strings>
let useGlobalLabelStrings: unit => globalLabelStrings
