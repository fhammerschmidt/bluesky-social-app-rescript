module Style = NativeStyle

// The legacy native/web Pager supplies the actual typed drag progress and
// selection callback. Both platforms share this contract.
type tabBarInput = {
  selectedPage: int,
  onSelect?: int => unit,
  tabBarAnchor?: Null.t<React.element>,
  dragProgress: Reanimated.sharedValue<float>,
  dragState: Reanimated.sharedValue<HomePagerUi.scrollState>,
}

module Pager = {
  type props = {
    ref: React.ref<Nullable.t<HomePagerUi.pagerMethods>>,
    testID: string,
    initialPage: int,
    onPageSelected: int => unit,
    renderTabBar: tabBarInput => React.element,
    children: React.element,
  }

  @module("#/view/com/pager/Pager") external make: React.component<props> = "Pager"
}

module TabBar = {
  type props = {
    ...tabBarInput,
    testID: string,
    items: array<string>,
    onPressSelected: int => unit,
  }

  @module("#/view/com/pager/TabBar") external make: React.component<props> = "TabBar"
}

module TitleText = {
  type props = {style: Style.t, children: React.element}

  @module("#/components/Layout") @scope("Header")
  external make: React.component<props> = "TitleText"
}

module HeaderButton = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    color: [#secondary],
    size: [#small],
    shape: [#round],
    hitSlop: NativeEvents.hitSlop,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module AboutAtmosphereDialog = {
  type props = {control: BadgeUi.dialogControl}

  @module("#/components/atmosphere/dialogs/AboutAtmosphereDialog")
  external make: React.component<props> = "AboutAtmosphereDialog"
}

let tabs: array<AtmosphereMetricTypes.tab> = [#combined, #apps]
let appsTabIndex = 1

type section = {title: string, component: React.element}
type tabFeedback = {tab: option<AtmosphereMetricTypes.tab>}
type featureFeedback = {betaFeatureKeys: array<string>}

@send
external feedbackOpen: (PostUi.analytics, @as("atmosphere:feedback:open") _, tabFeedback) => unit =
  "metric"

@send
external betaFeedbackOpen: (
  PostUi.analytics,
  @as("betaFeatures:feedback:open") _,
  featureFeedback,
) => unit = "metric"

module Inner = {
  @react.component
  let make = () => {
    let analytics = PostUi.useAnalytics()
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let pagerRef = React.useRef((Nullable.null: Nullable.t<HomePagerUi.pagerMethods>))
    let activityTabRef = React.useRef((Nullable.null: Nullable.t<AtmosphereAppsTab.handle>))
    let appsTabRef = React.useRef((Nullable.null: Nullable.t<AtmosphereAppsTab.handle>))
    let tabRefs = [activityTabRef, appsTabRef]
    let tabMetrics = UseTabMetrics.useTabMetrics(tabs)
    let aboutDialogControl = BadgeUi.useDialogControl()
    let feedbackDialogControl = BadgeUi.useDialogControl()
    let feedbackFeatures: array<BetaFeaturesUi.feature> = [
      {
        key: PostUi.atmosphereFlag(PostUi.features(analytics)),
        name: translate(Lingui.msgTag`Atmosphere Screen`),
      },
    ]
    let sections = [
      {
        title: translate(Lingui.msgTag`Activity`),
        component: <AtmosphereActivityTab
          ref={ReactRef.Object(activityTabRef)}
          onPressSeeMoreApps={() =>
            pagerRef.current
            ->Nullable.toOption
            ->Option.forEach(pager => HomePagerUi.setPage(pager, appsTabIndex))}
        />,
      },
      {
        title: translate(Lingui.msgTag`Apps`),
        component: <AtmosphereAppsTab ref={ReactRef.Object(appsTabRef)} />,
      },
    ]
    <LayoutHeaderUi.Screen testID="atmosphereScreen">
      <Pager
        ref=pagerRef
        testID="atmospherePager"
        initialPage=0
        onPageSelected=tabMetrics.onPageSelected
        renderTabBar={({selectedPage, ?onSelect, ?tabBarAnchor, dragProgress, dragState}) =>
          <LayoutHeaderUi.Center
            style={Style.Array([
              RescriptUi.z10,
              RescriptUi.web(
                Style.Array([RescriptUi.sticky, Style.Object(dict{"top": JsValue.toUnknown(0.0)})]),
              ),
            ])}
          >
            <LayoutHeaderUi.Outer noBottomBorder=true>
              <LayoutHeaderUi.BackButton />
              <LayoutHeaderUi.Content align=#left>
                <NativeView
                  style={Style.Array([
                    RescriptUi.flexRow,
                    RescriptUi.alignCenter,
                    RescriptUi.gapSm,
                  ])}
                >
                  <TitleText style=RescriptUi.flexShrink>
                    {Lingui.trans(Lingui.msg({message: "Atmosphere"}))}
                  </TitleText>
                  <NativeView
                    testID="atmosphereBetaBadge"
                    style={Style.Array([
                      RescriptUi.flexShrink0,
                      RescriptUi.pxSm,
                      RescriptUi.pyXs,
                      RescriptUi.roundedFull,
                      Style.Object(
                        dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_100)},
                      ),
                    ])}
                  >
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.textXs,
                        RescriptUi.fontSemiBold,
                        RescriptUi.leadingTight,
                        Style.Object(dict{"color": JsValue.toUnknown(theme.palette.primary_600)}),
                      ])}
                    >
                      {Lingui.trans(Lingui.msg({message: "Beta"}))}
                    </RescriptUi.Text>
                  </NativeView>
                </NativeView>
              </LayoutHeaderUi.Content>
              <LayoutHeaderUi.Slot>
                <HeaderButton
                  testID="atmosphereFeedbackButton"
                  label={translate(Lingui.msgTag`Share feedback about the Atmosphere`)}
                  accessibilityHint={translate(Lingui.msgTag`Opens a feedback form`)}
                  color=#secondary
                  size=#small
                  shape=#round
                  hitSlop={{...RescriptUi.hitSlop10, right: 4.0}}
                  style=RescriptUi.bgTransparent
                  onPress={() => {
                    feedbackOpen(analytics, {tab: tabs[tabMetrics.page]})
                    betaFeedbackOpen(
                      analytics,
                      {betaFeatureKeys: feedbackFeatures->Array.map(feature => feature.key)},
                    )
                    BadgeUi.openDialog(feedbackDialogControl)
                  }}
                >
                  <AddMembersFlowUi.ButtonIcon
                    icon=SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded" size=#lg
                  />
                </HeaderButton>
              </LayoutHeaderUi.Slot>
              <LayoutHeaderUi.Slot>
                <HeaderButton
                  testID="atmosphereInfoButton"
                  label={translate(Lingui.msgTag`About the Atmosphere`)}
                  accessibilityHint={translate(
                    Lingui.msgTag`Opens a dialog with more information about the Atmosphere`,
                  )}
                  color=#secondary
                  size=#small
                  shape=#round
                  hitSlop={{...RescriptUi.hitSlop10, left: 4.0}}
                  style=RescriptUi.bgTransparent
                  onPress={() => {
                    PostUi.metric(analytics, "atmosphere:info:press", dict{})
                    BadgeUi.openDialog(aboutDialogControl)
                  }}
                >
                  <AddMembersFlowUi.ButtonIcon
                    icon=SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded" size=#lg
                  />
                </HeaderButton>
              </LayoutHeaderUi.Slot>
            </LayoutHeaderUi.Outer>
            <TabBar
              testID="atmosphereTabBar"
              items={sections->Array.map(section => section.title)}
              selectedPage
              ?onSelect
              ?tabBarAnchor
              dragProgress
              dragState
              onPressSelected={index =>
                tabRefs[index]->Option.forEach(ref =>
                  ref.current
                  ->Nullable.toOption
                  ->Option.forEach(handle => handle.scrollToTopAndRefresh())
                )}
            />
          </LayoutHeaderUi.Center>}
      >
        {sections
        ->Array.mapWithIndex((section, index) =>
          <NativeView key=section.title style=RescriptUi.flex1>
            <AtmosphereMetricsContext.Scope
              tab=?{tabs[index]}
              surface=#tab
              isActive={tabMetrics.isShowing && tabMetrics.page === index}
            >
              {section.component}
            </AtmosphereMetricsContext.Scope>
          </NativeView>
        )
        ->React.array}
      </Pager>
      <AboutAtmosphereDialog control=aboutDialogControl />
      <BetaFeaturesFeedbackDialog
        control=feedbackDialogControl
        betaFeatures=feedbackFeatures
        description={translate(
          Lingui.msgTag`Have some thoughts about the new Atmosphere screens? Share it here!`,
        )}
      />
    </LayoutHeaderUi.Screen>
  }
}

@react.component
let make = () => {
  let analytics = PostUi.useAnalytics()
  let features = PostUi.features(analytics)
  if PostUi.enabled(features, PostUi.atmosphereFlag(features)) {
    <Inner />
  } else {
    <ModerationInboxScreenUi.NotFound />
  }
}

let \"AtmosphereScreen" = make
