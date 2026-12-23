let createGIFDescription: (string, option<string>) => string
type parsed = {isPreferred: bool, alt: string}
let parseAltFromGIFDescription: string => parsed
