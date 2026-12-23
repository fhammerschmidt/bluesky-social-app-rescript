module Lingui = Bindings.Lingui

type props = {
  value: AdvancedSearchUtils.repliesFilter,
  onChange: AdvancedSearchUtils.repliesFilter => unit,
}

let \"RepliesDropdown" = React.component((props: props) => {
  let {translate: l} = Lingui.useLingui()
  let options: array<AdvancedSearchDropdown.item<AdvancedSearchUtils.repliesFilter>> = [
    {value: #all, label: l(Lingui.msg({message: "No post filter"}))},
    {value: #none, label: l(Lingui.msg({message: "Only posts"}))},
    {value: #only, label: l(Lingui.msg({message: "Only replies"}))},
  ]
  let currentLabel = switch options->Array.find(option => option.value === props.value) {
  | Some(option) => option.label
  | None => l(Lingui.msg({message: "No post filter"}))
  }
  AdvancedSearchDropdown.render(
    ~value=props.value,
    ~onChange=props.onChange,
    ~options,
    ~currentLabel,
    ~label=l(
      Lingui.msg({
        message: Lingui.macroTemplate`Include posts and/or replies (currently: ${Lingui.Text(
          currentLabel,
        )})`,
      }),
    ),
    ~keyOf=value => (value :> string),
  )
})
