type exceptionEntry = {did: string, allow: array<string>}
type liveNow = {allow: array<string>, exceptions: array<exceptionEntry>}
type response = {liveNow: liveNow}
type props = {children?: React.element}
let \"DEFAULT_APP_CONFIG_RESPONSE": response
let make: React.component<props>
let \"Provider": React.component<props>
let prefetchAppConfig: unit => promise<unit>
let useAppConfig: unit => response
