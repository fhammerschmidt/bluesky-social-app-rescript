module Style = Bindings.NativeStyle
module Ui = RescriptUi
module S = DmRequestListUi
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
type variant = {name: string, handle: string, lines: array<string>}

let variants = [
  {name: "35%", handle: "30%", lines: ["90%", "50%"]},
  {name: "45%", handle: "35%", lines: ["65%"]},
  {name: "30%", handle: "40%", lines: ["100%", "70%"]},
  {name: "40%", handle: "25%", lines: ["80%"]},
]

let width = value => Style.Object(dict{"width": JsValue.toUnknown(value)})

module ChatItemSkeleton = {
  @react.component
  let make = (~index) => {
    let {name, handle, lines} = variants->Array.getUnsafe(mod(index, variants->Array.length))
    <View style={Style.Array([Ui.flexRow, S.alignStart, Ui.gapMd, S.pxLg, S.pyMd])}>
      <S.SkeletonCircle size=52. />
      <S.SkeletonCol style={Style.Array([Ui.justifyCenter])}>
        <S.SkeletonRow style={Style.Array([Ui.alignCenter, Ui.gapSm, S.pb2xs])}>
          <S.SkeletonText style={Style.Array([Ui.textMd, Ui.fontSemiBold, width(name)])} />
          <S.SkeletonText blend=true style={Style.Array([Ui.textSm, width(28.)])} />
        </S.SkeletonRow>
        <View style={Style.Array([Ui.pbXs])}>
          <S.SkeletonText blend=true style={Style.Array([Ui.textSm, width(handle)])} />
        </View>
        <S.SkeletonCol>
          {React.array(
            lines->Array.mapWithIndex((w, i) =>
              <S.SkeletonText
                key={Int.toString(i)} blend=true style={Style.Array([Ui.textMd, width(w)])}
              />
            ),
          )}
        </S.SkeletonCol>
      </S.SkeletonCol>
    </View>
  }
}

let \"ChatListSkeleton" = (_: dict<unknown>) => <>
  {React.array(
    Array.fromInitializer(~length=12, index =>
      <ChatItemSkeleton key={Int.toString(index)} index />
    ),
  )}
</>

let \"ChatListSkeleton" = React.component(\"ChatListSkeleton")
