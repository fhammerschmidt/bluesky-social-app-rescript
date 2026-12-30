module U = LanguagePickerUi
module Ui = RescriptUi
module V = JsValue
module Style = NativeStyle
module View = U.View

type innerProps = {
  titleText?: React.element,
  subtitleText?: React.element,
  currentLanguages?: array<string>,
  onSelectLanguages?: array<string> => unit,
  maxLanguages?: float,
}

type props = {
  control: BadgeUi.dialogControl,
  titleText?: React.element,
  subtitleText?: React.element,
  currentLanguages?: array<string>,
  onSelectLanguages: array<string> => unit,
  maxLanguages?: float,
}

type displayed = {
  all: array<U.language>,
  checkedRecent: array<U.language>,
  uncheckedRecent: array<U.language>,
}

module DialogError = {
  @react.component
  let make = (~details=?) => {
    let l = Lingui.useLingui().translate
    let control = U.useDialogContext()
    <U.ScrollableInner style=Ui.gapMd label={l(Lingui.msg({message: "An error has occurred"}))}>
      {React.jsx(U.close, dict{})}
      <LegacyErrorScreen
        title={l(Lingui.msg({message: "Oh no!"}))}
        message={l(
          Lingui.msg({
            message: "There was an unexpected issue in the application. Please let us know if this happened to you!",
          }),
        )}
        ?details
      />
      <U.Button
        label={l(Lingui.msg({message: "Close dialog"}))}
        onPress={() => control->BadgeUi.close}
        color=#primary
        size=#large
      >
        <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</U.ButtonText>
      </U.Button>
    </U.ScrollableInner>
  }
}

