module Style = NativeStyle
open DialogPresentationTypes

module BackdropView = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    let {reduceMotionEnabled} = RescriptUi.useA11y()
    <NativeView style={Style.Object(dict{"opacity": JsValue.toUnknown(0.8)})}>
      <NativeView
        style={Style.Array([
          RescriptUi.fixed,
          RescriptUi.inset0,
          Style.Object(dict{"backgroundColor": JsValue.toUnknown(RescriptUi.black(theme.palette))}),
          whenStyle(!reduceMotionEnabled, RescriptUi.fadeIn),
        ])}
      />
    </NativeView>
  }
}

module Portal = {
  type props = {children: React.element}
  @module("#/components/Portal") external make: React.component<props> = "Portal"
}

module OuterView = {
  @react.componentWithProps
  let make = (
    {control, ?children, ?onOpen, ?onClose, ?preventDismiss, ?webOptions}: outerProps,
  ) => {
    let {translate} = Lingui.useLingui()
    let {gtMobile} = RescriptUi.useBreakpoints()
    let (isOpen, setIsOpen) = ReactState.useBoolState(false)
    let {?setDialogIsOpen} = DialogStateContext.useDialogStateControlContext()
    let setDialogIsOpen = setDialogIsOpen->Option.getOrThrow
    let preventDismiss = preventDismiss->Option.getOr(false)
    let open_ = React.useCallback4(_ => {
      onOpen->Option.forEach(f => f())
      setDialogIsOpen(control.id, true)
      setIsOpen(true)
    }, (setIsOpen, setDialogIsOpen, control.id, onOpen))
    let close = React.useCallback3(callback => {
      setDialogIsOpen(control.id, false)
      setIsOpen(false)
      NativeControl.tryCatchSync(
        () => {
          switch callback {
          | Some(callback) if typeof(callback) === #function =>
            Timer.setTimeoutDefault(callback)->ignore
          | _ => ()
          }
        },
        reason =>
          logWebError("Dialog closeCallback failed", {message: JsPromise.rawMessage(reason)}),
      )
      onClose->Option.forEach(f => f()->ignore)
    }, (control.id, onClose, setDialogIsOpen))
    let pressStartTarget = React.useRef(JsValue.toUnknown(Nullable.null))
    let handleBackgroundPress = React.useCallback3(async event => {
      let startTarget = pressStartTarget.current
      pressStartTarget.current = JsValue.toUnknown(Nullable.null)
      if (
        !(JsValue.isTruthy(startTarget) && startTarget !== JsValue.toUnknown(target(event))) &&
        !preventDismiss
      ) {
        switch webOptions->Option.flatMap(o => o.onBackgroundPress) {
        | Some(handle) => handle(event)->ignore
        | None => close(None)->ignore
        }
      }
    }, (webOptions, close, preventDismiss))
    React.useImperativeHandle2(
      Nullable.make(control.ref),
      () => Nullable.make({DialogTypes.open_, close}),
      (close, open_),
    )
    let context = React.useMemo2((): DialogTypes.context => {
      DialogTypes.close,
      isNativeDialog: false,
      availableWidth: None,
      presentationBottomOffset: 0.0,
      isNativePopover: false,
      nativeSnapPoint: Hidden,
      disableDrag: false,
      preventDismiss,
      setDisableDrag: _ => (),
      isWithinDialog: true,
      isHeightConstrained: false,
      setContentScrollViewTag: _ => (),
    }, (close, preventDismiss))
    if !isOpen {
      React.null
    } else {
      <Portal>
        <ContextProvider value=context>
          <RadixFocus.RemoveScrollBar />
          <NativePressable.PointerPress
            accessibilityHint=None
            accessibilityLabel={translate(Lingui.msg({message: "Close active dialog"}))}
            style=RescriptUi.z10
            onPointerDown={event =>
              pressStartTarget.current = JsValue.toUnknown(pointerTarget(event))}
            onPress=handleBackgroundPress
          >
            <NativeView
              style={Style.Array([
                RescriptUi.web(RescriptUi.fixed),
                RescriptUi.inset0,
                RescriptUi.pxXl,
                webOptions->Option.flatMap(o => o.alignCenter)->Option.getOr(false)
                  ? RescriptUi.justifyCenter
                  : Style.Undefined,
                RescriptUi.alignCenter,
                Style.Object(
                  dict{
                    "overflowY": JsValue.toUnknown("auto"),
                    "paddingVertical": gtMobile
                      ? JsValue.toUnknown("10vh")
                      : JsValue.toUnknown(RescriptUi.paddingTop(RescriptUi.ptXl)),
                  },
                ),
              ])}
            >
              <BackdropView />
              <NativeView
                style={Style.Array([
                  RescriptUi.wFull,
                  RescriptUi.z20,
                  RescriptUi.alignCenter,
                  RescriptUi.web(
                    Style.Object(
                      dict{
                        "minHeight": JsValue.toUnknown("60vh"),
                        "position": JsValue.toUnknown("static"),
                      },
                    ),
                  ),
                ])}
              >
                {childrenOrNull(children)}
              </NativeView>
            </NativeView>
          </NativePressable.PointerPress>
        </ContextProvider>
      </Portal>
    }
  }
}

let \"Outer" = OuterView.make
let \"Backdrop" = BackdropView.make
