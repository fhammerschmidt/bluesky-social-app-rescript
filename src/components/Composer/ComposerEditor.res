module Style = NativeStyle

@tag("platform")
type submitRequest =
  | @as("web") Web({shiftKey: bool, metaKey: bool, nativeEvent: BrowserNavigation.keyboardEvent})
  | @as("native") Native({nativeEvent: NativeTextInput.Field.editingEvent})

type internalApi = {
  input?: Tapper.input,
  clear: unit => unit,
  insert: string => unit,
  setAutocompleteAnchor: NativeView.anchorRef,
}

let useComposerInternalApiRef = () => React.useRef((Nullable.null: Nullable.t<internalApi>))

type props = {
  ...NativeTextInput.Field.composableOptions,
  placeholder?: string,
  secureTextEntry?: bool,
  children?: React.element,
  label: string,
  minRows?: float,
  maxRows?: float,
  onUpdateHeight?: float => unit,
  rawValue?: string,
  ref?: React.ref<Nullable.t<NativeTextInput.target>>,
  internalApiRef?: ReactRef.t<internalApi>,
  outerStyle?: Style.t,
  contentTextStyle?: Style.t,
  contentPaddingStyle?: Style.padding,
  onChange?: string => unit,
  onActiveFacet?: Null.t<Tapper.activeFacet> => unit,
  onFacetCommitted?: Tapper.facet => unit,
  onRequestSubmit?: submitRequest => unit,
  autocompletePlacement?: Sift.placement,
  disableEmojiFacets?: bool,
}

type callbacks = {
  onActiveFacetOuter: option<Null.t<Tapper.activeFacet> => unit>,
  onFacetCommittedOuter: option<Tapper.facet => unit>,
}

type textareaDefaults = {
  label: string,
  placeholder: option<string>,
  placeholderTextColor: string,
  accessibilityLabel: string,
  accessibilityHint: string,
  onSubmitEditing: NativeTextInput.Field.editingEvent => unit,
  style: Style.t,
}

type textareaOverrides = {
  ref: ReactRef.t<NativeTextInput.target>,
  rawValue: string,
  onBlur: NativeEvents.focusEvent => unit,
  onKeyPress: option<NativeTextInput.Web.keyEvent => unit>,
  onScroll: NativeEvents.scrollEvent => unit,
  onCompositionStart: unit => unit,
  onCompositionEnd: unit => unit,
  onUpdateHeight: float => unit,
  children: React.element,
}

// Tapper and Sift supply real native input props. Preserve their original
// spread precedence and raw web composition/key event contracts.
@val @scope("Object")
external textareaProps: (
  textareaDefaults,
  dict<unknown>,
  Tapper.inputProps,
  Sift.inputTarget,
  textareaOverrides,
) => AutosizedTextarea.props = "assign"

let atom = name => Alf.atoms->Dict.getUnsafe(name)
let absentStyle = value => value->Option.getOr(Style.Undefined)

type autocompleteProps = {
  inverted?: bool,
  sift: Sift.t,
  activeFacet: Tapper.activeFacet,
  onDismiss: unit => unit,
}

module AutocompleteInner = {
  @react.componentWithProps
  let make = ({?inverted, sift, activeFacet, onDismiss}: autocompleteProps) => {
    let {items} = AutocompleteQuery.useAutocomplete({
      kind: (
        AutocompleteUtil.parseAutocompleteItemType(activeFacet.kind) :> AutocompleteItemTypes.kind
      ),
      query: activeFacet.value,
    })
    React.useEffect2(() => {
      if (
        activeFacet.kind == "emoji" &&
        activeFacet.value->String.length > 0 &&
        activeFacet.raw->String.endsWith(":")
      ) {
        switch items->Array.get(0) {
        | Some(item) =>
          activeFacet->Tapper.replace(
            AutocompleteItemTypes.value(item),
            ~options={noTrailingSpace: true},
          )
          onDismiss()
        | None => ()
        }
      }
      None
    }, (items, activeFacet))
    if items->Array.length > 0 {
      <Autocomplete
        inverted=?inverted
        sift
        data=items
        render={row =>
          switch row.Sift.item {
          | AutocompleteItemTypes.Profile(_) => React.jsx(AutocompleteItemProfile.make, row)
          | Emoji(_) => React.jsx(AutocompleteItemEmoji.make, row)
          | _ => <NativeView />
          }}
        onSelect={item => {
          activeFacet->Tapper.replace(AutocompleteItemTypes.value(item))
          onDismiss()
        }}
        onDismiss
      />
    } else {
      React.null
    }
  }
}

