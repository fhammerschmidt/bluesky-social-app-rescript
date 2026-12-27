let minAccessAge: float
let \"MIN_ACCESS_AGE": float
let platform: [#web | #ios | #android]
let \"AGE_ASSURANCE_PLATFORM": [#web | #ios | #android]
let deviceSignalsSupported: bool
let \"DEVICE_SIGNALS_SUPPORTED": bool
let fallbackRegionConfig: RescriptAtproto.AgeAssurance.region
let \"FALLBACK_REGION_CONFIG": RescriptAtproto.AgeAssurance.region

type declaredRuleInput = {age: float, access: string}
type defaultRuleInput = {access: string}
let buildDeclaredRule: declaredRuleInput => RescriptAtproto.AgeAssurance.rule
let buildDefaultRule: defaultRuleInput => RescriptAtproto.AgeAssurance.rule
