module Style = NativeStyle

type item = {href: string}
type props = {item: item}

let \"ThreadItemReadMoreUp" = React.component(({item}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let outerSpace = ThreadNavigationUi.outerSpace
  let linearAviWidth = ThreadNavigationUi.linearAviWidth
  <ThreadNavigationUi.NavigationLink
    label={translate(Lingui.msgTag`Continue thread`)}
    to=item.href
    style={Style.Array([
      RescriptUi.gapXs,
      Style.Object(
        dict{
          "paddingTop": JsValue.toUnknown(outerSpace),
          "paddingHorizontal": JsValue.toUnknown(outerSpace),
        },
      ),
    ])}
  >
    {({hovered, pressed}) => {
      let interacted = hovered || pressed
      <NativeView>
        <NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
        >
          <NativeView
            style={Style.Array([
              RescriptUi.alignCenter,
              Style.Object(dict{"width": JsValue.toUnknown(linearAviWidth)}),
            ])}
          >
            {React.jsx(
              SvgIconArrowTopCircle.\"ArrowTopCircle_Stroke2_Corner0_Rounded",
              dict{
                "fill": JsValue.toUnknown(
                  RescriptUi.color(
                    interacted
                      ? theme.atoms.text_contrast_high
                      : RescriptUi.textContrastLow(theme.atoms),
                  ),
                ),
                "width": JsValue.toUnknown(24.0),
              },
            )}
          </NativeView>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(theme.atoms.text_contrast_medium),
              interacted ? Style.Array([RescriptUi.underline]) : Style.False,
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Continue thread...`)}
          </RescriptUi.Text>
        </NativeView>
        <NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            Style.Object(dict{"width": JsValue.toUnknown(linearAviWidth)}),
          ])}
        >
          <NativeView
            style={Style.Array([
              RescriptUi.mtXs,
              Style.Object(
                dict{
                  "height": JsValue.toUnknown(outerSpace / 2.0),
                  "width": JsValue.toUnknown(ThreadNavigationUi.replyLineWidth),
                  "backgroundColor": JsValue.toUnknown(
                    RescriptUi.borderColor(theme.atoms.border_contrast_low),
                  ),
                },
              ),
            ])}
          />
        </NativeView>
      </NativeView>
    }}
  </ThreadNavigationUi.NavigationLink>
})

let \"ThreadItemReadMoreUp" = React.memo(\"ThreadItemReadMoreUp")
let make = \"ThreadItemReadMoreUp"
