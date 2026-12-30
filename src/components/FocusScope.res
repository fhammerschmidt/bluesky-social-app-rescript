module Style = NativeStyle

type props = {children: React.element}
type childRef = {ref: React.ref<Null.t<NativeView.node>>}

module Noop = {
  @react.component
  let make = () =>
    <NativeControls.AccessibleText
      accessible=false
      style={Style.Object(
        dict{
          "height": JsValue.toUnknown(1.0),
          "opacity": JsValue.toUnknown(0.0),
        },
      )}
    >
      {React.string(" ")}
    </NativeControls.AccessibleText>
}

module FocusTrap = {
  @react.componentWithProps
  let make = ({children}: props) => {
    let child = React.useRef(Null.null)
    let decoratedChildren = React.useMemo1(() =>
      React.Children.toArray(children)->Array.mapWithIndex((node, index) => {
        if index == 0 && React.isValidElement(node) {
          if node->ReactElements.props->Dict.get("ref")->Option.isSome {
            JsExn.throw(JsError.make("FocusScope needs to override the ref on its first child."))
          }
          React.cloneElement(node, {ref: child})
        } else {
          node
        }
      })
    , [children])
    let focusNode = React.useCallback0(ref =>
      switch ref {
      | Null.Value(node) =>
        switch NativeView.findNodeHandle(node) {
        | Some(handle) if handle != 0.0 => NativeApi.Accessibility.setAccessibilityFocus(handle)
        | _ => ()
        }
      | Null.Null => ()
      }
    )
    React.useEffect1(() => {
      Timer.setTimeout(() => focusNode(child.current), 1000.0)->ignore
      None
    }, [focusNode])
    let {translate} = Lingui.useLingui()
    let handleAction = (event: NativeEvents.accessibilityActionEvent) =>
      if event.nativeEvent["actionName"] == "activate" {
        focusNode(child.current)
      }
    let actions: array<NativeEvents.accessibilityActionInfo> = [
      {name: "activate", label: "activate"},
    ]
    let hint = translate(
      Lingui.msgTag`Please go back, or activate this element to return to the start of the active content.`,
    )
    <>
      <NativePressable.FocusGuard
        accessible=true
        accessibilityLabel={translate(
          Lingui.msgTag`You've reached the start of the active content.`,
        )}
        accessibilityHint=hint
        accessibilityActions=actions
        onAccessibilityAction=handleAction
      >
        <Noop />
      </NativePressable.FocusGuard>
      <NativeView.ModalFocus accessibilityViewIsModal=true>
        {React.array(decoratedChildren)}
      </NativeView.ModalFocus>
      <NativePressable.FocusGuard
        accessibilityLabel={translate(Lingui.msgTag`You've reached the end of the active content.`)}
        accessibilityHint=hint
        accessibilityActions=actions
        onAccessibilityAction=handleAction
      >
        <Noop />
      </NativePressable.FocusGuard>
    </>
  }
}

@react.componentWithProps
let make = ({children}: props) =>
  if A11y.useA11y().screenReaderEnabled {
    <FocusTrap>{children}</FocusTrap>
  } else {
    children
  }

let \"FocusScope" = make
