type props = RepostButtonMenu.props

type dialogProps = {
  isReposted: bool,
  onRepost: unit => unit,
  onQuote: unit => unknown,
  embeddingDisabled: bool,
}

let \"RepostButtonDialog": React.component<props>
let make: React.component<props>
let \"RepostButtonDialogInner": React.component<dialogProps>
