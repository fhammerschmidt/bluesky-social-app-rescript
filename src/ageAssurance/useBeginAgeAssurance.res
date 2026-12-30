module Client = RescriptAtproto.Client
module Age = RescriptAtproto.AgeAssurance

let appview =
  AgeAssuranceApiUi.proxyDid !== AgeAssuranceApiUi.publicAppviewDid
    ? AgeAssuranceApiUi.devAppview
    : AgeAssuranceApiUi.publicAppview

let useBeginAgeAssurance = () => {
  let analytics = PostUi.useAnalytics()
  let pdsClient = AccountDataDialogsUi.usePdsClient()
  let geolocation = AgeAssuranceUtil.useGeolocation()
  let patchState = AgeAssuranceApiUi.usePatchState()
  ReactQuery.useErrorVariableMutation({
    mutationFn: async (props: Age.beginInput) => {
      let countryCode =
        GeolocationTypes.countryCode(geolocation)->Nullable.toOption->Option.map(String.toUpperCase)
      let regionCode =
        GeolocationTypes.regionCode(geolocation)->Nullable.toOption->Option.map(String.toUpperCase)
      let countryCode = switch countryCode {
      | Some(code) if code !== "" => code
      | _ => JsExn.throw(JsError.make("Geolocation not available, cannot init age assurance."))
      }
      let {token} = await Client.call(
        pdsClient,
        AgeAssuranceApiUi.serviceAuth,
        {
          aud: AgeAssuranceApiUi.proxyDid,
          lxm: "app.bsky.ageassurance.begin",
        },
      )
      // One-use service-auth client: keep the original static token, trusted
      // appview host, device-session headers and exact response validation.
      let scopedClient = LexClient.createLexClient(
        RescriptAtproto.Client.Factory.fromAgentConfig({
          service: appview,
          headers: Fetch.HeaderRecord(dict{"authorization": `Bearer ${token}`}),
        }),
        Some({includeDeviceSessionHeaders: true, validateResponse: false}),
      )
      AgeAssuranceApiUi.metricBegin(
        analytics,
        "ageAssurance:api:begin",
        {platform: (NativeApi.Platform.os :> string), countryCode, regionCode},
      )->ignore
      // Give the verification email time to arrive before presenting success.
      let data = await Wait.wait(
        2000.0,
        Client.call(
          scopedClient,
          AgeAssuranceApiUi.begin,
          {
            email: props.email,
            language: props.language,
            countryCode,
            regionCode,
          },
        ),
      )
      patchState(data)->ignore
    },
    onError: reason =>
      if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
        AgeAssuranceLogger.errorWithDetails(
          AgeAssuranceLogger.logger,
          "useBeginAgeAssurance failed",
          {"safeMessage": reason},
        )->ignore
      },
  })
}
