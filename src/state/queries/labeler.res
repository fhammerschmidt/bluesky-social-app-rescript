module Client = RescriptAtproto.Client
module Profile = ProfileModeration

let labelerInfoQueryKeyRoot = "labeler-info"
let labelerInfoQueryKey = did => [labelerInfoQueryKeyRoot, did]
let labelersInfoQueryKeyRoot = "labelers-info"

let labelersInfoQueryKey = dids => {
  let sorted = dids->Array.copy
  sorted->Array.sort(String.compare)
  (labelersInfoQueryKeyRoot, sorted)
}

type detailedArgs = {dids: array<string>}
type persisted = {persistedVersion: int}

@module("#/state/queries/util")
external createQueryKey: (string, detailedArgs, persisted) => (string, detailedArgs, persisted) =
  "createQueryKey"

let createLabelersDetailedInfoQueryKey = dids =>
  createQueryKey("labelers-detailed-info", {dids: dids}, {persistedVersion: 1})

type serviceParams = {dids: array<option<string>>, detailed: bool}
type servicesParams = {dids: array<string>, detailed?: bool}
type services = {views: array<Profile.labeler>}

@module("#/lexicons") @scope(("app", "bsky", "labeler"))
external getService: Client.method<serviceParams, services> = "getServices"

@module("#/lexicons") @scope(("app", "bsky", "labeler"))
external getServices: Client.method<servicesParams, services> = "getServices"

type labelerOptions = {did?: string, enabled?: bool}

let useLabelerInfoQuery = ({?did, ?enabled}: labelerOptions) => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useEnabledQuery({
    enabled: JsValue.isTruthy(did) && enabled !== Some(false),
    queryKey: (labelerInfoQueryKeyRoot, did),
    queryFn: async () => {
      let result = await client->Client.call(getService, {dids: [did], detailed: true})
      // An absent view is the original query's undefined-result failure, not
      // a successful null result.
      result.views->Array.get(0)
    },
  })
}

let useLabelersInfoQuery = ({dids}: detailedArgs) => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useEnabledQuery({
    enabled: dids->Array.length > 0,
    queryKey: labelersInfoQueryKey(dids),
    queryFn: async () => {
      let result = await client->Client.call(getServices, {dids: dids})
      result.views
    },
  })
}

@module("#/state/queries") @scope("GCTIME") external gcInfinity: float = "INFINITY"

let useLabelersDetailedInfoQuery = ({dids}: detailedArgs) => {
  let client = ListQueryContext.useAppviewClient()
  ReactQuery.useStoredQuery({
    enabled: dids->Array.length > 0,
    queryKey: createLabelersDetailedInfoQueryKey(dids),
    gcTime: gcInfinity,
    staleTime: ListQueryContext.oneMinute,
    queryFn: async () => {
      let result = await client->Client.call(getServices, {dids, detailed: true})
      result.views
    },
  })
}

let invalidate = queryClient =>
  ReactQuery.invalidateQueries(queryClient, {queryKey: PreferenceQueries.preferencesQueryKey})

let useRemoveLabelersMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = ListQueryContext.usePdsClient()
  ReactQuery.useAsyncSuccessMutation({
    mutationFn: async ({dids}: detailedArgs) => {
      let _ = await Promise.all(
        dids->Array.map(did => client->Client.call(BskyPreferences.removeLabeler, did)),
      )
    },
    onSuccess: async (_, _) => await invalidate(queryClient),
  })
}

type subscription = {did: string, subscribe: bool}
type profileParams = {actors: array<string>}
type profiles = {profiles: array<Profile.view>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfiles: Client.method<profileParams, Nullable.t<profiles>> = "getProfiles"

@module("#/lib/constants") external maxLabelers: int = "MAX_LABELERS"

// Older cached preference records may lack these fields.
@get
external optionalModerationPrefs: PreferenceQueries.response => Nullable.t<
  SdkModerationTypes.fullPrefs,
> = "moderationPrefs"

@get
external optionalLabelers: SdkModerationTypes.fullPrefs => Nullable.t<
  array<SdkModerationTypes.prefsLabeler>,
> = "labelers"

let useLabelerSubscriptionMutation = () => {
  let queryClient = ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let preferences = PreferenceQueries.usePreferencesQuery()
  ReactQuery.useAsyncSuccessMutation({
    mutationFn: async ({did, subscribe}: subscription) => {
      // The public JS mutation boundary retains its real runtime validation.
      ZodSchema.object_(dict{"did": ZodSchema.string(), "subscribe": ZodSchema.boolean()})
      ->ZodSchema.parse({did, subscribe})
      ->ignore
      let labelerDids = switch ReactQuery.fullDataObserved(preferences) {
      | Nullable.Value(prefs) =>
        switch optionalModerationPrefs(prefs) {
        | Nullable.Value(prefs) =>
          optionalLabelers(prefs)->Nullable.getOr([])->Array.map(labeler => labeler.did)
        | _ => []
        }
      | _ => []
      }
      // Check the cap only after removing unavailable/deactivated/non-labelers.
      let invalidLabelers = []
      if labelerDids->Array.length > 0 {
        switch await appviewClient->Client.call(getProfiles, {actors: labelerDids}) {
        | Nullable.Value(result) =>
          for labelerDid of labelerDids->Array.asIterable {
            switch result.profiles->Array.find(profile => Profile.did(profile) === labelerDid) {
            | None => invalidLabelers->Array.push(labelerDid)->ignore
            | Some(profile) =>
              switch Profile.associated(profile) {
              | Some(associated) if !JsValue.isTruthy(associated.labeler) =>
                invalidLabelers->Array.push(labelerDid)->ignore
              | _ => ()
              }
            }
          }
        | _ => ()
        }
      }
      if invalidLabelers->Array.length > 0 {
        let _ = await Promise.all(
          invalidLabelers->Array.map(did =>
            pdsClient->Client.call(BskyPreferences.removeLabeler, did)
          ),
        )
      }
      if subscribe {
        if labelerDids->Array.length - invalidLabelers->Array.length >= maxLabelers {
          JsExn.throw(JsError.make("MAX_LABELERS"))
        }
        await pdsClient->Client.call(BskyPreferences.addLabeler, did)
      } else {
        await pdsClient->Client.call(BskyPreferences.removeLabeler, did)
      }
    },
    onSuccess: async (_, _) => await invalidate(queryClient),
  })
}
