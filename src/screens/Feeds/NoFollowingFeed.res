module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {onAddFeed?: unit => unit}

let \"NoFollowingFeed" = React.component(({?onAddFeed}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {mutateAsync: addSavedFeeds} = FeedDefaultsUi.useAdd()
  let addRecommendedFeeds = e => {
    NativeEvents.preventGestureDefault(e)
    addSavedFeeds([FeedDefaultsUi.SavedRecord.pin(FeedDefaultsUi.timeline)])->ignore
    onAddFeed->Nullable.fromOption->Nullable.toOption->Option.forEach(f => f())
    false
  }
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.flexWrap,
      RescriptUi.alignCenter,
      RescriptUi.pyMd,
      RescriptUi.pxLg,
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([RescriptUi.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
    >
      {Lingui.transWithComponents(
        Lingui.msg({
          message: "Looks like you're missing a following feed. <0>Click here to add one.</0>",
        }),
        dict{
          "0": <FeedDefaultsUi.InlineLinkText
            to="#"
            label={l(Lingui.msgTag`Add the default feed of only people you follow`)}
            onPress=addRecommendedFeeds
            style={Style.Array([RescriptUi.leadingSnug])}
          />,
        },
      )}
    </RescriptUi.Text>
  </NativeView>
})

let make = \"NoFollowingFeed"
