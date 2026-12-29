module Style = NativeStyle
module Ui = RescriptUi

let icons: ToastTypes.icons = {
  default: SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded",
  success: SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded",
  error: SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
  warning: SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
  info: SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
}

type config = {id: string, @as("type") kind: ToastTypes.kind}
let context: React.Context.t<config> = React.createContext({id: "", kind: #default})
ReactState.setContextDisplayName(context, "ToastConfigContext")

module Provider = {
  let make = React.Context.provider(context)
}

module ConfigView = {
  @react.componentWithProps
  let make = ({id, kind, children}: ToastTypes.configProps) =>
    <Provider value={React.useMemo2(() => {id, kind}, (id, kind))}>{children}</Provider>
}

type colors = {backgroundColor: string, borderColor: string, iconColor: string, textColor: string}

let useToastStyles = kind => {
  let theme = Ui.useTheme()
  let {atoms, palette} = theme
  React.useMemo2(() =>
    switch kind {
    | #success =>
      let color = Ui.selectThemeColor(
        Ui.themeName(theme),
        {
          light: palette.primary_600,
          dim: Ui.primary700(palette),
          dark: Ui.primary700(palette),
        },
      )
      {
        backgroundColor: Ui.primary25(palette),
        borderColor: Ui.selectThemeColor(
          Ui.themeName(theme),
          {
            light: palette.primary_300,
            dim: Ui.primary200(palette),
            dark: palette.primary_100,
          },
        ),
        iconColor: color,
        textColor: color,
      }
    | #error =>
      let color = Ui.selectThemeColor(
        Ui.themeName(theme),
        {
          light: Ui.negative700(palette),
          dim: Ui.negative900(palette),
          dark: Ui.negative900(palette),
        },
      )
      {
        backgroundColor: Ui.negative25(palette),
        borderColor: Ui.selectThemeColor(
          Ui.themeName(theme),
          {
            light: Ui.negative200(palette),
            dim: Ui.negative200(palette),
            dark: Ui.negative100(palette),
          },
        ),
        iconColor: color,
        textColor: color,
      }
    | #default | #warning | #info => {
        backgroundColor: Ui.backgroundColor(atoms.bg_contrast_25),
        borderColor: Ui.borderColor(atoms.border_contrast_low),
        iconColor: Ui.color(atoms.text),
        textColor: Ui.color(atoms.text),
      }
    }
  , (theme, kind))
}

let useFontScaleCompensation = () => {
  let scale = Ui.useAlf().fonts->Ui.fontScaleName
  React.useMemo1(() => Float.parseInt(scale) * -1.0 * 0.65, [scale])
}

module OuterView = {
  @react.componentWithProps
  let make = ({children}: ToastTypes.children) => {
    let theme = Ui.useTheme()
    let {kind} = React.useContext(context)
    let styles = useToastStyles(kind)
    <NativeView
      style={Style.Array([
        Ui.flex1,
        Ui.pLg,
        Ui.roundedMd,
        Ui.border,
        Ui.flexRow,
        Ui.gapSm,
        Ui.themeShadowSm(theme.atoms),
        Style.Object(
          dict{
            "paddingVertical": JsValue.toUnknown(14),
            "backgroundColor": JsValue.toUnknown(styles.backgroundColor),
            "borderColor": JsValue.toUnknown(styles.borderColor),
          },
        ),
      ])}
    >
      {children}
    </NativeView>
  }
}

module IconView = {
  @react.componentWithProps
  let make = ({?icon}: ToastTypes.iconProps) => {
    let {kind} = React.useContext(context)
    let styles = useToastStyles(kind)
    let component = switch icon {
    | Some(icon) => icon
    | None =>
      switch kind {
      | #default => icons.default
      | #success => icons.success
      | #error => icons.error
      | #warning => icons.warning
      | #info => icons.info
      }
    }
    React.jsx(
      component,
      dict{"size": JsValue.toUnknown("md"), "fill": JsValue.toUnknown(styles.iconColor)},
    )
  }
}

module TextView = {
  @react.componentWithProps
  let make = ({children}: ToastTypes.children) => {
    let {kind} = React.useContext(context)
    let {textColor} = useToastStyles(kind)
    let compensation = useFontScaleCompensation()
    <NativeView
      style={Style.Array([
        Ui.flex1,
        Ui.prLg,
        Style.Object(dict{"top": JsValue.toUnknown(compensation)}),
      ])}
    >
      <Typography
        selectable=false
        style={Style.Array([
          Ui.textMd,
          Ui.fontMedium,
          Ui.leadingSnug,
          Ui.pointerEventsNone,
          Style.Object(dict{"color": JsValue.toUnknown(textColor)}),
        ])}
      >
        {children}
      </Typography>
    </NativeView>
  }
}

type actionColors = {textColor: string, backgroundColor: string}
type actionStyles = {base: actionColors, interacted: actionColors}

let useActionStyles = (theme: Ui.theme, kind) => {
  let {palette, atoms} = theme
  React.useMemo2(() => {
    let isLight = Ui.themeName(theme) == "light"
    switch kind {
    | #success => {
        base: {
          textColor: isLight ? Ui.primary800(palette) : Ui.primary900(palette),
          backgroundColor: Ui.primary25(palette),
        },
        interacted: {
          textColor: isLight ? Ui.primary900(palette) : Ui.primary975(palette),
          backgroundColor: palette.primary_50,
        },
      }
    | #error => {
        base: {
          textColor: isLight ? Ui.negative700(palette) : Ui.negative900(palette),
          backgroundColor: Ui.negative25(palette),
        },
        interacted: {
          textColor: isLight ? Ui.negative900(palette) : Ui.negative975(palette),
          backgroundColor: Ui.negative50(palette),
        },
      }
    | #default | #warning | #info => {
        base: {
          textColor: Ui.contrast600(palette),
          backgroundColor: Ui.backgroundColor(atoms.bg_contrast_25),
        },
        interacted: {
          textColor: Ui.color(atoms.text),
          backgroundColor: Ui.backgroundColor(Ui.bgContrast50(atoms)),
        },
      }
    }
  }, (theme, kind))
}

