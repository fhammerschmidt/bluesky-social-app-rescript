module Style = NativeStyle

type props = {
  ...NativeTextInput.Field.baseOptions,
  ref?: ReactRef.t<NativeTextInput.target>,
  placeholder?: string,
  secureTextEntry?: bool,
  children?: React.element,
  label: string,
  minRows?: float,
  maxRows?: float,
  onUpdateHeight?: float => unit,
  rawValue?: string,
}

type heights = {
  style: Style.t,
  minInputHeight: float,
  maxInputHeight: float,
  verticalContentPadding: float,
}

type overrides = {
  ref: ReactRef.t<NativeTextInput.target>,
  onChangeText: string => unit,
  onContentSizeChange: NativeTextInput.Field.contentSizeEvent => unit,
}

@val @scope("Object")
external inputProps: (
  NativeTextInput.Field.props,
  dict<unknown>,
  overrides,
) => NativeTextInput.Field.props = "assign"

@react.componentWithProps
let make = (
  {
    ?ref,
    label,
    ?minRows,
    ?maxRows,
    ?onUpdateHeight,
    ?rawValue,
    onChangeText: ?onChangeTextOuter,
    onContentSizeChange: ?onContentSizeChangeOuter,
    style: ?outerStyle,
  } as props: props,
) => {
  let rest = JsObject.omitBabelRest(
    props,
    [
      "ref",
      "label",
      "minRows",
      "maxRows",
      "onUpdateHeight",
      "rawValue",
      "onChangeText",
      "onContentSizeChange",
      "style",
    ],
  )
  let {theme, fonts} = Alf.useAlf()
  let internalRef = React.useRef(Nullable.null)
  let minRows = minRows->Option.getOr(1.0)
  let {style, minInputHeight, maxInputHeight, verticalContentPadding} = React.useMemo5(() => {
    let normalized = TypographyStyles.normalizeTextStyles(
      Style.Array([
        Alf.atoms->Dict.getUnsafe("text_md"),
        Alf.atoms->Dict.getUnsafe("leading_snug"),
        Style.Object(theme.atoms.text),
        outerStyle->Option.getOr(Style.Undefined),
      ]),
      {fontScale: fonts.scaleMultiplier, fontFamily: fonts.family, flags: dict{}},
    )
    let lineHeight = switch normalized->TypographyStyles.lineHeight {
    | Some(height) if JsValue.isTruthy(height) => height
    | _ => 20.
    }
    let {paddingTop, paddingBottom} = Alf.extractPadding(Style.Object(normalized))
    let verticalContentPadding = paddingTop + paddingBottom
    let minInputHeight = lineHeight * minRows + verticalContentPadding
    let maxInputHeight = switch maxRows {
    | Some(rows) if JsValue.isTruthy(rows) => lineHeight * rows + verticalContentPadding
    | _ => Float.Constants.positiveInfinity
    }
    // iOS uses native min/max height and needs one pixel of extra headroom.
    let constraints = if AppEnv.isIos {
      dict{
        "minHeight": JsValue.toUnknown(minInputHeight),
        "maxHeight": JsValue.toUnknown(maxInputHeight + 1.),
      }
    } else {
      dict{"height": JsValue.toUnknown(minInputHeight)}
    }
    {
      style: Style.Object(JsObject.copyWithOverrides(normalized, constraints)),
      minInputHeight,
      maxInputHeight,
      verticalContentPadding,
    }
  }, (theme, fonts, outerStyle, minRows, maxRows))
  let prevWebHeight = React.useRef(0.)
  let handleResizeWeb = () =>
    switch internalRef.current {
    | Nullable.Value(element) =>
      let style = NativeTextInput.Web.style(element)
      style->NativeTextInput.Web.setHeight("0px")
      let scrollHeight = NativeTextInput.Web.scrollHeight(element)->Math.ceil
      let nextHeight = Math.min(Math.max(scrollHeight, minInputHeight), maxInputHeight)
      style->NativeTextInput.Web.setHeight(Float.toString(nextHeight) ++ "px")
      style->NativeTextInput.Web.setOverflowY(scrollHeight > maxInputHeight ? #auto : #hidden)
      if nextHeight !== prevWebHeight.current {
        prevWebHeight.current = nextHeight
        onUpdateHeight->Option.forEach(report => report(nextHeight))
      }
    | _ => ()
    }
  let onChangeText = text => {
    if AppEnv.isWeb {
      handleResizeWeb()
    }
    onChangeTextOuter->Option.forEach(change => change(text))
  }
  let (nativeHeight, setNativeHeight) = ReactState.useFloatState(minInputHeight)
  let onContentSizeChange = (event: NativeTextInput.Field.contentSizeEvent) => {
    let contentSize = Math.ceil(event.nativeEvent.contentSize.height)
    let height = AppEnv.isIos ? contentSize + verticalContentPadding : contentSize
    let nextHeight = Math.min(Math.max(height, minInputHeight), maxInputHeight)
    if nextHeight !== nativeHeight {
      setNativeHeight(nextHeight)
      onUpdateHeight->Option.forEach(report => report(nextHeight))
    }
    onContentSizeChangeOuter->Option.forEach(change => change(event))
  }
  let reportHeight = React.useEffectEvent(height =>
    onUpdateHeight->Option.forEach(report => report(height))
  )
  let prevRawValue = React.useRef(rawValue->Option.getOr(""))
  React.useEffect2(() => {
    if AppEnv.isNative {
      rawValue->Option.forEach(value => {
        if prevRawValue.current != "" && value == "" {
          setNativeHeight(minInputHeight)
          reportHeight(minInputHeight)
        }
        prevRawValue.current = value
      })
    }
    None
  }, (rawValue, minInputHeight))
  let merged = ReactRefInterop.mergeRefs([
    ReactRef.Callback(
      node => {
        internalRef.current = node
        if AppEnv.isWeb {
          switch node {
          | Nullable.Value(_) => handleResizeWeb()
          | _ => ()
          }
        }
        None
      },
    ),
    ref->Option.getOr(ReactRef.Undefined),
  ])
  // RNW supports additional input props (including composition events). All
  // foreign rest props pass through, with the original default/override order.
  let defaults: NativeTextInput.Field.props = {
    multiline: true,
    placeholderTextColor: theme.palette.contrast_500,
    accessibilityLabel: label,
    accessibilityHint: label,
    placeholder: label,
    keyboardAppearance: (theme.scheme :> [#default | #light | #dark]),
    submitBehavior: #newline,
    scrollEnabled: nativeHeight >= maxInputHeight,
    style: Style.Array([
      Alf.atoms->Dict.getUnsafe("relative"),
      Alf.atoms->Dict.getUnsafe("border_0"),
      Style.Object(
        dict{
          "textAlignVertical": JsValue.toUnknown("top"),
          "includeFontPadding": JsValue.toUnknown(false),
        },
      ),
      AlfSdk.webStyle(
        Style.Object(
          dict{
            "resize": JsValue.toUnknown("none"),
            "outline": JsValue.toUnknown("none"),
            "whiteSpace": JsValue.toUnknown("pre-wrap"),
            "wordBreak": JsValue.toUnknown("break-word"),
          },
        ),
      ),
      style,
      AppEnv.isAndroid
        ? Style.Object(dict{"height": JsValue.toUnknown(nativeHeight)})
        : Style.False,
      AppEnv.isIos && rawValue === Some("")
        ? Style.Object(dict{"height": JsValue.toUnknown(minInputHeight)})
        : Style.False,
    ]),
  }
  <NativeTextInput.Field
    {...inputProps(
      defaults,
      rest,
      {ref: ReactRef.Callback(merged), onChangeText, onContentSizeChange},
    )}
  />
}

let \"AutosizedTextarea" = make
