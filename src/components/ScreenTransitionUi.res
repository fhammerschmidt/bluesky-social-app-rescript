type props = {
  direction: [#Forward | #Backward],
  enabledWeb?: bool,
  style?: Bindings.NativeStyle.t,
  children: React.element,
}

@module("#/components/ScreenTransition") external make: React.component<props> = "ScreenTransition"
