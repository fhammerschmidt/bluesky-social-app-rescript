type props = {
  view: RescriptAtproto.Graph.listView,
  showPinButton?: bool,
  style?: Bindings.NativeStyle.t,
}

let make: React.component<props>
let \"Default": React.component<props>
let \"Link": React.component<dict<unknown>>
type hrefProps = {list: RescriptAtproto.Graph.listView}
let createProfileListHref: hrefProps => string

type titleProps = {
  title: string,
  creator?: Bindings.ProfileModeration.view,
  purpose?: string,
  modUi?: Bindings.ProfileModeration.ui,
}

let \"TitleAndByline": React.component<titleProps>

module Byline: {
  let make: React.component<titleProps>
}

let \"Avatar": React.component<FeedCard.avatarProps>
let \"AvatarPlaceholder": React.component<FeedCard.avatarPlaceholderProps>
let \"Description": React.component<dict<unknown>>
let \"Header": React.component<FeedCard.childrenProps>
let \"Outer": React.component<FeedCard.childrenProps>
let \"SaveButton": React.component<dict<unknown>>
let \"TitleAndBylinePlaceholder": React.component<FeedCard.titlePlaceholderProps>
