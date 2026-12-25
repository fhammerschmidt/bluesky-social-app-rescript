// The app's existing GrowthBook singleton and refresh wrapper.
@module("#/analytics/features") external keys: dict<string> = "Features"
type engine
@module("#/analytics/features") external features: engine = "features"
type feature = {value: unknown}
@send external evalFeature: (engine, string) => feature = "evalFeature"

@module("#/analytics/features") @scope("Features")
external postGalleryEmbedEnable: string = "PostGalleryEmbedEnable"

@send external isOn: (engine, string) => bool = "isOn"
