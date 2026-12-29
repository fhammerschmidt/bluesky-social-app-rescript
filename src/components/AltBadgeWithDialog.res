module Style = NativeStyle
module Ui = RescriptUi

type position = [#"top-left" | #"top-right" | #"bottom-left" | #"bottom-right"]
let padding = Ui.padding(Ui.pXs)

let topLeft = Style.Object(
  dict{"top": JsValue.toUnknown(padding), "left": JsValue.toUnknown(padding)},
)

let topRight = Style.Object(
  dict{"top": JsValue.toUnknown(padding), "right": JsValue.toUnknown(padding)},
)

let bottomLeft = Style.Object(
  dict{"bottom": JsValue.toUnknown(padding), "left": JsValue.toUnknown(padding)},
)

let bottomRight = Style.Object(
  dict{"bottom": JsValue.toUnknown(padding), "right": JsValue.toUnknown(padding)},
)

let positionStyle = position =>
  switch position {
  | #"top-left" => topLeft
  | #"top-right" => topRight
  | #"bottom-left" => bottomLeft
  | #"bottom-right" => bottomRight
  }

type props = {text: string, position?: position}

@react.componentWithProps
let make = ({text, ?position}: props) => {
  let theme = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let large = LargeAltBadge.useLargeAltBadgeEnabled()
  let control = Prompt.usePromptControl()
  let pos = switch position {
  | Some(position) => Style.Array([Ui.absolute, positionStyle(position)])
  | None => Style.Object(dict{})
  }
  <>
    <Pressable
      testID="altBadgeWithDialogButton"
      accessibilityRole=#button
      accessibilityLabel={l(Lingui.msgTag`Show alt text`)}
      accessibilityHint=""
      hitSlop=Ui.hitSlop20
      onPress={DialogTypes.openFromGesture(control)}
      style={NativePressable.Callback(
        ({pressed, ?hovered}) => Style.Array([
          Ui.justifyCenter,
          Ui.roundedSm,
          Ui.pXs,
          Ui.z10,
          Style.Object(theme.atoms.bg_contrast_25),
          switch large {
          | Some(true) => Style.Object(dict{"padding": JsValue.toUnknown(6)})
          | Some(false) => Style.False
          | None => Style.Undefined
          },
          Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
          pos,
          Style.Array(
            pressed || hovered->Option.getOr(false)
              ? [Style.Object(dict{"opacity": JsValue.toUnknown(1)})]
              : [],
          ),
        ]),
      )}
    >
      <Typography
        accessible=false
        style={Style.Array([
          Ui.fontBold,
          large === Some(true) ? Ui.textXs : Style.Object(dict{"fontSize": JsValue.toUnknown(8)}),
        ])}
      >
        {React.string(l(Lingui.msgTag`ALT`))}
      </Typography>
    </Pressable>
    <Prompt.OuterView control>
      <Prompt.ContentView>
        <Prompt.TitleTextView>{React.string(l(Lingui.msgTag`Alt Text`))}</Prompt.TitleTextView>
        <Prompt.DescriptionTextView selectable=true>
          {React.string(text)}
        </Prompt.DescriptionTextView>
      </Prompt.ContentView>
      <Prompt.ActionsView>
        <Prompt.CancelView cta={l(Lingui.msgTag`Close`)} />
      </Prompt.ActionsView>
    </Prompt.OuterView>
  </>
}

let \"AltBadgeWithDialog" = make
