module Style = NativeStyle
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
  <RadixTooltip.Provider delayDuration=200.>
    <RadixTooltip.Root>
      <RadixTooltip.Trigger asChild=true>
        <NativeView>{children}</NativeView>
      </RadixTooltip.Trigger>
      <RadixTooltip.Portal>
        <RadixTooltip.Content
          side=#top
          sideOffset=4.
          collisionPadding=minEdgeSpace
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
          <RadixTooltip.Arrow width=arrowSize height={arrowSize /. 2.} fill={style.surface} />
        </RadixTooltip.Content>
      </RadixTooltip.Portal>
    </RadixTooltip.Root>
  </RadixTooltip.Provider>
})

let \"LinkHoverPreview" = make
