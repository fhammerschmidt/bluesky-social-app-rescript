module Ui = RescriptUi
module Style = NativeStyle

module SheetCompatProviderView = {
  @react.componentWithProps
  let make = ({children}: TooltipTypes.children) => <>{children}</>
}

ReactState.setComponentDisplayName(SheetCompatProviderView.make, "TooltipProvider")
type context = {position: TooltipTypes.position, color: TooltipTypes.color, maxWidth: float}

let tooltipContext = React.createContext({
  position: #bottom,
  color: #default,
  maxWidth: TooltipStyle.bubbleMaxWidth,
})

ReactState.setContextDisplayName(tooltipContext, "TooltipContext")

module ContextProvider = {
  let make = React.Context.provider(tooltipContext)
}

module OuterView = {
  @react.componentWithProps
  let make = (
    {children, ?position, ?color, ?maxWidth, ?modal, visible, onVisibleChange}: TooltipTypes.outer,
  ) => {
    let position = position->Option.getOr(#bottom)
    let color = color->Option.getOr(#default)
    let maxWidth = maxWidth->Option.getOr(TooltipStyle.bubbleMaxWidth)
    let context = React.useMemo3(() => {position, color, maxWidth}, (position, color, maxWidth))
    <RadixPopover.Root
      open_=visible onOpenChange=onVisibleChange modal={modal->Option.getOr(false)}
    >
      <ContextProvider value=context>{children}</ContextProvider>
    </RadixPopover.Root>
  }
}

module TargetView = {
  @react.componentWithProps
  let make = ({children}: TooltipTypes.children) =>
    <RadixPopover.Trigger asChild=true>
      <NativeView.Collapsable collapsable=false>{children}</NativeView.Collapsable>
    </RadixPopover.Trigger>
}

module ContentView = {
  @react.componentWithProps
  let make = ({children, label}: TooltipTypes.content) => {
    let theme = Ui.useTheme()
    let {position, color, maxWidth} = React.useContext(tooltipContext)
    let style = TooltipStyle.getTooltipStyle(theme, color)
    <RadixPopover.Portal>
      <RadixPopover.Content
        className="radix-popover-content"
        ariaLabel=label
        side=position
        sideOffset=4.0
        collisionPadding=TooltipStyle.minEdgeSpace
        onInteractOutside={event => {
          if RadixPopover.eventType(event) === "dismissableLayer.focusOutside" {
            RadixPopover.preventDefault(event)
          }
        }}
        style={Ui.flattenToCSS([
          Ui.roundedSm,
          Style.Object(
            dict{
              "backgroundColor": JsValue.toUnknown(style.surface),
              "borderColor": JsValue.toUnknown(style.border.color),
              "borderWidth": JsValue.toUnknown(style.border.width),
              "borderStyle": JsValue.toUnknown("solid"),
              "minWidth": JsValue.toUnknown("max-content"),
              "boxShadow": JsValue.toUnknown(`0 0 24px ${Ui.alpha(Ui.black(theme.palette), 0.2)}`),
            },
          ),
        ])}
      >
        <RadixPopover.Arrow
          width=TooltipStyle.arrowSize height={TooltipStyle.arrowSize / 2.0} fill=style.surface
        />
        <NativeView
          style={Style.Array([
            color === #outlined ? Ui.pxSm : Ui.pxMd,
            Ui.pySm,
            Style.Object(
              dict{
                "maxWidth": JsValue.toUnknown(
                  `min(${Float.toString(maxWidth)}px, calc(100vw - ${Float.toString(
                      TooltipStyle.minEdgeSpace * 2.0,
                    )}px))`,
                ),
              },
            ),
          ])}
        >
          {children}
        </NativeView>
      </RadixPopover.Content>
    </RadixPopover.Portal>
  }
}

module BubbleTextView = {
  @react.componentWithProps
  let make = ({children, label}: TooltipTypes.content) => {
    let theme = Ui.useTheme()
    let {color} = React.useContext(tooltipContext)
    let style = TooltipStyle.getTooltipStyle(theme, color)
    <ContentView label>
      <NativeView style={Style.Array([Ui.gapXs])}>
        <Typography
          style={Style.Array([
            Ui.textSm,
            Ui.leadingSnug,
            Style.Object(dict{"color": JsValue.toUnknown(style.text)}),
          ])}
        >
          {children}
        </Typography>
      </NativeView>
    </ContentView>
  }
}

let \"SheetCompatProvider" = SheetCompatProviderView.make
let \"Provider" = SheetCompatProviderView.make
let \"Outer" = OuterView.make
let \"Target" = TargetView.make
let \"Content" = ContentView.make
let \"BubbleText" = BubbleTextView.make
