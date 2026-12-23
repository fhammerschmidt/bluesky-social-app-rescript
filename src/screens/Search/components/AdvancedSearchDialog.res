module U = AdvancedSearchDialogUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module State = Bindings.ReactState
module Utils = AdvancedSearchUtils
module D = BadgeUi

module DateField = {
  let make = ClearableDateField.\"ClearableDateField"
}

module Input = {
  let make = ClearableInput.\"ClearableInput"
}

module Language = {
  let make = SearchLanguageDropdown.\"SearchLanguageDropdown"
}

module Media = {
  let make = MediaDropdown.\"MediaDropdown"
}

module Replies = {
  let make = RepliesDropdown.\"RepliesDropdown"
}

module From = {
  let make = FromDropdown.\"FromDropdown"
}

module Filter = {
  let make = FilterBlock.\"FilterBlock"
}

let maxFilters = 20
let defaultDate = ClearableDateField.\"DEFAULT_DATE"

type props = {
  disabled: bool,
  q: string,
  filters: SearchParams.filters,
  onSubmit: (string, SearchParams.filters) => unit,
}

@get external fieldPatch: dict<string> => option<Utils.filterField> = "field"
@get external modePatch: dict<string> => option<Utils.filterMode> = "mode"

let applyPatch = (filter: Utils.filter, patch) => {
  ...filter,
  field: patch->fieldPatch->Option.getOr(filter.field),
  mode: patch->modePatch->Option.getOr(filter.mode),
  value: patch->Dict.get("value")->Option.getOr(filter.value),
}

// Retain the original named ICU placeholder in the translation catalogue.
let limitMessage = \"MAX_FILTERS" =>
  Lingui.trans(
    Lingui.msg({
      message: Lingui.macroTemplate`You’ve reached the maximum of ${Lingui.Text(
        Lingui.pluralText(\"MAX_FILTERS", {one: "# filter", other: "# filters"}),
      )}. Add more values to an existing filter instead of creating new ones.`,
    }),
  )

