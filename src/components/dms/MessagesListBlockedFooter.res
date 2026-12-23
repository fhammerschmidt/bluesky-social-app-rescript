module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration

type props = {recipient: Profile.view, convoId: string, moderation: Profile.decision, isGroup: bool}

type blocks = {
  listBlocks: array<BlockedByListDialog.cause>,
  userBlock: option<BlockedByListDialog.cause>,
}

type shadow

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => shadow = "useProfileShadow"

@module("#/state/queries/profile")
external useBlockMutationQueue: shadow => (unit => promise<unknown>, unit => promise<unknown>) =
  "useProfileBlockMutationQueue"

@get external alerts: Profile.ui => array<BlockedByListDialog.cause> = "alerts"
@get external openDialog: BadgeUi.dialogControl => unit => unit = "open"

module Button = {
  type props = {
    label: string,
    color: [#secondary_inverted],
    size: [#large],
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/alf") @scope("atoms") external pLg: Style.t = "p_lg"
@module("#/alf") @scope("atoms") external mbXs: Style.t = "mb_xs"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"

let \"MessagesListBlockedFooter" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let recipient = useProfileShadow(props.recipient)
  let (_, queueUnblock) = useBlockMutationQueue(recipient)
  let leaveControl = BadgeUi.useDialogControl()
  let listControl = BadgeUi.useDialogControl()
  let {listBlocks, userBlock} = React.useMemo1(() => {
    let blocks =
      props.moderation
      ->Profile.ui("profileView")
      ->alerts
      ->Array.filter(alert => alert.kind == "blocking")
    let listBlocks = blocks->Array.filter(alert => alert.source.kind == "list")
    let userBlock = blocks->Array.find(alert => alert.source.kind == "user")
    {listBlocks, userBlock}
  }, [props.moderation])
  let isBlocking = userBlock->Option.isSome || listBlocks->Array.length > 0
  let onUnblockPress = React.useCallback3(() => {
    if listBlocks->Array.length > 0 {
      listControl->BadgeUi.openDialog
    } else {
      queueUnblock()->ignore
    }
  }, (listControl, listBlocks, queueUnblock))
  <View style={Style.Array([Ui.pMd])}>
    <View
      style={Style.Array([
        Ui.alignCenter,
        Ui.justifyCenter,
        pLg,
        Style.Object(t.atoms->bgContrast50),
        Style.Object(dict{"borderRadius": JsValue.toUnknown(40.0)}),
      ])}
    >
      {React.jsx(
        SvgIconPerson.\"PersonX_Stroke2_Corner0_Rounded",
        dict{
          "fill": JsValue.toUnknown(t.atoms.text->Ui.color),
          "size": JsValue.toUnknown("lg"),
          "style": JsValue.toUnknown(Style.Array([mbXs])),
        },
      )}
      <Ui.Text
        style={Style.Array([
          mbXs,
          Ui.textCenter,
          Ui.textMd,
          Ui.fontSemiBold,
          Style.Object(t.atoms.text),
        ])}
      >
        {React.string(
          if props.isGroup {
            l(Lingui.msg({message: "You are blocking the chat owner"}))
          } else if isBlocking {
            l(Lingui.msg({message: "You are blocking this person"}))
          } else {
            l(Lingui.msg({message: "This person is blocking you"}))
          },
        )}
      </Ui.Text>
      <Ui.Text
        style={Style.Array([
          Ui.textCenter,
          Ui.textSm,
          Ui.leadingSnug,
          Style.Object(t.atoms.text_contrast_high),
        ])}
      >
        {Lingui.trans(
          Lingui.msg({message: "You can read chat history but can’t send new messages."}),
        )}
      </Ui.Text>
      {isBlocking
        ? <Button
            label={l(Lingui.msg({message: "Unblock"}))}
            color=#secondary_inverted
            size=#large
            style={Style.Array([mtLg, Ui.wFull])}
            onPress=onUnblockPress
          >
            <ButtonIcon icon={SvgIconPerson.\"PersonCheck_Stroke2_Corner0_Rounded"} />
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msg({message: "Unblock"}))}
            </BadgeUi.ButtonText>
          </Button>
        : React.null}
      <Button
        label={l(Lingui.msg({message: "Leave chat"}))}
        color=#secondary_inverted
        size=#large
        style={Style.Array([mtLg, Ui.wFull])}
        onPress={leaveControl->openDialog}
      >
        <ButtonIcon icon={SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"} />
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Leave chat"}))}</BadgeUi.ButtonText>
      </Button>
      {React.jsx(
        LeaveConvoPrompt.\"LeaveConvoPrompt",
        {control: leaveControl, currentScreen: #conversation, convoId: props.convoId},
      )}
      {React.jsx(BlockedByListDialog.\"BlockedByListDialog", {control: listControl, listBlocks})}
    </View>
  </View>
}

let \"MessagesListBlockedFooter" = React.component(\"MessagesListBlockedFooter")
