type props = {view: RescriptAtproto.Graph.listView, showPinButton?: bool}
let make: React.component<props>
let \"Default": React.component<props>
let \"Link": React.component<dict<unknown>>
type hrefProps = {list: RescriptAtproto.Graph.listView}
let createProfileListHref: hrefProps => string

type titleProps = {
  title: string,
  creator: Nullable.t<Bindings.ProfileModeration.view>,
  purpose?: string,
  modUi: Nullable.t<Bindings.ProfileModeration.ui>,
}

let \"TitleAndByline": React.component<titleProps>
type avatarProps = {src: Nullable.t<string>, size?: float}
type avatarPlaceholderProps = {size?: float}
type descriptionProps = {description: Nullable.t<string>}
type childrenProps = {children: React.element}
type saveButtonProps = {view: RescriptAtproto.Graph.listView, pin?: bool}
type titlePlaceholderProps = {creator?: bool}
let \"Avatar": React.component<avatarProps>
let \"AvatarPlaceholder": React.component<avatarPlaceholderProps>
let \"Description": React.component<descriptionProps>
let \"Header": React.component<childrenProps>
let \"SaveButton": React.component<saveButtonProps>
let \"TitleAndBylinePlaceholder": React.component<titlePlaceholderProps>
let \"Outer": React.component<childrenProps>
