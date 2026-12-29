module Style = NativeStyle
module Ui = RescriptUi
module Layout = LayoutHeaderUi

@inline(never)
let readIsWeb = () => AppEnv.isWeb

module SettingsLink = {
  type props = {
    to: {screen: [#NotificationSettings]},
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module HeaderFade = {
  @react.component
  let make = (~midpoint=0.5) => {
    let theme = Ui.useTheme()
    let color = Ui.backgroundColor(theme.atoms.bg)
    <ExpoLinearGradient.TupleBackground
      key={Ui.themeName(theme)}
      pointerEvents=#none
      style={Style.Array([Ui.absolute, Ui.inset0])}
      start={(0.5, 0.0)}
      end={(0.5, 1.0)}
      colors={[color, Ui.alpha(color, 0.9), Ui.alpha(color, 0.0)]}
      locations={[0.0, midpoint, 1.0]}
    />
  }
}

@react.component
let make = (~children, ~titleHeight, ~onTitleLayout, ~onHeightChange, ~loadingLatestPages) => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let headerMode = MainScrollProvider.useHomeHeaderMode()
  let {selectedPage} = NotificationPagerContext.usePager()
  let {gtMobile} = Ui.useBreakpoints()
  let insets = NativeSafeArea.useInsets()
  let headerPinnedHeight = AppEnv.isNative ? insets.top : 0.0
  let isWeb = readIsWeb()
  let interpolate = Reanimated.interpolateValue
  let titleStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    if isWeb {
      Style.Object(dict{})
    } else {
      let mode = Reanimated.get(headerMode)
      Style.Object(
        dict{
          "opacity": JsValue.toUnknown(Math.pow(1.0 - mode, ~exp=2.0)),
          "pointerEvents": JsValue.toUnknown(mode === 0.0 ? "auto" : "none"),
        },
      )
    }
  })
  let pillsStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    if isWeb {
      Style.Object(dict{})
    } else {
      Style.Object(
        dict{
          "transform": JsValue.toUnknown([
            {
              "translateY": interpolate(
                Reanimated.get(headerMode),
                [0.0, 1.0],
                [0.0, headerPinnedHeight - Reanimated.get(titleHeight)],
              ),
            },
          ]),
        },
      )
    }
  })
  let ref = React.useRef(Nullable.null)
  let height = Reanimated.useSharedValue(0.0)
  // Hidden web screens measure zero; restore the last nonzero layout.
  let updateHeight = React.useCallback2(headerHeight => {
    if headerHeight !== 0.0 {
      Reanimated.set(height, headerHeight)
      onHeightChange(headerHeight)
    }
  }, (height, onHeightChange))
  React.useLayoutEffect1(() => {
    let headerHeight = switch ref.current {
    | Nullable.Value(node) => NativeView.getBoundingClientRect(node).height
    | _ => 0.0
    }
    updateHeight(headerHeight)
    None
  }, [updateHeight])
  let (pillsHeight, setPillsHeight) = ReactState.useFloatState(0.0)
  // Scale the fade from the top so it ends at the moving pills.
  let fadeStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => {
    let fullHeight = Reanimated.get(height)
    if fullHeight === 0.0 {
      Style.Object(dict{})
    } else {
      let shownHeight =
        fullHeight - Reanimated.get(headerMode) * (Reanimated.get(titleHeight) - headerPinnedHeight)
      Style.Object(dict{"transform": JsValue.toUnknown([{"scaleY": shownHeight / fullHeight}])})
    }
  })
  <NativeView.RefLayout
    ref
    pointerEvents=#"box-none"
    style={Style.Array([Ui.fixed, Ui.z10, Ui.top0, Ui.left0, Ui.right0])}
    onLayout={event => updateHeight(event.nativeEvent["layout"].height)}
  >
    {/* Native has one fade; web uses separate centered title/pill backgrounds. */}
    {!AppEnv.isWeb
      ? <Reanimated.View
          pointerEvents=#none
          style={Style.Array([
            Ui.absolute,
            Ui.top0,
            Ui.bottom0,
            Ui.wFull,
            Ui.selfCenter,
            gtMobile
              ? Style.Object(dict{"maxWidth": JsValue.toUnknown(HomeHeaderUi.centerColumnWidth)})
              : Style.False,
            Style.Object(dict{"transformOrigin": JsValue.toUnknown("top")}),
            fadeStyle,
          ])}
        >
          <HeaderFade
            midpoint=?{pillsHeight > 0.0
              ? Some((headerPinnedHeight + pillsHeight / 2.0) / (headerPinnedHeight + pillsHeight))
              : None}
          />
        </Reanimated.View>
      : ReactElements.falseNode}
    <Reanimated.View
      style={Style.Array([
        AppEnv.isNative
          ? Style.Object(dict{"paddingTop": JsValue.toUnknown(insets.top)})
          : Style.False,
        titleStyle,
      ])}
      onLayout=onTitleLayout
    >
      {AppEnv.isWeb
        ? <Layout.Center
            pointerEvents=#none
            style={Style.Array([Ui.absolute, Ui.inset0, Style.Object(theme.atoms.bg)])}
          />
        : ReactElements.falseNode}
      <Layout.Outer noBottomBorder=true sticky=false>
        <Layout.MenuButton />
        <Layout.Content>
          <Layout.TitleText>
            {Lingui.trans(Lingui.msg({message: "Notifications"}))}
          </Layout.TitleText>
        </Layout.Content>
        <Layout.Slot>
          <SettingsLink
            to={{screen: #NotificationSettings}}
            label={translate(Lingui.msgTag`Notification settings`)}
            size=#small
            variant=#ghost
            color=#secondary
            shape=#round
            style={Style.Array([Ui.justifyCenter, Ui.bgTransparent])}
          >
            <SearchShellUi.ButtonIcon
              icon={loadingLatestPages->Set.has(selectedPage)
                ? PostImageScreenUi.loaderIcon
                : SvgIconSettingsGear2.\"SettingsGear2_Stroke2_Corner0_Rounded"}
              size=#lg
            />
          </SettingsLink>
        </Layout.Slot>
      </Layout.Outer>
    </Reanimated.View>
    <Reanimated.View
      style=pillsStyle onLayout={event => setPillsHeight(event.nativeEvent.layout.height)}
    >
      {AppEnv.isWeb
        ? <Layout.Center pointerEvents=#none style={Style.Array([Ui.absolute, Ui.inset0])}>
            <HeaderFade />
          </Layout.Center>
        : ReactElements.falseNode}
      <Layout.Center>{children}</Layout.Center>
    </Reanimated.View>
    {AppEnv.isWeb && gtMobile
      ? <Layout.Center
          pointerEvents=#none
          style={Style.Array([
            Ui.absolute,
            Ui.inset0,
            Ui.borderX,
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(dict{"maxWidth": JsValue.toUnknown(HomeHeaderUi.centerColumnWidth + 2.0)}),
          ])}
        />
      : ReactElements.falseNode}
  </NativeView.RefLayout>
}
