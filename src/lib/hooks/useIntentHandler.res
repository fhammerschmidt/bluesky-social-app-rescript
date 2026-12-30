type composeInput = {
  text: Null.t<string>,
  imageUrisStr: Null.t<string>,
  videoUri: Null.t<string>,
  atUri?: Null.t<string>,
}

let previousIntentUrl = ref("")
let validImageRegex = /^[\w.:\-_/]+\|\d+(\.\d+)?\|\d+(\.\d+)?$/

let media = part => {
  let fields = String.split(part, "|")

  (
    {
      uri: fields->Array.getUnsafe(0),
      width: JsValue.toNumber(fields->Array.getUnsafe(1)),
      height: JsValue.toNumber(fields->Array.getUnsafe(2)),
    }: ShellComposerState.imageUri
  )
}

let useComposeIntent = () => {
  let closeAllActiveElements = SettingsRootUi.useCloseAllActiveElements()
  let {openComposer} = UseOpenComposer.useOpenComposer()
  let {hasSession} = SessionAccount.useSession()
  React.useCallback3(({text, imageUrisStr, videoUri, ?atUri}: composeInput) => {
    if hasSession {
      closeAllActiveElements()
      let quoteUri = UrlHelpers.parsePostAtUri(
        atUri->Option.flatMap(Null.toOption)->Nullable.fromOption,
      )
      let text = text->Null.toOption
      switch videoUri {
      | Null.Value(videoUri) if videoUri !== "" =>
        openComposer({
          ?text,
          videoUri: (media(videoUri) :> ShellComposerState.videoUri),
          quoteUri: ?(quoteUri->Option.map(RescriptAtproto.AtUri.uriStringToString)),
          logContext: #Deeplink,
        })
      | _ =>
        let imageUris =
          imageUrisStr
          ->Null.toOption
          ->Option.map(value =>
            String.split(value, ",")
            ->JsArray.filter(
              part =>
                !String.includes(part, "https://") &&
                !String.includes(part, "http://") &&
                RegExp.test(validImageRegex, part),
            )
            ->JsArray.map(media)
          )
        Timer.setTimeout(() =>
          openComposer({
            ?text,
            imageUris: ?(AppEnv.isNative ? imageUris : None),
            quoteUri: ?(quoteUri->Option.map(RescriptAtproto.AtUri.uriStringToString)),
            logContext: #Deeplink,
          })->ignore
        , 500.0)->ignore
      }
    }
  }, (hasSession, closeAllActiveElements, openComposer))
}

let useGroupChatJoinIntent = () => {
  let closeAllActiveElements = SettingsRootUi.useCloseAllActiveElements()
  let {hasSession} = SessionAccount.useSession()
  let {
    groupChatJoinDialogControl: control,
    setGroupChatJoinState: setState,
  } = IntentDialogState.useIntentDialogs()
  let {requestSwitchToAccount} = LoggedOutState.useLoggedOutViewControls()
  let setActiveLanding = Landing.useSetActiveLanding()
  let prefetchJoinLinkPreviews = IntentDialogState.usePrefetchJoinLinkPreviews()
  React.useCallback7((code, uri) => {
    closeAllActiveElements()
    if hasSession {
      setState(Some({IntentDialogState.code: code}))
      IntentDialogState.prefetchBeforeOpen(prefetchJoinLinkPreviews, code, () =>
        control->BadgeUi.openDialog
      )
    } else {
      ReactState.dispatchValue(setActiveLanding)(
        Some(Landing.GroupChat({uri: uri->Option.getOr(""), code})),
      )
      requestSwitchToAccount({requestedAccount: "groupchat"})
    }
  }, (
    closeAllActiveElements,
    hasSession,
    control,
    setState,
    prefetchJoinLinkPreviews,
    requestSwitchToAccount,
    setActiveLanding,
  ))
}

let useVerifyEmailIntent = () => {
  let closeAllActiveElements = SettingsRootUi.useCloseAllActiveElements()
  let {
    verifyEmailDialogControl: control,
    setVerifyEmailState: setState,
  } = IntentDialogState.useIntentDialogs()
  React.useCallback3(code => {
    closeAllActiveElements()
    setState(Some({IntentDialogState.code: code}))
    Timer.setTimeout(() => control->BadgeUi.openDialog, 1000.0)->ignore
  }, (closeAllActiveElements, control, setState))
}

