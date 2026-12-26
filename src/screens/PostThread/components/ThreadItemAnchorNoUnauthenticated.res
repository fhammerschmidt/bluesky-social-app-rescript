module Style = NativeStyle
type props = {}

let \"ThreadItemAnchorNoUnauthenticated" = React.component((_props: props) => {
  let theme = RescriptUi.useTheme()
  <NativeView style={Style.Array([RescriptUi.pLg, RescriptUi.gapMd])}>
    <Skeleton.RowView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapMd])}>
      <Skeleton.Round size=42.0>
        {React.jsx(
          SvgIconLock.\"Lock_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("md"),
            "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_medium)),
          },
        )}
      </Skeleton.Round>
      <Skeleton.Column>
        <Skeleton.TextLine
          style={Style.Array([
            RescriptUi.textLg,
            Style.Object(dict{"width": JsValue.toUnknown("20%")}),
          ])}
        />
        <Skeleton.TextLine
          blend=true
          style={Style.Array([
            RescriptUi.textMd,
            Style.Object(dict{"width": JsValue.toUnknown("40%")}),
          ])}
        />
      </Skeleton.Column>
    </Skeleton.RowView>
    <NativeView style={Style.Array([RescriptUi.pySm])}>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textXl,
          RescriptUi.italic,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(
          Lingui.msgTag`This author has chosen to make their posts visible only to people who are signed in.`,
        )}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
})

let make = \"ThreadItemAnchorNoUnauthenticated"
