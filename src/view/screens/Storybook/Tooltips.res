module Style = NativeStyle
module Ui = RescriptUi

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let (defaultVisible, defaultDispatch) = ReactState.useDataDispatchState(false)
  let (primaryVisible, primaryDispatch) = ReactState.useDataDispatchState(false)
  <NativeView style={Style.Array([Ui.gapMd, Ui.alignStart])}>
    {React.jsx(Typography.\"H1", {children: React.string("Tooltips")})}
    <NativeView style={Style.Array([Ui.flexRow, Ui.gapMd, Ui.alignStart])}>
      <Tooltip.OuterView
        visible=defaultVisible onVisibleChange={ReactState.dispatchValue(defaultDispatch)}
      >
        <Tooltip.TargetView>
          <Button
            color=#secondary
            size=#small
            label="Toggle default tooltip"
            onPress={_ => ReactState.dispatchUpdate(defaultDispatch)(visible => !visible)}
          >
            <Button.Text>{React.string("Default")}</Button.Text>
          </Button>
        </Tooltip.TargetView>
        <Tooltip.BubbleTextView label="This is a default tooltip.">
          {React.string("This is a default tooltip.")}
        </Tooltip.BubbleTextView>
      </Tooltip.OuterView>
      <Tooltip.OuterView
        color=#primary
        visible=primaryVisible
        onVisibleChange={ReactState.dispatchValue(primaryDispatch)}
      >
        <Tooltip.TargetView>
          <Button
            color=#primary_subtle
            size=#small
            label="Toggle primary tooltip"
            onPress={_ => ReactState.dispatchUpdate(primaryDispatch)(visible => !visible)}
          >
            <Button.Text>{React.string("Primary")}</Button.Text>
          </Button>
        </Tooltip.TargetView>
        <Tooltip.BubbleTextView label="This is a primary tooltip.">
          {React.string("This is a primary tooltip.")}
        </Tooltip.BubbleTextView>
      </Tooltip.OuterView>
    </NativeView>
  </NativeView>
}

let \"Tooltips" = make
