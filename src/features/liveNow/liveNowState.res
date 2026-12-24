module Lingui = Bindings.Lingui

let \"DEFAULT_ALLOWED_DOMAINS" = [
  "twitch.tv",
  "stream.place",
  "bluecast.app",
  "youtube.com",
  "substack.com",
  "beehiiv.com",
]

type configException = {did: string, allow: array<string>}
type workerConfig = {allow: array<string>, exceptions: array<configException>}
type appConfig = {liveNow: workerConfig}
@module("#/state/appConfig") external useAppConfig: unit => appConfig = "useAppConfig"
@get external liveNowBetaDisable: PostUi.features => string = "LiveNowBetaDisable"

type config = {
  canGoLive: bool,
  currentAccountAllowedHosts: Set.t<string>,
  defaultAllowedHosts: Set.t<string>,
  allowedHostsExceptionsByDid: Map.t<string, Set.t<string>>,
}

let useLiveNowConfig = () => {
  let ax = PostUi.useAnalytics()
  let {liveNow} = useAppConfig()
  let {?currentAccount} = BadgeUi.useSession()
  React.useMemo3(() => {
    let features = ax->PostUi.features
    let disabled = features->PostUi.enabled(features->liveNowBetaDisable)
    let defaultAllowedHosts = \"DEFAULT_ALLOWED_DOMAINS"->Array.concat(liveNow.allow)->Set.fromArray
    let allowedHostsExceptionsByDid = Map.make()
    liveNow.exceptions->Array.forEach(ex =>
      allowedHostsExceptionsByDid->Map.set(
        ex.did,
        \"DEFAULT_ALLOWED_DOMAINS"->Array.concat(ex.allow)->Set.fromArray,
      )
    )
    switch currentAccount {
    | Some(account)
      if Bindings.JsValue.isTruthy(account) &&
      Bindings.JsValue.isTruthy(account.did) &&
      !disabled => {
        canGoLive: true,
        currentAccountAllowedHosts: allowedHostsExceptionsByDid
        ->Map.get(account.did)
        ->Option.getOr(defaultAllowedHosts),
        defaultAllowedHosts,
        allowedHostsExceptionsByDid,
      }
    | _ => {
        canGoLive: false,
        currentAccountAllowedHosts: Set.make(),
        defaultAllowedHosts,
        allowedHostsExceptionsByDid,
      }
    }
  }, (ax, liveNow, currentAccount))
}

type status = LiveStatusTypes.status
@get external statusKind: status => string = "status"
@get @return(nullable) external statusUri: status => option<string> = "uri"
@get external rawUri: status => option<string> = "uri"
@get external cid: status => option<string> = "cid"
@get external embed: status => unknown = "embed"
@get external disabled: status => option<bool> = "isDisabled"
@get external expiresAt: status => option<string> = "expiresAt"
@get external record: status => unknown = "record"
@get external profileStatus: Bindings.ProfileModeration.view => Nullable.t<status> = "status"

@obj
external makeDefault: (
  ~status: string,
  ~isDisabled: bool,
  ~isActive: bool,
  ~record: dict<unknown>,
) => status = ""

@obj
external makeActive: (
  ~uri: option<string>,
  ~cid: option<string>,
  ~isDisabled: bool,
  ~isActive: bool,
  ~status: string,
  ~embed: unknown,
  ~expiresAt: option<string>,
  ~record: unknown,
) => status = ""

let defaultState = makeDefault(~status="", ~isDisabled=false, ~isActive=false, ~record=dict{})

let isStatusValidForViewers = (status, config) =>
  if status->statusKind !== "app.bsky.actor.status#live" {
    false
  } else {
    switch status->statusUri {
    | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
      try {
        let liveDid = uri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.host
        switch LexiconBindings.asType(LexiconBindings.externalStatusEmbedView, status->embed) {
        | Nullable.Value(embed) =>
          let host = LiveNowUtils.getLiveNowHost(embed.externalData.uri)
          let isValidException =
            config.allowedHostsExceptionsByDid
            ->Map.get(liveDid)
            ->Option.map(hosts => LiveNowUtils.isAllowedLiveNowHost(host, hosts))
            ->Option.getOr(false)
          let isValidForAnyone = LiveNowUtils.isAllowedLiveNowHost(host, config.defaultAllowedHosts)
          isValidException || isValidForAnyone
        | _ => false
        }
      } catch {
      | _ => false
      }
    | _ => false
    }
  }

@module("#/state/cache/profile-shadow")
external useMaybeProfileShadow: Nullable.t<Bindings.ProfileModeration.view> => Nullable.t<
  Bindings.ProfileModeration.view,
> = "useMaybeProfileShadow"

@get external filters: Bindings.ProfileModeration.ui => bool = "filter"

let getStatus = profile =>
  switch profile {
  | Nullable.Value(profile)
    if Bindings.JsValue.isTruthy(profile) && Bindings.JsObject.hasProperty(profile, "status") =>
    let status = profile->profileStatus
    Bindings.JsValue.isTruthy(status) ? status : Nullable.undefined
  | _ => Nullable.undefined
  }

