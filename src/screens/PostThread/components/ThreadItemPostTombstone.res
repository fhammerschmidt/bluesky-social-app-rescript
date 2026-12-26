module Style = NativeStyle

type kind = [#"not-found" | #blocked]
type props = {@as("type") kind: kind}

let \"ThreadItemPostTombstone" = React.component(({kind}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let (copy, icon) = React.useMemo2(() => {
    switch kind {
    | #blocked => (
        translate(Lingui.msgTag`Post blocked`),
        SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded",
      )
    | _ => (translate(Lingui.msgTag`Post not found`), SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded")
    }
  }, (translate, kind))
  let outerSpace = ThreadNavigationUi.outerSpace
  <NativeView
    style={Style.Array([
      RescriptUi.mbXs,
      Style.Object(
        dict{
          "paddingHorizontal": JsValue.toUnknown(outerSpace),
          "paddingTop": JsValue.toUnknown(outerSpace / 1.2),
        },
      ),
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.roundedSm,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(dict{"paddingVertical": JsValue.toUnknown(outerSpace / 1.2)}),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.justifyCenter,
          Style.Object(dict{"width": JsValue.toUnknown(ThreadNavigationUi.linearAviWidth)}),
        ])}
      >
        {React.jsx(
          icon,
          dict{
            "style": JsValue.toUnknown(
              Style.Array([Style.Object(theme.atoms.text_contrast_medium)]),
            ),
          },
        )}
      </NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.fontSemiBold,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {React.string(copy)}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
})

let make = \"ThreadItemPostTombstone"
