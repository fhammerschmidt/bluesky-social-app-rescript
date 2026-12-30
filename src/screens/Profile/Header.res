module Profile = ProfileModeration
module Animated = Reanimated
module Style = NativeStyle

type styles = {avi: Style.t, content: Style.t, buttonsLine: Style.t, br45: Style.t, br50: Style.t}

let styles = NativeApi.StyleSheet.create({
  avi: Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "top": JsValue.toUnknown(110),
      "left": JsValue.toUnknown(10),
      "width": JsValue.toUnknown(94),
      "height": JsValue.toUnknown(94),
      "borderRadius": JsValue.toUnknown(47),
      "borderWidth": JsValue.toUnknown(2),
    },
  ),
  content: Style.Object(
    dict{
      "paddingTop": JsValue.toUnknown(12),
      "paddingHorizontal": JsValue.toUnknown(16),
      "paddingBottom": JsValue.toUnknown(8),
    },
  ),
  buttonsLine: Style.Object(
    dict{
      "flexDirection": JsValue.toUnknown("row"),
      "marginLeft": JsValue.toUnknown("auto"),
    },
  ),
  br45: Style.Object(dict{"borderRadius": JsValue.toUnknown(45)}),
  br50: Style.Object(dict{"borderRadius": JsValue.toUnknown(50)}),
})

module Loading = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    <NativeView style={Style.Object(theme.atoms.bg)}>
      <LoadingPlaceholder
        width={Text("100%")}
        height={Number(150.)}
        style={Style.Object(dict{"borderRadius": JsValue.toUnknown(0)})}
      />
      <NativeView
        style={Style.Array([
          Style.Object(theme.atoms.bg),
          Style.Object(
            dict{
              "borderColor": JsValue.toUnknown(theme.atoms.bg->RescriptUi.backgroundColor),
            },
          ),
          styles.avi,
        ])}
      >
        <LoadingPlaceholder width={Number(90.)} height={Number(90.)} style=styles.br45 />
      </NativeView>
      <NativeView style=styles.content>
        <NativeView style={Style.Array([styles.buttonsLine])}>
          <LoadingPlaceholder width={Number(140.)} height={Number(34.)} style=styles.br50 />
        </NativeView>
      </NativeView>
    </NativeView>
  }

  let make = React.memo(make)
}

let \"ProfileHeaderLoading" = Loading.make

let hasLabeler = profile =>
  profile
  ->Profile.associated
  ->Option.mapOr(false, associated => JsValue.isTruthy(associated.labeler))

module Minimal = {
  type props = {
    onLayout: NativeEvents.layoutEvent => unit,
    profile: Profile.view,
    labeler: Nullable.t<Profile.labeler>,
    hideBackButton?: bool,
  }