module DialogInner = {
  @react.component
  let make = (~control, ~q, ~filters as filterParams, ~onSubmit) => {
    let ax = PostUi.useAnalytics()
    let t = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let {gtTablet} = JoinRequestUi.useBreakpoints()
    let twoColumn = U.isWeb && gtTablet

    let parsed = React.useMemo2(() => Utils.parseAdvancedSearch(q, filterParams), (q, filterParams))
    let (query, setQuery) = State.useStringState(parsed.query)
    let (exactPhrase, setExactPhrase) = State.useStringState(parsed.exactPhrase)
    let (negatedWords, setNegatedWords) = State.useStringState(parsed.negatedWords)
    let (language, setLanguage) = State.useStringState(parsed.language)
    let (media, setMedia) = State.useVariantState(parsed.media)
    let (replies, setReplies) = State.useVariantState(parsed.replies)
    let (following, setFollowing) = State.useVariantState(parsed.following)
    // Keep a valid date even when the accompanying active flag is false.
    let (dateSince, setDateSince) = State.useStringState(
      parsed.since !== "" ? parsed.since : defaultDate,
    )
    let (dateSinceActive, setDateSinceActive) = State.useBoolState(parsed.since !== "")
    let (dateUntil, setDateUntil) = State.useStringState(
      parsed.until !== "" ? parsed.until : defaultDate,
    )
    let (dateUntilActive, setDateUntilActive) = State.useBoolState(parsed.until !== "")
    let (filters, setFilters) = React.useState(() => parsed.filters)
    let scrollRef = React.useRef(Null.null)
    let filtersSectionRef = React.useRef(Null.null)

    let addFilter = () =>
      if filters->Array.length < maxFilters {
        setFilters(prev => prev->Array.concat([Utils.makeFilter(#authors, None, None)]))
        ax->PostUi.metric(
          "search:addFilter:press",
          dict{"filterCount": JsValue.toUnknown(filters->Array.length + 1)},
        )
        // Wait for the new row to render before scrolling the bottom into view.
        View.requestAnimationFrame(() =>
          if U.isWeb {
            switch filtersSectionRef.current {
            | Null.Value(node) =>
              switch node->View.scrollIntoViewMethod {
              | Some(method) =>
                method->View.callScrollIntoView(node, {behavior: #smooth, block: #end})
              | None => ()
              }
            | Null => ()
            }
          } else {
            switch scrollRef.current {
            | Null.Value(scrollView) => scrollView->View.scrollToEnd({animated: true})
            | Null => ()
            }
          }
        )->ignore
      }

    let updateFilter = (id, patch) =>
      setFilters(prev =>
        prev->Array.map(filter => filter.Utils.id === id ? applyPatch(filter, patch) : filter)
      )
    let removeFilter = id =>
      setFilters(prev => prev->Array.filter(filter => filter.Utils.id !== id))
    let handlePressSearch = () => {
      let {q: nextQ, filters: nextFilters} = Utils.serializeAdvancedSearch({
        query,
        exactPhrase,
        negatedWords,
        language,
        replies,
        media,
        following,
        dateSince,
        dateSinceActive,
        dateUntil,
        dateUntilActive,
        filters,
      })
      // Submit after the close callback, including on native.
      control->D.closeThen(() => onSubmit(nextQ, nextFilters))
    }
    let cancelButton = () =>
      <U.Button
        label={l(Lingui.msg({message: "Cancel"}))}
        onPress={() => control->D.close}
        size=#small
        color=#secondary
        variant=#ghost
        style={Style.Array([Ui.roundedFull])}
      >
        <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Cancel"}))}</U.ButtonText>
      </U.Button>
    let searchButton = () =>
      <U.Button
        label={l(Lingui.msg({message: "Search"}))}
        onPress=handlePressSearch
        size=#small
        color=#primary
        style={Style.Array([Ui.roundedFull])}
      >
        <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Search"}))}</U.ButtonText>
      </U.Button>

    let column = twoColumn ? Ui.flexRow : Ui.flexCol
    let fieldLabelStyle = Style.Array([
      Ui.textSm,
      Ui.fontMedium,
      Style.Object(t.atoms.text_contrast_medium),
      LanguagePickerUi.mbSm,
    ])

    <U.ScrollableInner
      ref=scrollRef
      label={l(Lingui.msg({message: "Dialog: Set search filters"}))}
      contentContainerStyle={Style.Array([LanguagePickerUi.px0, U.pt0])}
      header={<U.Header renderLeft=cancelButton renderRight=searchButton>
        <U.HeaderText>
          {Lingui.trans(Lingui.msg({message: "Filters", context: "search"}))}
        </U.HeaderText>
      </U.Header>}
    >
      <View style={Style.Array([U.mtXl, U.pxXl, U.gapXl])}>
        <View style={Style.Array([Ui.flex1])}>
          <U.LabelText>{Lingui.trans(Lingui.msg({message: "All of these words"}))}</U.LabelText>
          <Input
            label={l(Lingui.msg({message: "Search query"}))}
            value=query
            placeholder={Some(
              l(
                Lingui.msg({
                  message: "cats dogs",
                  comment: "Advanced search: Example of an “all of these words” search. Paired with “cows pigs”.",
                }),
              ),
            )}
            onChangeText=setQuery
            onSubmitEditing={Some(handlePressSearch)}
          />
        </View>

        <View style={Style.Array([column, U.gapXl])}>
          <View style={Style.Array([Ui.flex1])}>
            <U.LabelText>{Lingui.trans(Lingui.msg({message: "None of these words"}))}</U.LabelText>
            <Input
              label={l(Lingui.msg({message: "None of these words"}))}
              value=negatedWords
              placeholder={Some(
                l(
                  Lingui.msg({
                    message: "cows pigs",
                    comment: "Advanced search: Example of a “none of these words” search. Paired with “cats dogs”.",
                  }),
                ),
              )}
              onChangeText=setNegatedWords
              onSubmitEditing={Some(handlePressSearch)}
            />
          </View>
          <View style={Style.Array([Ui.flex1])}>
            <U.LabelText>{Lingui.trans(Lingui.msg({message: "This exact phrase"}))}</U.LabelText>
            <Input
              label={l(Lingui.msg({message: "This exact phrase"}))}
              value=exactPhrase
              placeholder={Some(
                l(
                  Lingui.msg({
                    message: "what’s up",
                    comment: "Advanced search: Example of an “exact phrase” search",
                  }),
                ),
              )}
              onChangeText=setExactPhrase
              onSubmitEditing={Some(handlePressSearch)}
            />
          </View>
        </View>

        <View>
          <View style={Style.Array([Ui.flexRow, Ui.gapLg])}>
            <View style={Style.Array([Ui.flex1])}>
              <U.LabelText>{Lingui.trans(Lingui.msg({message: "Since"}))}</U.LabelText>
              <DateField
                label={l(Lingui.msg({message: "Since"}))}
                value=dateSince
                active=dateSinceActive
                accessibilityHint={Some(
                  l(
                    Lingui.msg({
                      message: "Include posts made since this date",
                      comment: "Advanced search filter",
                    }),
                  ),
                )}
                maximumDate={Some(dateUntilActive ? dateUntil : defaultDate)}
                minimumDate=None
                onConfirm={value => {
                  setDateSince(value)
                  setDateSinceActive(true)
                }}
                onClear={() => {
                  setDateSinceActive(false)
                  setDateSince(defaultDate)
                }}
              />
            </View>
            <View style={Style.Array([Ui.flex1])}>
              <U.LabelText>{Lingui.trans(Lingui.msg({message: "Until"}))}</U.LabelText>
              <DateField
                label={l(Lingui.msg({message: "Until"}))}
                value=dateUntil
                active=dateUntilActive
                accessibilityHint={Some(
                  l(
                    Lingui.msg({
                      message: "Include posts made until this date",
                      comment: "Advanced search filter",
                    }),
                  ),
                )}
                maximumDate=None
                minimumDate={dateSinceActive ? Some(dateSince) : None}
                onConfirm={value => {
                  setDateUntil(value)
                  setDateUntilActive(true)
                }}
                onClear={() => {
                  setDateUntilActive(false)
                  setDateUntil(defaultDate)
                }}
              />
            </View>
          </View>
        </View>

        <View style={Style.Array([column, Ui.gapLg])}>
          <View style={Style.Array([Ui.flex1])}>
            <U.Text style=fieldLabelStyle>{Lingui.trans(Lingui.msg({message: "Language"}))}</U.Text>
            <View style={Style.Array([Ui.flexRow])}>
              <Language showIcon={Some(false)} value=language onChange=setLanguage />
            </View>
          </View>
          <View style={Style.Array([Ui.flex1])}>
            <U.Text style=fieldLabelStyle>{Lingui.trans(Lingui.msg({message: "Media"}))}</U.Text>
            <View style={Style.Array([Ui.flexRow])}>
              <Media value=media onChange=setMedia />
            </View>
          </View>
        </View>

        <View style={Style.Array([column, Ui.gapLg])}>
          <View style={Style.Array([Ui.flex1])}>
            <U.Text style=fieldLabelStyle>
              {Lingui.trans(
                Lingui.msg({
                  message: "Post type",
                  comment: "Include search results with or without replies",
                }),
              )}
            </U.Text>
            <View style={Style.Array([Ui.flexRow])}>
              <Replies value=replies onChange=setReplies />
            </View>
          </View>
          <View style={Style.Array([Ui.flex1])}>
            <U.Text style=fieldLabelStyle>
              {Lingui.trans(
                Lingui.msg({
                  message: "Author",
                  comment: "Filter search results by a specific post author",
                }),
              )}
            </U.Text>
            <View style={Style.Array([Ui.flexRow])}>
              <From value=following onChange=setFollowing />
            </View>
          </View>
        </View>

        <View.RefView ref=filtersSectionRef style={Style.Array([Ui.gapMd])}>
          {filters
          ->Array.map(filter =>
            <Filter
              key={filter.Utils.id}
              filter
              onChange={patch => updateFilter(filter.id, patch)}
              onSubmitEditing={Some(handlePressSearch)}
              onRemove={() => removeFilter(filter.id)}
            />
          )
          ->React.array}
          {filters->Array.length >= maxFilters
            ? <U.Admonition kind=#info>{limitMessage(maxFilters->Float.fromInt)}</U.Admonition>
            : React.null}
          <U.Button
            label={l(Lingui.msg({message: "Add another search filter"}))}
            size=#small
            color=#secondary
            disabled={filters->Array.length >= maxFilters}
            style={Style.Array([U.mtSm])}
            onPress=addFilter
          >
            <U.ButtonIcon icon={SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"} />
            <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Add filter"}))}</U.ButtonText>
          </U.Button>
        </View.RefView>
      </View>
    </U.ScrollableInner>
  }
}

let \"AdvancedSearchDialog" = React.component((props: props) => {
  let {q, filters, disabled, onSubmit} = props
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let control = D.useDialogControl()
  let filtersActive = SearchParams.hasActiveFilters(filters)
  let stateKey = React.useMemo2(
    () =>
      Bindings.JsObject.stringify(
        JsValue.toUnknown(
          [q]->Array.concat(
            SearchParams.\"FILTER_PARAM_KEYS"->Array.map(
              key => filters->SearchParams.readFilter(key)->Nullable.toOption->Option.getOr(""),
            ),
          ),
        ),
      ),
    (q, filters),
  )
  <>
    <View style={Style.Array([Ui.relative])}>
      <U.Button
        disabled
        label={l(Lingui.msg({message: "Open advanced search options"}))}
        size=#small
        color={filtersActive ? #primary_subtle : #secondary}
        style={Ui.native(Style.Array([Ui.pySm, Ui.pxSm]))}
        onPress={() => {
          ax->PostUi.metric(
            "search:advanced:press",
            dict{"filterCount": JsValue.toUnknown(SearchParams.countActiveFilters(filters))},
          )
          control->D.openDialog
        }}
      >
        <U.ButtonIcon
          icon={SvgIconSettingsSlider.\"SettingsSliderVertical_Stroke2_Corner0_Rounded"}
        />
        <U.ButtonText>
          {Lingui.trans(Lingui.msg({message: "Filters", context: "search"}))}
        </U.ButtonText>
      </U.Button>
    </View>
    <U.Outer control nativeOptions={{preventExpansion: true}}>
      {React.jsx(U.Handle.make, dict{})}
      <DialogInner key=stateKey control q filters onSubmit />
    </U.Outer>
  </>
})
