type outerProps = {children?: React.element, style?: NativeStyle.t}
type avatarProps = {avatar: Nullable.t<string>}
type titleProps = {value: string}
type descriptionProps = {value?: string, handle: string}
type likeProps = {likeCount: float}
type childrenProps = {children?: React.element}
type defaultProps = {labeler: ProfileModeration.labeler, style?: NativeStyle.t}

type linkProps = {
  labeler: ProfileModeration.labeler,
  children: ReactElements.RenderChild.t<RescriptUi.interaction>,
}

type emptyProps = {}
type errorProps = {error: string}
type labelerProps = {labeler: ProfileModeration.labeler}

type loaderProps = {
  did: string,
  loading?: React.component<emptyProps>,
  error?: React.component<errorProps>,
  component: React.component<labelerProps>,
}

let \"Outer": React.component<outerProps>
let \"Avatar": React.component<avatarProps>
let \"Title": React.component<titleProps>
let \"Description": React.component<descriptionProps>
let \"RegionalNotice": React.component<emptyProps>
let \"LikeCount": React.component<likeProps>
let \"Content": React.component<childrenProps>
let \"Default": React.component<defaultProps>
let \"Link": React.component<linkProps>
let \"DefaultSkeleton": React.component<emptyProps>
let \"Loader": React.component<loaderProps>
