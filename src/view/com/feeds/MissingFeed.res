module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// App-specific projections retaining the exact Button and ProfileCard props.
module FeedButton = {
  type props = {
    label: string,
    accessibilityHint: string,
    onPress: RescriptUi.gestureEvent => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CloseButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#small],
    variant: [#solid],
    color: [#secondary],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CreatorLink = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Link"
}

module CreatorAvatar = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    moderationOpts: Bindings.ProfileModeration.options,
    disabledPreview: bool,
  }

  @module("#/components/ProfileCard") external make: React.component<props> = "Avatar"
}

module DialogInner = {
  type props = {uri: string, @as("type") kind: [#feed | #list], error: Bindings.JsPromise.reason}

  let make = React.component(({uri, kind, error}: props) => {
    let control = AfterReportUi.useDialogContext()
    let t = RescriptUi.useTheme()
    let l = Lingui.useLingui().translate
    let atUri = RescriptAtproto.AtUri.make(uri)
    let {data: profile, isError: isProfileError} = AfterReportUi.useProfileQuery({
      did: atUri->RescriptAtproto.AtUri.host,
    })
    let moderationOpts = PostUi.useModerationOpts()
    <BadgeUi.DialogScrollableInner
      label={kind == #feed
        ? l(Lingui.msg({message: "Unavailable feed information"}))
        : l(Lingui.msg({message: "Deleted list"}))}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(500)}))}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.fontBold, RescriptUi.text2xl])}>
          {kind == #feed
            ? Lingui.trans(Lingui.msg({message: "Could not connect to feed service"}))
            : Lingui.trans(Lingui.msg({message: "Deleted list"}))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([Style.Object(t.atoms.text_contrast_high), RescriptUi.leadingSnug])}
        >
          {kind == #feed
            ? Lingui.trans(
                Lingui.msg({
                  message: "We could not connect to the service that provides this custom feed. It may be temporarily experiencing issues, or permanently unavailable.",
                }),
              )
            : Lingui.trans(
                Lingui.msg({message: "We could not find this list. It was probably deleted."}),
              )}
        </RescriptUi.Text>
        <ProfileSectionUi.Divider style={Style.Array([DmStatusUi.myMd])} />
        <RescriptUi.Text
          style={Style.Array([RescriptUi.fontSemiBold, Style.Object(t.atoms.text_contrast_high)])}
        >
          {kind == #feed
            ? Lingui.trans(Lingui.msg({message: "Feed creator"}))
            : Lingui.trans(Lingui.msg({message: "List creator"}))}
        </RescriptUi.Text>
        {switch (profile, moderationOpts) {
        | (Nullable.Value(profile), Value(moderationOpts)) =>
          <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.alignStart])}>
            <CreatorLink profile onPress={() => control->BadgeUi.close}>
              <ProfileCardUi.Header>
                <CreatorAvatar profile moderationOpts disabledPreview=true />
                <ProfileCardUi.NameAndHandle profile moderationOpts />
              </ProfileCardUi.Header>
            </CreatorLink>
          </Bindings.NativeView>
        | _ => React.null
        }}
        {if isProfileError {
          <RescriptUi.Text
            style={Style.Array([
              Style.Object(t.atoms.text_contrast_high),
              RescriptUi.italic,
              RescriptUi.textCenter,
              RescriptUi.wFull,
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Could not find profile"}))}
          </RescriptUi.Text>
        } else {
          React.null
        }}
        {if kind == #feed {
          <>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text_contrast_high),
                RescriptUi.mtMd,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Feed identifier"}))}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                Style.Object(t.atoms.text_contrast_high),
                RescriptUi.italic,
              ])}
            >
              {React.string(atUri->RescriptAtproto.AtUri.rkey)}
            </RescriptUi.Text>
          </>
        } else {
          React.null
        }}
        {switch error {
        | Bindings.JsPromise.Error(e) =>
          <>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text_contrast_high),
                RescriptUi.mtMd,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Error message"}))}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                Style.Object(t.atoms.text_contrast_high),
                RescriptUi.italic,
              ])}
            >
              {React.string(Lists.cleanError(JsError.message(e)))}
            </RescriptUi.Text>
          </>
        | _ => React.null
        }}
      </Bindings.NativeView>
      {if DraftUi.isNative {
        <CloseButton
          label={l(Lingui.msg({message: "Close"}))}
          onPress={() => control->BadgeUi.close}
          size=#small
          variant=#solid
          color=#secondary
          style={Style.Array([RescriptUi.mt5xl])}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</BadgeUi.ButtonText>
        </CloseButton>
      } else {
        React.null
      }}
      {React.jsx(AfterReportUi.Close.make, dict{})}
    </BadgeUi.DialogScrollableInner>
  })
}

type props = {
  style?: Style.t,
  hideTopBorder?: bool,
  uri: string,
  error?: Bindings.JsPromise.reason,
}

let \"MissingFeed" = React.component(({?style, ?hideTopBorder, uri, ?error}: props) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let control = BadgeUi.useDialogControl()
  let kind = FeedSourceInfo.getFeedTypeFromUri(uri)
  // The original (!hideTopBorder && !a.border_t) is false: border_t is a
  // truthy style atom. Keep the false array slot; do not introduce a border.
  let _ = hideTopBorder
  <>
    <FeedButton
      label={kind == #feed
        ? l(Lingui.msg({message: "Could not connect to custom feed"}))
        : l(Lingui.msg({message: "Deleted list"}))}
      accessibilityHint={l(Lingui.msg({message: "Tap for more information"}))}
      onPress={control->BadgeUi.openAction}
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.pLg,
        RescriptUi.gapMd,
        Style.False,
        Style.Object(t.atoms.border_contrast_low),
        RescriptUi.justifyStart,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(36),
                "height": Bindings.JsValue.toUnknown(36),
              },
            ),
            Style.Object(t.atoms.bg_contrast_25),
            RescriptUi.roundedSm,
            RescriptUi.mrMd,
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
          ])}
        >
          {React.jsx(
            SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
            dict{"size": Bindings.JsValue.toUnknown("lg")},
          )}
        </Bindings.NativeView>
        <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
          <RescriptUi.Text
            emoji=true
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.fontSemiBold,
              RescriptUi.leadingSnug,
              RescriptUi.italic,
            ])}
            numberOfLines=1.0
          >
            {kind == #feed
              ? Lingui.trans(Lingui.msg({message: "Feed unavailable"}))
              : Lingui.trans(Lingui.msg({message: "Deleted list"}))}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textSm,
              Style.Object(t.atoms.text_contrast_medium),
              RescriptUi.leadingSnug,
              RescriptUi.italic,
            ])}
            numberOfLines=1.0
          >
            {DraftUi.isWeb
              ? Lingui.trans(Lingui.msg({message: "Click for information"}))
              : Lingui.trans(Lingui.msg({message: "Tap for information"}))}
          </RescriptUi.Text>
        </Bindings.NativeView>
      </Bindings.NativeView>
    </FeedButton>
    <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
      {React.jsx(AfterReportUi.Handle.make, dict{})}
      <DialogInner uri kind error={error->Option.getOr(Bindings.JsPromise.Undefined)} />
    </BadgeUi.DialogOuter>
  </>
})

let make = \"MissingFeed"
