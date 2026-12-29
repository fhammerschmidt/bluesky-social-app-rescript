module Ui = RescriptUi
module Style = NativeStyle
let topMargin = 50.
let bottomBarHeight = 61.
@module("react-native") @scope("StyleSheet") external createStyles: 'a => 'a = "create"

let styles = createStyles({
  "container": Style.Object(
    dict{
      "marginTop": JsValue.toUnknown(topMargin),
      "maxWidth": JsValue.toUnknown(600.),
      "width": JsValue.toUnknown("100%"),
      "paddingVertical": JsValue.toUnknown(0.),
      "borderRadius": JsValue.toUnknown(8.),
      "marginBottom": JsValue.toUnknown(0.),
      "borderWidth": JsValue.toUnknown(1.),
      "maxHeight": JsValue.toUnknown("calc(100% - (40px * 2))"),
      "overflow": JsValue.toUnknown("hidden"),
    },
  ),
  "containerMobile": Style.Object(
    dict{
      "borderRadius": JsValue.toUnknown(0.),
      "marginBottom": JsValue.toUnknown(bottomBarHeight),
      "maxHeight": JsValue.toUnknown(
        `calc(100% - ${Float.toString(topMargin + bottomBarHeight)}px)`,
      ),
    },
  ),
})

module Inner = {
  @react.component
  let make = (~state: ShellComposerState.options) => {
    let ref = ShellComposerUi.useComposerCancelRef()
    let theme = Ui.useTheme()
    let {gtMobile} = Breakpoints.useBreakpoints()
    let {reduceMotionEnabled} = Ui.useA11y()
    RadixFocus.useFocusGuards()
    <RadixFocus.Scope loop=true trapped=true asChild=true>
      <RadixFocus.DismissableLayer
        role=#dialog
        ariaModal=true
        style={Style.Object(
          Ui.flattenStyleObject(
            Style.Array([
              Style.Object(dict{"position": JsValue.toUnknown("fixed")}),
              Ui.inset0,
              Ui.z10,
              Style.Object(dict{"backgroundColor": JsValue.toUnknown("#000c")}),
              Ui.flex,
              Ui.flexCol,
              Ui.alignCenter,
              !reduceMotionEnabled ? Ui.fadeIn : Style.False,
            ]),
          ),
        )}
        onFocusOutside=RadixFocus.DismissableLayer.preventDefault
        onInteractOutside=RadixFocus.DismissableLayer.preventDefault
        onDismiss={() => ShellComposerUi.cancel(ref)}
      >
        <NativeView
          style={Style.Array([
            styles["container"],
            !gtMobile ? styles["containerMobile"] : Style.False,
            Style.Object(theme.atoms.bg),
            Style.Object(theme.atoms.border_contrast_medium),
            !reduceMotionEnabled
              ? Style.Array([
                  Ui.zoomFadeIn,
                  Style.Object(dict{"animationDelay": JsValue.toUnknown(0.1)}),
                  Style.Object(dict{"animationFillMode": JsValue.toUnknown("backwards")}),
                ])
              : Style.False,
          ])}
        >
          {switch state.editPost {
          | Some(post) => <EditPostComposer post cancelRef=Some(ref) />
          | None =>
            <ShellComposerUi.ComposePost
              cancelRef=ref
              replyTo=state.replyTo
              quote=state.quote
              quoteUri=state.quoteUri
              onPost=state.onPost
              onPostSuccess=state.onPostSuccess
              mention=state.mention
              text=state.text
              topic=state.topic
              imageUris=state.imageUris
              openGallery=?state.openGallery
            />
          }}
        </NativeView>
      </RadixFocus.DismissableLayer>
    </RadixFocus.Scope>
  }
}

@react.component
let make = () =>
  switch ShellComposerState.useComposerState() {
  | None => React.null
  | Some(state) =>
    <>
      <RadixFocus.RemoveScrollBar />
      <Inner state />
    </>
  }

let \"Composer" = make
