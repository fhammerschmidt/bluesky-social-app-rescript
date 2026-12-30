module Style = NativeStyle
type state = {visible: bool, close: unit => unit}

let useInternalState = () => {
  let aa = AgeAssuranceUi.useAgeAssurance()
  let nux = switch NuxQueries.useNux(
    NuxQueries.\"Nux"->Dict.getUnsafe("AgeAssuranceDismissibleFeedBanner"),
  ) {
  | NuxQueries.Resolved({nux}) => nux
  | _ => None
  }
  let mutation = NuxQueries.useSaveNux()
  let save = mutation.mutate
  let variables = mutation.variables
  let hidden = JsValue.isTruthy(variables)
  let visible = React.useMemo3(() =>
    if aa.state.access == aa.access.full || JsValue.isTruthy(aa.state.lastInitiatedAt) {
      false
    } else {
      switch aa.state.error {
      | Some(#config) => false
      | _ =>
        !hidden &&
        !(
          switch nux {
          | Some(nux) => nux.completed
          | _ => false
          }
        )
      }
    }
  , (aa, hidden, nux))
  let close = () =>
    save({
      id: NuxQueries.\"Nux"->Dict.getUnsafe("AgeAssuranceDismissibleFeedBanner"),
      completed: true,
      data: None,
    })->ignore
  {visible, close}
}

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let analytics = PostUi.useAnalytics()
  let {translate} = Lingui.useLingui()
  let internal = useInternalState()
  let visible = internal.visible
  let close = internal.close
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  if !visible {
    React.null
  } else {
    <NativeView
      style={Style.Array([
        RescriptUi.pxLg,
        Style.Object(
          dict{
            "paddingVertical": JsValue.toUnknown(10),
            "backgroundColor": JsValue.toUnknown(
              RescriptUi.selectThemeColor(
                RescriptUi.themeName(theme),
                {
                  light: RescriptUi.primary25(theme.palette),
                  dark: RescriptUi.primary25(theme.palette),
                  dim: RescriptUi.primary25(theme.palette),
                },
              ),
            ),
          },
        ),
      ])}
    >
      <AgeAssuranceUi.BannerLink
        label={translate(Lingui.msgTag`Learn more about age assurance`)}
        to="/settings/account"
        onPress={() => {
          close()
          PostUi.metricEvent(analytics, MetricEvent.ageAssuranceNavigateToSettings, {})->ignore
        }}
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.justifyBetween,
          RescriptUi.alignCenter,
          RescriptUi.gapMd,
        ])}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.roundedFull,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(42),
                "height": JsValue.toUnknown(42),
                "backgroundColor": JsValue.toUnknown(
                  RescriptUi.selectThemeColor(
                    RescriptUi.themeName(theme),
                    {
                      light: theme.palette.primary_100,
                      dark: theme.palette.primary_100,
                      dim: theme.palette.primary_100,
                    },
                  ),
                ),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded",
            dict{"size": JsValue.toUnknown("lg")},
          )}
        </NativeView>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            Style.Object(dict{"paddingRight": JsValue.toUnknown(40)}),
          ])}
        >
          <NativeView style={Style.Object(dict{"maxWidth": JsValue.toUnknown(400)})}>
            <RescriptUi.Text style={Style.Array([RescriptUi.leadingSnug])}>
              {React.string(copy.banner)}
            </RescriptUi.Text>
          </NativeView>
        </NativeView>
      </AgeAssuranceUi.BannerLink>
      <AgeAssuranceUi.DismissBannerButton
        label={translate(Lingui.msgTag`Don't show again`)}
        size=#small
        onPress={() => {
          close()
          PostUi.metricEvent(analytics, MetricEvent.ageAssuranceDismissFeedBanner, {})->ignore
        }}
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          Style.Object(
            dict{
              "top": JsValue.toUnknown(0),
              "bottom": JsValue.toUnknown(0),
              "right": JsValue.toUnknown(0),
              "paddingRight": JsValue.toUnknown(RescriptUi.pxMdPaddingLeft),
            },
          ),
        ])}
      >
        {React.jsx(
          SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(20),
            "fill": JsValue.toUnknown(
              RescriptUi.selectThemeColor(
                RescriptUi.themeName(theme),
                {
                  light: theme.palette.primary_600,
                  dark: theme.palette.primary_600,
                  dim: theme.palette.primary_600,
                },
              ),
            ),
          },
        )}
      </AgeAssuranceUi.DismissBannerButton>
    </NativeView>
  }
}

let \"AgeAssuranceDismissibleFeedBanner" = make
