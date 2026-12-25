module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
type props = {onAddRecommendedFeeds?: unit => unit}

// Only use this CTA if there are no existing saved feeds: it overwrites them.
let \"NoSavedFeedsOfAnyType" = React.component(({?onAddRecommendedFeeds}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {isPending, mutateAsync: overwriteSavedFeeds} = FeedDefaultsUi.useOverwrite()
  let addRecommendedFeeds = async () => {
    onAddRecommendedFeeds->Nullable.fromOption->Nullable.toOption->Option.forEach(f => f())
    let _ = await overwriteSavedFeeds(
      FeedDefaultsUi.recommended->Array.map(FeedDefaultsUi.SavedRecord.withId),
    )
  }
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.flexWrap,
      RescriptUi.justifyBetween,
      RescriptUi.pXl,
      RescriptUi.gapMd,
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.leadingSnug,
        Style.Object(t.atoms.text_contrast_medium),
        Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(310)}),
      ])}
    >
      {Lingui.trans(
        Lingui.msgTag`Looks like you haven't saved any feeds! Use our recommendations or browse more below.`,
      )}
    </RescriptUi.Text>
    <FeedDefaultsUi.Button
      disabled=isPending
      label={l(Lingui.msgTag`Apply default recommended feeds`)}
      size=#small
      color=#primary_subtle
      onPress=addRecommendedFeeds
    >
      <InterestTabsUi.ButtonIcon icon=SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded" />
      <BadgeUi.ButtonText>{React.string(l(Lingui.msgTag`Use recommended`))}</BadgeUi.ButtonText>
    </FeedDefaultsUi.Button>
  </Bindings.NativeView>
})

let make = \"NoSavedFeedsOfAnyType"
