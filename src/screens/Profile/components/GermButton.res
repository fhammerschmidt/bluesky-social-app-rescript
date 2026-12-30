module Ui = RescriptUi
module Style = NativeStyle
module Client = RescriptAtproto.Client
module Toast = RescriptUi.Toast

// The full signed declaration is SDK-owned and must be put back unchanged on undo.
type declaration

@module("#/lexicons") @scope(("com", "germnetwork"))
external declaration: Client.recordSchema<declaration> = "declaration"

@module("#/lib/async/until")
external until: (
  int,
  float,
  (option<ProfileModeration.view>, JsPromise.reason) => bool,
  unit => promise<ProfileModeration.view>,
) => promise<bool> = "until"

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

let whenAppViewReady = async (client, actor, condition) => {
  (
    await until(5, 1000., condition, () =>
      client->Client.call(ProfileQueries.getProfile, {actor: actor})
    )
  )->ignore
}

let platform = () =>
  if AppEnv.isIos {
    "iOS"
  } else if AppEnv.isAndroid {
    "android"
  } else {
    "web"
  }

let constructGermUrl = (germ, profile, viewerDid) =>
  try {
    let url = Url.make(ProfileModeration.germMessageMeUrl(germ))
    let path = Url.pathname(url)
    if path->String.endsWith("/") {
      Url.setPathname(url, path->String.slice(~start=0, ~end=path->String.length - 1))
    }
    Url.setPathname(url, Url.pathname(url) ++ "/" ++ platform())
    let did = ProfileModeration.did(profile)
    let hash = switch viewerDid {
    | Some(viewerDid) if viewerDid !== "" => "#" ++ did ++ "+" ++ viewerDid
    | _ => "#" ++ did
    }
    Url.setHash(url, hash)
    Some(Url.toString(url))
  } catch {
  | _ => None
  }

let isCustomGermDomain = url =>
  try Url.make(url)->Url.hostname !== "landing.ger.mx" catch {
  | _ => false
  }

let visible = germ =>
  switch ProfileModeration.germShowButtonTo(germ) {
  | "everyone" | "usersIFollow" => true
  | _ => false
  }

let isGermButtonVisible = germ => germ->Nullable.toOption->Option.mapOr(false, visible)

let visibleToViewer = (germ, profile) =>
  ProfileModeration.germShowButtonTo(germ) !== "usersIFollow" ||
    switch ProfileModeration.viewer(profile) {
    | Nullable.Value(viewer) => JsValue.isTruthy(ProfileModeration.followedBy(viewer))
    | _ => false
    }

let isGermButtonShown = (germ, profile, viewerDid) =>
  switch germ {
  | Nullable.Value(germ) if visible(germ) =>
    viewerDid === Some(ProfileModeration.did(profile)) ||
      (visibleToViewer(germ, profile) && constructGermUrl(germ, profile, viewerDid)->Option.isSome)
  | _ => false
  }

module Logo = {
  @react.component
  let make = (~size: [#small | #large]) => {
    let dimension = size === #large ? 32 : 16
    <ExpoImage.AssetWithCodec
      source={ExpoImage.requireAsset("../../../../assets/icons/community/germ_logo.webp")}
      accessibilityIgnoresInvertColors=false
      contentFit=#cover
      useAppleWebpCodec=true
      style={Style.Array([
        Ui.roundedFull,
        Style.Object(
          dict{"width": JsValue.toUnknown(dimension), "height": JsValue.toUnknown(dimension)},
        ),
      ])}
    />
  }
}

let pillStyle = right => Style.Object(
  dict{
    "paddingVertical": JsValue.toUnknown(PillSize.pillVertical),
    "paddingLeft": JsValue.toUnknown(PillSize.pillLeft),
    "paddingRight": JsValue.toUnknown(right),
  },
)

let profileHasGerm = profile =>
  profile
  ->ProfileModeration.associated
  ->Option.mapOr(false, associated => JsValue.isTruthy(ProfileModeration.germ(associated)))

let errorMessage = e =>
  switch e {
  | JsPromise.Null | Undefined => None
  | _ => JsPromise.rawMessageText(e)
  }

let logFailure = (ax, message, reason) =>
  if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
    PostUi.loggerErrorRaw(
      PostUi.logger(ax),
      message,
      dict{"safeMessage": JsValue.toUnknown(reason)},
    )->ignore
  }

