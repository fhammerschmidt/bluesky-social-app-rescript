module Style = NativeStyle
type props = {children: React.element, style?: Style.t}

module Inner = {
  type props = {style?: Style.t, control: BadgeUi.dialogControl, children: React.element}

  @react.componentWithProps
  let make = (props: props) => {
    let children = props.children
    let style = props.style
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    <>
      <NativeView style=?style>
        <NativeView
          style={Style.Array([
            RescriptUi.pMd,
            RescriptUi.roundedMd,
            RescriptUi.border,
            RescriptUi.flexRow,
            RescriptUi.alignStart,
            RescriptUi.gapSm,
            Style.Object(
              dict{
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
                "borderColor": JsValue.toUnknown(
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
          <NativeView
            style={Style.Array([
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              RescriptUi.roundedFull,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(32),
                  "height": JsValue.toUnknown(32),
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
              dict{"size": JsValue.toUnknown("md")},
            )}
          </NativeView>
          <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs, RescriptUi.pr4xl])}>
            <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
              {children}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.leadingSnug,
                RescriptUi.fontSemiBold,
              ])}
            >
              {Lingui.transWithComponents(
                Lingui.msg({
                  message: Lingui.macroTemplate`Learn more in your <0>account settings.</0>`,
                }),
                dict{
                  "0": <AgeAssuranceUi.InlineSettingsLink
                    label={translate(Lingui.msgTag`Go to account settings`)}
                    to="/settings/account"
                    style={Style.Array([
                      RescriptUi.textSm,
                      RescriptUi.leadingSnug,
                      RescriptUi.fontSemiBold,
                    ])}
                    onPress={() =>
                      PostUi.metricRaw(
                        analytics,
                        "ageAssurance:navigateToSettings",
                        dict{},
                      )->ignore}
                  />,
                },
              )}
            </RescriptUi.Text>
          </NativeView>
        </NativeView>
      </NativeView>
    </>
  }
}

@react.componentWithProps
let make = (props: props) => {
  let children = props.children
  let style = props.style
  let control = AgeAssuranceUi.useDialogControl()
  let aa = AgeAssuranceUi.useAgeAssurance()
  if aa.state.access == aa.access.full {
    React.null
  } else {
    switch aa.state.error {
    | Some(#config) => <AgeAssuranceErrors ?style />
    | _ => <Inner ?style control>{children}</Inner>
    }
  }
}

let \"AgeAssuranceAdmonition" = make
