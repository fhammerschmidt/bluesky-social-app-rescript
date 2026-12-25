module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

type props = {did: string, account?: AccountData.accountPreview}

module UserAvatar = {
  type props = {
    @as("type") kind: [#user],
    size: float,
    avatar: Nullable.t<string>,
    moderation: Profile.ui,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

@module("#/lexicons") @scope(("app", "bsky", "actor", "profile"))
external profileType: string = "$type"

@get_index external stringProperty: (unknown, string) => string = ""

let fallbackDisplayName = snapshot =>
  if (
    Bindings.JsValue.isTruthy(snapshot) &&
    typeof(snapshot) == #object &&
    Bindings.JsObject.hasProperty(snapshot, "$type") &&
    stringProperty(snapshot, "$type") == profileType &&
    Bindings.JsObject.hasProperty(snapshot, "displayName") &&
    typeof(Bindings.JsObject.get(snapshot, "displayName")) == #string
  ) {
    Some(stringProperty(snapshot, "displayName"))
  } else {
    None
  }

let \"AccountSubjectPreview" = React.component(({did, ?account}: props) => {
  let {i18n, translate: l} = Lingui.useLingui()
  let {
    query,
    profile,
    moderation,
    name,
    handle,
  } = UseSubjectPreviewProfile.useSubjectPreviewProfile(Some(did))
  let metadataText = []
  let snapshot =
    account->Option.map(account => account.profile)->Option.getOr(Bindings.JsValue.toUnknown(None))
  let fallbackName = switch fallbackDisplayName(snapshot) {
  | Some(name) if Bindings.JsValue.isTruthy(name) =>
    Some(DisplayNames.sanitizeDisplayName(name, Nullable.undefined))
  | _ => None
  }
  let fallbackHandle = switch account->Option.flatMap(account => account.handle) {
  | Some(handle) if Bindings.JsValue.isTruthy(handle) =>
    Some(Handles.sanitizeHandle(handle, Some("@"), None))
  | _ => None
  }
  let (avatar, content) = switch (profile, moderation) {
  | (Nullable.Value(profile), Nullable.Value(moderation)) =>
    let avatar =
      <UserAvatar
        kind=#user
        size=40.0
        avatar={Profile.avatar(profile)}
        moderation={Profile.ui(moderation, "avatar")}
      />
    let content = switch handle {
    | Some(handle) if Bindings.JsValue.isTruthy(handle) =>
      <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textSm])}>
        {React.string(handle)}
      </RescriptUi.Text>
    | _ => React.null
    }
    switch Profile.createdAt(profile) {
    | Nullable.Value(rawDate) if Bindings.JsValue.isTruthy(rawDate) =>
      let createdAt = Lingui.dateWithOptions(i18n, Date.fromString(rawDate), {dateStyle: #medium})
      metadataText->Array.push(l(Lingui.msgTag`Joined ${Lingui.Text(createdAt)}`))->ignore
    | _ => ()
    }
    (Some(avatar), content)
  | _ =>
    let text = switch fallbackHandle {
    | Some(handle) if Bindings.JsValue.isTruthy(handle) => React.string(handle)
    | _ =>
      if Option.isSome(account) {
        React.string(did)
      } else {
        Lingui.trans(Lingui.msgTag`Account unavailable`)
      }
    }
    (
      None,
      <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd])}>{text}</RescriptUi.Text>,
    )
  }
  let hasProfile = profile->Nullable.toOption->Option.isSome
  let hasModeration = moderation->Nullable.toOption->Option.isSome
  let title = if hasProfile && hasModeration {
    name
  } else {
    switch fallbackName {
    | Some(name) if Bindings.JsValue.isTruthy(name) => name
    | _ => l(Lingui.msgTag`Account`)
    }
  }
  let to =
    hasProfile && hasModeration
      ? Some(
          PreviewContent.Route({
            screen: "Profile",
            params: dict{"name": Bindings.JsValue.toUnknown(did)},
          }),
        )
      : None
  <PreviewContent
    testID="moderationInboxAccountPreview"
    title
    leading=?avatar
    loading={Option.isNone(account) && (query.isPending || (hasProfile && !hasModeration))}
    moderation={moderation
    ->Nullable.toOption
    ->Option.map(value => Profile.ui(value, "contentView"))
    ->Nullable.fromOption}
    metadataText
    to=?to
    openLabel={l(Lingui.msgTag`Open account`)}
  >
    {content}
  </PreviewContent>
})

let make = \"AccountSubjectPreview"
