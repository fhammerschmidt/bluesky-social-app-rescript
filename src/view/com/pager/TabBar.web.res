type alignment = [#center | #left]

type props = {
  testID?: string,
  selectedPage: int,
  items: array<string>,
  unread?: array<bool>,
  align?: alignment,
  indicatorColor?: string,
  backgroundColor?: string,
  onSelect?: int => unit,
  onPressSelected?: int => unit,
  dragProgress?: Reanimated.sharedValue<float>,
  dragState?: Reanimated.sharedValue<Pager.scrollState>,
  transparent?: bool,
}

module Ui = RescriptUi
module Style = NativeStyle
let style = fields => Style.Object(fields)
let value = JsValue.toUnknown
let offscreenItemWidth = 20.
let suffix = (testID, suffix) => testID->Option.map(name => name ++ "-" ++ suffix)
let conditional = (c, v) => c ? v : Style.False

type styles = {
  outer: Style.t,
  contentContainer: Style.t,
  item: Style.t,
  itemInner: Style.t,
  itemText: Style.t,
  itemIndicator: Style.t,
  outerBottomBorder: Style.t,
}

let makeStyles = desktop =>
  NativeApi.StyleSheet.create(
    (
      {
        outer: style(
          desktop
            ? dict{"flexDirection": value("row"), "width": value(600)}
            : dict{"flexDirection": value("row")},
        ),
        contentContainer: style(
          dict{
            "flexGrow": value(1),
            "backgroundColor": value("transparent"),
            "paddingHorizontal": value(desktop ? 0 : 6),
          },
        ),
        item: style(
          dict{
            "flexGrow": value(1),
            "alignItems": value("stretch"),
            "paddingTop": value(desktop ? 14 : 10),
            "paddingHorizontal": value(desktop ? 14 : 10),
            "justifyContent": value("center"),
          },
        ),
        itemInner: style(
          desktop
            ? dict{"alignItems": value("center"), "overflowX": value("hidden")}
            : dict{
                "flexGrow": value(1),
                "alignItems": value("center"),
                "overflowX": value("hidden"),
              },
        ),
        itemText: style(dict{"textAlign": value("center"), "paddingBottom": value(13)}),
        itemIndicator: style(
          dict{
            "position": value("absolute"),
            "bottom": value(0),
            "height": value(3),
            "left": value("50%"),
            "transform": value("translateX(-50%)"),
            "minWidth": value(45),
            "width": value("100%"),
          },
        ),
        outerBottomBorder: style(
          dict{
            "position": value("absolute"),
            "left": value(0),
            "right": value(0),
            "top": value("100%"),
            "borderBottomWidth": value(NativeApi.StyleSheet.value.hairlineWidth),
          },
        ),
      }: styles
    ),
  )

let desktopStyles = makeStyles(true)
let mobileStyles = makeStyles(false)
let leftAlignedItem = style(dict{"flexGrow": value(0), "flexShrink": value(0)})

let unreadStyle = color =>
  style(
    dict{
      "position": value("absolute"),
      "top": value(2),
      "right": value(0),
      "width": value(8),
      "height": value(8),
      "borderRadius": value(4),
      "backgroundColor": value(color),
    },
  )

@react.componentWithProps
let make = (
  {?testID, selectedPage, items, ?unread, ?align, ?onSelect, ?onPressSelected}: props,
) => {
  let align = align->Option.getOr(#center)
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  let scrollElRef = React.useRef(Nullable.null)
  let itemRefs = React.useRef([])
  let {gtMobile} = Ui.useBreakpoints()
  let styles = gtMobile ? desktopStyles : mobileStyles
  React.useEffect4(() => {
    switch scrollElRef.current {
    | Nullable.Value(scroll) =>
      switch (
        NativeView.scrollableDomNode(scroll),
        Array.getUnsafe(itemRefs.current, selectedPage),
      ) {
      | (Nullable.Value(parent), Nullable.Value(child)) =>
        let parentRect = BrowserGeometry.horizontalRect(parent)
        let childRect = NativeView.horizontalRect(child)
        let dx = if childRect.right >= parentRect.right {
          childRect.right -
          parentRect.right +
          parentRect.width -
          childRect.width -
          offscreenItemWidth
        } else if childRect.left <= parentRect.left {
          -(parentRect.left - childRect.left) -
          (parentRect.width -
          childRect.width -
          offscreenItemWidth)
        } else {
          0.
        }
        let x = Math.min(
          Math.max(0., BrowserGeometry.scrollLeft(parent) + dx),
          BrowserGeometry.scrollWidth(parent) - parentRect.width,
        )
        if dx !== 0. {
          BrowserGeometry.scrollHorizontal(parent, {left: x, behavior: #smooth})
        }
      | _ => ()
      }
    | _ => ()
    }
    None
  }, (scrollElRef, selectedPage, styles, align))
  let onPressItem = React.useCallback3(index => {
    onSelect->Option.forEach(callback => callback(index))
    if index === selectedPage {
      onPressSelected->Option.forEach(callback => callback(index))
    }
  }, (onSelect, selectedPage, onPressSelected))
  <NativeView.Styled
    ?testID
    style={Style.Array([Style.Object(theme.atoms.bg), styles.outer])}
    accessibilityRole=#tablist
  >
    <DraggableScrollView
      testID={testID->Option.getOr("undefined") ++ "-selector"}
      horizontal=true
      showsHorizontalScrollIndicator=false
      ref={ReactRef.Object(scrollElRef)}
      contentContainerStyle=styles.contentContainer
    >
      {items
      ->Array.mapWithIndex((item, index) => {
        let selected = index === selectedPage
        let unread = unread->Option.flatMap(values => values->Array.get(index))
        let hasUnread = unread->Option.getOr(false)
        <PressableWithHover
          testID={testID->Option.getOr("undefined") ++ "-selector-" ++ Int.toString(index)}
          key={item ++ "-" ++ Int.toString(index)}
          ref={ReactRef.Callback(
            node => {
              Array.setUnsafe(itemRefs.current, index, node)
              None
            },
          )}
          style={NativePressable.Array([
            styles.item,
            conditional(align === #left, leftAlignedItem),
          ])}
          hoverStyle={Style.Object(theme.atoms.bg_contrast_25)}
          onPress={_ => onPressItem(index)}
          accessibilityLabel=?{hasUnread
            ? Some(translate(Lingui.msgTag`${Lingui.Text(item)}, unread`))
            : None}
          accessibilityHint=""
          accessibilityRole="tab"
        >
          <NativeView style=styles.itemInner>
            <NativeView
              style={conditional(
                Option.isSome(unread),
                style(dict{"paddingHorizontal": value(12)}),
              )}
            >
              <Typography
                emoji=true
                testID=?{suffix(testID, item)}
                style={Style.Array([
                  styles.itemText,
                  Style.Object(selected ? theme.atoms.text : theme.atoms.text_contrast_medium),
                  Ui.textMd,
                  Ui.fontSemiBold,
                  style(dict{"lineHeight": value(20)}),
                ])}
              >
                {React.string(item)}
                <NativeView
                  style={Style.Array([
                    styles.itemIndicator,
                    conditional(
                      selected,
                      style(dict{"backgroundColor": value(theme.palette.primary_500)}),
                    ),
                  ])}
                />
              </Typography>
              {hasUnread
                ? <NativeView.AriaHidden
                    ariaHidden=true
                    testID=?{suffix(testID, "unread-" ++ Int.toString(index))}
                    style={unreadStyle(theme.palette.primary_500)}
                  />
                : ReactElements.falseNode}
            </NativeView>
          </NativeView>
        </PressableWithHover>
      })
      ->React.array}
    </DraggableScrollView>
    <NativeView
      style={Style.Array([Style.Object(theme.atoms.border_contrast_low), styles.outerBottomBorder])}
    />
  </NativeView.Styled>
}

let \"TabBar" = make
