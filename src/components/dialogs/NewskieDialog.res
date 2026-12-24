module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

@module("#/env") external isNative: bool = "IS_NATIVE"

type innerProps = {profile: Profile.view, createdAt: string, now: float}

let inner = React.component(({profile, createdAt, now}: innerProps) => {
  let control = AfterReportUi.useDialogContext()
  let {translate: l, i18n} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let moderationOpts = PostUi.useModerationOpts()
  let {?currentAccount} = BadgeUi.useSession()
  let isMe =
    Some(profile->Profile.did) ===
      currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did)
  let profileName = React.useMemo2(() => {
    let name = switch profile->Profile.displayName {
    | Some(name) if Bindings.JsValue.isTruthy(name) => name
    | _ => profile->Profile.handle
    }
    switch moderationOpts {
    | Nullable.Value(opts) if Bindings.JsValue.isTruthy(opts) =>
      let moderation = Profile.moderate(profile, opts)
      DisplayNames.sanitizeDisplayName(name, Nullable.make(moderation->Profile.ui("displayName")))
    | _ => name
    }
  }, (moderationOpts, profile))
  <BadgeUi.DialogScrollableInner
    label={l(Lingui.msgTag`New user info dialog`)}
    style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(400)}))}
  >
    <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
      <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter])}>
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(
              dict{
                "height": Bindings.JsValue.toUnknown(60),
                "width": Bindings.JsValue.toUnknown(64),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconNewskie.\"Newskie",
            dict{
              "width": Bindings.JsValue.toUnknown(64),
              "height": Bindings.JsValue.toUnknown(64),
              "fill": Bindings.JsValue.toUnknown(theme.palette->RescriptUi.yellow),
              "style": Bindings.JsValue.toUnknown(
                Style.Array([RescriptUi.absolute, RescriptUi.inset0]),
              ),
            },
          )}
        </Bindings.NativeView>
        <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textXl])}>
          {isMe
            ? Lingui.trans(Lingui.msgTag`Welcome, friend!`)
            : Lingui.trans(Lingui.msgTag`Say hello!`)}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textMd, RescriptUi.textCenter, RescriptUi.leadingSnug])}
      >
        {React.string(
          NewskieUtils.getJoinMessage({
            i18n,
            profileName,
            isMe,
            joinedViaStarterPack: Bindings.JsValue.isTruthy(profile->Profile.joinedViaStarterPack),
            createdAt,
            now,
          }),
        )}
      </RescriptUi.Text>
      {switch profile->Profile.joinedViaStarterPack {
      | Nullable.Value(starterPack) if Bindings.JsValue.isTruthy(starterPack) =>
        React.jsx(
          StarterPackCard.\"Link",
          {
            starterPack,
            onPress: () => control->BadgeUi.close,
            children: Bindings.JsValue.toUnknown(
              <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.wFull,
                  RescriptUi.mtSm,
                  RescriptUi.pLg,
                  RescriptUi.border,
                  RescriptUi.roundedSm,
                  Style.Object(theme.atoms.border_contrast_low),
                ])}
              >
                <StarterPackCard.CardView starterPack />
              </Bindings.NativeView>,
            ),
          },
        )
      | _ => React.null
      }}
      {isNative
        ? <BadgeUi.SmallStyledButton
            label={l(Lingui.msgTag`Close`)}
            color=#secondary
            size=#small
            style={Style.Array([RescriptUi.mtSm])}
            onPress={() => control->BadgeUi.close}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Close`)}</BadgeUi.ButtonText>
          </BadgeUi.SmallStyledButton>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </BadgeUi.DialogScrollableInner>
})

type props = {profile: Profile.view, disabled?: bool}

let make = React.component(({profile, ?disabled}: props) => {
  let theme = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let control = BadgeUi.useDialogControl()
  let createdAt = profile->Profile.createdAt
  let (now, _) = React.useState(() => Date.now())
  let daysOld = React.useMemo2(() =>
    switch createdAt {
    | Nullable.Value(createdAt) if Bindings.JsValue.isTruthy(createdAt) =>
      Bindings.DateFns.differenceInSeconds(now, Date.fromString(createdAt)) /. 86400.
    | _ => Float.Constants.positiveInfinity
    }
  , (createdAt, now))
  switch createdAt {
  | Nullable.Value(createdAt) if Bindings.JsValue.isTruthy(createdAt) && !(daysOld > 7.) =>
    <Bindings.NativeView style={Style.Array([RescriptUi.pr2xs])}>
      <BadgeUi.RenderBadgeButton
        disabled=?disabled
        label={l(Lingui.msgTag`This user is new here. Press for more info about when they joined.`)}
        hitSlop=RescriptUi.hitSlop10
        onPress={control->BadgeUi.openAction}
      >
        {({hovered, pressed}) =>
          React.jsx(
            SvgIconNewskie.\"Newskie",
            dict{
              "size": Bindings.JsValue.toUnknown("lg"),
              "fill": Bindings.JsValue.toUnknown(theme.palette->RescriptUi.yellow),
              "style": Bindings.JsValue.toUnknown(
                dict{"opacity": Bindings.JsValue.toUnknown(hovered || pressed ? 0.5 : 1.)},
              ),
            },
          )}
      </BadgeUi.RenderBadgeButton>
      <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
        {React.jsx(AfterReportUi.Handle.make, dict{})}
        {React.jsx(inner, {profile, createdAt, now})}
      </BadgeUi.DialogOuter>
    </Bindings.NativeView>
  | _ => React.null
  }
})

let \"NewskieDialog" = make
