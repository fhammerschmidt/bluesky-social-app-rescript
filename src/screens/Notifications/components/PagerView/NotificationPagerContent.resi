type props = {
  children: React.element,
  manageDrawerGesture?: bool,
  scrollEnabled?: bool,
  style?: NativeStyle.t,
  testID?: string,
}

let make: React.component<props>
