module Style = NativeStyle
module Ui = RescriptUi

type props = {}
type queueInfo = {activated: bool, estimatedTimeMs?: float, placeInQueue?: float}
type logDetails = {err: string}

@module("#/lexicons") @scope(("com", "atproto", "temp"))
external checkSignupQueue: RescriptAtproto.Client.method<unit, queueInfo> = "checkSignupQueue"

let msToString = ms =>
  switch ms {
  | Some(ms) if JsValue.isTruthy(ms) && ms > 0. =>
    let estimatedTimeMins = Math.ceil(ms / 60000.)
    if estimatedTimeMins > 59. {
      let estimatedTimeHrs = Math.round(estimatedTimeMins / 60.)
      if estimatedTimeHrs > 6. {
        None
      } else {
        Some(
          `${Float.toString(estimatedTimeHrs)} ${Lingui.pluralText(
              estimatedTimeHrs,
              {one: "hour", other: "hours"},
            )}`,
        )
      }
    } else {
      Some(
        `${Float.toString(estimatedTimeMins)} ${Lingui.pluralText(
            estimatedTimeMins,
            {one: "minute", other: "minutes"},
          )}`,
      )
    }
  | _ => None
  }

let colWidth = Style.Object(dict{"maxWidth": JsValue.toUnknown(400)})

