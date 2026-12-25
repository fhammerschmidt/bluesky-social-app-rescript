type size = [#sm | #lg]
type commonProps = {size?: size}
type rowProps = {size?: size, style?: Bindings.NativeStyle.t, children: React.element}

type labelProps = {
  cause: UseModerationCauseDescription.cause,
  size?: size,
  disableDetailsDialog?: bool,
  noBg?: bool,
}

type labelBaseProps = {
  label: string,
  cta?: string,
  onPress: unit => unit,
  disabled?: bool,
  noBg?: bool,
  icon?: React.element,
  size?: size,
}

let \"Row": React.component<rowProps>
let \"Label": React.component<labelProps>
let \"LabelBase": React.component<labelBaseProps>
let \"FollowsYou": React.component<commonProps>
let \"MutedOnlyReposts": React.component<commonProps>
