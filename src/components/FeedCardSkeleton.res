module Style = Bindings.NativeStyle

// Enough cards to fill a tall screen.
let cardCount = 10
let avatarSize = 36.0

type props = {
  index?: int,
  style?: Style.t,
  showDescription?: bool,
  showTopBorder?: Nullable.t<bool>,
}

// Share the loaded card's padding to avoid layout jumps on replacement.
let \"FeedCardSkeleton" = React.component((
  {?index, ?style, ?showDescription, ?showTopBorder}: props,
) => {
  let t = RescriptUi.useTheme()
  let even = index->Option.getOr(0)->Int.mod(2) == 0
  let width = value => Style.Object(dict{"width": Bindings.JsValue.toUnknown(value)})
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.pLg,
      RescriptUi.gapMd,
      switch showTopBorder->Option.getOr(Nullable.make(true)) {
      | Nullable.Value(true) =>
        Style.Array([RescriptUi.borderT, Style.Object(t.atoms.border_contrast_low)])
      | Value(false) => Style.False
      | Null => Style.Null
      | Undefined => Style.Undefined
      },
      style->Option.getOr(Style.Undefined),
    ])}
  >
    <Skeleton.RowView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapMd])}>
      <Skeleton.Box
        style={Style.Array([
          RescriptUi.roundedSm,
          Style.Object(
            dict{
              "width": Bindings.JsValue.toUnknown(avatarSize),
              "height": Bindings.JsValue.toUnknown(avatarSize),
            },
          ),
        ])}
      />
      <Skeleton.Column>
        <Skeleton.TextLine
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.fontSemiBold,
            width(even ? "45%" : "55%"),
          ])}
        />
        <Skeleton.TextLine
          blend=true style={Style.Array([RescriptUi.textSm, width(even ? "35%" : "30%")])}
        />
      </Skeleton.Column>
    </Skeleton.RowView>
    {showDescription->Option.getOr(true)
      ? <Skeleton.Column>
          <Skeleton.TextLine blend=true style={Style.Array([RescriptUi.textSm, width("100%")])} />
          <Skeleton.TextLine
            blend=true style={Style.Array([RescriptUi.textSm, width(even ? "60%" : "80%")])}
          />
        </Skeleton.Column>
      : React.null}
  </Bindings.NativeView>
})

let make = \"FeedCardSkeleton"

type listProps = {}

let \"FeedCardListSkeleton" = React.component((_: listProps) => <>
  {Array.fromInitializer(~length=cardCount, index =>
    React.jsxKeyed(make, {index: index}, ~key=Int.toString(index), ())
  )->React.array}
</>)

module List = {
  let make = \"FeedCardListSkeleton"
}
