module Style = NativeStyle
type ui = {showParentReplyLine: bool, showChildReplyLine: bool}
type item = {ui: ui}
type props = {item: item}

let \"ThreadItemPostNoUnauthenticated" = React.component(({item}: props) => {
  let theme = RescriptUi.useTheme()
  let outerSpace = ThreadNavigationUi.outerSpace
  let linearAviWidth = ThreadNavigationUi.linearAviWidth
  let replyLineWidth = ThreadNavigationUi.replyLineWidth
  <NativeView
    style={Style.Array([Style.Object(dict{"paddingHorizontal": JsValue.toUnknown(outerSpace)})])}
  >
    <NativeView
      style={Style.Array([RescriptUi.flexRow, Style.Object(dict{"height": JsValue.toUnknown(12)})])}
    >
      <NativeView style={Style.Object(dict{"width": JsValue.toUnknown(linearAviWidth)})}>
        {item.ui.showParentReplyLine
          ? <NativeView
              style={Style.Array([
                RescriptUi.mxAuto,
                RescriptUi.flex1,
                RescriptUi.mbXs,
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(replyLineWidth),
                    "backgroundColor": JsValue.toUnknown(
                      RescriptUi.borderColor(theme.atoms.border_contrast_low),
                    ),
                  },
                ),
              ])}
            />
          : ReactElements.falseNode}
      </NativeView>
    </NativeView>
    <Skeleton.RowView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapMd])}>
      <Skeleton.Round size=linearAviWidth>
        {React.jsx(
          SvgIconLock.\"Lock_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("md"),
            "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_medium)),
          },
        )}
      </Skeleton.Round>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.italic,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(
          Lingui.msgTag`This author has chosen to make their posts visible only to people who are signed in.`,
        )}
      </RescriptUi.Text>
    </Skeleton.RowView>
    <NativeView
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.justifyCenter,
        Style.Object(
          dict{
            "height": JsValue.toUnknown(outerSpace / 1.5),
            "width": JsValue.toUnknown(linearAviWidth),
          },
        ),
      ])}
    >
      {item.ui.showChildReplyLine
        ? <NativeView
            style={Style.Array([
              RescriptUi.mtXs,
              RescriptUi.hFull,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(replyLineWidth),
                  "backgroundColor": JsValue.toUnknown(
                    RescriptUi.borderColor(theme.atoms.border_contrast_low),
                  ),
                },
              ),
            ])}
          />
        : ReactElements.falseNode}
    </NativeView>
  </NativeView>
})

let make = \"ThreadItemPostNoUnauthenticated"
