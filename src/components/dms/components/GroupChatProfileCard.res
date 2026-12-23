module Ui = RescriptUi
module Style = Bindings.NativeStyle
module U = DmProfilePickerUi
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
type props = {profile: Profile.view, moderationOpts: Profile.options}

let \"GroupChatProfileCard" = ({profile, moderationOpts}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let enabled = Util.canBeAddedToGroup(profile)
  let moderation = Profile.moderate(profile, moderationOpts)
  let handle = Handles.sanitizeHandle(DmInfoPanelUi.handle(profile), Some("@"), None)
  let name = profile->U.displayName->Nullable.toOption
  let displayName = DisplayNames.sanitizeDisplayName(
    switch name {
    | Some(name) if name !== "" => name
    | _ => Handles.sanitizeHandle(DmInfoPanelUi.handle(profile), None, None)
    },
    Nullable.make(moderation->ConvoHeaderUi.displayNameModeration(#displayName)),
  )
  let viewer = profile->U.viewer->Nullable.toOption
  let disabledReason = switch viewer {
  | Some(viewer) if JsValue.isTruthy(viewer.blocking) || JsValue.isTruthy(viewer.blockingByList) =>
    l(Lingui.msg({message: "You have blocked this account and can’t add them."}))
  | Some(viewer) if JsValue.isTruthy(viewer.blockedBy) =>
    l(Lingui.msg({message: "This account has blocked you and can’t be added."}))
  | _ => l(Lingui.msgTag`${Lingui.Text(handle)} can’t be added`)
  }
  <U.ToggleItem
    key={profile->Profile.did}
    disabled={!enabled}
    name={profile->Profile.did}
    label={enabled ? displayName : `${displayName}. ${disabledReason}`}
    style={Style.Array([Ui.flex1, Ui.pySm, DmRequestListUi.pxLg])}
  >
    {({disabled, selected}) => <>
      <View
        style={Style.Array([
          U.flexGrow,
          !enabled || (disabled && !selected)
            ? Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})
            : Style.Null,
        ])}
      >
        <U.Header>
          <U.Avatar profile moderationOpts size=44. disabledPreview=true />
          <View style={Style.Array([Ui.flex1])}>
            <U.Name profile moderationOpts />
            {enabled
              ? <U.Handle profile />
              : <Ui.Text
                  style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_high)])}
                  numberOfLines=2.
                >
                  {React.string(disabledReason)}
                </Ui.Text>}
          </View>
        </U.Header>
      </View>
      {enabled ? React.jsx(U.Checkbox.make, dict{}) : React.null}
    </>}
  </U.ToggleItem>
}

let \"GroupChatProfileCard" = React.component(\"GroupChatProfileCard")
