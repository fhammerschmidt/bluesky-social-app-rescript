module U = SearchResultsUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Profile = ProfileModeration
module Item = AutocompleteItemTypes
module Lingui = Bindings.Lingui
module V = JsValue

module Card = {
  let make = SearchProfileCard.\"SearchProfileCard"
}

module Touchable = NativeControls.SimpleTouchable

type props = {
  items: array<Item.t>,
  isFetching: bool,
  searchText: string,
  onSubmit: unit => unit,
  onResultPress: unit => unit,
  onProfileClick: Profile.view => unit,
}

module SearchLinkCard = {
  @react.component
  let make = (~label, ~to, ~onPress, ~style) => {
    let t = Ui.useTheme()
    let inner =
      <View
        style={Style.Array([
          Ui.flex1,
          U.pyLg,
          Ui.pxMd,
          Style.Object(t.atoms.border_contrast_low),
          style,
        ])}
      >
        <Ui.Text emoji=true style={Style.Array([Ui.textMd, Style.Object(t.atoms.text)])}>
          {React.string(label)}
        </Ui.Text>
      </View>
    switch onPress {
    | Some(onPress) =>
      <Touchable onPress accessibilityLabel=label accessibilityHint="">{inner}</Touchable>
    | None =>
      switch to {
      | Some(to) if to !== "" => <U.Link label to>{inner}</U.Link>
      | _ => inner
      }
    }
  }
}

let \"AutocompleteResults" = React.component((props: props) => {
  let {items, isFetching, searchText, onSubmit, onResultPress, onProfileClick} = props
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let t = Ui.useTheme()
  let moderationOpts = AdvancedSearchAutocompleteUi.useModerationOpts()
  let topics = TopicAutocomplete.useTopicAutocomplete(searchText)
  let profilesLoading = (isFetching && items->Array.length === 0) || moderationOpts->Option.isNone
  <>
    {profilesLoading && topics->Array.length === 0
      ? <U.Content>
          <View style={Style.Array([U.pyXl, Ui.alignCenter])}>
            <U.Loader size=#xl />
          </View>
        </U.Content>
      : <U.Content keyboardShouldPersistTaps=#handled keyboardDismissMode=#"on-drag">
          <SearchLinkCard
            label={l(
              Lingui.msg({
                message: Lingui.macroTemplate`Search for “${Lingui.Text(searchText)}”`,
              }),
            )}
            onPress={U.nativeAction(onSubmit)}
            to={AppEnv.isNative ? None : Some("/search?q=" ++ encodeURIComponent(searchText))}
            style=U.borderB
          />
          {topics->Array.length > 0
            ? <View
                style={Style.Array([
                  Ui.gapSm,
                  Ui.pxMd,
                  U.ptMd,
                  U.pbLg,
                  U.borderB,
                  Style.Object(t.atoms.border_contrast_low),
                ])}
              >
                <View style={Style.Array([Ui.flexRow, U.flexWrap, Ui.gapSm])}>
                  {topics
                  ->Array.map(topic =>
                    <AutocompleteItemTopic.Suggestion key={topic.TopicAutocomplete.key} topic>
                      {(label, content) =>
                        <U.TopicLink
                          to={U.makeTopicLink(topic.value)}
                          label
                          onPress=onResultPress
                          style={Style.Array([
                            Ui.maxWFull,
                            Ui.gapXs,
                            Ui.pxMd,
                            Ui.pySm,
                            Ui.roundedFull,
                            Ui.border,
                            Style.Object(t.atoms.border_contrast_low),
                            Style.Object(t.atoms.bg_contrast_25),
                          ])}
                          hoverStyle={Style.Object(t.atoms->U.bgContrast50)}
                        >
                          {content}
                        </U.TopicLink>}
                    </AutocompleteItemTopic.Suggestion>
                  )
                  ->React.array}
                </View>
              </View>
            : React.null}
          {items
          ->Array.mapWithIndex((item, index) =>
            switch (item, moderationOpts) {
            | (Item.Profile({key, profile}), Some(moderationOpts)) =>
              <Card
                key
                profile
                moderationOpts
                onPress={Some(
                  () => {
                    ax->PostUi.metric(
                      "search:autocomplete:press",
                      dict{
                        "profileDid": V.toUnknown(Profile.did(profile)),
                        "position": V.toUnknown(index),
                      },
                    )
                    onProfileClick(profile)
                    onResultPress()
                  },
                )}
              />
            | _ => React.null
            }
          )
          ->React.array}
          <View style={Style.Object(dict{"height": V.toUnknown(200)})} />
        </U.Content>}
  </>
})

let \"AutocompleteResults" = React.memo(\"AutocompleteResults")