let useActorStatus = actor => {
  let shadowed = useMaybeProfileShadow(actor)
  let hasStatus = Bindings.JsValue.isTruthy(getStatus(shadowed))
  let tick = PollCardUi.useTickEveryMinute(hasStatus)
  let config = useLiveNowConfig()
  let moderationOpts = PostUi.useModerationOpts()
  let moderation = React.useMemo2(() => {
    switch (actor, moderationOpts) {
    | (Nullable.Value(actor), Nullable.Value(opts))
      if Bindings.JsValue.isTruthy(actor) &&
      Bindings.JsObject.hasProperty(actor, "status") &&
      Bindings.JsValue.isTruthy(actor->profileStatus) =>
      Nullable.make(Bindings.ProfileModeration.moderateStatus(actor, opts))
    | _ => Nullable.undefined
    }
  }, (actor, moderationOpts))
  React.useMemo4(() => {
    // Keep an actual tick read in emitted JS: React Compiler otherwise removes the minute dependency.
    let _ = Bindings.JsValue.isTruthy(tick)
    let filtered = switch moderation {
    | Nullable.Value(decision) => decision->Bindings.ProfileModeration.ui("contentList")->filters
    | _ => false
    }
    if filtered {
      defaultState
    } else {
      switch getStatus(shadowed) {
      | Nullable.Value(status) =>
        let isValid = isStatusValidForViewers(status, config)
        let isDisabled = switch status->disabled {
        | Some(value) if Bindings.JsValue.isTruthy(value) => value
        | _ => false
        }
        let isActive = LiveNowUtils.isStatusStillActive(status->expiresAt)
        makeActive(
          ~uri=status->rawUri,
          ~cid=status->cid,
          ~isDisabled,
          ~isActive=isValid && !isDisabled && isActive,
          ~status="app.bsky.actor.status#live",
          ~embed=status->embed,
          ~expiresAt=status->expiresAt,
          ~record=status->record,
        )
      | _ => defaultState
      }
    }
  }, (shadowed, config, tick, moderation))
}

type linkMeta = {url: string}

@module("#/lib/link-meta/link-meta")
external getLinkMeta: string => promise<linkMeta> = "getLinkMeta"

let useLiveLinkMetaQuery = url => {
  let liveNowConfig = useLiveNowConfig()
  let l = Lingui.useLingui().translate
  Bindings.ReactQuery.useEnabledQuery({
    enabled: Bindings.JsValue.isTruthy(url),
    queryKey: ("link-meta", url),
    queryFn: async () => {
      switch url {
      | Null.Value(url) if Bindings.JsValue.isTruthy(url) =>
        let host = LiveNowUtils.getLiveNowHost(url)
        if !LiveNowUtils.isAllowedLiveNowHost(host, liveNowConfig.currentAccountAllowedHosts) {
          let {formatted} = LiveNowUtils.getLiveServiceNames(
            liveNowConfig.currentAccountAllowedHosts,
          )
          JsError.throwWithMessage(
            l(
              Lingui.msgTag`This service is not supported while the Live feature is in beta. Allowed services: ${Lingui.Text(
                formatted,
              )}.`,
            ),
          )
        }
        let meta = await getLinkMeta(url)
        Some(meta)
      | _ => None
      }
    },
  })
}

@module("#/state/session") external usePdsClient: unit => RescriptAtproto.Client.t = "usePdsClient"
type liveRecord

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external liveStatusSchema: RescriptAtproto.Client.recordSchema<liveRecord> = "status"

type logger
@get external logger: PostUi.analytics => logger = "logger"
type logDetails = {safeMessage: Bindings.JsPromise.reason}
@send external logError: (logger, string, logDetails) => unit = "error"
type shadowUpdate = {status: option<status>}

@module("#/state/cache/profile-shadow")
external updateProfileShadow: (Bindings.ReactQuery.client, string, shadowUpdate) => unit =
  "updateProfileShadow"

let useRemoveLiveStatusMutation = () => {
  let ax = PostUi.useAnalytics()
  let {?currentAccount} = BadgeUi.useSession()
  let pdsClient = usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let control = LiveViewerUi.useDialogContext()
  let l = Lingui.useLingui().translate
  Bindings.ReactQuery.useSettledAction({
    mutationFn: async () => {
      switch currentAccount {
      | Some(account) if Bindings.JsValue.isTruthy(account) =>
        let _ = await pdsClient->RescriptAtproto.Client.delete(
          liveStatusSchema,
          {repo: account.did, rkey: "self"},
        )
      | _ => JsError.throwWithMessage("Not logged in")
      }
    },
    onError: e => ax->logger->logError("Failed to remove live status", {safeMessage: e}),
    onSuccess: () => {
      ax->PostUi.metric("live:remove", dict{})
      DmMessageActionUi.toast(l(Lingui.msgTag`You are no longer live`))
      control.close(() =>
        switch currentAccount {
        | Some(account) if Bindings.JsValue.isTruthy(account) =>
          updateProfileShadow(queryClient, account.did, {status: None})
        | _ => ()
        }
      )
      ()
    },
  })
}
