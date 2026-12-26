module Style = NativeStyle

type item = {
  key: string,
  depth: float,
  href: string,
  moreReplies: float,
  skippedIndentIndices: Set.t<float>,
}

type props = {item: item, view: [#tree | #linear]}

let \"ThreadItemReadMore" = React.component(({item, view}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let isTreeView = view == #tree
  let indent = Math.max(0.0, item.depth - 1.0)
  let treeIndent = ThreadNavigationUi.treeIndent
  let treeAviWidth = ThreadNavigationUi.treeAviWidth
  let linearAviWidth = ThreadNavigationUi.linearAviWidth
  let replyLineWidth = ThreadNavigationUi.replyLineWidth
  let spacers = if isTreeView {
    JsArray.sparseWithLength(indent)
    ->JsArray.fromArray
    ->JsArray.mapWithIndex((_, index) =>
      <NativeView
        key={item.key ++ "-padding-" ++ Int.toString(index)}
        style={Style.Array([
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(
            dict{
              "borderRightWidth": JsValue.toUnknown(
                Set.has(item.skippedIndentIndices, Int.toFloat(index)) ? 0.0 : replyLineWidth,
              ),
              "width": JsValue.toUnknown(treeIndent + treeAviWidth / 2.0),
              "left": JsValue.toUnknown(1),
            },
          ),
        ])}
      />
    )
    ->React.array
  } else {
    React.null
  }
  <NativeView style={Style.Array([RescriptUi.flexRow])}>
    {spacers}
    <NativeView
      style={Style.Array([
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(
          dict{
            "marginLeft": JsValue.toUnknown(
              isTreeView
                ? treeIndent + treeAviWidth / 2.0 - 1.0
                : (linearAviWidth - replyLineWidth) / 2.0 + 16.0,
            ),
            "borderLeftWidth": JsValue.toUnknown(2),
            "borderBottomWidth": JsValue.toUnknown(2),
            "borderBottomLeftRadius": JsValue.toUnknown(RescriptUi.roundedSmRadius),
            "height": JsValue.toUnknown(18),
            "width": JsValue.toUnknown(isTreeView ? treeIndent : linearAviWidth / 2.0 + 10.0),
          },
        ),
      ])}
    />
    <ThreadNavigationUi.NavigationLink
      label={translate(Lingui.msgTag`Read more replies`)}
      to=item.href
      style={Style.Array([RescriptUi.ptSm, RescriptUi.pbMd, RescriptUi.gapXs])}
    >
      {({hovered, pressed}) => {
        let interacted = hovered || pressed
        <>
          {React.jsx(
            SvgIconCirclePlus.\"CirclePlus_Stroke2_Corner0_Rounded",
            dict{
              "fill": JsValue.toUnknown(
                RescriptUi.color(
                  interacted
                    ? theme.atoms.text_contrast_high
                    : RescriptUi.textContrastLow(theme.atoms),
                ),
              ),
              "width": JsValue.toUnknown(18),
            },
          )}
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(theme.atoms.text_contrast_medium),
              interacted ? RescriptUi.underline : Style.False,
            ])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: `Read ${Lingui.pluralText(
                    item.moreReplies,
                    {one: "# more reply", other: "# more replies"},
                  )}`,
              }),
            )}
          </RescriptUi.Text>
        </>
      }}
    </ThreadNavigationUi.NavigationLink>
  </NativeView>
})

let \"ThreadItemReadMore" = React.memo(\"ThreadItemReadMore")
let make = \"ThreadItemReadMore"
