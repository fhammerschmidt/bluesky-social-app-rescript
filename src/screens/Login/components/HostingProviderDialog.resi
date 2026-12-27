type props = {
  control: BadgeUi.dialogControl,
  currentOverride: Null.t<string>,
  isEmail: bool,
  onSelectManual: string => unit,
  onSelectAutomatic: unit => unit,
}

let make: React.component<props>
let \"HostingProviderDialog": React.component<props>
