module RenderButton = {
  type props = {
    testID: string,
    style: NativeStyle.t,
    onPress?: unit => unit,
    label: string,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}