@react.componentWithProps
let make = (_: props) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let insets = NativeSafeArea.useInsets()
  let {gtMobile} = Breakpoints.useBreakpoints()
  let onboardingDispatch = ShellOnboarding.useOnboardingDispatch()
  let {logoutCurrentAccount, refreshSession} = SessionContexts.useSessionApi()
  let pdsClient = SessionContexts.usePdsClient()
  let (isProcessing, setProcessing) = ReactState.useBoolState(false)
  let (estimatedTime, setEstimatedTime) = ReactState.useEmptyStringState()
  let (placeInQueue, setPlaceInQueue) = ReactState.useEmptyFloatState()

  let checkStatus = React.useCallback6(
    NativeControl.createConditionalAwaitChainGuard(
      () => {
        setProcessing(true)
        true
      },
      () => pdsClient->RescriptAtproto.Client.callWithoutParams(checkSignupQueue),
      (_, result) =>
        if result.activated {
          // Use the freshly exchanged token, not the current render’s stale account scope.
          Some({
            pending: refreshSession(),
            finish: refreshed => {
              if (
                !SessionData.isSignupQueued(refreshed->Option.flatMap(account => account.accessJwt))
              ) {
                onboardingDispatch(ShellOnboarding.Start({}))
              }
            },
          })
        } else {
          setEstimatedTime(msToString(result.estimatedTimeMs))
          result.placeInQueue->Option.forEach(position => setPlaceInQueue(Math.max(position, 1.)))
          setProcessing(false)
          None
        },
      () => setProcessing(false),
      reason => {
        Logger.logger.error(
          LoggerTypes.Text("Failed to check signup queue"),
          Some(({err: JsPromise.rawToString(reason)}: logDetails)),
        )
        setProcessing(false)
      },
    ),
    (
      setProcessing,
      setEstimatedTime,
      setPlaceInQueue,
      onboardingDispatch,
      pdsClient,
      refreshSession,
    ),
  )
  React.useEffect1(() => {
    checkStatus()->ignore
    let interval = Timer.setIntervalReturning(checkStatus, 60000.)
    Some(() => Timer.clearInterval(interval))
  }, [checkStatus])

  let checkBtn =
    <Button.Async
      variant=#solid
      color=#primary
      size=#large
      label={translate(Lingui.msgTag`Check my status`)}
      onPress=checkStatus
      disabled=isProcessing
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Check my status"}))}</Button.Text>
      {isProcessing ? <Button.Icon icon=Loader.make /> : ReactElements.falseNode}
    </Button.Async>
  let logoutBtn =
    <Button
      variant=#ghost
      size=#large
      color=#primary
      label={translate(Lingui.msgTag`Sign out`)}
      onPress={_ => logoutCurrentAccount(#SignupQueued)}
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Sign out"}))}</Button.Text>
    </Button>
  let webLayout = AppEnv.isWeb && gtMobile

  <NativeControls.FormSheetModal
    visible=true
    animationType=?{Platform.native(#slide)}
    presentationStyle=#formSheet
    supportedOrientations={AppEnv.isIpad
      ? [#portrait, #"portrait-upside-down", #"landscape-left", #"landscape-right"]
      : [#portrait]}
    style={Style.Array([Ui.web(Ui.utilScreenOuter)])}
  >
    {AppEnv.isIos && !Ui.isLiquidGlass
      ? <NativeStatusBar.View animated=true barStyle=#"light-content" />
      : ReactElements.falseNode}
    <NativeControls.ScrollView
      style={Style.Array([Ui.flex1, Style.Object(theme.atoms.bg)])}
      contentContainerStyle={Style.Object(dict{"borderWidth": JsValue.toUnknown(0)})}
      bounces=false
    >
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.justifyCenter,
          gtMobile ? Ui.pt4xl : Style.Array([Ui.pxXl, Ui.ptXl]),
        ])}
      >
        <NativeView style={Style.Array([Ui.flex1, colWidth])}>
          <NativeView style={Style.Array([Ui.wFull, Ui.justifyCenter, Ui.alignCenter, Ui.my4xl])}>
            <SplashUi.Logo allowVariants=false width=120. />
          </NativeView>
          <Ui.Text style={Style.Array([Ui.text4xl, Ui.fontBold, Ui.pbSm])}>
            {Lingui.trans(Lingui.msg({message: "You're in line"}))}
          </Ui.Text>
          <Typography.Paragraph
            style={Style.Array([Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: "There's been a rush of new users to Bluesky! We'll activate your account as soon as we can.",
              }),
            )}
          </Typography.Paragraph>
          <NativeView
            style={Style.Array([
              Ui.roundedSm,
              Ui.px2xl,
              Ui.py4xl,
              Ui.mt2xl,
              Ui.mbMd,
              Ui.border,
              Style.Object(theme.atoms.bg_contrast_25),
              Style.Object(theme.atoms.border_contrast_medium),
            ])}
          >
            {switch placeInQueue {
            | Some(position) =>
              <Ui.Text style={Style.Array([Ui.text5xl, Ui.textCenter, Ui.fontBold, Ui.mb2xl])}>
                {React.float(position)}
              </Ui.Text>
            | None => ReactElements.falseNode
            }}
            <Typography.Paragraph style={Style.Array([Ui.textCenter])}>
              {placeInQueue->Option.isSome
                ? Lingui.trans(Lingui.msg({message: "left to go."}))
                : Lingui.trans(Lingui.msg({message: "You are in line."}))}
              {React.string(" ")}
              {switch estimatedTime {
              | Some(estimatedTime) if JsValue.isTruthy(estimatedTime) =>
                Lingui.trans(
                  Lingui.msgTag`We estimate ${Lingui.Text(
                    estimatedTime,
                  )} until your account is ready.`,
                )
              | _ =>
                Lingui.trans(
                  Lingui.msg({message: "We will let you know when your account is ready."}),
                )
              }}
            </Typography.Paragraph>
          </NativeView>
          {if webLayout {
            <NativeView
              style={Style.Array([
                Ui.wFull,
                Ui.flexRow,
                Ui.justifyBetween,
                Ui.pt5xl,
                Style.Object(dict{"paddingBottom": JsValue.toUnknown(200)}),
              ])}
            >
              {logoutBtn}
              {checkBtn}
            </NativeView>
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
      </NativeView>
    </NativeControls.ScrollView>
    {if !webLayout {
      <NativeView
        style={Style.Array([
          Ui.alignCenter,
          Style.Object(theme.atoms.bg),
          gtMobile ? Ui.px5xl : Ui.pxXl,
          Style.Object(
            dict{
              "paddingBottom": JsValue.toUnknown(
                Math.max(insets.bottom, Ui.paddingBottom(Ui.pb5xl)),
              ),
            },
          ),
        ])}
      >
        <NativeView style={Style.Array([Ui.wFull, Ui.gapSm, colWidth])}>
          {checkBtn}
          {logoutBtn}
        </NativeView>
      </NativeView>
    } else {
      ReactElements.falseNode
    }}
  </NativeControls.FormSheetModal>
}

let \"SignupQueued" = make
