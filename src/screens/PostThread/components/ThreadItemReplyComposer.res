module Style = NativeStyle

type props = {}

let \"ThreadItemReplyComposerSkeleton" = React.component((_props: props) => {
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  if !gtMobile {
    React.null
  } else {
    <NativeView
      style={Style.Array([
        RescriptUi.pxSm,
        RescriptUi.pyXs,
        RescriptUi.borderT,
        Style.Object(theme.atoms.border_contrast_low),
      ])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          RescriptUi.pxSm,
          RescriptUi.pySm,
        ])}
      >
        <Skeleton.Round size=24.0 />
        <Skeleton.TextLine
          style={Style.Array([
            RescriptUi.textMd,
            Style.Object(dict{"maxWidth": JsValue.toUnknown(119)}),
          ])}
        />
      </NativeView>
    </NativeView>
  }
})

let make = \"ThreadItemReplyComposerSkeleton"
