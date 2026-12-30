module Style = NativeStyle

type rootProps = {children?: React.element, isInvalid?: bool, style?: Style.t}
type labelProps = {nativeID?: string, children?: React.element}
type iconProps = {icon: TEMPLATE.icon}

type suffixProps = {
  children?: React.element,
  label: string,
  accessibilityHint?: string,
  style?: Style.t,
}

type ghostProps = {children: string, value: string}

type context = {
  inputRef: Null.t<React.ref<Nullable.t<NativeTextInput.target>>>,
  isInvalid: bool,
  hovered: bool,
  onHoverIn: unit => unit,
  onHoverOut: unit => unit,
  focused: bool,
  onFocus: unit => unit,
  onBlur: unit => unit,
}

let context = React.createContext({
  inputRef: Null.null,
  isInvalid: false,
  hovered: false,
  onHoverIn: () => (),
  onHoverOut: () => (),
  focused: false,
  onFocus: () => (),
  onBlur: () => (),
})

ReactState.setContextDisplayName(context, "TextFieldContext")
let useTextFieldContext = () => React.useContext(context)

module Provider = {
  let make = React.Context.provider(context)
}

let style = fields => Style.Object(fields)
let emptyStyle = style(dict{})

module RootComponent = {
  type props = rootProps

  @react.componentWithProps
  let make = ({?children, ?isInvalid, ?style}: props) => {
    let inputRef = React.useRef(Nullable.null)
    let {
      state: hovered,
      onIn: onHoverIn,
      onOut: onHoverOut,
    } = UseInteractionState.useInteractionState()
    let {state: focused, onIn: onFocus, onOut: onBlur} = UseInteractionState.useInteractionState()
    let isInvalid = isInvalid->Option.getOr(false)
    let value = ReactState.useMemo8(() => {
      inputRef: Null.make(inputRef),
      hovered,
      onHoverIn,
      onHoverOut,
      focused,
      onFocus,
      onBlur,
      isInvalid,
    }, (inputRef, hovered, onHoverIn, onHoverOut, focused, onFocus, onBlur, isInvalid))
    <Provider value>
      <NativeView.HoverRegion
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.relative,
          RescriptUi.wFull,
          RescriptUi.pxMd,
          Style.Object(dict{"zIndex": JsValue.toUnknown(0)}),
          style->Option.getOr(Style.Undefined),
        ])}
        onClick=?{AppEnv.isWeb
          ? Some(() => inputRef.current->Nullable.toOption->Option.forEach(NativeTextInput.focus))
          : None}
        onMouseOver=?{AppEnv.isWeb ? Some(onHoverIn) : None}
        onMouseOut=?{AppEnv.isWeb ? Some(onHoverOut) : None}
      >
        {children->Option.getOr(React.null)}
      </NativeView.HoverRegion>
    </Provider>
  }
}

let \"Root" = RootComponent.make

type sharedInputStyles = {
  chromeHover: Style.t,
  chromeFocus: Style.t,
  chromeError: Style.t,
  chromeErrorHover: Style.t,
}

let useSharedInputStyles = () => {
  let theme = RescriptUi.useTheme()
  React.useMemo1(() => {
    let hover = style(dict{"borderColor": JsValue.toUnknown(RescriptUi.contrast100(theme.palette))})
    let focus = style(
      dict{
        "backgroundColor": JsValue.toUnknown(RescriptUi.primary25(theme.palette)),
        "borderColor": JsValue.toUnknown(theme.palette.primary_500),
      },
    )
    let error = style(
      dict{
        "backgroundColor": JsValue.toUnknown(RescriptUi.negative25(theme.palette)),
        "borderColor": JsValue.toUnknown(RescriptUi.negative300(theme.palette)),
      },
    )
    let errorHover = style(
      dict{
        "backgroundColor": JsValue.toUnknown(RescriptUi.negative25(theme.palette)),
        "borderColor": JsValue.toUnknown(RescriptUi.negative500(theme.palette)),
      },
    )
    {
      chromeHover: NativeApi.flattenStyle(Style.Array([hover])),
      chromeFocus: NativeApi.flattenStyle(Style.Array([focus])),
      chromeError: NativeApi.flattenStyle(Style.Array([error])),
      chromeErrorHover: NativeApi.flattenStyle(Style.Array([errorHover])),
    }
  }, [theme])
}

