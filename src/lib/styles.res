module Style = NativeStyle

/** Deprecated: use ALF colors instead. */
let colors = dict{
  "white": "#ffffff",
  "black": "#000000",
  "gray1": "#F3F3F8",
  "gray2": "#E2E2E4",
  "gray3": "#B9B9C1",
  "gray4": "#8D8E96",
  "gray5": "#545664",
  "gray6": "#373942",
  "gray7": "#26272D",
  "gray8": "#141417",
  "blue0": "#bfe1ff",
  "blue1": "#8bc7fd",
  "blue2": "#52acfe",
  "blue3": "#0085ff",
  "blue4": "#0062bd",
  "blue5": "#034581",
  "blue6": "#012561",
  "blue7": "#001040",
  "red1": "#ffe6eb",
  "red2": "#fba2b2",
  "red3": "#ec4868",
  "red4": "#d11043",
  "red5": "#970721",
  "red6": "#690419",
  "red7": "#4F0314",
  "pink1": "#f8ccff",
  "pink2": "#e966ff",
  "pink3": "#db00ff",
  "pink4": "#a601c1",
  "pink5": "#570066",
  "purple1": "#ebdbff",
  "purple2": "#ba85ff",
  "purple3": "#9747ff",
  "purple4": "#6d00fa",
  "purple5": "#380080",
  "green1": "#c1ffb8",
  "green2": "#27f406",
  "green3": "#20bc07",
  "green4": "#148203",
  "green5": "#082b03",
}

/** Deprecated: use ALF atoms instead. */
let s = NativeApi.StyleSheet.create(
  dict{
    "footerSpacer": Style.Object(dict{"height": JsValue.toUnknown(100.0)}),
    "contentContainer": Style.Object(dict{"paddingBottom": JsValue.toUnknown(200.0)}),
    "mr2": Style.Object(dict{"marginRight": JsValue.toUnknown(2.0)}),
    "mr5": Style.Object(dict{"marginRight": JsValue.toUnknown(5.0)}),
    "mr10": Style.Object(dict{"marginRight": JsValue.toUnknown(10.0)}),
    "mr20": Style.Object(dict{"marginRight": JsValue.toUnknown(20.0)}),
    "ml2": Style.Object(dict{"marginLeft": JsValue.toUnknown(2.0)}),
    "ml5": Style.Object(dict{"marginLeft": JsValue.toUnknown(5.0)}),
    "ml10": Style.Object(dict{"marginLeft": JsValue.toUnknown(10.0)}),
    "ml20": Style.Object(dict{"marginLeft": JsValue.toUnknown(20.0)}),
    "mt2": Style.Object(dict{"marginTop": JsValue.toUnknown(2.0)}),
    "mt5": Style.Object(dict{"marginTop": JsValue.toUnknown(5.0)}),
    "mt10": Style.Object(dict{"marginTop": JsValue.toUnknown(10.0)}),
    "mt20": Style.Object(dict{"marginTop": JsValue.toUnknown(20.0)}),
    "mb2": Style.Object(dict{"marginBottom": JsValue.toUnknown(2.0)}),
    "mb5": Style.Object(dict{"marginBottom": JsValue.toUnknown(5.0)}),
    "mb10": Style.Object(dict{"marginBottom": JsValue.toUnknown(10.0)}),
    "mb20": Style.Object(dict{"marginBottom": JsValue.toUnknown(20.0)}),
    "p2": Style.Object(dict{"padding": JsValue.toUnknown(2.0)}),
    "p5": Style.Object(dict{"padding": JsValue.toUnknown(5.0)}),
    "p10": Style.Object(dict{"padding": JsValue.toUnknown(10.0)}),
    "p20": Style.Object(dict{"padding": JsValue.toUnknown(20.0)}),
    "pr2": Style.Object(dict{"paddingRight": JsValue.toUnknown(2.0)}),
    "pr5": Style.Object(dict{"paddingRight": JsValue.toUnknown(5.0)}),
    "pr10": Style.Object(dict{"paddingRight": JsValue.toUnknown(10.0)}),
    "pr20": Style.Object(dict{"paddingRight": JsValue.toUnknown(20.0)}),
    "pl2": Style.Object(dict{"paddingLeft": JsValue.toUnknown(2.0)}),
    "pl5": Style.Object(dict{"paddingLeft": JsValue.toUnknown(5.0)}),
    "pl10": Style.Object(dict{"paddingLeft": JsValue.toUnknown(10.0)}),
    "pl20": Style.Object(dict{"paddingLeft": JsValue.toUnknown(20.0)}),
    "pt2": Style.Object(dict{"paddingTop": JsValue.toUnknown(2.0)}),
    "pt5": Style.Object(dict{"paddingTop": JsValue.toUnknown(5.0)}),
    "pt10": Style.Object(dict{"paddingTop": JsValue.toUnknown(10.0)}),
    "pt20": Style.Object(dict{"paddingTop": JsValue.toUnknown(20.0)}),
    "pb2": Style.Object(dict{"paddingBottom": JsValue.toUnknown(2.0)}),
    "pb5": Style.Object(dict{"paddingBottom": JsValue.toUnknown(5.0)}),
    "pb10": Style.Object(dict{"paddingBottom": JsValue.toUnknown(10.0)}),
    "pb20": Style.Object(dict{"paddingBottom": JsValue.toUnknown(20.0)}),
    "px5": Style.Object(dict{"paddingHorizontal": JsValue.toUnknown(5.0)}),
    "hContentRegion": AppEnv.isWeb
      ? Style.Object(dict{"minHeight": JsValue.toUnknown("100%")})
      : Style.Object(dict{"height": JsValue.toUnknown("100%")}),
    "textCenter": Style.Object(dict{"textAlign": JsValue.toUnknown("center")}),
    "white": Style.Object(dict{"color": JsValue.toUnknown(colors->Dict.getUnsafe("white"))}),
    "black": Style.Object(dict{"color": JsValue.toUnknown(colors->Dict.getUnsafe("black"))}),
  },
)

let lh = (theme: LegacyThemeTypes.theme, kind: LegacyThemeTypes.typographyVariant, height) => {
  let typography = theme.typography->Dict.getUnsafe(kind :> string)
  let fontSize = switch typography.fontSize {
  | Some(size) if JsValue.isTruthy(size) => size
  | _ => 16.0
  }
  Style.Object(dict{"lineHeight": JsValue.toUnknown(Math.round(fontSize * height))})
}

let addStyle = (base, addedStyle) =>
  switch base {
  | Style.Array(styles) => Style.Array(Array.concat(styles, [addedStyle]))
  | _ => Style.Array([base, addedStyle])
  }
