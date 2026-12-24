module Style = Bindings.NativeStyle

// Enough cards to fill a tall screen.
let cardCount = 10
let avatarSize = 36.0

module SkeletonBlock = {
  type props = {style: Style.t}
  @module("#/components/Skeleton") external make: React.component<props> = "Block"
}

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
    <DmRequestListUi.SkeletonRow style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapMd])}>
      <SkeletonBlock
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
      <DmRequestListUi.SkeletonCol>
        <DmRequestListUi.SkeletonText
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.fontSemiBold,
            width(even ? "45%" : "55%"),
          ])}
        />
        <DmRequestListUi.SkeletonText
          blend=true style={Style.Array([RescriptUi.textSm, width(even ? "35%" : "30%")])}
        />
      </DmRequestListUi.SkeletonCol>
    </DmRequestListUi.SkeletonRow>
    {showDescription->Option.getOr(true)
      ? <DmRequestListUi.SkeletonCol>
          <DmRequestListUi.SkeletonText
            blend=true style={Style.Array([RescriptUi.textSm, width("100%")])}
          />
          <DmRequestListUi.SkeletonText
            blend=true style={Style.Array([RescriptUi.textSm, width(even ? "60%" : "80%")])}
          />
        </DmRequestListUi.SkeletonCol>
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
