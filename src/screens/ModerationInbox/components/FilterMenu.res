module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Menu = LanguagePickerUi.Menu
type filter = [#all | #pending | #resolved | #unread]
type tab = [#reports | #account]
type props = {tab: tab, filter: filter, setFilter: filter => unit}

let \"FilterMenu" = React.component(({tab, filter, setFilter}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let labels = dict{
    "all": l(Lingui.msg({context: "moderation-report-filter", message: "All"})),
    "pending": l(Lingui.msg({context: "moderation-report-filter", message: "Under review"})),
    "resolved": l(Lingui.msg({context: "moderation-report-filter", message: "Resolved"})),
    "unread": l(Lingui.msg({context: "moderation-report-filter", message: "Unread"})),
  }
  let options: array<filter> = [#all, #pending, #resolved, #unread]
  let currentLabel = labels->Dict.getUnsafe(filter :> string)
  <Menu.Root>
    <Menu.Trigger
      label={l(Lingui.msgTag`Filter moderation reports (currently: ${Lingui.Text(currentLabel)})`)}
    >
      {({props}) =>
        React.jsxs(
          Bindings.NativePressable.raw,
          dict{
            ...props,
            "style": Bindings.JsValue.toUnknown(
              Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
                RescriptUi.gapXs,
              ]),
            ),
            "children": Bindings.JsValue.toUnknown(
              React.array([
                <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontMedium])}>
                  {React.string(currentLabel)}
                </RescriptUi.Text>,
                React.jsx(
                  SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
                  dict{
                    "size": Bindings.JsValue.toUnknown("xs"),
                    "style": Bindings.JsValue.toUnknown([t.atoms.text]),
                  },
                ),
              ]),
            ),
          },
        )}
    </Menu.Trigger>
    <Menu.Outer>
      <Menu.Group>
        {options
        ->Array.map(value => {
          let label = labels->Dict.getUnsafe(value :> string)
          <Menu.Item
            key={value :> string}
            label
            onPress={() => {
              PostUi.metric(
                ax,
                "moderation:inbox:filter",
                dict{
                  "tab": Bindings.JsValue.toUnknown(tab),
                  "filter": Bindings.JsValue.toUnknown(value),
                },
              )
              setFilter(value)
            }}
          >
            <Menu.ItemText>{React.string(label)}</Menu.ItemText>
            <Menu.ItemRadio selected={filter == value} />
          </Menu.Item>
        })
        ->React.array}
      </Menu.Group>
    </Menu.Outer>
  </Menu.Root>
})

let make = \"FilterMenu"
