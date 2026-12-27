@module("#/state/ShellState") external useTickEveryMinute: bool => float = "useTickEveryMinute"

module Group = {
  type props = {
    @as("type") kind: [#radio],
    label: string,
    disabled: bool,
    values: array<string>,
    onChange: array<string> => unit,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module Item = {
  type renderState = {focused: bool}

  type props = {
    key?: string,
    name: string,
    hitSlop: RescriptUi.hitSlop,
    label: string,
    children: renderState => React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}