@react.componentWithProps
let make = (
  {
    label,
    ?ref,
    ?internalApiRef,
    ?outerStyle,
    ?contentTextStyle,
    ?contentPaddingStyle,
    onChange: ?onChangeOuter,
    onActiveFacet: ?onActiveFacetOuter,
    onFacetCommitted: ?onFacetCommittedOuter,
    ?onRequestSubmit,
    ?autocompletePlacement,
    ?defaultValue,
    ?disableEmojiFacets,
  } as props: props,
) => {
  let rest = JsObject.omitBabelRest(
    props,
    [
      "label",
      "ref",
      "internalApiRef",
      "outerStyle",
      "contentTextStyle",
      "contentPaddingStyle",
      "onChange",
      "onActiveFacet",
      "onFacetCommitted",
      "onRequestSubmit",
      "autocompletePlacement",
      "defaultValue",
      "disableEmojiFacets",
    ],
  )
  let {theme, fonts} = Alf.useAlf()
  let disableEmojiFacets = disableEmojiFacets->Option.getOr(!AppEnv.isWeb)
  let tapper = Tapper.useTapper({
    initialText: defaultValue->Option.getOr(""),
    facets: disableEmojiFacets
      ? {mention: Tapper.facets.mention, tag: Tapper.facets.tag, url: Tapper.facets.url}
      : Tapper.facets,
  })
  let sift = Sift.useSift({
    offset: RescriptUi.padding(atom("p_sm")),
    placement: ?autocompletePlacement,
    dynamicWidth: AppEnv.isWeb,
  })
  let targetProps = Sift.inputTarget(sift)
  let inputRef = ReactRefInterop.mergeRefs([
    ref->Option.map(ref => ReactRef.Object(ref))->Option.getOr(ReactRef.Undefined),
    tapper.inputProps.ref,
    targetProps.ref,
  ])
  let (activeFacet, setActiveFacet) = ReactState.useDataDispatchState(Null.null)
  let setActiveFacet = ReactState.dispatchValue(setActiveFacet)
  let inputScroll = Reanimated.useSharedValue(0.)
  ReactState.useImperativeHandleRef4(
    internalApiRef,
    () => {
      input: tapper.input,
      clear: () => {
        tapper.inputProps.onChangeText("")
        inputScroll->Reanimated.setValue(0.)
      },
      insert: tapper.insert,
      setAutocompleteAnchor: Sift.refs(sift).setAnchor,
    },
    (tapper.input, tapper.insert, inputScroll, Sift.refs(sift).setAnchor),
  )
  let isFirstRender = React.useRef(true)
  React.useEffect2(() => {
    if isFirstRender.current {
      isFirstRender.current = false
    } else {
      onChangeOuter->Option.forEach(change => change(tapper.state.text))
    }
    None
  }, (tapper.state.text, onChangeOuter))
  let callbackRefs = React.useRef(({onActiveFacetOuter, onFacetCommittedOuter}: callbacks))
  callbackRefs.current = {onActiveFacetOuter, onFacetCommittedOuter}
  React.useEffect2(() => {
    let offActiveFacet = tapper->Tapper.onActiveFacet(facet => {
      setActiveFacet(facet)
      callbackRefs.current.onActiveFacetOuter->Option.forEach(callback => callback(facet))
    })
    let offFacetCommitted =
      tapper->Tapper.onFacetCommitted(facet =>
        callbackRefs.current.onFacetCommittedOuter->Option.forEach(callback => callback(facet))
      )
    let offAfterInsert = tapper->Tapper.onAfterInsert(_ => tapper.input.focus())
    Some(
      () => {
        offActiveFacet()
        offFacetCommitted()
        offAfterInsert()
      },
    )
  }, (tapper.on, tapper.input))
  let previewScrollStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"transform": JsValue.toUnknown([{"translateY": -Reanimated.value(inputScroll)}])},
  ))
  let textStyle = React.useMemo2(() => {
    let style = TypographyStyles.normalizeTextStyles(
      Style.Array([
        atom("leading_snug"),
        Style.Object(theme.atoms.text),
        absentStyle(contentTextStyle),
      ]),
      {fontScale: fonts.scaleMultiplier, fontFamily: fonts.family, flags: dict{}},
    )

    // RN iOS text baseline alignment with TextInput requires no line height here.
    if AppEnv.isIos {
      style->Dict.delete("lineHeight")
    }
    style
  }, (contentTextStyle, fonts))
  let isComposing = React.useRef(false)
  let onKeyPressWeb = (event: NativeTextInput.Web.keyEvent) => {
    if (
      !AppEnv.isWebTouchDevice &&
      !isComposing.current &&
      event.key == "Enter" &&
      event.keyCode !== 229
    ) {
      onRequestSubmit->Option.forEach(callback =>
        callback(
          Web({shiftKey: event.shiftKey, metaKey: event.metaKey, nativeEvent: event.nativeEvent}),
        )
      )
    }
  }
  let updateAutocompletePosition = _ => Sift.updatePosition(sift)->ignore
  let textContent =
    <Typography
      style={Style.Array([
        Style.Object(textStyle),
        AlfSdk.webStyle(Style.Object(dict{"whiteSpace": JsValue.toUnknown("pre-wrap")})),
      ])}
    >
      {React.array(
        tapper.state.nodes->Array.mapWithIndex((node, index) => {
          let key = Int.toString(index)
          switch node {
          | Tapper.Text({value}) =>
            <NativeControls.Text key>{React.string(value)}</NativeControls.Text>
          | Trigger({raw}) | Facet({raw}) =>
            let style = switch node {
            | Facet(_) =>
              Style.Object(
                dict{"color": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_link))},
              )
            | _ => Style.False
            }
            <NativeControls.AnchorSpan
              key ref=?{AppEnv.isWeb ? Some(Sift.refs(sift).setAnchor) : None} style
            >
              {React.string(raw)}
            </NativeControls.AnchorSpan>
          }
        }),
      )}
    </Typography>
  let padding = contentPaddingStyle->Option.map(Style.padding)->Option.getOr(Style.Undefined)
  <>
    <NativeView style={Style.Array([atom("relative"), absentStyle(outerStyle)])}>
      {AppEnv.isWeb
        ? <NativeView
            pointerEvents=#none
            style={Style.Array([
              atom("absolute"),
              atom("inset_0"),
              atom("z_10"),
              Style.Object(dict{"overflow": JsValue.toUnknown("hidden")}),
            ])}
            ref={node =>
              node
              ->Nullable.toOption
              ->Option.forEach(node => NativeView.setAttribute(node, "inert", ""))}
          >
            <Reanimated.StyledView
              style={Style.Array([
                padding,
                Style.Object(
                  dict{
                    "position": JsValue.toUnknown("absolute"),
                    "left": JsValue.toUnknown(0),
                    "right": JsValue.toUnknown(0),
                  },
                ),
                previewScrollStyle,
              ])}
            >
              {textContent}
            </Reanimated.StyledView>
          </NativeView>
        : ReactElements.falseNode}
      {React.jsx(
        AutosizedTextarea.make,
        textareaProps(
          {
            // Composer formerly omitted this required prop. Keep the final native
            // placeholder absent unless the caller supplied one, as before.
            label,
            placeholder: None,
            placeholderTextColor: theme.palette.contrast_500,
            accessibilityLabel: label,
            accessibilityHint: label,
            onSubmitEditing: event =>
              onRequestSubmit->Option.forEach(callback => callback(Native({nativeEvent: event}))),
            style: Style.Array([
              Style.Object(textStyle),
              padding,
              atom("z_20"),
              Style.Object(dict{"background": JsValue.toUnknown("transparent")}),
              AlfSdk.webStyle(
                Style.Object(
                  dict{
                    "color": JsValue.toUnknown("transparent"),
                    "caretColor": textStyle
                    ->Style.colorValue
                    ->Option.getOr(JsValue.toUnknown("black")),
                    "overscrollBehavior": JsValue.toUnknown("none"),
                    "scrollbarWidth": JsValue.toUnknown("thin"),
                    "scrollbarColor": JsValue.toUnknown(
                      theme.palette.contrast_200 ++ " transparent",
                    ),
                  },
                ),
              ),
            ]),
          },
          rest,
          tapper.inputProps,
          targetProps,
          {
            ref: ReactRef.Callback(inputRef),
            rawValue: tapper.state.text,
            onBlur: event => {
              props.onBlur->Option.forEach(blur => blur(event))
              setActiveFacet(Null.null)
            },
            onKeyPress: AppEnv.isWeb ? Some(onKeyPressWeb) : None,
            onScroll: event =>
              inputScroll->Reanimated.set(
                AppEnv.isWeb
                  ? event->NativeTextInput.Web.scrollTarget->NativeTextInput.Web.scrollTop
                  : event.nativeEvent.contentOffset.y,
              ),
            onCompositionStart: () => isComposing.current = true,
            onCompositionEnd: () => isComposing.current = false,
            onUpdateHeight: updateAutocompletePosition,
            children: AppEnv.isWeb ? React.null : textContent,
          },
        ),
      )}
    </NativeView>
    {switch activeFacet {
    | Null.Value(facet) if facet.kind != "url" =>
      <AutocompleteInner
        inverted=?{autocompletePlacement->Option.map(placement =>
          (placement :> string)->String.startsWith("top")
        )}
        sift
        activeFacet=facet
        onDismiss={() => setActiveFacet(Null.null)}
      />
    | _ => React.null
    }}
  </>
}

let \"Composer" = make
