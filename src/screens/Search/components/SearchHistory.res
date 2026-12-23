module U = SearchHistoryUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Content = SearchResultsUi.Content
module ButtonText = LanguagePickerUi.ButtonText
module ButtonIcon = LanguagePickerUi.ButtonIcon
module Scroll = Bindings.NativeControls.ScrollView
module Prompt = U.Prompt

type props = {
  searchHistory: array<string>,
  selectedProfiles: array<Profile.view>,
  onItemClick: string => unit,
  onProfileClick: Profile.view => unit,
  onRemoveItemClick: string => unit,
  onRemoveProfileClick: Profile.view => unit,
  onClearAll: unit => unit,
}

module SearchHistoryItem = {
  @react.component
  let make = (~q, ~filterCount, ~onPress, ~onRemove) => {
    let t = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    <View style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
      <U.RenderButton
        label={l(Lingui.msgTag`Search for ${Lingui.Text(q)}`)}
        onPress
        style={Style.Array([Ui.flex1])}
      >
        {state =>
          <View
            style={Style.Array([
              Ui.flex1,
              Ui.flexRow,
              Ui.alignCenter,
              Ui.gapSm,
              TopicPickerUi.pxLg,
              TopicPickerUi.pyMd,
              U.pr5xl,
              state.hovered || state.focused || state.pressed
                ? Style.Object(t.atoms.bg_contrast_25)
                : Style.False,
            ])}
          >
            <Ui.Text
              emoji=true
              style={Style.Array([Ui.textMd, Ui.leadingSnug, Ui.flexShrink])}
              numberOfLines=1.
            >
              {React.string(q)}
            </Ui.Text>
            {filterCount > 0
              ? <View
                  style={Style.Array([
                    Ui.flexShrink0,
                    AdvancedSearchAutocompleteUi.roundedSm,
                    Ui.pxSm,
                    U.py2xs,
                    Style.Object(t.atoms.bg_contrast_25),
                  ])}
                >
                  <Ui.Text
                    style={Style.Array([
                      Ui.textXs,
                      Ui.fontMedium,
                      Style.Object(t.atoms.text_contrast_medium),
                    ])}
                  >
                    {Lingui.trans(
                      Lingui.msg({
                        message: Lingui.pluralText(
                          filterCount->Float.fromInt,
                          {one: "+# filter", other: "+# filters"},
                        ),
                      }),
                    )}
                  </Ui.Text>
                </View>
              : React.null}
          </View>}
      </U.RenderButton>
      <U.RemoveButton
        label={l(Lingui.msgTag`Remove ${Lingui.Text(q)}`)}
        onPress=onRemove
        size=#small
        variant=#ghost
        color=#secondary
        shape=#round
        style={Style.Array([
          Ui.absolute,
          Style.Object(dict{"right": V.toUnknown(16)}),
          U.bgTransparent,
        ])}
      >
        <ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
      </U.RemoveButton>
    </View>
  }
}

module RecentProfileItem = {
  @react.component
  let make = (~profile, ~moderationOpts, ~onPress, ~onRemove) => {
    let {translate: l} = Lingui.useLingui()
    let width = 80.
    let moderation = Profile.moderate(profile, moderationOpts)
    let name = DisplayNames.sanitizeDisplayName(
      switch Profile.displayName(profile) {
      | Some(name) if name !== "" => name
      | _ => Handles.sanitizeHandle(Profile.handle(profile), None, None)
      },
      Nullable.make(moderation->Profile.ui("displayName")),
    )
    <View style={Style.Array([Ui.relative])}>
      <U.ProfileLink
        to={ConvoHeaderUi.makeProfileLink(profile)}
        label={Profile.handle(profile)}
        onPress
        style={Style.Array([
          Ui.flexCol,
          Ui.alignCenter,
          Ui.gapXs,
          Style.Object(dict{"width": V.toUnknown(width)}),
        ])}
      >
        <U.Avatar
          avatar={Profile.avatar(profile)}
          kind={switch Profile.associated(profile) {
          | Some({labeler: Nullable.Value(true)}) => #labeler
          | _ => #user
          }}
          size={width -. 8.}
          moderation={moderation->Profile.ui("avatar")}
        />
        <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.justifyCenter, Ui.wFull])}>
          <Ui.Text emoji=true style={Style.Array([Ui.textXs, Ui.leadingSnug])} numberOfLines=1.>
            {React.string(name)}
          </Ui.Text>
          <ProfileBadges profile size=#xs style={Style.Array([Ui.plXs])} />
        </View>
      </U.ProfileLink>
      <U.RemoveButton
        label={l(Lingui.msg({message: "Remove profile"}))}
        hitSlop={U.createHitslop(6.)}
        size=#tiny
        variant=#outline
        color=#secondary
        shape=#round
        onPress=onRemove
        style={Style.Array([
          Ui.absolute,
          Style.Object(
            dict{
              "top": V.toUnknown(0),
              "right": V.toUnknown(0),
              "height": V.toUnknown(18),
              "width": V.toUnknown(18),
            },
          ),
        ])}
      >
        <ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
      </U.RemoveButton>
    </View>
  }
}

