module Style = NativeStyle
module Ui = RescriptUi

type sample = SetString | RemoveString | SetBool | SetNumber | AddToSet | RemoveFromSet

let sampleActions = [
  ("setStringBtn", "Set String", SetString),
  ("removeStringBtn", "Remove String", RemoveString),
  ("setBoolBtn", "Set Bool", SetBool),
  ("setNumberBtn", "Set Number", SetNumber),
  ("addToSetBtn", "Add to Set", AddToSet),
  ("removeFromSetBtn", "Remove from Set", RemoveFromSet),
]

let run = action =>
  switch action {
  | SetString =>
    ExpoSwissArmy.removeValue("testerString")
    ExpoSwissArmy.setValue("testerString", Text("Hello"))
    let value = ExpoSwissArmy.getString("testerString")
    Console.log(JsObject.stringify(JsValue.toUnknown(value)))
    JsValue.toString(value)
  | RemoveString =>
    ExpoSwissArmy.removeValue("testerString")
    JsValue.toString(ExpoSwissArmy.getString("testerString"))
  | SetBool =>
    ExpoSwissArmy.removeValue("testerBool")
    ExpoSwissArmy.setValue("testerBool", Boolean(true))
    JsValue.toString(ExpoSwissArmy.getBool("testerBool"))
  | SetNumber =>
    ExpoSwissArmy.removeValue("testerNumber")
    ExpoSwissArmy.setValue("testerNumber", Number(123.))
    JsValue.toString(ExpoSwissArmy.getNumber("testerNumber"))
  | AddToSet =>
    ExpoSwissArmy.removeFromSet("testerSet", "Hello!")
    ExpoSwissArmy.addToSet("testerSet", "Hello!")
    JsValue.toString(ExpoSwissArmy.setContains("testerSet", "Hello!"))
  | RemoveFromSet =>
    ExpoSwissArmy.removeFromSet("testerSet", "Hello!")
    JsValue.toString(ExpoSwissArmy.setContains("testerSet", "Hello!"))
  }

type props = {}

module Tester = {
  @react.componentWithProps
  let make = (_: props) => {
    let (currentTestOutput, setCurrentTestOutput) = ReactState.useStringState("")
    <NativeView style={Style.Array([Ui.flex1])}>
      <NativeView>
        <Typography.TextView testID="testOutput">
          {React.string(currentTestOutput)}
        </Typography.TextView>
      </NativeView>
      <NativeView style={Style.Array([Ui.flexWrap])}>
        {sampleActions
        ->Array.map(((testID, title, action)) =>
          <Button.Async
            key=testID
            label="btn"
            testID
            style={Style.Array([Ui.selfCenter])}
            variant=#solid
            color=#primary
            size=#small
            onPress={async () => setCurrentTestOutput(run(action))}
          >
            <Button.Text>{React.string(title)}</Button.Text>
          </Button.Async>
        )
        ->React.array}
      </NativeView>
    </NativeView>
  }
}

let make = Tester.make
let \"SharedPreferencesTester" = make

module Screen = {
  @react.componentWithProps
  let make = (_: props) =>
    <Layout.ScreenView>
      <Views.ScrollViewComponent
        contentContainerStyle={Style.Object(dict{"backgroundColor": JsValue.toUnknown("red")})}
      >
        <Tester />
      </Views.ScrollViewComponent>
    </Layout.ScreenView>
}

let \"SharedPreferencesTesterScreen" = Screen.make
