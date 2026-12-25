module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module SavedFeed = RescriptAtproto.SavedFeed

type props = {preferences: ProfileListScreenUi.preferences}

let \"NoFeedsPinned" = React.component(({preferences}: props) => {
  let {translate: l} = Lingui.useLingui()
  let headerOffset = FeedDefaultsUi.useHeaderOffset()
  let {isPending, mutateAsync: overwriteSavedFeeds} = FeedDefaultsUi.useOverwrite()
  let savedFeeds = FeedDefaultsUi.savedFeeds(preferences)
  let addRecommendedFeeds = React.useCallback2(async () => {
    let skippedTimeline = ref(false)
    let skippedDiscover = ref(false)
    let remainingSavedFeeds = []
    // Only the first occurrence of each default is replaced.
    for savedFeed of FeedDefaultsUi.savedFeeds(preferences) {
      if SavedFeed.kind(savedFeed) == "timeline" && !skippedTimeline.contents {
        skippedTimeline := true
      } else if (
        SavedFeed.value(savedFeed) == FeedDefaultsUi.discover.value && !skippedDiscover.contents
      ) {
        skippedDiscover := true
      } else {
        remainingSavedFeeds->Array.push(savedFeed)->ignore
      }
    }
    let toSave =
      [
        FeedDefaultsUi.SavedRecord.pinWithId(FeedDefaultsUi.discover),
        FeedDefaultsUi.SavedRecord.pinWithId(FeedDefaultsUi.timeline),
      ]->Array.concat(remainingSavedFeeds)
    let _ = await overwriteSavedFeeds(toSave)
  }, (overwriteSavedFeeds, savedFeeds))
  <Lists.CenteredView sideBorders=true style={Style.Array([Lists.hFullVh])}>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        Lists.hFullVh,
        FindContactsSettingsUi.py3xl,
        RescriptUi.pxXl,
        Style.Object(
          dict{
            "paddingTop": Bindings.JsValue.toUnknown(headerOffset + FeedDefaultsUi.py3xlPaddingTop),
          },
        ),
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapSm, RescriptUi.pbXl])}
      >
        <RescriptUi.Text style={Style.Array([RescriptUi.textXl, RescriptUi.fontSemiBold])}>
          {Lingui.trans(Lingui.msgTag`Whoops!`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.textCenter,
            RescriptUi.leadingSnug,
            Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(340)}),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`Looks like you unpinned all your feeds. But don't worry, you can add some below 😄`,
          )}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.gapMd,
          RescriptUi.justifyCenter,
          RescriptUi.flexWrap,
        ])}
      >
        <FeedDefaultsUi.Button
          disabled=isPending
          label={l(Lingui.msgTag`Apply default recommended feeds`)}
          size=#large
          variant=#solid
          color=#primary
          onPress=addRecommendedFeeds
        >
          <ProfileEditFormUi.ButtonIcon
            icon=SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded" position=#left
          />
          <BadgeUi.ButtonText>
            {React.string(l(Lingui.msgTag`Add recommended feeds`))}
          </BadgeUi.ButtonText>
        </FeedDefaultsUi.Button>
        <FeedDefaultsUi.Link
          label={l(Lingui.msgTag`Browse other feeds`)}
          to="/feeds"
          size=#large
          variant=#solid
          color=#secondary
        >
          <ProfileEditFormUi.ButtonIcon
            icon=SvgIconListSparkle.\"ListSparkle_Stroke2_Corner0_Rounded" position=#left
          />
          <BadgeUi.ButtonText>
            {React.string(l(Lingui.msgTag`Browse other feeds`))}
          </BadgeUi.ButtonText>
        </FeedDefaultsUi.Link>
      </Bindings.NativeView>
    </Bindings.NativeView>
  </Lists.CenteredView>
})

let make = \"NoFeedsPinned"
