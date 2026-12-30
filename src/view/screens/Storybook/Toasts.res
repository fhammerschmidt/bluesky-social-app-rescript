module Style = NativeStyle
module Ui = RescriptUi

let globe = SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded"
let longMessage = "This is a longer message to test how the toast handles multiple lines of text content."

module DefaultToast = {
  @react.component
  let make = (~content, ~kind=#default) =>
    <Toast.ConfigView id="default-toast" kind>
      <Toast.OuterView>
        <Toast.IconView icon=globe />
        <Toast.TextView>{React.string(content)}</Toast.TextView>
      </Toast.OuterView>
    </Toast.ConfigView>
}

module ToastWithAction = {
  @react.component
  let make = () =>
    <Toast.OuterView>
      <Toast.IconView icon=globe />
      <Toast.TextView>{React.string("This toast has an action button")}</Toast.TextView>
      <Toast.ActionView label="Action" onPress={_ => JsValue.consoleLog("Action clicked!")}>
        {React.string("Action")}
      </Toast.ActionView>
    </Toast.OuterView>
}

module LongToastWithAction = {
  @react.component
  let make = () =>
    <Toast.OuterView>
      <Toast.IconView icon=globe />
      <Toast.TextView>{React.string(longMessage)}</Toast.TextView>
      <Toast.ActionView label="Action" onPress={_ => JsValue.consoleLog("Action clicked!")}>
        {React.string("Action")}
      </Toast.ActionView>
    </Toast.OuterView>
}

type sample = {content: string, kind?: ToastTypes.kind, duration?: float}

let samples: array<sample> = [
  {content: "Hey I'm a toast!"},
  {content: "This toast will disappear after 6 seconds", duration: 6000.},
  {content: longMessage},
  {content: "Success! Yayyyyyyy :)", kind: #success},
  {content: "I'm providing info!", kind: #info},
  {content: "This is a warning toast", kind: #warning},
  {content: "This is an error toast :(", kind: #error},
]

let showSample = ({content, ?kind, ?duration}: sample) => {
  let options = switch (kind, duration) {
  | (None, None) => None
  | (Some(kind), None) => Some({ToastTypes.kind: kind})
  | (None, Some(duration)) => Some({ToastTypes.duration: duration})
  | (Some(kind), Some(duration)) => Some({ToastTypes.kind, duration})
  }
  Toast.show(React.string(content), options)
}

type props = {}

@react.componentWithProps
let make = (_: props) =>
  <NativeView style={Style.Array([Ui.gapMd])}>
    {React.jsx(Typography.\"H1", {children: React.string("Toast Examples")})}
    <NativeView style={Style.Array([Ui.gapMd])}>
      <NativePressable.RoleAction
        accessibilityRole=#button
        onPress={() => Toast.show(<ToastWithAction />, Some({kind: #success}))}
      >
        <ToastWithAction />
      </NativePressable.RoleAction>
      <NativePressable.RoleAction
        accessibilityRole=#button
        onPress={() => Toast.show(<ToastWithAction />, Some({kind: #error}))}
      >
        <ToastWithAction />
      </NativePressable.RoleAction>
      <NativePressable.RoleAction
        accessibilityRole=#button onPress={() => Toast.show(<LongToastWithAction />, None)}
      >
        <LongToastWithAction />
      </NativePressable.RoleAction>
      {React.array(
        samples->Array.map(sample =>
          <NativePressable.RoleAction
            key=sample.content accessibilityRole=#button onPress={() => showSample(sample)}
          >
            <DefaultToast content=sample.content kind=?sample.kind />
          </NativePressable.RoleAction>
        ),
      )}
      <NativePressable.RoleAction
        accessibilityRole=#button
        onPress={() =>
          LegacyToast.show("This is a test of the deprecated API", Some(#"exclamation-circle"))}
      >
        <DefaultToast content="This is a test of the deprecated API" kind=#warning />
      </NativePressable.RoleAction>
    </NativeView>
  </NativeView>

let \"Toasts" = make
