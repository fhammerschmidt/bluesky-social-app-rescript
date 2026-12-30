module Style = NativeStyle
module Ui = RescriptUi

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let theme = Ui.useTheme()
  let translate = Lingui.useLingui().translate
  let (expanded, setExpanded) = ReactState.useArrayState([])
  let timeAgo = UseTimeAgo.useGetTimeAgo(None)
  let tick = ShellState.useTickEveryMinute()
  let toggler = id =>
    () => {
      NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
      if expanded->Array.includes(id) {
        setExpanded(expanded->Array.filter(value => value != id))
      } else {
        setExpanded(Array.concat(expanded, [id]))
      }
    }
  <Layout.ScreenView>
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        <LayoutHeader.TitleTextView>
          {Lingui.trans(Lingui.msgTag`System log`)}
        </LayoutHeader.TitleTextView>
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView />
    </LayoutHeader.OuterView>
    <Layout.ContentView>
      {React.array(
        LogDump.getEntries()
        ->Array.copy
        ->Array.map(entry => {
          let isExpanded = expanded->Array.includes(entry.id)
          <NativeView key={`entry-${entry.id}`}>
            <NativePressable.StyledAction
              style={Style.Array([
                Ui.flexRow,
                Ui.alignStart,
                Ui.pyMd,
                Ui.pxSm,
                Ui.borderB,
                Style.Object(theme.atoms.border_contrast_low),
                Style.Object(theme.atoms.bg),
                Ui.gapSm,
              ])}
              onPress={toggler(entry.id)}
              accessibilityLabel={translate(Lingui.msgTag`View debug entry`)}
              accessibilityHint={translate(
                Lingui.msgTag`Opens additional details for a debug entry`,
              )}
            >
              {if entry.level == #warn || entry.level == #error {
                React.jsx(
                  SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
                  dict{
                    "size": JsValue.toUnknown("sm"),
                    "fill": JsValue.toUnknown(Ui.negative500(theme.palette)),
                  },
                )
              } else {
                React.jsx(
                  SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
                  dict{"size": JsValue.toUnknown("sm")},
                )
              }}
              <NativeView style={Style.Array([Ui.flex1, Ui.gapSm])}>
                {switch entry.context {
                | Some(context) =>
                  <Typography.TextView
                    style={Style.Array([Style.Object(theme.atoms.text_contrast_medium)])}
                  >
                    {React.string(`(${JsValue.toString(context)})`)}
                  </Typography.TextView>
                | None => ReactElements.undefined
                }}
                <Typography.TextView>
                  {React.string(JsValue.toString(entry.message))}
                </Typography.TextView>
              </NativeView>
              {if (
                JsValue.isTruthy(entry.metadata) &&
                Dict.keysToArray(entry.metadata)->Array.length > 0
              ) {
                React.jsx(
                  isExpanded
                    ? SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded"
                    : SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
                  dict{
                    "size": JsValue.toUnknown("sm"),
                    "style": JsValue.toUnknown([theme.atoms.text_contrast_low]),
                  },
                )
              } else {
                ReactElements.falseNode
              }}
              <Typography.TextView
                style={Style.Array([
                  Style.Object(dict{"minWidth": JsValue.toUnknown(40.)}),
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
              >
                {React.string(
                  timeAgo(UseTimeAgo.Number(entry.timestamp), Number(tick), Nullable.undefined),
                )}
              </Typography.TextView>
            </NativePressable.StyledAction>
            {if isExpanded {
              <NativeView
                style={Style.Array([
                  Style.Object(theme.atoms.bg_contrast_25),
                  Ui.roundedXs,
                  Ui.pSm,
                  Ui.borderB,
                  Style.Object(theme.atoms.border_contrast_low),
                ])}
              >
                <NativeView style={Style.Array([Ui.pxSm, Ui.pyXs])}>
                  <Typography.TextView
                    style={Style.Array([
                      Ui.leadingSnug,
                      Style.Object(dict{"fontFamily": JsValue.toUnknown("monospace")}),
                    ])}
                  >
                    {React.string(JsObject.stringifyPretty(entry.metadata, 2))}
                  </Typography.TextView>
                </NativeView>
              </NativeView>
            } else {
              ReactElements.falseNode
            }}
          </NativeView>
        }),
      )}
    </Layout.ContentView>
  </Layout.ScreenView>
}

let \"LogScreen" = make
