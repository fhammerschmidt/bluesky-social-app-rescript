module Style = NativeStyle
let obj = fields => Style.Object(fields)
let number = (value: float) => JsValue.toUnknown(value)
let text = (value: string) => JsValue.toUnknown(value)

type styles = {
  bottomBar: Style.t,
  bottomBarWeb: Style.t,
  ctrl: Style.t,
  notificationCount: Style.t,
  notificationCountWeb: Style.t,
  notificationCountLabel: Style.t,
  hasNewBadge: Style.t,
  ctrlIcon: Style.t,
  ctrlIconSizingWrapper: Style.t,
  homeIcon: Style.t,
  feedsIcon: Style.t,
  searchIcon: Style.t,
  bellIcon: Style.t,
  profileIcon: Style.t,
  profileIconSquare: Style.t,
  messagesIcon: Style.t,
  onProfile: Style.t,
  onProfileSquare: Style.t,
}

let styles = NativeApi.StyleSheet.create({
  bottomBar: obj(
    dict{
      "position": text("absolute"),
      "bottom": number(0.),
      "left": number(0.),
      "right": number(0.),
      "flexDirection": text("row"),
      "borderTopWidth": number(NativeApi.StyleSheet.value.hairlineWidth),
      "paddingLeft": number(RescriptUi.spaceSm),
      "paddingRight": number(RescriptUi.spaceSm),
    },
  ),
  bottomBarWeb: JsObject.copyWithOverrides(RescriptUi.fixed, dict{"zIndex": number(1.)}),
  ctrl: obj(dict{"flex": number(1.), "paddingTop": number(13.), "paddingBottom": number(4.)}),
  notificationCount: obj(
    dict{
      "position": text("absolute"),
      "left": text("52%"),
      "top": number(8.),
      "paddingHorizontal": number(5.),
      "paddingTop": number(1.),
      "paddingBottom": number(2.),
      "borderRadius": number(6.),
      "zIndex": number(1.),
    },
  ),
  notificationCountWeb: obj(
    dict{"paddingTop": number(3.), "paddingBottom": number(3.), "borderRadius": number(12.)},
  ),
  notificationCountLabel: obj(
    dict{
      "fontSize": number(12.),
      "fontWeight": text("600"),
      "color": text("white"),
      "fontVariant": JsValue.toUnknown(["tabular-nums"]),
      "includeFontPadding": JsValue.toUnknown(false),
    },
  ),
  hasNewBadge: obj(
    dict{
      "position": text("absolute"),
      "left": text("54%"),
      "marginLeft": number(4.),
      "top": number(10.),
      "width": number(8.),
      "height": number(8.),
      "borderRadius": number(4.),
      "zIndex": number(1.),
    },
  ),
  ctrlIcon: obj(dict{"marginLeft": text("auto"), "marginRight": text("auto")}),
  ctrlIconSizingWrapper: obj(dict{}),
  homeIcon: obj(dict{}),
  feedsIcon: obj(dict{}),
  searchIcon: obj(dict{"top": number(-1.)}),
  bellIcon: obj(dict{}),
  profileIcon: obj(
    dict{
      "borderRadius": number(100.),
      "borderWidth": number(1.),
      "borderColor": text("transparent"),
    },
  ),
  profileIconSquare: obj(
    dict{"borderRadius": number(3.), "borderWidth": number(1.), "borderColor": text("transparent")},
  ),
  messagesIcon: obj(dict{}),
  onProfile: obj(dict{"borderWidth": number(1.), "borderRadius": number(100.)}),
  onProfileSquare: obj(dict{"borderWidth": number(1.), "borderRadius": number(3.)}),
})
