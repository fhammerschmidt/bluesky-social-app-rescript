module Style = NativeStyle
type profileRoute = {name: string}

module Handle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module Close = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}

module Link = {
  type props = {
    testID: string,
    to: string,
    label: string,
    color: [#primary | #secondary],
    size: [#large],
    style: Style.t,
    onPress: RescriptUi.gestureEvent => KnownFollowersUi.pressResult,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module ButtonIcon = {
  type props = {icon: React.component<dict<unknown>>, position: [#right]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/components/Link")
external isClickEventWithMetaKey: RescriptUi.gestureEvent => bool = "isClickEventWithMetaKey"

module Inner = {
  @react.component
  let make = (~app: UseAtmosphereAppsQuery.app, ~metric) => {
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let analytics = PostUi.useAnalytics()
    let metricContext = AtmosphereMetricsContext.useAtmosphereMetricContext()
    let control = BadgeUi.useDialogContext()
    let openLink = PostMenuUi.useOpenLink()
    let navigation = ReactNavigation.useNavigation()
    let closeThen = (event, action) =>
      if isClickEventWithMetaKey(event) {
        KnownFollowersUi.Void
      } else {
        BadgeUi.preventDefault(event)
        BadgeUi.closeThen(control, action)
        KnownFollowersUi.False
      }
    let profile = app.profile->Nullable.toOption
    let url = app.url->Option.filter(url => url !== "")
    <NativeView style={Style.Array([RescriptUi.gapLg])}>
      <NativeView style=RescriptUi.relative>
        <AppBanner source=?app.banner />
        <Close />
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.px2xs, RescriptUi.gapLg])}>
        <AppCardParts.Identity app size=#lg />
        {switch app.description {
        | Some(description) if description !== "" =>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_high),
            ])}
          >
            {React.string(description)}
          </RescriptUi.Text>
        | _ => ReactElements.undefined
        }}
        <AppCardParts.Followers profile=app.profile />
        {if Option.isSome(url) || Option.isSome(profile) {
          <NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.flexWrap, RescriptUi.gapSm])}
          >
            {switch url {
            | Some(url) =>
              <Link
                testID="appDialogVisit"
                to=url
                label={translate(Lingui.msgTag`Visit the ${Lingui.Text(app.title)} website`)}
                color=#primary
                size=#large
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.justifyCenter,
                  Style.Object(dict{"minWidth": JsValue.toUnknown(130.0)}),
                ])}
                onPress={event => {
                  AppCardMetricEvents.log(
                    analytics,
                    metricContext,
                    metric,
                    #"atmosphere:appDialog:websitePressed",
                  )
                  closeThen(event, () => openLink(url)->ignore)
                }}
              >
                <BadgeUi.ButtonText>
                  {React.string(translate(Lingui.msgTag`Website`))}
                </BadgeUi.ButtonText>
                <ButtonIcon
                  icon={SvgIconSquare.\"SquareArrowTopRight_Stroke2_Corner0_Rounded"}
                  position=#right
                />
              </Link>
            | None => ReactElements.undefined
            }}
            {switch profile {
            | Some(profile) =>
              <Link
                testID="appDialogProfile"
                to={PostUi.makeProfileLink(profile, [])}
                label={translate(Lingui.msgTag`View profile`)}
                color=#secondary
                size=#large
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.justifyCenter,
                  Style.Object(dict{"minWidth": JsValue.toUnknown(180.0)}),
                ])}
                onPress={event => {
                  AppCardMetricEvents.log(
                    analytics,
                    metricContext,
                    metric,
                    #"atmosphere:appDialog:profilePressed",
                  )
                  closeThen(event, () =>
                    ReactNavigation.navigateWithParams(
                      navigation,
                      "Profile",
                      {name: ProfileModeration.did(profile)},
                    )->ignore
                  )
                }}
              >
                <BadgeUi.ButtonText>
                  {React.string(translate(Lingui.msgTag`View profile`))}
                </BadgeUi.ButtonText>
              </Link>
            | None => ReactElements.undefined
            }}
          </NativeView>
        } else {
          ReactElements.undefined
        }}
      </NativeView>
    </NativeView>
  }
}

@react.component
let make = (~control, ~app: UseAtmosphereAppsQuery.app, ~metric) => {
  let {translate} = Lingui.useLingui()
  let snapshot = AtmosphereMetricsContext.useAtmosphereMetricsSnapshot()
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <Handle />
    <LiveViewerUi.ScrollableInner
      label={translate(Lingui.msgTag`${Lingui.Text(app.title)} details`)}
      style={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.web(
          Style.Object(
            dict{"maxWidth": JsValue.toUnknown(440.0), "borderRadius": JsValue.toUnknown(24.0)},
          ),
        ),
      ])}
      contentContainerStyle={Style.Array([RescriptUi.pLg])}
    >
      <AtmosphereMetricsContext.Restore snapshot surface=#appDialog>
        <Inner app metric />
      </AtmosphereMetricsContext.Restore>
    </LiveViewerUi.ScrollableInner>
  </BadgeUi.DialogOuter>
}

let \"AppDialog" = make
