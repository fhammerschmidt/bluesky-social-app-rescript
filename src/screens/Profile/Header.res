module Profile = ProfileModeration
module Animated = Reanimated
module Style = NativeStyle

@module("#/env") external isNative: bool = "IS_NATIVE"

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

let \"ProfileHeaderLoading" = React.component((_: dict<unknown>) => {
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
})

let \"ProfileHeaderLoading" = React.memo(\"ProfileHeaderLoading")

type minimalProps = {
  onLayout: NativeEvents.layoutEvent => unit,
  profile: Profile.view,
  labeler: Nullable.t<ProfileHeaderUi.labeler>,
  hideBackButton: option<bool>,
}

let hasLabeler = profile =>
  profile
  ->Profile.associated
  ->Option.mapOr(false, associated => JsValue.isTruthy(associated.labeler))

let minimalHeader = React.component((
  {onLayout, profile: profileUnshadowed, labeler, hideBackButton}: minimalProps,
) => {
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
  ProfileHeaderUi.useSetLightStatusBar(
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
        | _ => React.jsx(ProfileCardUi.NamePlaceholder.make, dict{})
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
              <ProfileHeaderUi.StandardButtons profile moderation moderationOpts minimal=true />
            </NativeView>
          | (Nullable.Undefined, _) => ReactElements.undefined
          | _ => React.null
          }
        : switch labeler {
          | Nullable.Value(labeler) if JsValue.isTruthy(labeler) =>
            <NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd, RescriptUi.gapXs])}
            >
              <ProfileHeaderUi.LabelerButtons profile minimal=true />
            </NativeView>
          | Nullable.Undefined => ReactElements.undefined
          | _ => React.null
          }}
    </LayoutHeaderUi.Outer>
  </Animated.AccessibleLayoutView>
})

let minimalHeader = React.memo(minimalHeader)
minimalHeader->ReactElements.setComponentDisplayName("MinimalHeader")

let \"ProfileHeader" = React.component((props: ProfileHeaderUi.rootProps) => {
  let setMinimumHeight = props.setMinimumHeight
  let childProps = JsObject.omitOwnEnumerable(props, ["setMinimumHeight"])
  let profile = childProps->ProfileHeaderUi.profile
  let labeler = childProps->ProfileHeaderUi.labeler
  let content = if hasLabeler(profile) {
    if JsValue.isTruthy(labeler) {
      let labelerProps = dict{...childProps}
      labelerProps->Dict.set("labeler", JsValue.toUnknown(labeler))
      React.jsx(ProfileHeaderUi.labelerHeader, labelerProps)
    } else {
      React.jsx(\"ProfileHeaderLoading", dict{})
    }
  } else {
    React.jsx(ProfileHeaderUi.standard, childProps)
  }
  <>
    {isNative
      ? React.jsx(
          minimalHeader,
          {
            onLayout: evt => setMinimumHeight(evt.nativeEvent.layout.height),
            profile,
            labeler,
            hideBackButton: childProps->ProfileHeaderUi.hideBackButton,
          },
        )
      : ReactElements.falseNode}
    {content}
  </>
})

let \"ProfileHeader" = React.memo(\"ProfileHeader")
let make = \"ProfileHeader"
