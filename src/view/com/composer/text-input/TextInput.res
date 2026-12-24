module U = ComposerTextInputUi
module RichText = Bindings.RichText
module Style = Bindings.NativeStyle
module Input = Bindings.NativeTextInput
module V = Bindings.JsValue
module View = Bindings.NativeView
module Wrapper = Bindings.ExpoPasteInput.TextInputWrapper
module StyledText = Bindings.NativeControls.StyledText
module Lingui = Bindings.Lingui
module Link = ComposerTextInputUtil
let a = U.atoms
let styles = U.styles
let unknown = V.toUnknown

let \"TextInput" = (allProps: U.props) => {
  let {
    ref: inputApi,
    ?header,
    richtext,
    ?placeholder,
    hasRightPadding,
    setRichText,
    onPhotoPasted,
    onNewLink,
    onError,
  } = allProps
  let props = Bindings.JsObject.omitOwnEnumerable(
    allProps,
    [
      "ref",
      "header",
      "richtext",
      "placeholder",
      "hasRightPadding",
      "setRichText",
      "onPhotoPasted",
      "onNewLink",
      "onError",
    ],
  )
  let {Lingui.translate: l} = Lingui.useLingui()
  let {U.theme: t, fonts} = U.useAlf()
  let textInput = React.useRef(Nullable.null)
  let textInputSelection = React.useRef(Nullable.make({Input.start: 0, end: 0}))
  let theme = U.useTheme()
  let (autocompletePrefix, setAutocompletePrefix) = U.useValueState("")
  let prevLength = React.useRef(richtext->RichText.textLength)
  ComposerAutocompleteUi.useImperativeHandle(inputApi, () => {
    U.focus: () =>
      switch textInput.current {
      | Nullable.Value(input) => input->Input.focus
      | _ => ()
      },
    blur: () =>
      switch textInput.current {
      | Nullable.Value(input) => input->Input.blur
      | _ => ()
      },
    getCursorPosition: () => None,
    maybeClosePopup: () => false,
  })

  let pastSuggestedUris = React.useRef(Set.make())
  let prevDetectedUris = React.useRef(Map.make())
  let cursorPosition = () =>
    switch textInputSelection.current {
    | Nullable.Value(selection) => selection.start
    | _ => 0
    }

  let onChangeText = React.useCallback4(async newText => {
    let mayBePaste = Int.toFloat(newText->String.length) > Int.toFloat(prevLength.current) +. 1.
    let newRt = RichText.makeText({text: newText})
    newRt->RichText.detectFacetsWithoutResolution
    setRichText(newRt)
    // onChangeText may precede the selection event after deletion.
    switch MentionManip.getMentionAt(newText, min(cursorPosition(), newText->String.length)) {
    | Some(prefix) => setAutocompletePrefix(prefix.value)
    | None if autocompletePrefix != "" => setAutocompletePrefix("")
    | None => ()
    }
    let nextDetectedUris = Map.make()
    switch newRt->RichText.facets {
    | Some(facets) =>
      let i = ref(0)
      while i.contents < facets->Array.length {
        let facet = facets->Array.getUnsafe(i.contents)
        i.contents = i.contents + 1
        let j = ref(0)
        while j.contents < facet.features->Array.length {
          let feature = facet.features->Array.getUnsafe(j.contents)
          j.contents = j.contents + 1
          switch feature->U.facetUri {
          | Some(uri) if MediaUtil.isUriImage(uri) =>
            let result = await U.downloadAndResize(
              dict{
                "uri": unknown(uri),
                ...U.imageSizeConfigPosts,
                "timeout": unknown(15000.),
              },
            )
            switch result {
            | Some(result) => onPhotoPasted(result.path)->ignore
            | None => ()
            }
          | Some(uri) => nextDetectedUris->Map.set(uri, {Link.facet, rt: newRt})
          | None => ()
          }
        }
      }
    | _ => ()
    }
    let suggestedUri = Link.suggestLinkCardUri(
      mayBePaste,
      nextDetectedUris,
      prevDetectedUris.current,
      pastSuggestedUris.current,
    )
    prevDetectedUris.current = nextDetectedUris
    suggestedUri->Option.forEach(uri => onNewLink(uri)->ignore)
    prevLength.current = newText->String.length
  }, (setRichText, autocompletePrefix, onPhotoPasted, onNewLink))

  let onPaste = React.useCallback3((payload: Bindings.ExpoPasteInput.payload) =>
    switch payload.kind {
    | "unsupported" => onError(l(Lingui.msgTag`Unsupported clipboard content`))->ignore
    | "images" =>
      payload.uris->Array.forEach(uri => {
        if MediaUtil.isUriImage(uri) {
          onPhotoPasted(uri)->ignore
        }
      })
    | _ => ()
    }
  , (l, onError, onPhotoPasted))
  let onSelectionChange = React.useCallback1((evt: Input.selectionEvent) => {
    textInputSelection.current = evt.nativeEvent.selection
  }, [textInputSelection])
  let onSelectAutocompleteItem = React.useCallback3(item => {
    onChangeText(
      MentionManip.insertMentionAt(richtext->RichText.text, cursorPosition(), item),
    )->ignore
    setAutocompletePrefix("")
  }, (onChangeText, richtext, setAutocompletePrefix))

  let inputTextStyle = React.useMemo2(() => {
    let style = U.normalizeInputStyle(t, fonts)
    if U.isAndroid {
      style->U.setFontVariant(
        switch style->U.fontVariant {
        | Some(U.Text(text)) => Some(text)
        | Some(List(values)) => Some(values->Array.join(" "))
        | _ => None
        },
      )
    }
    style
  }, (t, fonts))

  let textDecorated = React.useMemo3(() =>
    richtext
    ->RichText.segments
    ->Array.fromIterable
    ->Array.mapWithIndex((segment, i) =>
      <StyledText
        key={Int.toString(i)}
        style={styles([
          Style.Object(inputTextStyle),
          Style.Object(
            dict{
              "color": unknown(
                V.isTruthy(segment->RichText.segmentFacet)
                  ? t.atoms.text_link->RescriptUi.color
                  : t.atoms.text->RescriptUi.color,
              ),
              "marginTop": unknown(-1.),
            },
          ),
        ])}
      >
        {React.string(segment->RichText.segmentText)}
      </StyledText>
    )
  , (t, richtext, inputTextStyle))

  let raw = dict{
    "testID": unknown("composerTextInput"),
    "ref": unknown(textInput),
    "onChangeText": unknown(newText => onChangeText(newText)->ignore),
    "onSelectionChange": unknown(onSelectionChange),
    "placeholder": unknown(placeholder),
    "placeholderTextColor": unknown(t.atoms->U.textContrastLow->RescriptUi.color),
    "keyboardAppearance": unknown(theme.colorScheme),
    "autoFocus": unknown(props->Dict.get("autoFocus")->Option.getOr(unknown(true))),
    "allowFontScaling": unknown(true),
    "multiline": unknown(true),
    "scrollEnabled": unknown(false),
    "autoCapitalize": unknown("sentences"),
    ...props,
    "style": unknown(
      styles([
        Style.Object(inputTextStyle),
        a.w_full,
        autocompletePrefix == "" ? a.h_full : Style.False,
        Style.Object(
          dict{
            "textAlignVertical": unknown("top"),
            "minHeight": unknown(60.),
            "includeFontPadding": unknown(false),
          },
        ),
        Style.Object(dict{"borderWidth": unknown(1.), "borderColor": unknown("transparent")}),
        props->U.restStyle->Option.getOr(Style.Undefined),
      ]),
    ),
    "children": unknown(textDecorated),
  }
  <View style={styles([a.flex_1, a.pl_md, hasRightPadding ? a.pr_4xl : Style.False])}>
    {header->Option.getOr(React.null)}
    <Wrapper onPaste style={V.isTruthy(header) ? a.flex_shrink : Style.Undefined}>
      {React.jsx(Input.raw, raw)}
    </Wrapper>
    <ComposerMobileAutocomplete prefix={autocompletePrefix} onSelect={onSelectAutocompleteItem} />
  </View>
}

let make = React.component(\"TextInput")