// ReScript exposes the shared form-field props. The TS/native and custom
// component boundary also forwards any extra own enumerable properties.
type baseInputProps = {
  ...NativeTextInput.Field.options,
  label: string,
  placeholder?: Null.t<string>,
  isInvalid?: bool,
  inputRef?: ReactRef.t<NativeTextInput.target>,
}

type inputProps = {...baseInputProps, secureTextEntry?: bool, children?: React.element}

// These internal views are applied only after merging the actual open foreign
// props with the required typed input fields, preserving native string/symbol rest.
external forwardedInputProps: dict<unknown> => inputProps = "%identity"
external forwardedNativeProps: dict<unknown> => NativeTextInput.Field.props = "%identity"

let inputExcluded = [
  "label",
  "placeholder",
  "value",
  "onChangeText",
  "onFocus",
  "onBlur",
  "isInvalid",
  "inputRef",
  "style",
]

let createInput = (component: React.component<NativeTextInput.Field.props>) => {
  @react.componentWithProps
  let rec \"Input" = (props: inputProps) => {
    let {
      label,
      ?placeholder,
      ?value,
      ?onChangeText,
      ?onFocus,
      ?onBlur,
      ?isInvalid,
      ?inputRef,
      style: ?inputStyle,
    } = props
    let rest = FormControlProps.omit(props, inputExcluded)
    let theme = RescriptUi.useTheme()
    let {fonts} = RescriptUi.useAlf()
    let ctx = useTextFieldContext()
    let {chromeHover, chromeFocus, chromeError, chromeErrorHover} = useSharedInputStyles()
    switch ctx.inputRef->Null.toOption {
    | None =>
      let forwarded = FormControlProps.merge(
        dict{
          "label": JsValue.toUnknown(label),
          "placeholder": JsValue.toUnknown(placeholder),
          "value": JsValue.toUnknown(value),
          "onChangeText": JsValue.toUnknown(onChangeText),
          "isInvalid": JsValue.toUnknown(isInvalid),
        },
        rest,
        dict{},
      )
      <RootComponent isInvalid=?isInvalid>
        {React.jsx(React.component(\"Input"), forwardedInputProps(forwarded))}
      </RootComponent>
    | Some(contextRef) =>
      let refs =
        [ReactRef.Object(contextRef)]
        ->Array.concat(
          switch inputRef {
          | Some(ReactRef.Null | Undefined) | None => []
          | Some(ref) => [ref]
          },
        )
        ->ReactRefInterop.mergeRefs
      let multiline = rest->Dict.get("multiline")->Option.map(JsValue.isTruthy)->Option.getOr(false)
      let layout = style(
        dict{
          "lineHeight": JsValue.toUnknown(RescriptUi.atomFontSize(RescriptUi.textMd) * 1.2),
          "textAlignVertical": JsValue.toUnknown(multiline ? Some("top") : None),
          "minHeight": JsValue.toUnknown(multiline ? Some(80) : None),
          "minWidth": JsValue.toUnknown(0),
          "paddingTop": JsValue.toUnknown(13),
          "paddingBottom": JsValue.toUnknown(13),
        },
      )
      let webMargins = RescriptUi.web(
        style(
          dict{
            "paddingTop": JsValue.toUnknown(11),
            "paddingBottom": JsValue.toUnknown(11),
            "marginTop": JsValue.toUnknown(2),
            "marginBottom": JsValue.toUnknown(2),
          },
        ),
      )
      let flattened = dict{}
      let source = RescriptUi.flattenStyleObject(
        Style.Array([
          RescriptUi.relative,
          RescriptUi.z20,
          RescriptUi.flex1,
          RescriptUi.textMd,
          style(theme.atoms.text),
          RescriptUi.pxXs,
          layout,
          webMargins,
          inputStyle->Option.getOr(Style.Undefined),
        ]),
      )
      if AppEnv.isWeb {
        JsObject.copyOwnEnumerableTo(flattened, source)
      } else {
        JsObject.assignOne(flattened, source)->ignore
      }
      RescriptUi.applyFonts(flattened, fonts.family)
      switch flattened->Dict.get("fontSize") {
      | Some(size) if JsValue.isTruthy(size) =>
        flattened->Dict.set(
          "fontSize",
          JsValue.toUnknown(Math.round(JsValue.toNumberValue(size) * fonts.scaleMultiplier)),
        )
      | _ => ()
      }
      let placeholder = switch placeholder {
      | None => Some(label)
      | Some(placeholder) =>
        switch Null.toOption(placeholder) {
        | None => AppEnv.isAndroid ? Some(" ") : None
        | Some(text) => Some(text === "" ? label : text)
        }
      }
      let focus = event => {
        ctx.onFocus()
        onFocus->Option.forEach(callback => callback(event)->ignore)
      }
      let blur = event => {
        ctx.onBlur()
        onBlur->Option.forEach(callback => callback(event)->ignore)
      }
      let forwarded = FormControlProps.merge(
        dict{
          "accessibilityHint": JsValue.toUnknown(None),
          "hitSlop": JsValue.toUnknown(RescriptUi.hitSlop20),
        },
        rest,
        dict{
          "accessibilityLabel": JsValue.toUnknown(label),
          "ref": JsValue.toUnknown(refs),
          "value": JsValue.toUnknown(value),
          "onChangeText": JsValue.toUnknown(onChangeText),
          "onFocus": JsValue.toUnknown(focus),
          "onBlur": JsValue.toUnknown(blur),
          "placeholder": JsValue.toUnknown(placeholder),
          "placeholderTextColor": JsValue.toUnknown(RescriptUi.contrast500(theme.palette)),
          "keyboardAppearance": JsValue.toUnknown(
            RescriptUi.themeName(theme) === "light" ? "light" : "dark",
          ),
          "style": JsValue.toUnknown(flattened),
        },
      )
      let invalid = ctx.isInvalid || isInvalid->Option.getOr(false)
      <>
        {React.jsx(component, forwardedNativeProps(forwarded))}
        <NativeView
          style={Style.Array([
            RescriptUi.z10,
            RescriptUi.absolute,
            RescriptUi.inset0,
            style(dict{"borderRadius": JsValue.toUnknown(10)}),
            style(RescriptUi.bgContrast50(theme.atoms)),
            style(
              dict{
                "borderColor": JsValue.toUnknown("transparent"),
                "borderWidth": JsValue.toUnknown(1),
              },
            ),
            ctx.hovered ? chromeHover : emptyStyle,
            ctx.focused ? chromeFocus : emptyStyle,
            invalid ? chromeError : emptyStyle,
            invalid && (ctx.hovered || ctx.focused) ? chromeErrorHover : emptyStyle,
          ])}
        />
      </>
    }
  }
  React.component(\"Input")
}

