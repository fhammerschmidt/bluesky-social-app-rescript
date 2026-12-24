module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView

@unboxed
type dimension =
  Number(float) | Text(string) | Animated(dict<unknown>) | @as(null) Null | @as(undefined) Undefined

type props = {width: dimension, height: dimension, style?: Style.t}
type styleProps = {style: Style.t}

type styles = {
  loadingPlaceholder: Style.t,
  post: Style.t,
  postCtrls: Style.t,
  postCtrl: Style.t,
  postBtn: Style.t,
  avatar: Style.t,
  notification: Style.t,
  profileCard: Style.t,
  profileCardAvi: Style.t,
  smallAvatar: Style.t,
}

@module("#/lib/styles") @scope("s") external mb5: Style.t = "mb5"
@module("#/lib/styles") @scope("s") external mb10: Style.t = "mb10"
let number = JsValue.toUnknown
let text = JsValue.toUnknown
let style = fields => Style.Object(fields)

let styles = Bindings.NativeApi.StyleSheet.create({
  loadingPlaceholder: style(dict{"borderRadius": number(6.0)}),
  post: style(
    dict{
      "flexDirection": text("row"),
      "alignItems": text("flex-start"),
      "paddingHorizontal": number(10.0),
      "paddingTop": number(20.0),
      "paddingBottom": number(5.0),
      "paddingRight": number(15.0),
    },
  ),
  postCtrls: style(
    dict{
      "opacity": number(0.5),
      "flexDirection": text("row"),
      "justifyContent": text("space-between"),
    },
  ),
  postCtrl: style(dict{"flex": number(1.0)}),
  postBtn: style(
    dict{
      "flex": number(1.0),
      "flexDirection": text("row"),
      "alignItems": text("center"),
      "padding": number(5.0),
    },
  ),
  avatar: style(dict{"borderRadius": number(999.0), "marginRight": number(12.0)}),
  notification: style(dict{"flexDirection": text("row"), "padding": number(10.0)}),
  profileCard: style(
    dict{"flexDirection": text("row"), "padding": number(10.0), "margin": number(1.0)},
  ),
  profileCardAvi: style(dict{"borderRadius": number(999.0), "marginRight": number(10.0)}),
  smallAvatar: style(dict{"borderRadius": number(999.0), "marginRight": number(10.0)}),
})

let \"LoadingPlaceholder" = React.component((props: props) => {
  let t = Ui.useTheme()
  <View
    style={Style.Array([
      styles.loadingPlaceholder,
      style(
        dict{
          "width": JsValue.toUnknown(props.width),
          "height": JsValue.toUnknown(props.height),
          "backgroundColor": text(t.palette.contrast_50),
        },
      ),
      props.style->Option.getOr(Style.Undefined),
    ])}
  />
})

let make = \"LoadingPlaceholder"

let \"NotificationLoadingPlaceholder" = React.component((props: styleProps) => {
  let t = Ui.useTheme()
  <View style={Style.Array([styles.notification, props.style])}>
    <View style={Style.Array([style(dict{"width": number(60.0)}), Ui.alignEnd, Ui.prSm, Ui.pt2xs])}>
      {React.jsx(
        SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
        dict{
          "size": text("xl"),
          "style": JsValue.toUnknown(style(dict{"color": text(t.palette.contrast_50)})),
        },
      )}
    </View>
    <View style={style(dict{"flex": number(1.0)})}>
      <View style={Style.Array([Ui.flexRow, mb10])}>
        {React.jsx(make, {width: Number(35.0), height: Number(35.0), style: styles.smallAvatar})}
      </View>
      {React.jsx(make, {width: Text("90%"), height: Number(6.0), style: Style.Array([mb5])})}
      {React.jsx(make, {width: Text("70%"), height: Number(6.0), style: Style.Array([mb5])})}
    </View>
  </View>
})

let \"ProfileCardLoadingPlaceholder" = React.component((props: styleProps) =>
  <View style={Style.Array([styles.profileCard, props.style])}>
    {React.jsx(make, {width: Number(40.0), height: Number(40.0), style: styles.profileCardAvi})}
    <View>
      {React.jsx(make, {width: Number(140.0), height: Number(8.0), style: Style.Array([mb5])})}
      {React.jsx(make, {width: Number(120.0), height: Number(8.0), style: Style.Array([mb10])})}
      {React.jsx(make, {width: Number(220.0), height: Number(8.0), style: Style.Array([mb5])})}
    </View>
  </View>
)

let \"NotificationFeedLoadingPlaceholder" = React.component((_: unit) => {
  let item = () => React.jsx(\"NotificationLoadingPlaceholder", {style: Style.Undefined})
  <>
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
  </>
})

type emptyProps = {}

let \"ProfileCardFeedLoadingPlaceholder" = React.component((_: emptyProps) => {
  let item = () => React.jsx(\"ProfileCardLoadingPlaceholder", {style: Style.Undefined})
  <>
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
    {item()}
  </>
})

module ProfileCardFeed = {
  let make = \"ProfileCardFeedLoadingPlaceholder"
}
