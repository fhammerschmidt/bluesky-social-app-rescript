module U = ConversationSettingsUi
module Style = NativeStyle
module Ui = RescriptUi
module View = NativeView

module AddFlow = {
  let make = AddMembersFlow.\"AddMembersFlow"
}

module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
type props = {convo: Util.convoWithDetails, disabled?: bool}

let \"AddMembersLink" = ({convo, ?disabled}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let addMembersControl = BadgeUi.useDialogControl()
  let convoId = convo.view.id
  let {mutate: addGroupMembers, isPending: isAddPending} = U.useAdd(
    Some(convoId),
    {
      onSuccess: data => {
        ax->PostUi.metric(
          "groupchat:owner:inviteMember",
          dict{"convoId": JsValue.toUnknown(convoId)},
        )
        addMembersControl->BadgeUi.closeThen(() => {
          let members = data.addedMembers->Nullable.toOption->Option.getOr([])
          let names = switch members->Array.length {
          | 0 => None
          | 1 =>
            Some(
              l(
                Lingui.msgTag`${Lingui.Text(
                  CreateSanitizedDisplayName.createSanitizedDisplayName(
                    members->Array.getUnsafe(0),
                    None,
                    Nullable.undefined,
                  ),
                )} added to chat`,
              ),
            )
          | 2 =>
            Some(
              l(
                Lingui.msgTag`${Lingui.Text(
                  CreateSanitizedDisplayName.createSanitizedDisplayName(
                    members->Array.getUnsafe(0),
                    None,
                    Nullable.undefined,
                  ),
                )} and ${Lingui.Text(
                  CreateSanitizedDisplayName.createSanitizedDisplayName(
                    members->Array.getUnsafe(1),
                    None,
                    Nullable.undefined,
                  ),
                )} added to chat`,
              ),
            )
          | _ =>
            let memberCount = (convo->U.details).memberCount -. 2.
            Some(
              l(
                Lingui.msg({
                  message: `${CreateSanitizedDisplayName.createSanitizedDisplayName(
                      members->Array.getUnsafe(0),
                      None,
                      Nullable.undefined,
                    )}, ${CreateSanitizedDisplayName.createSanitizedDisplayName(
                      members->Array.getUnsafe(1),
                      None,
                      Nullable.undefined,
                    )} and ${Lingui.pluralText(
                      memberCount,
                      {one: "# other", other: "# others"},
                    )} added to chat`,
                }),
              ),
            )
          }
          switch names {
          | Some(names) if names !== "" => GroupChatJoinUi.toast(names)
          | _ => ()
          }
        })
      },
      onError: reason => {
        let e = JsValue.toUnknown(reason)
        DmStatusUi.logError("Failed to add group chat members", {message: e})
        DmMessageActionUi.toastWithOptions(
          l(GetAddGroupMembersErrorMessage.getAddGroupMembersErrorMessage(e)),
          {kind: #error},
        )
      },
    },
  )
  <>
    <U.AddButton
      disabled={JsValue.isTruthy(disabled) || isAddPending}
      label={l(Lingui.msg({message: "Add members"}))}
      onPress={addMembersControl->DmInfoPanelUi.rawOpen}
    >
      {({interacting}) =>
        <View
          style={Style.Array([
            Ui.wFull,
            Ui.flexRow,
            Ui.alignCenter,
            InviteTextButtonUi.justifyBetween,
            U.pxXl,
            Ui.pySm,
            Style.Array(interacting ? [Style.Object(t.atoms.bg_contrast_25)] : []),
          ])}
        >
          <View style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
            <View
              style={Style.Array([
                Ui.flexRow,
                Ui.alignCenter,
                Ui.justifyCenter,
                U.pLg,
                Ui.roundedFull,
                Style.Object(
                  interacting ? t.atoms.bg_contrast_100 : t.atoms->ChatListItemUi.bgContrast50,
                ),
                Style.Object(
                  dict{"height": JsValue.toUnknown(48.), "width": JsValue.toUnknown(48.)},
                ),
              ])}
            >
              {React.jsx(
                SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown([t.atoms.text_contrast_high]),
                  "size": JsValue.toUnknown("sm"),
                },
              )}
            </View>
            <Ui.Text
              numberOfLines=1.
              style={Style.Array([Ui.textMd, Ui.fontSemiBold, U.mxSm, Style.Object(t.atoms.text)])}
            >
              {Lingui.trans(Lingui.msg({message: "Add members"}))}
            </Ui.Text>
          </View>
          {isAddPending
            ? <U.Loader size=#md />
            : React.jsx(
                SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                dict{
                  "style": JsValue.toUnknown([t.atoms.text_contrast_medium]),
                  "size": JsValue.toUnknown("md"),
                },
              )}
        </View>}
    </U.AddButton>
    <DmInfoPanelUi.DialogOuter
      control=addMembersControl testID="addChatMembersDialog" nativeOptions={{fullHeight: true}}
    >
      {React.jsx(AfterReportUi.Handle.make, dict{})}
      <AddFlow
        convo
        title={l(Lingui.msg({message: "Add members"}))}
        onAddMembers={(members, profiles) => addGroupMembers({members, profiles})}
      />
    </DmInfoPanelUi.DialogOuter>
  </>
}

let \"AddMembersLink" = React.component(\"AddMembersLink")

let make = \"AddMembersLink"