type actionOverrides = {
  onPress: Button.gesture,
  children: ReactElements.RenderChild.t<Button.context>,
}

@val @scope("Object")
external buttonProps: (@as(json`{}`) _, ToastTypes.actionProps, actionOverrides) => Button.props =
  "assign"

module ActionView = {
  @react.componentWithProps
  let make = ({children, onPress: ?outerOnPress} as props: ToastTypes.actionProps) => {
    let theme = Ui.useTheme()
    let compensation = useFontScaleCompensation()
    let {id, kind} = React.useContext(context)
    let styles = useActionStyles(theme, kind)
    let onPress = event => {
      JsValue.consoleLog2("Toast Action pressed, dismissing toast", id)
      ToastSonner.dismiss(id)->ignore
      outerOnPress->Option.forEach(f => f(event))
    }
    let render = (state: Button.context) => {
      let style = if state.pressed || state.hovered || state.focused {
        styles.interacted
      } else {
        styles.base
      }
      <>
        <NativeView
          style={Style.Array([
            Ui.absolute,
            Ui.curveContinuous,
            Style.Object(
              dict{
                "top": JsValue.toUnknown(-5),
                "bottom": JsValue.toUnknown(-5),
                "left": JsValue.toUnknown(-9),
                "right": JsValue.toUnknown(-9),
                "borderRadius": JsValue.toUnknown(6),
                "backgroundColor": JsValue.toUnknown(style.backgroundColor),
              },
            ),
          ])}
        />
        <Typography
          style={Style.Array([
            Ui.textMd,
            Ui.fontMedium,
            Ui.leadingSnug,
            Style.Object(dict{"color": JsValue.toUnknown(style.textColor)}),
          ])}
        >
          {children}
        </Typography>
      </>
    }
    <NativeView style={Style.Object(dict{"top": JsValue.toUnknown(compensation)})}>
      {React.jsx(
        Button.Render.make,
        buttonProps(props, {onPress, children: ReactElements.RenderChild.renderer(render)}),
      )}
    </NativeView>
  }
}