let \"Input" = createInput(NativeTextInput.Field.make)

module InputView = {
  type props = inputProps
  let make = \"Input"
}

module LabelComponent = {
  type props = labelProps

  @react.componentWithProps
  let make = ({?nativeID, ?children}: props) => {
    let theme = RescriptUi.useTheme()
    <RescriptUi.Text
      ?nativeID
      style={Style.Array([
        RescriptUi.textSm,
        RescriptUi.fontMedium,
        style(theme.atoms.text_contrast_medium),
        RescriptUi.mbSm,
      ])}
    >
      {children->Option.getOr(React.null)}
    </RescriptUi.Text>
  }
}

let \"LabelText" = LabelComponent.make

module IconComponent = {
  type props = iconProps

  @react.componentWithProps
  let make = ({icon}: props) => {
    let theme = RescriptUi.useTheme()
    let ctx = useTextFieldContext()
    let (hover, focus, errorHover, errorFocus) = React.useMemo1(
      () => (
        Style.Array([
          style(dict{"color": JsValue.toUnknown(RescriptUi.contrast800(theme.palette))}),
        ]),
        Style.Array([style(dict{"color": JsValue.toUnknown(theme.palette.primary_500)})]),
        Style.Array([
          style(dict{"color": JsValue.toUnknown(RescriptUi.negative500(theme.palette))}),
        ]),
        Style.Array([
          style(dict{"color": JsValue.toUnknown(RescriptUi.negative500(theme.palette))}),
        ]),
      ),
      [theme],
    )
    <NativeView style={Style.Array([RescriptUi.z20, RescriptUi.prXs])}>
      {React.jsx(
        icon,
        dict{
          "size": JsValue.toUnknown("md"),
          "style": JsValue.toUnknown(
            Style.Array([
              style(
                dict{
                  "color": JsValue.toUnknown(RescriptUi.contrast500(theme.palette)),
                  "pointerEvents": JsValue.toUnknown("none"),
                  "flexShrink": JsValue.toUnknown(0),
                },
              ),
              ctx.hovered ? hover : emptyStyle,
              ctx.focused ? focus : emptyStyle,
              ctx.isInvalid && ctx.hovered ? errorHover : emptyStyle,
              ctx.isInvalid && ctx.focused ? errorFocus : emptyStyle,
            ]),
          ),
        },
      )}
    </NativeView>
  }
}

