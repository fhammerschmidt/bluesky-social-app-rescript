module Style = Bindings.NativeStyle

module SkeletonText = {
  type props = {style: Style.t}
  @module("#/components/Skeleton") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"

type props = {
  titleText: React.element,
  subtitleText: React.element,
  bold?: bool,
  showSkeleton?: bool,
}

let \"ItemTextWithSubtitle" = React.component((
  {titleText, subtitleText, ?bold, ?showSkeleton}: props,
) => {
  let t = RescriptUi.useTheme()
  let bold = bold->Option.getOr(false)
  <Bindings.NativeView
    style={Style.Array([RescriptUi.flex1, bold ? RescriptUi.gapXs : RescriptUi.gap2xs])}
  >
    <SettingsList.ItemTextComponent
      style={bold ? Style.Array([RescriptUi.fontSemiBold, textLg]) : Style.False}
    >
      {titleText}
    </SettingsList.ItemTextComponent>
    {showSkeleton->Option.getOr(false)
      ? <SkeletonText
          style={Style.Array([
            RescriptUi.textSm,
            Style.Object(dict{"width": Bindings.JsValue.toUnknown(120)}),
          ])}
        />
      : <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            Style.Object(t.atoms.text_contrast_medium),
            RescriptUi.leadingSnug,
          ])}
        >
          {subtitleText}
        </RescriptUi.Text>}
  </Bindings.NativeView>
})

let make = \"ItemTextWithSubtitle"
