type meta = {isNoPwi: bool, allowOverride: bool}

type context = {
  isContentVisible: bool,
  setIsContentVisible: bool => unit,
  info: UseModerationCauseDescription.description,
  showInfoDialog: unit => unit,
  meta: meta,
}

type outerProps = {
  modui: Nullable.t<Bindings.ProfileModeration.ui>,
  isContentVisibleInitialState?: bool,
  allowOverride?: bool,
  children?: React.element,
}

type childrenProps = {children: React.element}
let useHider: unit => context
let \"Outer": React.component<outerProps>
let \"Content": React.component<childrenProps>
let \"Mask": React.component<childrenProps>