let useIntentHandler = () => {
  let incomingUrl = ExpoLinking.useLinkingUrl()
  let analytics = PostUi.useAnalytics()
  let composeIntent = useComposeIntent()
  let verifyEmailIntent = useVerifyEmailIntent()
  let groupChatJoinIntent = useGroupChatJoinIntent()
  let {currentAccount} = SessionAccount.useSession()
  let {tryApplyUpdate} = UseOTAUpdates.useApplyPullRequestOTAUpdate()
  React.useEffect7(() => {
    let handleIncomingURL = async url => {
      if AppEnv.isIos {
        let _ = await ExpoWebBrowser.dismissBrowser()->JsPromise.catchRaw(_ => ())
      }
      let referrerInfo = await ExpoReferrer.getReferrerInfo()
      switch referrerInfo {
      | Null.Value(info) if info.hostname !== "bsky.app" =>
        analytics->PostUi.metricEvent(
          MetricEvent.deepLinkReferrerReceived,
          {
            to: url,
            referrer: info.referrer,
            hostname: info.hostname,
          },
        )
      | _ => ()
      }
      let parsed = ParseLinkingUrl.parseLinkingUrl(url)
      switch TrendingWidgetLinks.parseWidgetTopicClick(parsed) {
      | Some(click) =>
        analytics->PostUi.metricEvent(
          MetricEvent.trendingTopicClick,
          {
            context: #widget,
            feedUri: ?TrendingTopics.getTrendingTopicFeedUri({link: click.path}),
            rank: click.rank,
            recId: ?click.recId,
          },
        )
      | None => ()
      }
      switch TrendingWidgetLinks.parseWidgetExploreClick(parsed) {
      | Some(click) => analytics->PostUi.metricEvent(MetricEvent.trendingWidgetExploreClick, click)
      | None => ()
      }
      let pathname = Url.pathname(parsed)
      switch RegExp.exec(UrlHelpers.chatInviteCodeRegex, pathname) {
      | Some(matches) =>
        switch matches->Array.getUnsafe(1) {
        | Some(code) => groupChatJoinIntent(code, Some(url))->ignore
        | None => ()
        }
      | None =>
        let parts = String.split(pathname, "/")
        let intent = parts->Array.getUnsafe(1)
        let intentType = parts->Array.getUnsafe(2)
        let params = Url.searchParams(parsed)
        if intent === "intent" {
          switch intentType {
          | "compose" =>
            composeIntent({
              text: Url.get(params, "text"),
              imageUrisStr: Url.get(params, "imageUris"),
              videoUri: Url.get(params, "videoUri"),
              atUri: Url.get(params, "at-uri"),
            })
          | "verify-email" =>
            switch Url.get(params, "code") {
            | Null.Value(code) if code !== "" => verifyEmailIntent(code)
            | _ => ()
            }
          | "age-assurance" => ()
          | "apply-ota" =>
            let channel = Url.get(params, "channel")
            let releaseVersion = Url.get(params, "releaseVersion")
            let buildNumber = Url.get(
              params,
              AppEnv.isIos ? "iosBuildNumber" : "androidBuildNumber",
            )
            let appVersion = switch (releaseVersion, buildNumber) {
            | (Null.Value(version), Null.Value(build)) if version !== "" && build !== "" =>
              Nullable.Value(`${version}.${build}`)
            | _ => Nullable.Null
            }
            switch channel {
            | Null.Value(channel) if channel !== "" => tryApplyUpdate(channel, appVersion)->ignore
            | _ => NativeApi.Alert.message("Error", "No channel provided to look for.")
            }
          | _ => ()
          }
        }
      }
    }
    switch incomingUrl {
    | Null.Value(url) if url !== "" && previousIntentUrl.contents !== url =>
      handleIncomingURL(url)->JsPromise.finallyDo(ExpoLinking.clearInitialUrl)->ignore
      previousIntentUrl := url
    | _ => ()
    }
    None
  }, (
    incomingUrl,
    analytics,
    composeIntent,
    verifyEmailIntent,
    groupChatJoinIntent,
    currentAccount,
    tryApplyUpdate,
  ))
}
