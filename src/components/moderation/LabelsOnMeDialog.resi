type props = {
  control: BadgeUi.dialogControl,
  labels: array<UseLabelInfo.label>,
  @as("type") kind: [#account | #content],
}

let \"LabelsOnMeDialog": React.component<props>
let make: React.component<props>
let useLabelsOnMeDialogControl: unit => BadgeUi.dialogControl
