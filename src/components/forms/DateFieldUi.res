module DialogOuter = {
  type props = {
    control: BadgeUi.dialogControl,
    testID?: string,
    nativeOptions: BadgeUi.DialogOuter.nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogScrollableInner = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module DialogHandle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}
