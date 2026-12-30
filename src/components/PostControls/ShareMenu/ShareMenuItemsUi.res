type navigation
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
type chatParams = {conversation: string, embed: string, embedSource: [#chatSearch]}
@send external navigateChat: (navigation, [#MessagesConversation], chatParams) => unit = "navigate"
@module("#/env") external isWeb: bool = "IS_WEB"

module ItemIcon = {
  type props = {icon: TEMPLATE.icon, position: [#right]}
  @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
}

module LabelText = {
  type props = {style: NativeStyle.t, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "LabelText"
}
