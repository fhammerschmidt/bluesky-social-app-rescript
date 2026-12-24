module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {list: RescriptAtproto.Graph.listView}

let \"SubscribeMenu" = React.component(({list}: props) => {
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let subscribeMutePromptControl = DraftUi.usePromptControl()
  let subscribeBlockPromptControl = DraftUi.usePromptControl()
  let {mutateAsync: muteList, isPending: isMutePending} = ProfileListMenuUi.useListMuteMutation()
  let {mutateAsync: blockList, isPending: isBlockPending} = ProfileListMenuUi.useListBlockMutation()
  let isPending = isMutePending || isBlockPending
  let uri = list->RescriptAtproto.Graph.listUri
  let failure = React.useCallback1(
    _ =>
      ProfileListMenuUi.showErrorToast(
        l(Lingui.msgTag`There was an issue. Please check your internet connection and try again.`),
        {kind: #error},
      ),
    [l],
  )
  let onSubscribeMute = React.useCallback5(() =>
    ProfileListMenuUi.listModerationAction(
      () => muteList({uri, mute: true}),
      () => {
        ProfileListMenuUi.showToast(l(Lingui.msg({message: "List muted", context: "toast"})))
        ax->ProfileListMenuUi.metric(#"moderation:subscribedToList", {listType: #mute})
      },
      failure,
    )
  , (muteList, uri, l, ax, failure))
  let onSubscribeBlock = React.useCallback5(() =>
    ProfileListMenuUi.listModerationAction(
      () => blockList({uri, block: true}),
      () => {
        ProfileListMenuUi.showToast(l(Lingui.msg({message: "List blocked", context: "toast"})))
        ax->ProfileListMenuUi.metric(#"moderation:subscribedToList", {listType: #block})
      },
      failure,
    )
  , (blockList, uri, l, ax, failure))
  <>
    <ProfileListMenuUi.MenuRoot>
      <ConvoUi.Trigger label={l(Lingui.msgTag`Subscribe to this list`)}>
        {({props}: DmEmojiUi.triggerChild) =>
          React.jsxs(
            RescriptUi.rawButton,
            dict{
              "label": props
              ->Dict.get("accessibilityLabel")
              ->Option.getOr(Bindings.JsValue.toUnknown(None)),
              "testID": Bindings.JsValue.toUnknown("subscribeBtn"),
              "size": Bindings.JsValue.toUnknown("small"),
              "color": Bindings.JsValue.toUnknown("primary_subtle"),
              "style": Bindings.JsValue.toUnknown(Style.Array([RescriptUi.roundedFull])),
              "disabled": Bindings.JsValue.toUnknown(isPending),
              ...props,
              "children": Bindings.JsValue.toUnknown([
                isPending
                  ? <ProfileEditFormUi.ButtonIcon icon=ProfileEditFormUi.loaderIcon />
                  : Bindings.ReactElements.falseNode,
                <ProfileListSectionUi.ButtonText>
                  {Lingui.trans(Lingui.msgTag`Subscribe`)}
                </ProfileListSectionUi.ButtonText>,
              ]),
            },
          )}
      </ConvoUi.Trigger>
      <ProfileListMenuUi.MenuOuter showCancel=true>
        <ConvoUi.Group>
          <ConvoUi.Item
            label={l(Lingui.msgTag`Mute accounts`)}
            onPress={subscribeMutePromptControl->ConvoUi.openControl}
          >
            <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Mute accounts`)}</ConvoUi.ItemText>
            <ProfileListMenuUi.MenuItemIcon
              position=#right icon=SvgIconMute.\"Mute_Stroke2_Corner0_Rounded"
            />
          </ConvoUi.Item>
          <ConvoUi.Item
            label={l(Lingui.msgTag`Block accounts`)}
            onPress={subscribeBlockPromptControl->ConvoUi.openControl}
          >
            <ConvoUi.ItemText>{Lingui.trans(Lingui.msgTag`Block accounts`)}</ConvoUi.ItemText>
            <ProfileListMenuUi.MenuItemIcon
              position=#right icon=SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded"
            />
          </ConvoUi.Item>
        </ConvoUi.Group>
      </ProfileListMenuUi.MenuOuter>
    </ProfileListMenuUi.MenuRoot>
    <ProfileListMenuUi.Prompt
      control=subscribeMutePromptControl
      title={l(Lingui.msgTag`Mute these accounts?`)}
      description={l(
        Lingui.msgTag`Muting is private. Muted accounts can interact with you, but you will not see their posts or receive notifications from them.`,
      )}
      onConfirm=onSubscribeMute
      confirmButtonCta={l(Lingui.msgTag`Mute list`)}
    />
    <ProfileListMenuUi.Prompt
      control=subscribeBlockPromptControl
      title={l(Lingui.msgTag`Block these accounts?`)}
      description={l(
        Lingui.msgTag`Blocking is public. Blocked accounts cannot reply in your threads, mention you, or otherwise interact with you.`,
      )}
      onConfirm=onSubscribeBlock
      confirmButtonCta={l(Lingui.msgTag`Block list`)}
      confirmButtonColor=#negative
    />
  </>
})

let make = \"SubscribeMenu"