module Self = {
  @react.component
  let make = (~did) => {
    let theme = Ui.useTheme()
    let ax = PostUi.useAnalytics()
    let {translate} = Lingui.useLingui()
    let control = Dialog.useDialogControl()
    let appviewClient = SessionContexts.useAppviewClient()
    let pdsClient = SessionContexts.usePdsClient()
    let queryClient = ReactQuery.useQueryClient()
    let key = ProfileQueries.\"RQKEY"(did)
    let params: Client.deleteRecordParams = {repo: did, rkey: "self"}
    let {mutate: deleteDeclaration, isPending} = ReactQuery.useSuccessErrorMutation({
      mutationFn: async () => {
        let previousRecord = await pdsClient
        ->Client.get(declaration, params)
        ->JsPromise.thenMap(result => Null.make(result.Client.value))
        ->JsPromise.catchMap(_ => Null.null)
        (await pdsClient->Client.delete(declaration, params))->ignore
        await whenAppViewReady(appviewClient, did, (profile, _) =>
          profile->Option.mapOr(false, profile => !profileHasGerm(profile))
        )
        previousRecord
      },
      onSuccess: (previousRecord, _) => {
        PostUi.metricEvent(ax, MetricEvent.profileAssociatedGermSelfDisconnect, {})
        let undo = () =>
          switch previousRecord {
          | Null.Null => ()
          | Value(record) =>
            let reconnect = async () => {
              (await pdsClient->Client.put(declaration, record, params))->ignore
              await whenAppViewReady(appviewClient, did, (profile, _) =>
                profile->Option.mapOr(false, profileHasGerm)
              )
              await ReactQuery.refetchQueries(queryClient, {queryKey: key})
              Toast.showDefault(React.string(translate(Lingui.msgTag`Germ DM reconnected`)))
              PostUi.metricEvent(ax, MetricEvent.profileAssociatedGermSelfReconnect, {})
            }
            reconnect()
            ->JsPromise.catchRaw(e => {
              Toast.showText(
                translate(
                  Lingui.optionalTextMsgTag`Failed to reconnect Germ DM. Error: ${errorMessage(e)}`,
                ),
                {kind: #error},
              )
              logFailure(ax, "Failed to reconnect Germ DM link", e)
            })
            ->ignore
          }
        BadgeUi.closeThen(control, () => {
          ReactQuery.refetchQueries(queryClient, {queryKey: key})->ignore
          Toast.showDefault(
            <Toast.Outer>
              <Toast.Icon />
              <Toast.Text>{Lingui.trans(Lingui.msgTag`Germ DM disconnected`)}</Toast.Text>
              {switch previousRecord {
              | Null.Null => ReactElements.falseNode
              | Value(_) =>
                <Toast.Action label={translate(Lingui.msgTag`Undo`)} onPress=undo>
                  {Lingui.trans(Lingui.msgTag`Undo`)}
                </Toast.Action>
              }}
            </Toast.Outer>,
          )
        })
      },
      onError: Some(
        error => {
          Toast.showText(
            translate(
              Lingui.optionalTextMsgTag`Failed to disconnect Germ DM. Error: ${errorMessage(
                error,
              )}`,
            ),
            {kind: #error},
          )
          logFailure(ax, "Failed to disconnect Germ DM link", error)
        },
      ),
    })
    <>
      <Button
        label={translate(Lingui.msgTag`Learn more about your Germ DM link`)}
        onPress={_ => {
          PostUi.metricEvent(ax, MetricEvent.profileAssociatedGermClickSelfInfo, {})
          BadgeUi.openDialog(control)
        }}
        size=#small
        color=#secondary
        style={pillStyle(PillSize.pillRightText)}
      >
        <Logo size=#small />
        <Button.Text style={Style.Object(theme.atoms.text)}>
          {Lingui.trans(Lingui.msgTag`Germ DM`)}
        </Button.Text>
      </Button>
      <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
        <Dialog.HandleView />
        <Dialog.ScrollableInnerView
          label={translate(Lingui.msgTag`Germ DM Link`)}
          style=?{Ui.web(
            Style.Array([
              Style.Object(
                dict{"maxWidth": JsValue.toUnknown(400), "borderRadius": JsValue.toUnknown(36)},
              ),
            ]),
          )->Style.optionalProp}
        >
          <NativeView
            style={Style.Array([
              Ui.flexRow,
              Ui.alignCenter,
              Style.Object(dict{"gap": JsValue.toUnknown(6)}),
            ])}
          >
            <Logo size=#large />
            <Typography style={Style.Array([Ui.text2xl, Ui.fontBold])}>
              {Lingui.trans(Lingui.msgTag`Germ DM Link`)}
            </Typography>
          </NativeView>
          <Typography style={Style.Array([Ui.textMd, Ui.leadingSnug, Ui.mtSm])}>
            {Lingui.trans(
              Lingui.msgTag`This button lets others open the Germ DM app to send you a message. You can manage its visibility from the Germ DM app, or you can disconnect your Bluesky account from Germ DM altogether by clicking the button below.`,
            )}
          </Typography>
          <NativeView style={Style.Array([Ui.mt2xl, Ui.gapMd])}>
            <Button
              label={translate(Lingui.msgTag`Got it`)}
              size=#large
              color=#primary
              onPress={_ => BadgeUi.close(control)}
            >
              <Button.Text>{Lingui.trans(Lingui.msgTag`Got it`)}</Button.Text>
            </Button>
            <Button
              label={translate(Lingui.msgTag`Disconnect Germ DM`)}
              size=#large
              color=#secondary
              onPress={_ => deleteDeclaration()}
              disabled=isPending
            >
              {isPending ? <Button.Icon icon=loaderIcon /> : ReactElements.falseNode}
              <Button.Text>{Lingui.trans(Lingui.msgTag`Disconnect Germ DM`)}</Button.Text>
            </Button>
          </NativeView>
        </Dialog.ScrollableInnerView>
      </Dialog.OuterView>
    </>
  }
}

type props = {germ: ProfileModeration.germ, profile: ProfileModeration.view}

@react.componentWithProps
let make = ({germ, profile}: props) => {
  let theme = Ui.useTheme()
  let ax = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let {currentAccount} = SessionContexts.useSession()
  let linkWarningControl = Dialog.useDialogControl()
  let viewerDid = currentAccount->Option.map(account => account.did)
  if !visible(germ) {
    React.null
  } else if viewerDid === Some(ProfileModeration.did(profile)) {
    <Self did={ProfileModeration.did(profile)} />
  } else if !visibleToViewer(germ, profile) {
    React.null
  } else {
    switch constructGermUrl(germ, profile, viewerDid) {
    | None => React.null
    | Some(url) =>
      <>
        <Link
          to={Link.Path(url)}
          onPress={event => {
            PostUi.metricEvent(ax, MetricEvent.profileAssociatedGermClickToChat, {})
            if isCustomGermDomain(url) {
              NativeEvents.preventGestureDefault(event)
              BadgeUi.openDialog(linkWarningControl)
              NativeEvents.False
            } else {
              NativeEvents.Void
            }
          }}
          label={translate(Lingui.msgTag`Open Germ DM`)}
          overridePresentation=false
          shouldProxy=false
          size=#small
          color=#secondary
          style={pillStyle(PillSize.pillRightArrow)}
        >
          <Logo size=#small />
          <Button.Text style={Style.Object(theme.atoms.text)}>
            {Lingui.trans(Lingui.msgTag`Germ DM`)}
          </Button.Text>
          {React.jsx(
            SvgIconArrow.\"ArrowTopRight_Stroke2_Corner0_Rounded",
            dict{
              "style": JsValue.toUnknown([
                Style.Object(theme.atoms.text),
                Style.Object(dict{"marginLeft": JsValue.toUnknown(-4)}),
              ]),
              "width": JsValue.toUnknown(12),
            },
          )}
        </Link>
        <LinkWarning.Custom
          control=linkWarningControl link={{href: url, displayText: "", share: false}}
        />
      </>
    }
  }
}

let \"GermButton" = make
