module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type profile = {did: string}

@unboxed
type author = Did(string) | Profile(profile)

type props = {parentAuthor: option<author>, isParentBlocked?: bool, isParentNotFound?: bool}
type account = {did: string}
type session = {currentAccount?: account}
@module("#/state/session") external useSession: unit => session = "useSession"

module ProfileHoverCard = {
  type props = {did: string, children?: React.element}

  @module("#/components/ProfileHoverCard")
  external make: React.component<props> = "ProfileHoverCard"
}

module UserInfoText = {
  type props = {did: string, attr: string, style: Style.t}
  @module("#/view/com/util/UserInfoText") external make: React.component<props> = "UserInfoText"
}

let \"PostRepliedTo" = React.component((props: props) => {
  let t = Ui.useTheme()
  let {?currentAccount} = useSession()
  let textStyle = Style.Array([
    Ui.textSm,
    Style.Object(t.atoms.text_contrast_medium),
    Ui.leadingSnug,
  ])
  let label = if props.isParentBlocked->Option.getOr(false) {
    Some(Lingui.trans(Lingui.msg({message: "Replied to a blocked post", context: "description"})))
  } else if props.isParentNotFound->Option.getOr(false) {
    Some(Lingui.trans(Lingui.msg({message: "Replied to a post", context: "description"})))
  } else {
    switch props.parentAuthor {
    | None => None
    | Some(author) if !Bindings.JsValue.isTruthy(author) => None
    | Some(author) =>
      let did = switch author {
      | Did(did) => did
      | Profile(profile) => profile.did
      }
      let isMe = currentAccount->Option.map(account => account.did == did)->Option.getOr(false)
      Some(
        isMe
          ? Lingui.trans(Lingui.msg({message: "Replied to you", context: "description"}))
          : Lingui.transWithComponents(
              Lingui.msg({message: "Replied to <0><1/></0>", context: "description"}),
              dict{
                "0": <ProfileHoverCard did />,
                "1": <UserInfoText did attr="displayName" style=textStyle />,
              },
            ),
      )
    }
  }
  switch label {
  | None => React.null
  | Some(label) =>
    <Ui.Text style={Style.Array([Ui.pbXs, textStyle])} numberOfLines=1.0>{label}</Ui.Text>
  }
})

let make = \"PostRepliedTo"
