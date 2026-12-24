module Profile = Bindings.ProfileModeration
module Animated = Bindings.Reanimated
module Style = Bindings.NativeStyle

@module("#/env") external isNative: bool = "IS_NATIVE"

type styles = {avi: Style.t, content: Style.t, buttonsLine: Style.t, br45: Style.t, br50: Style.t}

let styles = Bindings.NativeApi.StyleSheet.create({
  avi: Style.Object(
    dict{
      "position": Bindings.JsValue.toUnknown("absolute"),
      "top": Bindings.JsValue.toUnknown(110),
      "left": Bindings.JsValue.toUnknown(10),
      "width": Bindings.JsValue.toUnknown(94),
      "height": Bindings.JsValue.toUnknown(94),
      "borderRadius": Bindings.JsValue.toUnknown(47),
      "borderWidth": Bindings.JsValue.toUnknown(2),
    },
  ),
  content: Style.Object(
    dict{
      "paddingTop": Bindings.JsValue.toUnknown(12),
      "paddingHorizontal": Bindings.JsValue.toUnknown(16),
      "paddingBottom": Bindings.JsValue.toUnknown(8),
    },
  ),
  buttonsLine: Style.Object(
    dict{
      "flexDirection": Bindings.JsValue.toUnknown("row"),
      "marginLeft": Bindings.JsValue.toUnknown("auto"),
    },
  ),
  br45: Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(45)}),
  br50: Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(50)}),
})

let \"ProfileHeaderLoading" = React.component((_: dict<unknown>) => {
  let theme = RescriptUi.useTheme()
  <Bindings.NativeView style={Style.Object(theme.atoms.bg)}>
    <LoadingPlaceholder
      width={Text("100%")}
      height={Number(150.)}
      style={Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(0)})}
    />
    <Bindings.NativeView
      style={Style.Array([
        Style.Object(theme.atoms.bg),
        Style.Object(
          dict{
            "borderColor": Bindings.JsValue.toUnknown(theme.atoms.bg->RescriptUi.backgroundColor),
          },
        ),
        styles.avi,
      ])}
    >
      <LoadingPlaceholder width={Number(90.)} height={Number(90.)} style=styles.br45 />
    </Bindings.NativeView>
    <Bindings.NativeView style=styles.content>
      <Bindings.NativeView style={Style.Array([styles.buttonsLine])}>
        <LoadingPlaceholder width={Number(140.)} height={Number(34.)} style=styles.br50 />
      </Bindings.NativeView>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let \"ProfileHeaderLoading" = React.memo(\"ProfileHeaderLoading")

type minimalProps = {
  onLayout: Bindings.NativeEvents.layoutEvent => unit,
  profile: Profile.view,
  labeler: Nullable.t<ProfileHeaderUi.labeler>,
  hideBackButton: option<bool>,
}

let hasLabeler = profile =>
  profile
  ->Profile.associated
  ->Option.mapOr(false, associated => Bindings.JsValue.isTruthy(associated.labeler))

let minimalHeader = React.component((
  {onLayout, profile: profileUnshadowed, labeler, hideBackButton}: minimalProps,
) => {
  let hideBackButton = hideBackButton->Option.getOr(false)
  let theme = RescriptUi.useTheme()
  let insets = Bindings.NativeSafeArea.useInsets()
  let ctx = PagerHeaderContext.usePagerHeaderContext()
  let profile = ProfileCardUi.useProfileShadow(profileUnshadowed)
  let moderationOpts = PostUi.useModerationOpts()
  let moderation = React.useMemo2(() =>
    switch moderationOpts {
    | Nullable.Value(opts) if Bindings.JsValue.isTruthy(opts) =>
      Null.make(Profile.moderate(profile, opts))
    | _ => Null.null
    }
  , (moderationOpts, profile))
  let (visible, setVisible) = Bindings.ReactState.useBoolState(false)
  let (minimalHeaderHeight, setMinimalHeaderHeight) = Bindings.ReactState.useFloatState(insets.top)
  let isScreenFocused = Bindings.ReactNavigation.useIsFocused()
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
      Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0)})
    } else {
      Style.Object(
        dict{
          "opacity": Bindings.JsValue.toUnknown(opacity->Animated.get),
          "transform": Bindings.JsValue.toUnknown([
            {"translateY": translateY->Animated.getDerived},
          ]),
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
          "top": Bindings.JsValue.toUnknown(0),
          "left": Bindings.JsValue.toUnknown(0),
          "right": Bindings.JsValue.toUnknown(0),
          "paddingTop": Bindings.JsValue.toUnknown(insets.top),
        },
      ),
      animatedStyle,
    ])}
  >
    <LayoutHeaderUi.Outer noBottomBorder=true>
      {hideBackButton
        ? React.jsx(LayoutHeaderUi.MenuButton.make, dict{})
        : React.jsx(LayoutHeaderUi.BackButton.make, dict{})}
      <LayoutHeaderUi.Content align=#left>
        {switch moderationOpts {
        | Nullable.Value(moderationOpts) if Bindings.JsValue.isTruthy(moderationOpts) =>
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
            if Bindings.JsValue.isTruthy(moderationOpts) =>
            <Bindings.NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd, RescriptUi.gapXs])}
            >
              <ProfileHeaderUi.StandardButtons profile moderation moderationOpts minimal=true />
            </Bindings.NativeView>
          | (Nullable.Undefined, _) => Bindings.ReactElements.undefined
          | _ => React.null
          }
        : switch labeler {
          | Nullable.Value(labeler) if Bindings.JsValue.isTruthy(labeler) =>
            <Bindings.NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd, RescriptUi.gapXs])}
            >
              <ProfileHeaderUi.LabelerButtons profile minimal=true />
            </Bindings.NativeView>
          | Nullable.Undefined => Bindings.ReactElements.undefined
          | _ => React.null
          }}
    </LayoutHeaderUi.Outer>
  </Animated.AccessibleLayoutView>
})

let minimalHeader = React.memo(minimalHeader)
minimalHeader->Bindings.ReactElements.setComponentDisplayName("MinimalHeader")

let \"ProfileHeader" = React.component((props: ProfileHeaderUi.rootProps) => {
  let setMinimumHeight = props.setMinimumHeight
  let childProps = Bindings.JsObject.omitOwnEnumerable(props, ["setMinimumHeight"])
  let profile = childProps->ProfileHeaderUi.profile
  let labeler = childProps->ProfileHeaderUi.labeler
  let content = if hasLabeler(profile) {
    if Bindings.JsValue.isTruthy(labeler) {
      let labelerProps = dict{...childProps}
      labelerProps->Dict.set("labeler", Bindings.JsValue.toUnknown(labeler))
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
      : Bindings.ReactElements.falseNode}
    {content}
  </>
})

let \"ProfileHeader" = React.memo(\"ProfileHeader")
let make = \"ProfileHeader"
