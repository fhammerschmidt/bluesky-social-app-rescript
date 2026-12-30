module Style = NativeStyle

type props = Sift.row<AutocompleteItemTypes.t>
let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.componentWithProps
let make = ({active, isFirst, isLast, props: controls, item}: props) => {
  let theme = Alf.useTheme(None)
  switch item {
  | AutocompleteItemTypes.Search({value}) =>
    <Sift.Item
      role=controls.role
      ariaSelected=controls.ariaSelected
      onPress=controls.onPress
      style={state => Style.Array([
        atom("py_sm"),
        atom("px_md"),
        atom("flex_row"),
        atom("align_center"),
        atom("gap_sm"),
        Style.Array(
          active || state.hovered || state.pressed
            ? [Style.Object(theme.atoms.bg_contrast_25)]
            : [],
        ),
        isFirst
          ? Style.Object(
              dict{"paddingTop": JsValue.toUnknown(RescriptUi.paddingTop(atom("py_sm")) * 1.2)},
            )
          : Style.False,
        isLast
          ? Style.Object(
              dict{"paddingBottom": JsValue.toUnknown(RescriptUi.paddingTop(atom("py_sm")) * 1.2)},
            )
          : Style.False,
      ])}
    >
      <NativeView
        style={Style.Array([
          atom("align_center"),
          Style.Object(dict{"width": JsValue.toUnknown(40)}),
        ])}
      >
        {React.jsx(
          SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded",
          dict{
            "fill": JsValue.toUnknown(RescriptUi.color(RescriptUi.textContrastLow(theme.atoms))),
            "size": JsValue.toUnknown("xl"),
          },
        )}
      </NativeView>
      <Typography style={Style.Array([atom("text_md"), atom("leading_snug")])}>
        {React.string(value)}
      </Typography>
    </Sift.Item>
  | _ => React.null
  }
}

let \"AutocompleteItemSearch" = make
