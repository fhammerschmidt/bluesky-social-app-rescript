module Lingui = Bindings.Lingui

type props = {
  value: AdvancedSearchUtils.mediaFilter,
  onChange: AdvancedSearchUtils.mediaFilter => unit,
}

let \"MediaDropdown" = React.component((props: props) => {
  let {translate: l} = Lingui.useLingui()
  let options: array<AdvancedSearchDropdown.item<AdvancedSearchUtils.mediaFilter>> = [
    {value: #all, label: l(Lingui.msg({message: "No media filter"}))},
    {value: #media, label: l(Lingui.msg({message: "Only posts with media"}))},
    {value: #video, label: l(Lingui.msg({message: "Only posts with videos"}))},
  ]
  let currentLabel = switch options->Array.find(option => option.value === props.value) {
  | Some(option) => option.label
  | None => l(Lingui.msg({message: "No media filter"}))
  }
  AdvancedSearchDropdown.render(
    ~value=props.value,
    ~onChange=props.onChange,
    ~options,
    ~currentLabel,
    ~label=l(
      Lingui.msg({
        message: Lingui.macroTemplate`Filter search by media (currently: ${Lingui.Text(
          currentLabel,
        )})`,
      }),
    ),
    ~keyOf=value => (value :> string),
  )
})
