type props = {
  control: BadgeUi.dialogControl,
  host: string,
  identifier: string,
  passwordLength: int,
  onConfirm: unit => unit,
}

let make: React.component<props>
let \"ConfirmHostingProviderDialog": React.component<props>
