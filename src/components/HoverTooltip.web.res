module Style = NativeStyle
module Ui = RescriptUi

type colors = {surface: string, text: string}

@react.componentWithProps
let make = ({label, ?color, children}: HoverTooltipTypes.props) => {
  let theme = Alf.useTheme(None)
  let style = switch color {
  | Some(#subtle) => {
      surface: theme.name == #light ? theme.palette.contrast_100 : theme.palette.contrast_200,
      text: Ui.color(theme.atoms.text),
    }
  | _ => (TooltipStyle.getTooltipStyle(theme, #default) :> colors)
  }
  <RadixTooltip.Provider delayDuration=300.0>
    <RadixTooltip.Root>
      <RadixTooltip.Trigger asChild=true>
        <NativeView>{children}</NativeView>
      </RadixTooltip.Trigger>
      <RadixTooltip.Portal>
        <RadixTooltip.Content
          side=#top
          sideOffset=4.0
          collisionPadding=TooltipStyle.minEdgeSpace
          style={Flatten.flattenToCSS(
            Style.Array([
              Ui.roundedSm,
              Ui.pxSm,
              Style.Object(
                dict{
                  "paddingTop": JsValue.toUnknown(2),
                  "paddingBottom": JsValue.toUnknown(4),
                  "backgroundColor": JsValue.toUnknown(style.surface),
                  "boxShadow": JsValue.toUnknown(
                    `0 0 12px ${Alf.utils.alpha(theme.palette.black, 0.2)}`,
                  ),
                },
              ),
            ]),
          )}
        >
          <Typography
            style={Style.Array([
              Ui.textXs,
              Ui.fontMedium,
              Ui.leadingTight,
              Style.Object(dict{"color": JsValue.toUnknown(style.text)}),
            ])}
          >
            {React.string(label)}
          </Typography>
          <RadixTooltip.Arrow
            width=TooltipStyle.arrowSize height={TooltipStyle.arrowSize / 2.0} fill=style.surface
          />
        </RadixTooltip.Content>
      </RadixTooltip.Portal>
    </RadixTooltip.Root>
  </RadixTooltip.Provider>
}

let \"HoverTooltip" = make
