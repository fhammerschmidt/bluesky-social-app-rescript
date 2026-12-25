module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

module Button = {
  type props = {
    testID: string,
    label: string,
    accessibilityHint: string,
    @as("aria-busy") ariaBusy: bool,
    disabled: bool,
    onPress: unit => unit,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#sm]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

type props = {isOpen: bool, onFill: unit => promise<GapRowStatus.outcome>, hideTopBorder?: bool}

let \"GapRow" = React.component(({isOpen, onFill, ?hideTopBorder}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let (status, setStatus) = Bindings.ReactState.useVariantState((#idle: GapRowStatus.t))
  let isFilling = status == #filling
  let onPress = async () => {
    if !isFilling {
      setStatus(#filling)
      setStatus(GapRowStatus.gapRowStatusAfterFill(await onFill()))
    }
  }
  // Keep the same native host, even after the gap closes. Removing it in the
  // fill commit lets native list anchoring reuse another row's frame.
  <Bindings.NativeView.Collapsable collapsable=false>
    {isOpen
      ? <Button
          testID="followingGapBtn"
          label={switch status {
          | #filling => translate(Lingui.msgTag`Loading more posts`)
          | #failed => translate(Lingui.msgTag`Couldn’t load more posts. Try again`)
          | #idle => translate(Lingui.msgTag`Show more posts`)
          }}
          accessibilityHint={translate(
            Lingui.msgTag`Loads the posts missing between here and the posts below`,
          )}
          ariaBusy=isFilling
          disabled=isFilling
          onPress={() => onPress()->ignore}
          style={Style.Array([
            RescriptUi.gapSm,
            RescriptUi.pxLg,
            RescriptUi.pyLg,
            hideTopBorder->Option.getOr(false) ? Style.False : RescriptUi.borderT,
            Style.Object(theme.atoms.border_contrast_low),
          ])}
        >
          {({hovered, pressed}) => <>
            <SubtleHover hover={(hovered || pressed) && !isFilling} native=true />
            {isFilling ? <Loader size=#sm /> : Bindings.ReactElements.falseNode}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                Style.Object(isFilling ? theme.atoms.text_contrast_medium : theme.atoms.text_link),
              ])}
            >
              {status == #failed
                ? Lingui.trans(Lingui.msgTag`Couldn’t load more posts. Try again`)
                : Lingui.trans(Lingui.msgTag`Show more posts`)}
            </RescriptUi.Text>
          </>}
        </Button>
      : Bindings.ReactElements.falseNode}
  </Bindings.NativeView.Collapsable>
})

let make = \"GapRow"
