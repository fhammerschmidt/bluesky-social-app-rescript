module Lingui = Bindings.Lingui

type props = {
  value: AdvancedSearchUtils.fromFilter,
  onChange: AdvancedSearchUtils.fromFilter => unit,
}

let \"FromDropdown" = React.component((props: props) => {
  let {translate: l} = Lingui.useLingui()
  let options: array<AdvancedSearchDropdown.item<AdvancedSearchUtils.fromFilter>> = [
    {value: #anyone, label: l(Lingui.msg({message: "No author filter"}))},
    {
      value: #following,
      label: l(Lingui.msg({message: "People I follow", context: "display posts made by"})),
    },
    {value: #me, label: l(Lingui.msg({message: "Me"}))},
  ]
  let currentLabel = switch options->Array.find(option => option.value === props.value) {
  | Some(option) => option.label
  | None => l(Lingui.msg({message: "No author filter"}))
  }
  AdvancedSearchDropdown.render(
    ~value=props.value,
    ~onChange=props.onChange,
    ~options,
    ~currentLabel,
    ~label=l(
      Lingui.msg({
        message: Lingui.macroTemplate`Filter by author (currently: ${Lingui.Text(currentLabel)})`,
      }),
    ),
    ~keyOf=value => (value :> string),
  )
})
