module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module Status = DmStatusUi
type props = {item: Status.errorItem}
type message = {description: string, help: string, cta: string}

let \"MessageListError" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let item = props.item
  let {description, help, cta} = React.useMemo2(() => {
    // The original table eagerly translates both messages before choosing.
    let firehose = {
      description: l(Lingui.msg({message: "This chat was disconnected"})),
      help: l(Lingui.msg({message: "Press to attempt reconnection"})),
      cta: l(Lingui.msg({message: "Reconnect"})),
    }
    let history = {
      description: l(Lingui.msg({message: "Failed to load past messages"})),
      help: l(Lingui.msg({message: "Press to retry"})),
      cta: l(Lingui.msg({message: "Retry"})),
    }
    switch item.code {
    | #firehoseFailed => firehose
    | #historyFailed => history
    }
  }, (l, item.code))
  <View style={Style.Array([Status.myMd, Ui.wFull, Ui.flexRow, Ui.justifyCenter])}>
    <View
      style={Style.Array([
        Ui.flex1,
        Ui.flexRow,
        Ui.alignCenter,
        Ui.justifyCenter,
        Ui.gapSm,
        Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400.0)}),
      ])}
    >
      {React.jsx(
        SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
        dict{
          "size": JsValue.toUnknown("sm"),
          "fill": JsValue.toUnknown(t.palette->Status.negative400),
        },
      )}
      <Ui.Text style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}>
        {React.string(description)}
        {item.retry->Option.isSome
          ? <>
              {React.string(" ")}
              {React.string("· ")}
              {React.jsx(
                Status.inlineLink,
                dict{
                  "label": JsValue.toUnknown(help),
                  ...Status.createStaticClick(() => {
                    if item.retry->Option.isSome {
                      item->Status.retryError
                    }
                  }),
                  "children": JsValue.toUnknown(React.string(cta)),
                },
              )}
            </>
          : React.null}
      </Ui.Text>
    </View>
  </View>
}

let \"MessageListError" = React.component(\"MessageListError")
