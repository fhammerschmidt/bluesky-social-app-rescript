module Style = NativeStyle
module Lingui = Bindings.Lingui

@val external requireAsset: string => ExpoImage.asset = "require"

let useInternalState = () => {
  let ax = PostUi.useAnalytics()
  let nux = switch NuxQueries.useNux(
    NuxQueries.\"Nux"->Dict.getUnsafe("FindContactsDismissibleBanner"),
  ) {
  | Resolved({nux}) => nux
  | _ => None
  }
  let {mutate: save, variables} = NuxQueries.useSaveNux()
  let hidden = JsValue.isTruthy(variables)
  let isFeatureEnabled = CountryAllowlist.useIsFindContactsFeatureEnabledBasedOnGeolocation()
  let visible = React.useMemo3(() =>
    if ContactDiscoveryUi.isWeb || hidden {
      false
    } else {
      switch nux {
      | Some(nux) if nux.completed => false
      | _ => isFeatureEnabled
      }
    }
  , (hidden, nux, isFeatureEnabled))
  let close = () => {
    save({
      id: NuxQueries.\"Nux"->Dict.getUnsafe("FindContactsDismissibleBanner"),
      completed: true,
      data: None,
    })
    PostUi.metricEvent(ax, MetricEvent.contactsNuxBannerDismissed, {})
  }
  (visible, close)
}

let \"FindContactsBannerNUX" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let (visible, close) = useInternalState()
  if !visible {
    React.null
  } else {
    <NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.pLg,
        RescriptUi.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <NativeView style=RescriptUi.wFull>
        <ContactDiscoveryUi.FlowLink
          to={{screen: #FindContactsFlow}}
          label={l(Lingui.msgTag`Import contacts to find your friends`)}
          onPress={() => PostUi.metricEvent(ax, MetricEvent.contactsNuxBannerPressed, {})}
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedXl,
            RescriptUi.curveContinuous,
            RescriptUi.overflowHidden,
          ])}
        >
          <ExpoLinearGradient
            colors={[RescriptUi.primary200(t.palette), t.palette.primary_50]}
            start={{x: 0., y: 0.5}}
            end={{x: 1., y: 0.5}}
            style={Style.Array([
              RescriptUi.wFull,
              RescriptUi.hFull,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapLg,
              RescriptUi.plLg,
            ])}
          >
            <ExpoImage.AssetWithCodec
              source={requireAsset("../../../assets/images/find_friends_illustration_small.webp")}
              accessibilityIgnoresInvertColors=true
              style={Style.Array([
                Style.Object(
                  dict{
                    "height": JsValue.toUnknown(70.),
                    "aspectRatio": JsValue.toUnknown(573. /. 286.),
                  },
                ),
                RescriptUi.selfEnd,
                RescriptUi.mtSm,
              ])}
              useAppleWebpCodec=true
            />
            <NativeView
              style={Style.Array([
                RescriptUi.flex1,
                RescriptUi.justifyCenter,
                RescriptUi.pyXl,
                RescriptUi.pr5xl,
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textMd,
                  RescriptUi.fontBold,
                  Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.primary900(t.palette))}),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Import contacts to find your friends"}))}
              </RescriptUi.Text>
            </NativeView>
          </ExpoLinearGradient>
        </ContactDiscoveryUi.FlowLink>
        <ContactDiscoveryUi.DismissButton
          label={l(Lingui.msgTag`Dismiss banner`)}
          hitSlop=RescriptUi.hitSlop10
          onPress=close
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(14.),
                "right": JsValue.toUnknown(14.),
              },
            ),
          ])}
          hoverStyle={Style.Array([
            RescriptUi.bgTransparent,
            Style.Object(dict{"opacity": JsValue.toUnknown(0.5)}),
          ])}
        >
          {React.jsx(
            SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("xs"),
              "style": JsValue.toUnknown(
                Style.Array([Style.Object(RescriptUi.textContrastLow(t.atoms))]),
              ),
            },
          )}
        </ContactDiscoveryUi.DismissButton>
      </NativeView>
    </NativeView>
  }
})

let make = \"FindContactsBannerNUX"
