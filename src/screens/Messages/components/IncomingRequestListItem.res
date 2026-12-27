module Style = NativeStyle
module Ui = RescriptUi
module S = DmRequestListUi
module Profile = ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module View = NativeView

module ChatList = {
  let make = ChatListItem.\"ChatListItem"
}

module ItemPortal = {
  let make = ChatListItem.\"ChatListItemPortal".portal
}

type props = {convo: DmLexicon.convo}

let \"IncomingRequestListItem" = ({convo: convoView}: props) => {
  let {currentAccount} = DmInfoPanelUi.useSession()
  let moderationOpts = DmInfoPanelUi.useModerationOpts()
  let convo = Util.parseConvoView(
    convoView,
    currentAccount->Nullable.toOption->Option.map(account => account.did),
  )
  switch (convo, moderationOpts) {
  | (Null.Value(convo), Nullable.Value(moderationOpts)) =>
    let canAcceptRequest =
      convo.kind == #direct || (convo->Util.groupDetails).lockStatus == "unlocked"
    <View style={Style.Array([Ui.relative, Ui.flex1])}>
      <ChatList convo=convo.view showMenu=false>
        {switch convo.primaryMember {
        | Some(profile) if convo.kind == #direct =>
          <View style={Style.Array([RequestUi.ptXs, S.pb2xs])}>
            <RequestUi.KnownFollowers profile moderationOpts minimal=true showIfEmpty=true />
          </View>
        | _ => React.null
        }}
        <S.Spacer
          style={Style.Array([
            Ui.pyLg,
            Ui.wFull,
            Style.Object(dict{"opacity": JsValue.toUnknown(0.)}),
          ])}
          ariaHidden=true
        >
          <Ui.Text style={Style.Array([Ui.textXs, Ui.leadingTight, Ui.fontSemiBold])}>
            {Lingui.trans(
              Lingui.msg({message: "Accept Request", comment: "Accept a chat request"}),
            )}
          </Ui.Text>
        </S.Spacer>
        <ItemPortal>
          <View
            style={Style.Array([
              Ui.absolute,
              S.prMd,
              Ui.wFull,
              Ui.flexRow,
              Ui.alignCenter,
              Ui.gapSm,
              Style.Object(
                dict{
                  "bottom": JsValue.toUnknown(S.spaceMd),
                  "paddingLeft": JsValue.toUnknown(S.spaceLg +. 52. +. S.spaceMd),
                },
              ),
            ])}
          >
            {switch convo.primaryMember {
            | Some(profile) if DmInfoPanelUi.handle(profile) !== "missing.invalid" =>
              <>
                {canAcceptRequest
                  ? React.jsx(
                      RequestButtons.\"AcceptChatButton",
                      dict{
                        "convo": JsValue.toUnknown(convo.view),
                        "currentScreen": JsValue.toUnknown("list"),
                      },
                    )
                  : React.null}
                {React.jsx(
                  RequestButtons.\"RejectMenu",
                  dict{
                    "convo": JsValue.toUnknown(convo),
                    "profile": JsValue.toUnknown(profile),
                    "showDeleteConvo": JsValue.toUnknown(true),
                    "currentScreen": JsValue.toUnknown("list"),
                  },
                )}
              </>
            | _ =>
              <>
                {React.jsx(
                  RequestButtons.\"DeleteChatButton",
                  dict{
                    "convo": JsValue.toUnknown(convo.view),
                    "currentScreen": JsValue.toUnknown("list"),
                  },
                )}
                <View style=Ui.flex1 />
              </>
            }}
          </View>
        </ItemPortal>
      </ChatList>
    </View>
  | _ => React.null
  }
}

let \"IncomingRequestListItem" = React.component(\"IncomingRequestListItem")

let make = \"IncomingRequestListItem"