  @react.componentWithProps
  let make = ({onLayout, profile: profileUnshadowed, labeler, ?hideBackButton}: props) => {
    let hideBackButton = hideBackButton->Option.getOr(false)
    let theme = RescriptUi.useTheme()
    let insets = NativeSafeArea.useInsets()
    let ctx = PagerHeaderContext.usePagerHeaderContext()
    let profile = ProfileCardUi.useProfileShadow(profileUnshadowed)
    let moderationOpts = PostUi.useModerationOpts()
    let moderation = React.useMemo2(() =>
      switch moderationOpts {
      | Nullable.Value(opts) if JsValue.isTruthy(opts) => Null.make(Profile.moderate(profile, opts))
      | _ => Null.null
      }
    , (moderationOpts, profile))
    let (visible, setVisible) = ReactState.useBoolState(false)
    let (minimalHeaderHeight, setMinimalHeaderHeight) = ReactState.useFloatState(insets.top)
    let isScreenFocused = ReactNavigation.useIsFocused()
    let {scrollY, headerHeight} = switch ctx {
    | Null.Value(ctx) => ctx
    | Null => JsError.throwWithMessage("MinimalHeader cannot be used on web")
    }

    // Derived transforms only notify the style on actual offset changes.
    let opacity = Animated.useSharedValue(0.)
    let translateY = Animated.useDerivedValue(@directive("'worklet'") () =>
      Math.min(scrollY->Animated.get, headerHeight -. minimalHeaderHeight)
    )
    let animatedStyle = Animated.useAnimatedStyle(@directive("'worklet'") () =>
      if !Animated.inWorklet || minimalHeaderHeight == 0. {
        Style.Object(dict{"opacity": JsValue.toUnknown(0)})
      } else {
        Style.Object(
          dict{
            "opacity": JsValue.toUnknown(opacity->Animated.get),
            "transform": JsValue.toUnknown([{"translateY": translateY->Animated.getDerived}]),
          },
        )
      }
    )
    let withTiming = Animated.withTimingValue
    Animated.useReactionWithPrevious(
      @directive("'worklet'") () => scrollY->Animated.get > 100.,
      @directive("'worklet'") (value, prev) =>
        if Null.Value(value) !== prev {
          opacity->Animated.set(withTiming(value ? 1. : 0., {duration: 75.}))
          Animated.scheduleOnRNBool(setVisible, value)
        },
    )
    let {gtMobile} = RescriptUi.useBreakpoints()
    LightStatusBar.useSetLightStatusBar(
      ProfileHeaderLayout.shouldUseProfileLightStatusBar({
        gtMobile,
        isScreenFocused,
        isHeaderHidden: !visible,
      }),
    )
    <Animated.AccessibleLayoutView
      pointerEvents={visible ? #auto : #none}
      ariaHidden={!visible}
      accessibilityElementsHidden={!visible}
      importantForAccessibility={visible ? #auto : #"no-hide-descendants"}
      onLayout={evt => {
        setMinimalHeaderHeight(evt.nativeEvent.layout.height)
        onLayout(evt)
      }}
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.z50,
        Style.Object(theme.atoms.bg),
        Style.Object(
          dict{
            "top": JsValue.toUnknown(0),
            "left": JsValue.toUnknown(0),
            "right": JsValue.toUnknown(0),
            "paddingTop": JsValue.toUnknown(insets.top),
          },
        ),
        animatedStyle,
      ])}
    >
      <LayoutHeaderUi.Outer noBottomBorder=true>
        {hideBackButton ? <LayoutHeaderUi.MenuButton /> : <LayoutHeaderUi.BackButton />}
        <LayoutHeaderUi.Content align=#left>
          {switch moderationOpts {
          | Nullable.Value(moderationOpts) if JsValue.isTruthy(moderationOpts) =>
            <ProfileCardUi.Name
              profile moderationOpts textStyle={Style.Array([RescriptUi.fontBold])}
            />
          | _ => <ProfileCardUi.NamePlaceholder />
          }}
          <LayoutHeaderUi.SubtitleText>
            {React.string(Handles.sanitizeHandle(profile->Profile.handle, Some("@"), None))}
          </LayoutHeaderUi.SubtitleText>
        </LayoutHeaderUi.Content>
        {!hasLabeler(profile)
          ? switch (moderationOpts, moderation) {
            | (Nullable.Value(moderationOpts), Null.Value(moderation))
              if JsValue.isTruthy(moderationOpts) =>
              <NativeView
                style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd, RescriptUi.gapXs])}
              >
                <ProfileHeaderStandard.Buttons profile moderation moderationOpts minimal=true />
              </NativeView>
            | (Nullable.Undefined, _) => ReactElements.undefined
            | _ => React.null
            }
          : switch labeler {
            | Nullable.Value(labeler) if JsValue.isTruthy(labeler) =>
              <NativeView
                style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd, RescriptUi.gapXs])}
              >
                <ProfileHeaderLabeler.Buttons profile minimal=true />
              </NativeView>
            | Nullable.Undefined => ReactElements.undefined
            | _ => React.null
            }}
      </LayoutHeaderUi.Outer>
    </Animated.AccessibleLayoutView>
  }

  let make = React.memo(make)
  make->ReactElements.setComponentDisplayName("MinimalHeader")
}

type props = {
  profile: Profile.view,
  labeler: Nullable.t<Profile.labeler>,
  descriptionRT: Null.t<SdkRichText.t>,
  moderationOpts: Profile.options,
  hideBackButton?: bool,
  isPlaceholderProfile?: bool,
  setMinimumHeight: float => unit,
}

// The public typed profile header also forwards open JavaScript props. A
// typed view of that rest object retains extra fields and symbol keys without
// inventing a second public dict-shaped component contract.
external standardProps: dict<unknown> => ProfileHeaderStandardCore.props = "%identity"
external labelerProps: dict<unknown> => ProfileHeaderLabelerCore.props = "%identity"

@react.componentWithProps
let make = (props: props) => {
  let {setMinimumHeight, profile, labeler, ?hideBackButton} = props
  let childProps = JsObject.omitOwnEnumerable(props, ["setMinimumHeight"])
  let content = if hasLabeler(profile) {
    if JsValue.isTruthy(labeler) {
      let forwarded = dict{...childProps}
      forwarded->Dict.set("labeler", JsValue.toUnknown(labeler))
      React.jsx(ProfileHeaderLabeler.make, forwarded->labelerProps)
    } else {
      <Loading />
    }
  } else {
    React.jsx(ProfileHeaderStandard.make, childProps->standardProps)
  }
  <>
    {AppEnv.isNative
      ? <Minimal
          onLayout={evt => setMinimumHeight(evt.nativeEvent.layout.height)}
          profile
          labeler
          ?hideBackButton
        />
      : ReactElements.falseNode}
    {content}
  </>
}

let make = React.memo(make)
let \"ProfileHeader" = make
