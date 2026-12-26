module Style = NativeStyle

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapXs,
      RescriptUi.pxSm,
      RescriptUi.pyXs,
      RescriptUi.prSm,
      RescriptUi.roundedFull,
      Style.Object(
        dict{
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
      dict{"size": JsValue.toUnknown("sm")},
    )}
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.fontSemiBold,
        RescriptUi.leadingSnug,
        Style.Object(
          dict{
            "color": JsValue.toUnknown(
              RescriptUi.selectThemeColor(
                RescriptUi.themeName(theme),
                {
                  light: RescriptUi.primary800(theme.palette),
                  dark: RescriptUi.primary800(theme.palette),
                  dim: RescriptUi.primary800(theme.palette),
                },
              ),
            ),
          },
        ),
      ])}
    >
      {React.jsx(Lingui.transComponent, Lingui.msgTag`Age Assurance`)}
    </RescriptUi.Text>
  </NativeView>
}

let \"AgeAssuranceBadge" = make
