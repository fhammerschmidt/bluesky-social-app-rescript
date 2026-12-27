module Style = NativeStyle

type props = {
  leadin: string,
  title: string,
  description: string,
  children?: React.element,
  scrollable?: bool,
}

type styles = {
  container: Style.t,
  side: Style.t,
  content: Style.t,
  scrollableContent: Style.t,
  scrollViewContentContainer: Style.t,
  leadinText: Style.t,
  leadinTextSmall: Style.t,
  titleText: Style.t,
  titleTextSmall: Style.t,
  descriptionText: Style.t,
  contentWrapper: Style.t,
}

let styles = NativeApi.StyleSheet.create({
  container: Style.Object(
    dict{"flexDirection": JsValue.toUnknown("row"), "height": JsValue.toUnknown("100vh")},
  ),
  side: Style.Object(
    dict{
      "flex": JsValue.toUnknown(1.),
      "paddingHorizontal": JsValue.toUnknown(40.),
      "paddingBottom": JsValue.toUnknown(80.),
      "justifyContent": JsValue.toUnknown("center"),
    },
  ),
  content: Style.Object(
    dict{
      "flex": JsValue.toUnknown(2.),
      "paddingHorizontal": JsValue.toUnknown(40.),
      "justifyContent": JsValue.toUnknown("center"),
    },
  ),
  scrollableContent: Style.Object(dict{"flex": JsValue.toUnknown(2.)}),
  scrollViewContentContainer: Style.Object(
    dict{"flex": JsValue.toUnknown(1.), "paddingHorizontal": JsValue.toUnknown(40.)},
  ),
  leadinText: Style.Object(
    dict{
      "fontSize": JsValue.toUnknown(36.),
      "fontWeight": JsValue.toUnknown("800"),
      "textAlign": JsValue.toUnknown("right"),
    },
  ),
  leadinTextSmall: Style.Object(dict{"fontSize": JsValue.toUnknown(24.)}),
  titleText: Style.Object(
    dict{
      "fontSize": JsValue.toUnknown(58.),
      "fontWeight": JsValue.toUnknown("800"),
      "textAlign": JsValue.toUnknown("right"),
    },
  ),
  titleTextSmall: Style.Object(dict{"fontSize": JsValue.toUnknown(36.)}),
  descriptionText: Style.Object(
    dict{
      "maxWidth": JsValue.toUnknown(400.),
      "marginTop": JsValue.toUnknown(10.),
      "marginLeft": JsValue.toUnknown("auto"),
      "textAlign": JsValue.toUnknown("right"),
    },
  ),
  contentWrapper: Style.Object(dict{"maxWidth": JsValue.toUnknown(600.)}),
})

@react.componentWithProps
let make = ({leadin, title, description, ?children, ?scrollable}: props) => {
  let {isMobile, isTabletOrMobile} = AuthLayoutUi.useWebMediaQueries()
  let {width} = NativeDimensions.useWindowDimensions()
  let palette = AuthLayoutUi.usePalette(#default)
  let sideBg = AuthLayoutUi.useColorSchemeStyle(palette.viewLight, palette.view)
  let contentBg = AuthLayoutUi.useColorSchemeStyle(
    palette.view,
    Style.Object(
      dict{
        "backgroundColor": JsValue.toUnknown(palette.colors.background),
        "borderColor": JsValue.toUnknown(palette.colors.border),
        "borderLeftWidth": JsValue.toUnknown(1.),
      },
    ),
  )
  let children = children->Option.getOr(React.null)
  let scrollableStyle = switch scrollable {
  | Some(true) => RescriptUi.flex1
  | Some(false) => Style.False
  | None => Style.Undefined
  }
  let scrollable = scrollable->Option.getOr(false)
  if AppEnv.isNative || isMobile {
    let content =
      <AuthLayoutUi.BreakpointWidth
        value={AppEnv.isNative ? Some(Math.min(width, HomeHeaderUi.centerColumnWidth)) : None}
      >
        <NativeView
          style={Style.Array([
            scrollableStyle,
            RescriptUi.ptLg,
            AppEnv.isNative
              ? Style.Array([
                  RescriptUi.wFull,
                  RescriptUi.selfCenter,
                  Style.Object(dict{"maxWidth": JsValue.toUnknown(HomeHeaderUi.centerColumnWidth)}),
                ])
              : Style.False,
          ])}
        >
          {children}
        </NativeView>
      </AuthLayoutUi.BreakpointWidth>
    if scrollable {
      <NativeControls.ScrollView
        style=RescriptUi.flex1
        keyboardShouldPersistTaps=#handled
        keyboardDismissMode=#none
        contentContainerStyle={Style.Array([RescriptUi.flexGrow])}
      >
        {content}
      </NativeControls.ScrollView>
    } else {
      content
    }
  } else {
    <NativeView style=styles.container>
      <NativeView style={Style.Array([styles.side, sideBg])}>
        <AuthLayoutUi.LegacyText
          style={Style.Array([
            palette.textLight,
            styles.leadinText,
            isTabletOrMobile ? styles.leadinTextSmall : Style.False,
          ])}
        >
          {React.string(leadin)}
        </AuthLayoutUi.LegacyText>
        <AuthLayoutUi.LegacyText
          style={Style.Array([
            palette.link,
            styles.titleText,
            isTabletOrMobile ? styles.titleTextSmall : Style.False,
          ])}
        >
          {React.string(title)}
        </AuthLayoutUi.LegacyText>
        <AuthLayoutUi.LegacyText
          kind=#"2xl-medium" style={Style.Array([palette.textLight, styles.descriptionText])}
        >
          {React.string(description)}
        </AuthLayoutUi.LegacyText>
      </NativeView>
      {scrollable
        ? <NativeView style={Style.Array([styles.scrollableContent, contentBg])}>
            <NativeControls.ScrollView
              style=RescriptUi.flex1
              contentContainerStyle=styles.scrollViewContentContainer
              keyboardShouldPersistTaps=#handled
              keyboardDismissMode={AppEnv.isWeb ? #none : #"on-drag"}
            >
              <NativeView
                style={Style.Array([
                  styles.contentWrapper,
                  AppEnv.isWeb ? RescriptUi.myAuto : Style.False,
                ])}
              >
                {children}
              </NativeView>
            </NativeControls.ScrollView>
          </NativeView>
        : <NativeView style={Style.Array([styles.content, contentBg])}>
            <NativeView style=styles.contentWrapper>{children}</NativeView>
          </NativeView>}
    </NativeView>
  }
}

let \"LoggedOutLayout" = make
