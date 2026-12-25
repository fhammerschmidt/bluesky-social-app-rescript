type savedFeedAction = [#save | #unsave | #pin | #unpin]
type savedFeedChange = savedFeedAction => unit

type props = {
  view: RescriptAtproto.FeedView.t,
  onPress?: unit => unit,
  onSavedFeedChange?: savedFeedChange,
}

let make: React.component<props>
let \"Default": React.component<props>
let \"Link": React.component<dict<unknown>>
type hrefProps = {feed: RescriptAtproto.FeedView.t}
let createProfileFeedHref: hrefProps => string

type childrenProps = {children: React.element}
let \"Outer": React.component<childrenProps>
let \"Header": React.component<childrenProps>

module CardOuter: {
  let make: React.component<childrenProps>
}

module CardHeader: {
  let make: React.component<childrenProps>
}

type avatarProps = {src: Nullable.t<string>, size?: float}
let \"Avatar": React.component<avatarProps>

module CardAvatar: {
  let make: React.component<avatarProps>
}

type avatarPlaceholderProps = {size?: float}
let \"AvatarPlaceholder": React.component<avatarPlaceholderProps>

type titleProps = {
  title: string,
  creator: Nullable.t<Bindings.ProfileModeration.view>,
  uri?: string,
}

let \"TitleAndByline": React.component<titleProps>

module Byline: {
  let make: React.component<titleProps>
}

type titlePlaceholderProps = {creator?: bool}
let \"TitleAndBylinePlaceholder": React.component<titlePlaceholderProps>
let \"Description": React.component<dict<unknown>>
type emptyProps = {}
let \"DescriptionPlaceholder": React.component<emptyProps>
type likesProps = {count: float}
let \"Likes": React.component<likesProps>
let \"SaveButton": React.component<dict<unknown>>
