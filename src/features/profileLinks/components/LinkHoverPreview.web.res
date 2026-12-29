module Style = NativeStyle
type props = {url: string, children: React.element}

let make = React.component(({url, children}: props) => {
  let t = RescriptUi.useTheme()
  let style = TooltipStyle.getTooltipStyle(t, #default)
  <RadixTooltip.Provider delayDuration=200.>
    <RadixTooltip.Root>
      <RadixTooltip.Trigger asChild=true>
        <NativeView>{children}</NativeView>
      </RadixTooltip.Trigger>
      <RadixTooltip.Portal>
        <RadixTooltip.Content
          side=#top
          sideOffset=4.
          collisionPadding=TooltipStyle.minEdgeSpace
          style={RescriptUi.flattenToCSS([
            RescriptUi.roundedSm,
            RescriptUi.pxMd,
            RescriptUi.pySm,
            Style.Object(
              dict{
                "backgroundColor": JsValue.toUnknown(style.surface),
                "borderColor": JsValue.toUnknown(style.border.color),
                "borderWidth": JsValue.toUnknown(style.border.width),
                "borderStyle": JsValue.toUnknown("solid"),
                "maxWidth": JsValue.toUnknown(360.),
                "boxShadow": JsValue.toUnknown(
                  `0 0 24px ${RescriptUi.alpha(t.palette->RescriptUi.black, 0.2)}`,
                ),
              },
            ),
          ])}
        >
          <LinkDestination url />
          <RadixTooltip.Arrow
            width=TooltipStyle.arrowSize height={TooltipStyle.arrowSize / 2.0} fill={style.surface}
          />
        </RadixTooltip.Content>
      </RadixTooltip.Portal>
    </RadixTooltip.Root>
  </RadixTooltip.Provider>
})

let \"LinkHoverPreview" = make
