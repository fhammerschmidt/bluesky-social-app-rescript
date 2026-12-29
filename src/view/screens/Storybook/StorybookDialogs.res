module Style = NativeStyle
module Ui = RescriptUi

type triggerPresentation = {
  style: Style.t,
  label: string,
  color: Button.color,
  variant: Button.variant,
  size: Button.size,
}

// Preserve the menu's foreign host spread, including the native ref or
// Radix accessibility fields, with the original presentation-before-host order.
@val @scope("Object")
external menuButtonProps: (
  @as(json`{}`) _,
  triggerPresentation,
  'host,
  {children: React.element},
) => Button.nodeProps = "assign"

let menuButton = host =>
  React.jsx(
    Button.make,
    menuButtonProps(
      {style: Ui.mt2xl, label: "Open menu", color: #primary, variant: #solid, size: #large},
      host,
      {children: <Button.Text>{React.string("Open Menu")}</Button.Text>},
    ),
  )

module ActionButton = {
  @react.component
  let make = (~label, ~variant, ~color, ~onPress, ~children) =>
    <Button label variant color size=#small onPress>
      <Button.Text>{React.string(children)}</Button.Text>
    </Button>
}

let logClose = () => Console.log("close callback")

@react.component
let make = () => {
  let scrollable = Dialog.useDialogControl()
  let basic = Dialog.useDialogControl()
  let prompt = Prompt.usePromptControl()
  let withMenu = Dialog.useDialogControl()
  let testDialog = Dialog.useDialogControl()
  let {?closeAllDialogs} = DialogStateContext.useDialogStateControlContext()
  let unmountTestDialog = Dialog.useDialogControl()
  let (reducedMotionEnabled, setReducedMotionEnabled) = React.useState(() => None)
  let (shouldRenderUnmountTest, setShouldRenderUnmountTest) = React.useState(() => false)
  let unmountTestInterval = React.useRef(None)
  let onUnmountTestStartPressWithClose = _ => {
    setShouldRenderUnmountTest(_ => true)
    Timer.setTimeout(() => DialogTypes.openControl(unmountTestDialog), 1000.)->ignore
    Timer.setTimeout(() => DialogTypes.closeControl(unmountTestDialog), 4950.)->ignore
    Timer.setInterval(() => setShouldRenderUnmountTest(prev => !prev), 5000.)->ignore
  }
  let onUnmountTestStartPressWithoutClose = _ => {
    setShouldRenderUnmountTest(_ => true)
    Timer.setTimeout(() => DialogTypes.openControl(unmountTestDialog), 1000.)->ignore
    Timer.setInterval(() => setShouldRenderUnmountTest(prev => !prev), 5000.)->ignore
  }
  let onUnmountTestEndPress = _ => {
    setShouldRenderUnmountTest(_ => false)
    Timer.clearOptionalInterval(unmountTestInterval.current)
  }
  let dialogStyle = Style.Array([Ui.relative, Ui.gapMd, Ui.wFull])
  <NativeView style={Style.Array([Ui.gapMd])}>
    <ActionButton
      variant=#outline
      color=#secondary
      label="Open basic dialog"
      onPress={_ => {
        DialogTypes.openControl(scrollable)
        DialogTypes.openControl(prompt)
        DialogTypes.openControl(basic)
        DialogTypes.openControl(withMenu)
      }}
    >
      {"Open all dialogs"}
    </ActionButton>
    <ActionButton
      variant=#outline
      color=#secondary
      label="Open basic dialog"
      onPress={_ => DialogTypes.openControl(scrollable)}
    >
      {"Open scrollable dialog"}
    </ActionButton>
    <ActionButton
      variant=#outline
      color=#secondary
      label="Open basic dialog"
      onPress={_ => DialogTypes.openControl(basic)}
    >
      {"Open basic dialog"}
    </ActionButton>
    <ActionButton
      variant=#outline
      color=#primary
      label="Open dialog with menu in it"
      onPress={_ => DialogTypes.openControl(withMenu)}
    >
      {"Open dialog with menu in it"}
    </ActionButton>
    <ActionButton
      variant=#solid
      color=#primary
      label="Open prompt"
      onPress={_ => DialogTypes.openControl(prompt)}
    >
      {"Open prompt"}
    </ActionButton>
    <ActionButton
      variant=#solid color=#primary label="one" onPress={DialogTypes.openFromGesture(testDialog)}
    >
      {"Open Tester"}
    </ActionButton>
    <ActionButton
      variant=#solid color=#primary label="two" onPress=onUnmountTestStartPressWithClose
    >
      {"Start Unmount Test With `.close()` call"}
    </ActionButton>
    <ActionButton
      variant=#solid color=#primary label="two" onPress=onUnmountTestStartPressWithoutClose
    >
      {"Start Unmount Test Without `.close()` call"}
    </ActionButton>
    <ActionButton variant=#solid color=#primary label="two" onPress=onUnmountTestEndPress>
      {"End Unmount Test"}
    </ActionButton>
    <Button
      variant=#solid
      color=#primary
      size=#small
      label="two"
      onPress={_ => {
        let value = NativeSystemUi.getIsReducedMotionEnabled()
        setReducedMotionEnabled(_ => Some(value))
      }}
    >
      <Button.Text>
        {React.string("Is reduced motion enabled?: (")}
        {React.string(reducedMotionEnabled->Option.mapOr("undefined", Bool.toString))}
        {React.string(")")}
      </Button.Text>
    </Button>
    <Prompt.OuterView control=prompt>
      <Prompt.TitleTextView>{React.string("This is a prompt")}</Prompt.TitleTextView>
      <Prompt.DescriptionTextView>
        {React.string(
          "This is a generic prompt component. It accepts a title and a description, as well as two actions.",
        )}
      </Prompt.DescriptionTextView>
      <Prompt.ActionsView>
        <Prompt.CancelView />
        <Prompt.ActionView cta="Confirm" onPress={_ => ()} />
      </Prompt.ActionsView>
    </Prompt.OuterView>
    <Dialog.OuterView control=basic>
      <Dialog.InnerView label="test">
        <Typography.H3View nativeID="dialog-title">{React.string("Dialog")}</Typography.H3View>
        <Typography.Paragraph nativeID="dialog-description">
          {React.string("A basic dialog")}
        </Typography.Paragraph>
      </Dialog.InnerView>
    </Dialog.OuterView>
    <Dialog.OuterView control=withMenu>
      <Dialog.InnerView label="test">
        <Typography.H3View nativeID="dialog-title">
          {React.string("Dialog with Menu")}
        </Typography.H3View>
        <Menu.RootView>
          <Menu.TriggerView label="Open menu">
            {trigger =>
              switch trigger {
              | MenuTypes.Native({props}) => menuButton(props)
              | Web({props}) => menuButton(props)
              }}
          </Menu.TriggerView>
          <Menu.OuterView>
            <Menu.GroupView>
              <Menu.ItemView label="Item 1" onPress={_ => Console.log("item 1")}>
                <Menu.ItemTextView>{React.string("Item 1")}</Menu.ItemTextView>
              </Menu.ItemView>
              <Menu.ItemView label="Item 2" onPress={_ => Console.log("item 2")}>
                <Menu.ItemTextView>{React.string("Item 2")}</Menu.ItemTextView>
              </Menu.ItemView>
            </Menu.GroupView>
          </Menu.OuterView>
        </Menu.RootView>
      </Dialog.InnerView>
    </Dialog.OuterView>
    <Dialog.OuterView control=scrollable>
      <Dialog.ScrollableInnerView
        accessibilityDescribedBy="dialog-description" accessibilityLabelledBy="dialog-title"
      >
        <NativeView style=dialogStyle>
          <Typography.H3View nativeID="dialog-title">{React.string("Dialog")}</Typography.H3View>
          <Typography.Paragraph nativeID="dialog-description">
            {React.string("A scrollable dialog with an input within it.")}
          </Typography.Paragraph>
          <Dialog.InputView value="" onChangeText={_ => ()} label="Type here" />
          <Button
            variant=#outline
            color=#secondary
            size=#small
            onPress=?{closeAllDialogs->Option.map(close => _ => close()->ignore)}
            label="Close all dialogs"
          >
            <Button.Text>{React.string("Close all dialogs")}</Button.Text>
          </Button>
          <NativeView style={Style.Object(dict{"height": JsValue.toUnknown(1000.)})} />
          <NativeView style={Style.Array([Ui.flexRow, Ui.justifyEnd])}>
            <ActionButton
              variant=#outline
              color=#primary
              label="Open basic dialog"
              onPress={_ => scrollable.close(Some(() => Console.log("CLOSED")))}
            >
              {"Close dialog"}
            </ActionButton>
          </NativeView>
        </NativeView>
      </Dialog.ScrollableInnerView>
    </Dialog.OuterView>
    <Dialog.OuterView control=testDialog>
      <Dialog.ScrollableInnerView
        accessibilityDescribedBy="dialog-description" accessibilityLabelledBy="dialog-title"
      >
        <NativeView style=dialogStyle>
          <Typography.TextView>
            {React.string(
              "Watch the console logs to test each of these dialog edge cases. Functionality should be consistent across both native and web. If not then *sad face* something is wrong.",
            )}
          </Typography.TextView>
          <ActionButton
            variant=#outline
            color=#primary
            label="Close It"
            onPress={_ => testDialog.close(Some(logClose))}
          >
            {"Normal Use (Should just log)"}
          </ActionButton>
          <ActionButton
            variant=#outline
            color=#primary
            label="Close It"
            onPress={_ => {
              testDialog.close(Some(logClose))
              Timer.setTimeout(() => DialogTypes.openControl(testDialog), 100.)->ignore
            }}
          >
            {"Calls `.open()` in 100ms (Should log when the animation switches to open)"}
          </ActionButton>
          <ActionButton
            variant=#outline
            color=#primary
            label="Close It"
            onPress={_ => {
              Timer.setTimeout(() => DialogTypes.openControl(testDialog), 2000.)->ignore
              testDialog.close(Some(logClose))
            }}
          >
            {"Calls `.open()` in 2000ms (Should log after close animation and not log on open)"}
          </ActionButton>
          <ActionButton
            variant=#outline
            color=#primary
            label="Close It"
            onPress={_ => {
              testDialog.close(Some(logClose))
              Timer.setTimeout(
                () => testDialog.close(Some(() => Console.log("close callback after 100ms"))),
                100.,
              )->ignore
            }}
          >
            {"Calls `.close()` then again in 100ms (should log twice)"}
          </ActionButton>
          <ActionButton
            variant=#outline
            color=#primary
            label="Close It"
            onPress={_ => {
              testDialog.close(Some(logClose))
              testDialog.close(Some(() => Console.log("close callback 2")))
            }}
          >
            {"Call `close()` twice immediately (should just log twice)"}
          </ActionButton>
          <ActionButton
            variant=#outline
            color=#primary
            label="Close It"
            onPress={_ => {
              Console.log("Step 1")
              testDialog.close(Some(() => Console.log("Step 3")))
              Console.log("Step 2")
            }}
          >
            {"Log before `close()`, after `close()` and in the `close()` callback. Should be an order of 1 2 3"}
          </ActionButton>
        </NativeView>
      </Dialog.ScrollableInnerView>
    </Dialog.OuterView>
    {shouldRenderUnmountTest
      ? <Dialog.OuterView control=unmountTestDialog>
          <Dialog.InnerView label="test">
            <Typography.H3View nativeID="dialog-title">
              {React.string("Unmount Test Dialog")}
            </Typography.H3View>
            <Typography.Paragraph nativeID="dialog-description">
              {React.string("Will unmount in about 5 seconds")}
            </Typography.Paragraph>
          </Dialog.InnerView>
        </Dialog.OuterView>
      : React.null}
  </NativeView>
}

let \"Dialogs" = make
