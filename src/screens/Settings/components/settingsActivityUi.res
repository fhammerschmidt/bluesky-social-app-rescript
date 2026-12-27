module Style = NativeStyle

type declaration = {allowSubscriptions: option<string>}
type declarationData = {value: declaration}
type declarationQuery = {data: declarationData, isPending: bool, isError: bool}

@module("#/state/queries/ActivitySubscriptionsQueries")
external useNotificationDeclarationQuery: unit => declarationQuery =
  "useNotificationDeclarationQuery"

type declarationUpdate = {@as("$type") tag: string, allowSubscriptions: option<string>}
type declarationMutation = {mutate: declarationUpdate => unit}

@module("#/state/queries/ActivitySubscriptionsQueries")
external useNotificationDeclarationMutation: unit => declarationMutation =
  "useNotificationDeclarationMutation"

module RadioGroup = {
  type props = {
    @as("type") kind: [#radio],
    label: string,
    values: array<option<string>>,
    onChange: array<string> => unit,
    disabled?: bool,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module Radio = {
  @module("#/components/forms/Toggle")
  external make: React.component<SettingsScreenUi.emptyProps> = "Radio"
}

module RadioItem = {
  type props = {name: string, label: string, style: Style.t, children: React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Error = {
  type props = {@as("type") kind: [#error], children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

@module("#/alf") @scope("atoms") external ptMd: Style.t = "pt_md"
@module("#/alf") @scope("atoms") external pt5xl: Style.t = "pt_5xl"
@module("#/alf") @scope("atoms") external pyXs: Style.t = "py_xs"
