type options = GrowthBook.options
// Native/static development builds have no server-provided snapshot.
let readFeatureBootstrap = (_: options) => None
