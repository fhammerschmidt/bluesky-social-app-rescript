type props = {
  control: BadgeUi.dialogControl,
  convoId: string,
  did: string,
  onAfterSubmit?: unit => unit,
}

type subject = {convoId: string, did: string}

module ReportDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    subject: subject,
    onAfterSubmit: option<unit => unit>,
  }

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}

let \"ReportConversationDialog" = (props: props) =>
  React.jsx(
    ReportDialog.make,
    {
      control: props.control,
      subject: {convoId: props.convoId, did: props.did},
      onAfterSubmit: props.onAfterSubmit,
    },
  )

let \"ReportConversationDialog" = React.component(\"ReportConversationDialog")

let make = \"ReportConversationDialog"
