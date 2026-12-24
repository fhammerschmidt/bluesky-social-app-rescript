module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

@val external requireAsset: string => Bindings.ExpoImage.asset = "require"

let useInternalState = () => {
  let ax = PostUi.useAnalytics()
  let {nux} = ContactDiscoveryUi.useNux(ContactDiscoveryUi.bannerNux)
  let {mutate: save, variables} = ContactDiscoveryUi.useSaveNux()
  let hidden = Bindings.JsValue.isTruthy(variables)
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
    save({id: ContactDiscoveryUi.bannerNux, completed: true, data: None})
    PostUi.metric(ax, "contacts:nux:bannerDismissed", dict{})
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
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.pLg,
        RescriptUi.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <Bindings.NativeView style=RescriptUi.wFull>
        <ContactDiscoveryUi.FlowLink
          to={{screen: #FindContactsFlow}}
          label={l(Lingui.msgTag`Import contacts to find your friends`)}
          onPress={() => PostUi.metric(ax, "contacts:nux:bannerPressed", dict{})}
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedXl,
            RescriptUi.curveContinuous,
            RescriptUi.overflowHidden,
          ])}
        >
          <Bindings.ExpoLinearGradient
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
            <Bindings.ExpoImage.AssetWithCodec
              source={requireAsset("../../../assets/images/find_friends_illustration_small.webp")}
              accessibilityIgnoresInvertColors=true
              style={Style.Array([
                Style.Object(
                  dict{
                    "height": Bindings.JsValue.toUnknown(70.),
                    "aspectRatio": Bindings.JsValue.toUnknown(573. /. 286.),
                  },
                ),
                RescriptUi.selfEnd,
                RescriptUi.mtSm,
              ])}
              useAppleWebpCodec=true
            />
            <Bindings.NativeView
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
                  Style.Object(
                    dict{"color": Bindings.JsValue.toUnknown(RescriptUi.primary900(t.palette))},
                  ),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Import contacts to find your friends"}))}
              </RescriptUi.Text>
            </Bindings.NativeView>
          </Bindings.ExpoLinearGradient>
        </ContactDiscoveryUi.FlowLink>
        <ContactDiscoveryUi.DismissButton
          label={l(Lingui.msgTag`Dismiss banner`)}
          hitSlop=RescriptUi.hitSlop10
          onPress=close
          style={Style.Array([
            RescriptUi.absolute,
            Style.Object(
              dict{
                "top": Bindings.JsValue.toUnknown(14.),
                "right": Bindings.JsValue.toUnknown(14.),
              },
            ),
          ])}
          hoverStyle={Style.Array([
            RescriptUi.bgTransparent,
            Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)}),
          ])}
        >
          {React.jsx(
            SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("xs"),
              "style": Bindings.JsValue.toUnknown(
                Style.Array([Style.Object(RescriptUi.textContrastLow(t.atoms))]),
              ),
            },
          )}
        </ContactDiscoveryUi.DismissButton>
      </Bindings.NativeView>
    </Bindings.NativeView>
  }
})

let make = \"FindContactsBannerNUX"
