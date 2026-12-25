module Style = Bindings.NativeStyle

// Match the loaded post's padding/avatar and line heights.
let rowCount = 10.0
let avatarSize = 42.0
type shape = {name: string, handle: string, lines: array<string>, hasImage?: bool}

let variants = [
  {name: "25%", handle: "30%", lines: ["100%", "100%", "55%"]},
  {name: "35%", handle: "25%", lines: ["90%", "45%"], hasImage: true},
  {name: "20%", handle: "35%", lines: ["70%"]},
  {name: "30%", handle: "30%", lines: ["100%", "75%"]},
]

module PostControlsSkeleton = {
  type props = {}

  @module("#/components/PostControls")
  external make: React.component<props> = "PostControlsSkeleton"
}

let width = value => Style.Object(dict{"width": Bindings.JsValue.toUnknown(value)})

module PostSkeleton = {
  type props = {index: int}

  let \"PostSkeleton" = React.component(({index}: props) => {
    let theme = RescriptUi.useTheme()
    let variant = variants->Array.getUnsafe(mod(index, variants->Array.length))
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.borderT,
        RescriptUi.ptSm,
        RescriptUi.pbSm,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(
          dict{
            "paddingLeft": Bindings.JsValue.toUnknown(18),
            "paddingRight": Bindings.JsValue.toUnknown(15),
          },
        ),
      ])}
    >
      <Skeleton.RowView
        style={Style.Array([
          RescriptUi.alignStart,
          Style.Object(dict{"gap": Bindings.JsValue.toUnknown(10)}),
        ])}
      >
        <Skeleton.Round size=avatarSize />
        <Skeleton.Column style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
          <Skeleton.RowView style={Style.Array([RescriptUi.gapSm])}>
            <Skeleton.TextLine style={Style.Array([RescriptUi.textMd, width(variant.name)])} />
            <Skeleton.TextLine
              blend=true style={Style.Array([RescriptUi.textMd, width(variant.handle)])}
            />
          </Skeleton.RowView>
          <Skeleton.Column>
            {variant.lines
            ->Array.mapWithIndex((line, i) =>
              <Skeleton.TextLine
                key={Int.toString(i)}
                blend=true
                style={Style.Array([RescriptUi.textMd, width(line)])}
              />
            )
            ->React.array}
          </Skeleton.Column>
          {switch variant.hasImage {
          | Some(true) =>
            <Skeleton.Box
              blend=true
              style={Style.Array([
                RescriptUi.mtXs,
                RescriptUi.wFull,
                Style.Object(dict{"aspectRatio": Bindings.JsValue.toUnknown(16.0 / 9.0)}),
              ])}
            />
          | Some(false) => Bindings.ReactElements.falseNode
          | None => Bindings.ReactElements.undefined
          }}
          <PostControlsSkeleton />
        </Skeleton.Column>
      </Skeleton.RowView>
    </Bindings.NativeView>
  })

  let make = \"PostSkeleton"
}

type props = {}

// The original TSX compiler cached this static fragment per mounted list.
let \"PostFeedSkeleton" = React.component(@directive("'use memo'") (_: props) => <>
  {Bindings.JsArray.fromLengthWithIndex({length: rowCount}, (_, index) =>
    <PostSkeleton key={Int.toString(index)} index />
  )->React.array}
</>)

let make = \"PostFeedSkeleton"
