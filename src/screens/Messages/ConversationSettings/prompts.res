module U = ConversationSettingsUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
let \"MAX_GROUP_NAME_GRAPHEME_LENGTH" = U.maxGroupNameLength

type editProps = {
  control: BadgeUi.dialogControl,
  value: string,
  onChangeText: string => unit,
  onConfirm: unit => unit,
}

type lockProps = {control: BadgeUi.dialogControl, onConfirm: unit => unit}
type leaveProps = {control: BadgeUi.dialogControl, groupName: string, onConfirm: unit => unit}
type removeProps = {control: BadgeUi.dialogControl, displayName: string, onConfirm: unit => unit}

let \"EditNamePrompt" = ({control, value, onChangeText, onConfirm}: editProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let nameTooLong = U.isOverMaxGraphemeCount({
    text: value,
    maxCount: \"MAX_GROUP_NAME_GRAPHEME_LENGTH",
  })
  <U.PromptOuter control>
    <>
      <U.PromptContent>
        <U.PromptTitleText>
          {Lingui.trans(Lingui.msg({message: "Edit group name"}))}
        </U.PromptTitleText>
        <View style={Style.Array([U.mySm])}>
          <U.TextFieldRoot isInvalid=nameTooLong>
            <U.TextFieldInput
              label={l(Lingui.msg({message: "Edit group name"}))}
              placeholder={l(Lingui.msg({message: "Group name"}))}
              value
              onChangeText
              returnKeyType=#done
              autoCapitalize=#none
              autoComplete=#off
              autoCorrect=false
              autoFocus=true
              onSubmitEditing={nameTooLong ? None : Some(onConfirm)}
            />
          </U.TextFieldRoot>
          {nameTooLong
            ? <Ui.Text
                style={Style.Array([
                  Ui.textSm,
                  Ui.mtXs,
                  Ui.fontSemiBold,
                  Style.Object(dict{"color": JsValue.toUnknown(t.palette->DmStatusUi.negative400)}),
                ])}
              >
                {Lingui.trans(
                  Lingui.msg({
                    message: `Group name is too long. ${InviteLinkUi.pluralOtherText(
                        \"MAX_GROUP_NAME_GRAPHEME_LENGTH",
                        {other: "The maximum number of characters is #."},
                      )}`,
                  }),
                )}
              </Ui.Text>
            : React.null}
        </View>
      </U.PromptContent>
      <U.PromptActions>
        <U.PromptAction
          cta={l(Lingui.msg({message: "Save"}))} onPress=onConfirm disabled=nameTooLong
        />
        <U.PromptCancel />
      </U.PromptActions>
    </>
  </U.PromptOuter>
}

let \"EditNamePrompt" = React.component(\"EditNamePrompt")

let \"LockChatPrompt" = ({control, onConfirm}: lockProps) => {
  let l = Lingui.useLingui().translate
  <U.PromptBasic
    control
    title={l(Lingui.msg({message: "Lock group chat?"}))}
    description={l(
      Lingui.msg({message: "Members can still read chat history but can’t send new messages."}),
    )}
    confirmButtonCta={l(Lingui.msg({message: "Lock group chat"}))}
    cancelButtonCta={l(Lingui.msg({message: "Cancel"}))}
    onConfirm
  />
}

let \"LockChatPrompt" = React.component(\"LockChatPrompt")

let \"LeaveChatPrompt" = ({control, groupName, onConfirm}: leaveProps) => {
  let l = Lingui.useLingui().translate
  <U.PromptBasic
    control
    title={l(Lingui.msgTag`Are you sure you want to leave ${Lingui.Text(groupName)}?`)}
    description={l(Lingui.msg({message: "You won’t be able to rejoin unless you’re invited."}))}
    confirmButtonCta={l(Lingui.msg({message: "Leave group chat"}))}
    confirmButtonColor=#negative
    cancelButtonCta={l(Lingui.msg({message: "Cancel"}))}
    onConfirm
  />
}

let \"LeaveChatPrompt" = React.component(\"LeaveChatPrompt")

let \"LeaveAndLockChatPrompt" = ({control, groupName, onConfirm}: leaveProps) => {
  let l = Lingui.useLingui().translate
  <U.PromptBasic
    control
    title={l(Lingui.msgTag`Are you sure you want to leave ${Lingui.Text(groupName)}?`)}
    description={l(
      Lingui.msg({
        message: "Leaving this chat will lock it permanently and you won’t be able to rejoin.",
      }),
    )}
    confirmButtonCta={l(Lingui.msg({message: "Leave group chat"}))}
    confirmButtonColor=#negative
    cancelButtonCta={l(Lingui.msg({message: "Cancel"}))}
    onConfirm
  />
}

let \"LeaveAndLockChatPrompt" = React.component(\"LeaveAndLockChatPrompt")

let \"RemoveMemberPrompt" = ({control, displayName, onConfirm}: removeProps) => {
  let l = Lingui.useLingui().translate
  <U.PromptBasic
    control
    title={l(Lingui.msgTag`Remove ${Lingui.Text(displayName)}?`)}
    description={l(
      Lingui.msg({message: "They won’t be able to rejoin unless you invite them again."}),
    )}
    confirmButtonCta={l(Lingui.msg({message: "Remove"}))}
    confirmButtonColor=#negative
    cancelButtonCta={l(Lingui.msg({message: "Cancel"}))}
    onConfirm
  />
}

let \"RemoveMemberPrompt" = React.component(\"RemoveMemberPrompt")

module EditNameView = {
  let make = \"EditNamePrompt"
}

module LockChatView = {
  let make = \"LockChatPrompt"
}

module LeaveChatView = {
  let make = \"LeaveChatPrompt"
}

module LeaveAndLockChatView = {
  let make = \"LeaveAndLockChatPrompt"
}