let \"SearchHistory" = React.component((props: props) => {
  let {
    searchHistory,
    selectedProfiles,
    onItemClick,
    onProfileClick,
    onRemoveItemClick,
    onRemoveProfileClick,
    onClearAll,
  } = props
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let moderationOpts = AdvancedSearchAutocompleteUi.useModerationOpts()
  let clearAllPromptControl = DraftUi.usePromptControl()
  let totalCount = searchHistory->Array.length + selectedProfiles->Array.length
  <Content keyboardDismissMode=#interactive keyboardShouldPersistTaps=#handled>
    <View style={Style.Array([Ui.wFull, Ui.gapMd])}>
      {totalCount > 0
        ? <View
            style={Style.Array([
              Ui.flexRow,
              Ui.alignCenter,
              LanguagePickerUi.justifyBetween,
              Ui.gapMd,
              TopicPickerUi.pxLg,
              DraftUi.ptSm,
            ])}
          >
            <Ui.Text style={Style.Array([Ui.flex1, Ui.textMd, Ui.fontSemiBold])}>
              {Lingui.trans(Lingui.msg({message: "Recent searches"}))}
            </Ui.Text>
            {totalCount > 1
              ? <U.ClearAllButton
                  label={l(Lingui.msg({message: "Clear all recent searches"}))}
                  onPress={() => clearAllPromptControl->BadgeUi.openDialog}
                  size=#tiny
                  color=#secondary
                  style={Style.Array([Ui.flexShrink0])}
                  testID="searchHistoryClearAllBtn"
                >
                  <ButtonText>
                    {Lingui.trans(Lingui.msg({message: "Clear all", context: "action"}))}
                  </ButtonText>
                </U.ClearAllButton>
              : React.null}
          </View>
        : React.null}
      {selectedProfiles->Array.length > 0
        ? <View>
            <U.BlockDrawerGesture>
              <Scroll
                horizontal=true
                keyboardShouldPersistTaps=#handled
                showsHorizontalScrollIndicator=false
                contentContainerStyle={Style.Array([
                  TopicPickerUi.pxLg,
                  Ui.flexRow,
                  U.flexNowrap,
                  AdvancedSearchDialogUi.gapXl,
                ])}
              >
                {switch moderationOpts {
                | Some(moderationOpts) =>
                  selectedProfiles
                  ->Array.mapWithIndex((profile, index) =>
                    <RecentProfileItem
                      key={Profile.did(profile)}
                      profile
                      moderationOpts
                      onPress={() => {
                        ax->PostUi.metric(
                          "search:recent:press",
                          dict{
                            "profileDid": V.toUnknown(Profile.did(profile)),
                            "position": V.toUnknown(index),
                          },
                        )
                        onProfileClick(profile)
                      }}
                      onRemove={() => onRemoveProfileClick(profile)}
                    />
                  )
                  ->React.array
                | None => React.null
                }}
              </Scroll>
            </U.BlockDrawerGesture>
          </View>
        : React.null}
      {searchHistory->Array.length > 0
        ? <View style={Style.Array([DraftUi.ptSm])}>
            {searchHistory
            ->Array.slice(~start=0, ~end=5)
            ->Array.mapWithIndex((historyItem, index) => {
              let {q, filters} = SearchParams.parseHistoryEntry(historyItem)
              let filterCount = SearchParams.countActiveFilters(filters)
              <SearchHistoryItem
                key={Int.toString(index)}
                q
                filterCount
                onPress={() => {
                  ax->PostUi.metric(
                    "search:query",
                    dict{"source": V.toUnknown("history"), "filterCount": V.toUnknown(filterCount)},
                  )
                  onItemClick(historyItem)
                }}
                onRemove={() => onRemoveItemClick(historyItem)}
              />
            })
            ->React.array}
          </View>
        : React.null}
    </View>
    <Prompt
      control=clearAllPromptControl
      title={l(Lingui.msg({message: "Clear all recent searches?"}))}
      description={l(
        Lingui.msg({
          message: "This can’t be undone, and all of your recent searches will be removed.",
        }),
      )}
      onConfirm=onClearAll
      confirmButtonCta={l(Lingui.msg({message: "Clear", context: "action"}))}
      cancelButtonCta={l(Lingui.msg({message: "Cancel"}))}
      confirmButtonColor=#negative
    />
  </Content>
})
