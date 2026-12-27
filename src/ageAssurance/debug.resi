let enabled: bool
let geolocation: option<GeolocationTypes.t>
let deviceGeolocation: option<GeolocationTypes.t>
let otherRequiredData: AgeAssuranceDataBoundary.requiredData
let serverState: option<AgeAssuranceServerDataUi.serverData>
let config: RescriptAtproto.AgeAssurance.config
let useMockDeviceSignalsAPIResponse: bool
let deviceSignals: option<ExpoAgeRange.response>
let resolve: 'data => promise<'data>
