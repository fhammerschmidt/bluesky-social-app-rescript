module Style = NativeStyle

type props = {
  post: RescriptAtproto.PostView.t,
  editedAt: Nullable.t<string>,
  isThreadAuthor: bool,
  showViewCount: bool,
}

type widths = {available: float, date: float, meta: float, reply: float}
type part = Available | Date | Meta | Reply

let updatedWidth = (previous: widths, part, width) =>
  switch part {
  | Available => previous.available == width ? previous : {...previous, available: width}
  | Date => previous.date == width ? previous : {...previous, date: width}
  | Meta => previous.meta == width ? previous : {...previous, meta: width}
  | Reply => previous.reply == width ? previous : {...previous, reply: width}
  }

let fullWidth = Style.Object(dict{"width": JsValue.toUnknown("100%")})
let maxWidth = Style.Object(dict{"maxWidth": JsValue.toUnknown("100%")})
let layoutWidth = (event: NativeEvents.sizeEvent) => event.nativeEvent["layout"].width

let \"ExpandedPostDetails" = React.component((
  {post, editedAt, isThreadAuthor, showViewCount}: props,
) => {
  let theme = RescriptUi.useTheme()
  let {i18n} = Lingui.useLingui()
  let isRootPost = !JsObject.hasProperty(RescriptAtproto.PostView.record(post), "reply")
  let (widths, setWidths) = React.useState(() => {available: 0.0, date: 0.0, meta: 0.0, reply: 0.0})
  let hasMeta = widths.meta > 0.0
  let wrapMeta =
    hasMeta &&
    widths.available > 0.0 &&
    widths.date + RescriptUi.gapValue(RescriptUi.gapMd) + widths.meta + widths.reply >
      widths.available
  let wrapReply =
    widths.reply > 0.0 && widths.available > 0.0 && widths.date + widths.reply > widths.available
  let wrapMetaItems = widths.available > 0.0 && widths.meta > widths.available
  let measure = React.useCallback1(
    (part, width) => setWidths(previous => updatedWidth(previous, part, width)),
    [setWidths],
  )
  let metaRowRef: React.ref<Nullable.t<NativeView.node>> = React.useRef(Nullable.null)
  let editedRef: React.ref<Nullable.t<NativeView.node>> = React.useRef(Nullable.null)
  // The label's right edge gives the natural width even if its parent is capped.
  // Keep the last width when the edited label has wrapped to another line.
  let measureMetaRow = React.useCallback3(width => {
    switch (metaRowRef.current, editedRef.current) {
    | (Nullable.Value(row), Nullable.Value(edited)) =>
      NativeView.measureLayout(
        edited,
        row,
        (x, y, editedWidth, editedHeight) => {
          if y < editedHeight {
            measure(Meta, x + editedWidth)
          }
        },
      )
    | _ => measure(Meta, width)
    }
  }, (metaRowRef, editedRef, measure))
  // Match the original production compiler cache regions around measured rows.
  let meta = React.useMemo7(() =>
    if showViewCount || JsValue.isTruthy(editedAt) {
      <NativeView
        key="meta"
        style={Style.Array([
          maxWidth,
          (wrapMeta && !wrapReply) || wrapMetaItems
            ? fullWidth
            : Style.Object(
                dict{
                  "marginLeft": JsValue.toUnknown(
                    hasMeta && !wrapMeta ? RescriptUi.gapValue(RescriptUi.gapMd) : 0.0,
                  ),
                },
              ),
        ])}
      >
        <NativeView.RefLayout
          ref=metaRowRef
          onLayout={event => measureMetaRow(layoutWidth(event))}
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapMd,
            wrapMetaItems
              ? Style.Array([
                  RescriptUi.flexWrap,
                  Style.Object(
                    dict{"rowGap": JsValue.toUnknown(RescriptUi.gapValue(RescriptUi.gapXs))},
                  ),
                ])
              : RescriptUi.selfStart,
          ])}
        >
          {showViewCount
            ? <PostViewCount key={RescriptAtproto.PostView.uri(post)} post />
            : ReactElements.falseNode}
          {JsValue.isTruthy(editedAt)
            ? <NativeView.NullableRefChildren ref=editedRef>
                <ExpandedPostDetailsUi.EditedLabel post />
              </NativeView.NullableRefChildren>
            : ReactElements.FalsyChild.make(JsValue.toUnknown(editedAt))}
        </NativeView.RefLayout>
      </NativeView>
    } else {
      React.null
    }
  , (editedAt, hasMeta, post, showViewCount, wrapMeta, wrapMetaItems, wrapReply))
  let reply = React.useMemo3(() =>
    isRootPost
      ? <NativeView.LayoutWithStyle
          key="reply"
          onLayout={event => measure(Reply, layoutWidth(event))}
          style={Style.Object(
            dict{
              "marginLeft": JsValue.toUnknown("auto"),
              "paddingLeft": JsValue.toUnknown(RescriptUi.gapValue(RescriptUi.gapMd)),
              "maxWidth": JsValue.toUnknown("100%"),
            },
          )}
        >
          <ExpandedPostDetailsUi.WhoCanReply post isThreadAuthor plain=true />
        </NativeView.LayoutWithStyle>
      : React.null
  , (isRootPost, isThreadAuthor, post))
  let archive = React.useMemo1(() => <BackdatedPostIndicator post />, [post])
  let onAvailableLayout = React.useCallback1(
    event => measure(Available, layoutWidth(event)),
    [measure],
  )
  let onDateLayout = React.useCallback1(event => measure(Date, layoutWidth(event)), [measure])
  let indexedAt = RescriptAtproto.PostView.indexedAt(post)
  let dateText = React.useMemo2(
    () => ExpandedPostDetailsUi.niceDateTimestamp(i18n, indexedAt, #"dot separated"),
    (i18n, indexedAt),
  )
  <NativeView style={Style.Array([RescriptUi.gapMd, RescriptUi.ptMd, RescriptUi.alignStart])}>
    {archive}
    <NativeView.LayoutWithStyle
      onLayout=onAvailableLayout
      style={Style.Array([
        RescriptUi.selfStretch,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.flexWrap,
        Style.Object(dict{"rowGap": JsValue.toUnknown(RescriptUi.gapValue(RescriptUi.gapSm))}),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          wrapReply ? fullWidth : Style.False,
          maxWidth,
        ])}
      >
        <RescriptUi.LayoutText
          onLayout=onDateLayout
          style={Style.Array([
            RescriptUi.textSm,
            Style.Object(theme.atoms.text_contrast_medium),
            maxWidth,
          ])}
        >
          {React.string(dateText)}
        </RescriptUi.LayoutText>
      </NativeView>
      {React.array(wrapMeta && !wrapReply ? [reply, meta] : [meta, reply])}
    </NativeView.LayoutWithStyle>
  </NativeView>
})

let make = \"ExpandedPostDetails"