let \"Icon" = IconComponent.make

module SuffixComponent = {
  type props = suffixProps

  @react.componentWithProps
  let make = ({?children, label, ?accessibilityHint, style: ?inputStyle}: props) => {
    let theme = RescriptUi.useTheme()
    let ctx = useTextFieldContext()
    <RescriptUi.Text
      accessibilityLabel=label
      ?accessibilityHint
      numberOfLines=1.0
      style={Style.Array([
        RescriptUi.z20,
        RescriptUi.prSm,
        RescriptUi.textMd,
        style(theme.atoms.text_contrast_medium),
        RescriptUi.pointerEventsNone,
        RescriptUi.web(
          Style.Array([style(dict{"marginTop": JsValue.toUnknown(-2)}), RescriptUi.leadingSnug]),
        ),
        ctx.hovered || ctx.focused
          ? style(dict{"color": JsValue.toUnknown(RescriptUi.contrast800(theme.palette))})
          : Style.False,
        inputStyle->Option.getOr(Style.Undefined),
      ])}
    >
      {children->Option.getOr(React.null)}
    </RescriptUi.Text>
  }
}

let \"SuffixText" = SuffixComponent.make

module GhostComponent = {
  type props = ghostProps

  @react.componentWithProps
  let make = ({children, value}: props) => {
    let theme = RescriptUi.useTheme()
    let paddingLeft =
      (AppEnv.isNative ? RescriptUi.spaceMd : 0.0) +
      RescriptUi.spaceXl +
      RescriptUi.spaceXs +
      RescriptUi.spaceXs
    let lineHeight = style(
      dict{"lineHeight": JsValue.toUnknown(RescriptUi.atomFontSize(RescriptUi.textMd) * 1.1875)},
    )
    <NativeView.AccessibilityHidden
      style={Style.Array([
        RescriptUi.pointerEventsNone,
        RescriptUi.absolute,
        RescriptUi.z10,
        style(dict{"paddingLeft": JsValue.toUnknown(paddingLeft)}),
        RescriptUi.web(RescriptUi.prMd),
        RescriptUi.overflowHidden,
        RescriptUi.maxWFull,
      ])}
      ariaHidden=true
      accessibilityElementsHidden=true
      importantForAccessibility=#"no-hide-descendants"
    >
      <RescriptUi.Text
        style={Style.Array([
          style(dict{"color": JsValue.toUnknown("transparent")}),
          RescriptUi.textMd,
          lineHeight,
          RescriptUi.wFull,
        ])}
        numberOfLines=1.0
      >
        {React.string(children)}
        <RescriptUi.Text
          style={Style.Array([
            style(RescriptUi.textContrastLow(theme.atoms)),
            RescriptUi.textMd,
            lineHeight,
          ])}
        >
          {React.string(value)}
        </RescriptUi.Text>
      </RescriptUi.Text>
    </NativeView.AccessibilityHidden>
  }
}

let \"GhostText" = GhostComponent.make
