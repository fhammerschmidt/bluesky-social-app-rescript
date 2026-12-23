// Actual groups have senders; the shared private tab shape also supports the synthetic All tab.
type reaction = {
  key: string,
  value: string,
  senders?: array<DmLexicon.sender>,
  mutable count: float,
}

type props = {
  control: BadgeUi.dialogControl,
  relatedProfiles: Util.relatedProfiles,
  message: DmLexicon.message,
  onClose?: unit => unit,
}

let groupReactions: Nullable.t<array<DmLexicon.reaction>> => array<reaction>
let \"ReactionsDialog": React.component<props>
