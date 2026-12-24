module Style = Bindings.NativeStyle
type props = {url: string, children: React.element}
type border = {color: option<string>, width: float}
type tooltipStyle = {surface: string, border: border}

@module("#/components/Tooltip/const")
external getTooltipStyle: (RescriptUi.theme, [#default]) => tooltipStyle = "getTooltipStyle"

@module("#/components/Tooltip/const") external arrowSize: float = "ARROW_SIZE"
@module("#/components/Tooltip/const") external minEdgeSpace: float = "MIN_EDGE_SPACE"

let make = React.component(({url, children}: props) => {
  let t = RescriptUi.useTheme()
  let style = getTooltipStyle(t, #default)
  <Bindings.RadixTooltip.Provider delayDuration=200.>
    <Bindings.RadixTooltip.Root>
      <Bindings.RadixTooltip.Trigger asChild=true>
        <Bindings.NativeView>{children}</Bindings.NativeView>
      </Bindings.RadixTooltip.Trigger>
      <Bindings.RadixTooltip.Portal>
        <Bindings.RadixTooltip.Content
          side=#top
          sideOffset=4.
          collisionPadding=minEdgeSpace
          style={RescriptUi.flattenToCSS([
            RescriptUi.roundedSm,
            RescriptUi.pxMd,
            RescriptUi.pySm,
            Style.Object(
              dict{
                "backgroundColor": Bindings.JsValue.toUnknown(style.surface),
                "borderColor": Bindings.JsValue.toUnknown(style.border.color),
                "borderWidth": Bindings.JsValue.toUnknown(style.border.width),
                "borderStyle": Bindings.JsValue.toUnknown("solid"),
                "maxWidth": Bindings.JsValue.toUnknown(360.),
                "boxShadow": Bindings.JsValue.toUnknown(
                  `0 0 24px ${RescriptUi.alpha(t.palette->RescriptUi.black, 0.2)}`,
                ),
              },
            ),
          ])}
        >
          <LinkDestination url />
          <Bindings.RadixTooltip.Arrow
            width=arrowSize height={arrowSize /. 2.} fill={style.surface}
          />
        </Bindings.RadixTooltip.Content>
      </Bindings.RadixTooltip.Portal>
    </Bindings.RadixTooltip.Root>
  </Bindings.RadixTooltip.Provider>
})

let \"LinkHoverPreview" = make
