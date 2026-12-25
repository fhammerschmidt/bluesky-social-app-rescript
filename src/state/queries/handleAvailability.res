module Client = RescriptAtproto.Client
module Query = Bindings.ReactQuery
type keyOptions = {handle: string, domain: string, serviceDid: string}
@unboxed type key = Prefix(string) | Details(keyOptions)

let \"RQKEY_handleAvailability" = (handle, domain, serviceDid) => [
  Prefix("handle-availability"),
  Details({handle, domain, serviceDid}),
]

type availabilityInput = {handle: string, birthDate: option<string>, email: option<string>}
type extras = {email?: string, birthDate?: string}
type suggestion = {handle: string, method: string}
type unavailable = {suggestions: array<suggestion>}
type rawResult = {result: unknown}

@tag("available")
type result =
  | @as(true) Available({})
  | @as(false) Unavailable({suggestions?: array<suggestion>})

@module("#/lexicons") @scope(("com", "atproto", "temp", "checkHandleAvailability"))
external availableSchema: LexiconBindings.schema<unknown> = "resultAvailable"

@module("#/lexicons") @scope(("com", "atproto", "temp", "checkHandleAvailability"))
external unavailableSchema: LexiconBindings.schema<unavailable> = "resultUnavailable"

@module("#/lexicons") @scope(("com", "atproto", "temp"))
external availabilityMethod: Client.method<availabilityInput, rawResult> = "checkHandleAvailability"

@module("#/lib/constants") external serviceUrl: string = "BSKY_SERVICE"
@module("#/lib/constants") external serviceDid: string = "BSKY_SERVICE_DID"
@module("#/lib/constants") external publicService: string = "PUBLIC_BSKY_SERVICE"

let checkHandleAvailability = async (handle, targetDid, {?email, ?birthDate}: extras) => {
  if targetDid == serviceDid {
    let client = Service.createServiceClient(serviceUrl)
    let data = await Client.call(client, availabilityMethod, {handle, birthDate, email})
    if LexiconBindings.isType(availableSchema, data.result) {
      Available({})
    } else {
      switch LexiconBindings.asType(unavailableSchema, data.result) {
      | Nullable.Value(result) => Unavailable({suggestions: result.suggestions})
      | _ =>
        Bindings.NativeControl.raiseReason(
          JsError.make(
            "Unexpected result of `checkHandleAvailability`: " ++
            Bindings.JsValue.toString(Bindings.JsObject.stringify(data.result)),
          ),
        )
      }
    }
  } else {
    let client = Service.createServiceClient(publicService)
    try {
      let data = await Client.call(client, HandleQueries.resolveHandle, {handle: handle})
      Bindings.JsValue.isTruthy(data.did) ? Unavailable({}) : Available({})
    } catch {
    | _ => Available({})
    }
  }
}

type options = {
  username: string,
  serviceDomain: string,
  serviceDid: string,
  enabled: bool,
  birthDate?: string,
  email?: string,
}

let useHandleAvailabilityQuery = (
  {username, serviceDomain, serviceDid, enabled: requestedEnabled, ?birthDate, ?email}: options,
  debounceDelayMs: option<float>,
) => {
  let ax = PostUi.useAnalytics()
  let name = String.trim(username)
  let debouncedHandle = TopicPickerUi.useDebouncedValue(name, debounceDelayMs->Option.getOr(500.))
  let enabled = requestedEnabled && name == debouncedHandle
  {
    "debouncedUsername": debouncedHandle,
    "enabled": enabled,
    "query": Query.useEnabledQuery({
      enabled,
      queryKey: \"RQKEY_handleAvailability"(debouncedHandle, serviceDomain, serviceDid),
      queryFn: async () => {
        let handle = Handles.createFullHandle(name, serviceDomain)
        let res = await checkHandleAvailability(handle, serviceDid, {?email, ?birthDate})
        PostUi.metric(
          ax,
          switch res {
          | Available(_) => "signup:handleAvailable"
          | Unavailable(_) => "signup:handleTaken"
          },
          dict{"typeahead": Bindings.JsValue.toUnknown(true)},
        )
        res
      },
    }),
  }
}
