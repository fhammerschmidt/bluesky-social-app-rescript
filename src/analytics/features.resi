let features: GrowthBook.client
let \"Features": dict<string>
let init: promise<unit>
type fetchStrategy = [#"prefer-low-latency" | #"prefer-fresh-gates"]
type refreshOptions = {strategy: fetchStrategy}
let refresh: refreshOptions => promise<unit>
let getFeatures: unit => dict<GrowthBook.definition>
type featureDescription = {key: string, name: string, description?: string}
let getFeatureDescription: (string, Lingui.i18n) => Null.t<featureDescription>
let getTargetedFeatures: Lingui.i18n => array<featureDescription>
let isOnForBetaUser: FeatureKeys.key => bool
let setAttributes: Metadata.metadata => unit