let \"DialogInner" = (
  {?titleText, ?subtitleText, ?currentLanguages, ?onSelectLanguages, ?maxLanguages}: innerProps,
) => {
  let control = U.useDialogContext()
  let (headerHeight, setHeaderHeight) = U.useFloatState(0.)
  let (footerHeight, setFooterHeight) = U.useFloatState(0.)
  let allowedLanguages = React.useMemo0(() => {
    let unique = dict{}
    Languages.languages->Array.forEach(lang => {
      if V.isTruthy(lang.code2) {
        unique->Dict.set(lang.code2, lang)
      }
    })
    unique->U.objectValues
  })
  let langPrefs = U.useLanguagePrefs()
  let (checkedLanguagesCode2, setCheckedLanguagesCode2) = U.useArrayState(
    switch currentLanguages {
    | Some(languages) if V.isTruthy(languages) => languages
    | _ => [langPrefs.primaryLanguage]
    },
  )
  let (search, setSearch) = U.useStringState("")
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let handleClose = () =>
    control->BadgeUi.closeThen(() =>
      onSelectLanguages->Option.forEach(f => {
        if V.isTruthy(f) {
          f(checkedLanguagesCode2)
        }
      })
    )
  let displayedLanguages = React.useMemo5(() => {
    let mapCode2List = code2List =>
      code2List->Array.filterMap(code2 => Languages.mapCode2->Dict.get(code2))
    let recentLanguagesCode2 =
      [...checkedLanguagesCode2, ...langPrefs.postLanguageHistory]
      ->Set.fromArray
      ->Set.toArray
      ->Array.slice(~start=0, ~end=5)
    let recentLanguages = mapCode2List(recentLanguagesCode2)
    let searchLower = search->String.toLowerCase
    let matchesSearch = (lang: U.language) =>
      LocaleHelpers.languageName(lang, langPrefs.appLanguage)
      ->String.toLowerCase
      ->String.includes(searchLower) || lang.name->String.toLowerCase->String.includes(searchLower)
    let isChecked = (lang: U.language) => checkedLanguagesCode2->Array.includes(lang.code2)
    let isInRecents = (lang: U.language) => recentLanguagesCode2->Array.includes(lang.code2)
    let checkedRecent = recentLanguages->Array.filter(isChecked)
    if search != "" {
      let uncheckedRecent =
        recentLanguages->Array.filter(lang => !isChecked(lang))->Array.filter(matchesSearch)
      let unchecked = allowedLanguages->Array.filter(lang => !isChecked(lang))
      let all = unchecked->Array.filter(matchesSearch)->Array.filter(lang => !isInRecents(lang))
      {all, checkedRecent, uncheckedRecent}
    } else {
      let uncheckedRecent = recentLanguages->Array.filter(lang => !isChecked(lang))
      let all =
        allowedLanguages
        ->Array.filter(lang => !(recentLanguagesCode2->Array.includes(lang.code2)))
        ->Array.filter(lang => !isInRecents(lang))
      {all, checkedRecent, uncheckedRecent}
    }
  }, (
    allowedLanguages,
    search,
    langPrefs.postLanguageHistory,
    checkedLanguagesCode2,
    langPrefs.appLanguage,
  ))
  let listHeader =
    <View
      style={Style.Array([
        Ui.pbXs,
        Style.Object(t.atoms.bg),
        AppEnv.isNative ? U.pt2xl : Style.False,
      ])}
      onLayout={evt => setHeaderHeight(evt.nativeEvent["layout"].height)}
    >
      <View style={Style.Array([Ui.flexRow, Ui.wFull, U.justifyBetween])}>
        <View>
          <U.Text
            nativeID="dialog-title"
            style={Style.Array([
              Style.Object(t.atoms.text),
              U.textLeft,
              Ui.fontSemiBold,
              U.textXl,
              U.mbSm,
            ])}
          >
            {switch titleText {
            | Some(title) if title !== React.null => title
            | _ => Lingui.trans(Lingui.msg({message: "Choose languages"}))
            }}
          </U.Text>
          {switch subtitleText {
          | Some(subtitle) if V.isTruthy(subtitle) =>
            <U.Text
              nativeID="dialog-description"
              style={Style.Array([
                Style.Object(t.atoms.text_contrast_medium),
                U.textLeft,
                Ui.textMd,
                U.mbLg,
              ])}
            >
              {subtitle}
            </U.Text>
          | _ => React.null
          }}
        </View>
        {U.isWeb
          ? <U.Button
              variant=#ghost
              size=#small
              color=#secondary
              shape=#round
              label={l(Lingui.msg({message: "Close dialog"}))}
              onPress=handleClose
            >
              <U.ButtonIcon icon=SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded" />
            </U.Button>
          : React.null}
      </View>
      <View style={Style.Array([Ui.wFull, Ui.flexRow, U.alignStretch, Ui.gapXs, U.pb0])}>
        <U.SearchInput
          value=search
          onChangeText=setSearch
          placeholder={l(Lingui.msg({message: "Search languages"}))}
          label={l(Lingui.msg({message: "Search languages"}))}
          maxLength=50.
          onClearText={() => setSearch("")}
        />
      </View>
    </View>
  let isCheckedRecentEmpty =
    displayedLanguages.checkedRecent->Array.length > 0 ||
      displayedLanguages.uncheckedRecent->Array.length > 0
  let isDisplayedLanguagesEmpty = displayedLanguages.all->Array.length == 0
  let flatListData = [
    ...isCheckedRecentEmpty ? [U.Header({label: l(Lingui.msg({message: "Recently used"}))})] : [],
    ...displayedLanguages.checkedRecent->Array.map(lang => U.Item({lang: lang})),
    ...displayedLanguages.uncheckedRecent->Array.map(lang => U.Item({lang: lang})),
    ...isDisplayedLanguagesEmpty
      ? []
      : [U.Header({label: l(Lingui.msg({message: "All languages"}))})],
    ...displayedLanguages.all->Array.map(lang => U.Item({lang: lang})),
  ]
  let numItems = flatListData->Array.length
  <U.ToggleGroup
    values=checkedLanguagesCode2
    onChange=setCheckedLanguagesCode2
    kind=#checkbox
    maxSelections=maxLanguages
    label={l(Lingui.msg({message: "Select languages"}))}
    style={Ui.web(Style.Array([U.contents]))}
  >
    <U.FlatList
      data=flatListData
      listHeader
      stickyHeaderIndices={[0]}
      contentContainerStyle={Style.Array([
        U.gap0,
        AppEnv.isNative
          ? Style.Object(dict{"paddingBottom": V.toUnknown(footerHeight +. U.xlSpace)})
          : Style.False,
      ])}
      style={Style.Array([
        AppEnv.isNative ? U.pxLg : Style.False,
        U.isWeb ? Style.Object(dict{"paddingBottom": V.toUnknown(120.)}) : Style.False,
      ])}
      scrollIndicatorInsets={{top: headerHeight, bottom: footerHeight}}
      renderItem={({item, index}) =>
        switch item {
        | U.Header({label}) =>
          <U.Text
            key={Int.toString(index)}
            style={Style.Array([
              U.px0,
              U.pyMd,
              Ui.fontSemiBold,
              Ui.textXs,
              Style.Object(t.atoms->U.textContrastLow),
              U.pt3xl,
            ])}
          >
            {React.string(label)}
          </U.Text>
        | Item({lang}) =>
          let name = LocaleHelpers.languageName(lang, langPrefs.appLanguage)
          let isLastItem = index == numItems - 1
          <U.ToggleItem
            key=lang.code2
            name=lang.code2
            label=name
            style={Style.Array([
              Style.Object(t.atoms.border_contrast_low),
              !isLastItem ? U.borderB : Style.False,
              U.rounded0,
              U.px0,
              U.pyMd,
            ])}
          >
            <U.ToggleLabel style={Style.Array([Ui.flex1])}>{React.string(name)}</U.ToggleLabel>
            {React.jsx(U.checkbox, dict{})}
          </U.ToggleItem>
        }}
      footer={<U.FlatListFooter onLayout={evt => setFooterHeight(evt.nativeEvent["layout"].height)}>
        <U.Button
          label={l(Lingui.msg({message: "Close dialog"}))}
          onPress=handleClose
          color=#primary
          size=#large
        >
          <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Done"}))}</U.ButtonText>
        </U.Button>
      </U.FlatListFooter>}
    />
  </U.ToggleGroup>
}

let \"DialogInner" = React.component(\"DialogInner")

module Inner = {
  let make = \"DialogInner"
}

let \"LanguageSelectDialog" = (
  {control, ?titleText, ?subtitleText, ?currentLanguages, onSelectLanguages, ?maxLanguages}: props,
) => {
  let renderErrorBoundary = React.useCallback0(error =>
    <DialogError details={U.stringify(error)} />
  )
  <U.DialogOuter control nativeOptions={{"fullHeight": true}}>
    {React.jsx(U.handle, dict{})}
    <U.ErrorBoundary renderError=renderErrorBoundary>
      <Inner
        titleText=?titleText
        subtitleText=?subtitleText
        currentLanguages=?currentLanguages
        onSelectLanguages
        maxLanguages=?maxLanguages
      />
    </U.ErrorBoundary>
  </U.DialogOuter>
}

let \"LanguageSelectDialog" = React.component(\"LanguageSelectDialog")
let make = \"LanguageSelectDialog"
