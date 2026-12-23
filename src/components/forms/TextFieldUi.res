module Root = {
  type props = {children: React.element}
  @module("#/components/forms/TextField") external make: React.component<props> = "Root"
}

module Icon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/forms/TextField") external make: React.component<props> = "Icon"
}

@module("#/components/forms/TextField")
external rawInput: React.component<dict<unknown>> = "Input"
