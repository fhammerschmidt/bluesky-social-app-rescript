module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module View = Bindings.NativeView
module Header = ConvoHeaderUi

type props = {convo?: Null.t<Util.convoWithDetails>}
let pfpSize = 40.0
let minHeight = Style.Object(dict{"minHeight": JsValue.toUnknown(pfpSize)})

type muteProps = {muted: bool}

let \"MuteStatus" = (props: muteProps) => {
  let t = Ui.useTheme()
  props.muted
    ? <>
        <Ui.Text style={Style.Array([Ui.textMd, Style.Object(t.atoms.text_contrast_medium)])}>
          {React.string(" · ")}
        </Ui.Text>
        {React.jsx(
          SvgIconBell2.\"Bell2Off_Filled_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("sm"),
            "style": JsValue.toUnknown(t.atoms.text_contrast_medium),
          },
        )}
      </>
    : React.null
}

let \"MuteStatus" = React.component(\"MuteStatus")

type wrapperProps = {heading: React.element, settings: React.element}

let \"Wrapper" = (props: wrapperProps) =>
  <View style={Style.Array([Header.flex1])}>
    <View
      style={Style.Array([
        Ui.wFull,
        Ui.flexRow,
        Ui.alignCenter,
        DmEmojiUi.justifyBetween,
        Ui.gapSm,
      ])}
    >
      <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd, Header.flex1])}>
        {props.heading}
      </View>
      <View style={Style.Array([minHeight, Ui.justifyCenter, Ui.flexShrink0])}>
        <Header.Slot>{props.settings}</Header.Slot>
      </View>
    </View>
  </View>

let \"Wrapper" = React.component(\"Wrapper")

type readyProps = {convo: Util.convoWithDetails, moderationOpts: Profile.options}

let \"ProfileHeaderReady" = (props: readyProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let convo = props.convo
  let primaryMember = convo.primaryMember->Option.getOrThrow
  let {data: profileDetails} = AfterReportUi.useProfileQuery({did: primaryMember->Profile.did})
  let profile = Header.useProfileShadow(profileDetails->Nullable.getOr(primaryMember))
  let moderation = Profile.moderate(profile, props.moderationOpts)
  let blockInfo: ConvoUi.blockInfo = React.useMemo1(() => {
    let modui = moderation->Profile.ui("profileView")
    let blocks = modui->Header.alerts->Array.filter(alert => alert.kind === "blocking")
    let listBlocks = blocks->Array.filter(alert => alert.source.kind === "list")
    let userBlock = blocks->Array.find(alert => alert.source.kind === "user")
    {ConvoUi.listBlocks, userBlock}
  }, [moderation])
  let isDeletedAccount = PostUi.handle(profile) === "missing.invalid"
  let displayName = isDeletedAccount
    ? l(Lingui.msg({message: "Deleted Account"}))
    : CreateSanitizedDisplayName.createSanitizedDisplayName(
        profile,
        Some(true),
        Nullable.make(moderation->Header.displayNameModeration(#displayName)),
      )
  let handle = isDeletedAccount
    ? Null.null
    : Null.make(Handles.sanitizeHandle(PostUi.handle(profile), Some("@"), None))
  let pronouns = switch profileDetails {
  | Nullable.Value(details) => details->Header.pronouns->Nullable.toOption->Option.map(String.trim)
  | _ => None
  }
  let blockHide = switch profile->Header.viewer {
  | Nullable.Value(viewer) => JsValue.isTruthy(viewer.blocking) || viewer.blockedBy
  | _ => false
  }
  let showPronouns = switch pronouns {
  | Some(value) =>
    value !== "" && !blockHide && !(moderation->Profile.ui("profileView")->Header.blurred)
  | None => false
  }
  React.jsx(
    \"Wrapper",
    {
      heading: <Header.Link
        label={l(Lingui.msgTag`View ${Lingui.Text(displayName)}’s profile`)}
        style={Style.Array([Ui.flexRow, Ui.gapMd, Header.flex1])}
        to={Header.Path(Header.makeProfileLink(profile))}
      >
        <Header.Avatar
          size=pfpSize
          profile
          moderation={moderation->Profile.ui("avatar")}
          disableHoverCard={moderation->Header.blocked}
          disableLink=true
        />
        <View style={Style.Array([Header.flex1])}>
          <View
            style={Style.Array([Ui.flexRow, Ui.alignCenter, Header.flex1, Ui.web(Header.mb2xs)])}
          >
            <Ui.Text
              style={Style.Array([Header.textLg, Ui.fontSemiBold, Ui.flexShrink])}
              numberOfLines=1.0
              emoji=true
            >
              {React.string(displayName)}
            </Ui.Text>
            {React.jsx(ProfileBadges.make, {profile, size: #md, style: Style.Array([Ui.plXs])})}
            {React.jsx(\"MuteStatus", {muted: convo.view->ConvoUi.muted})}
          </View>
          {switch handle {
          | Null.Value(handle) if handle !== "" =>
            <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
              <Ui.Text
                style={Style.Array([
                  Ui.flexShrink,
                  Ui.textXs,
                  Style.Object(t.atoms.text_contrast_high),
                ])}
                numberOfLines=1.0
              >
                {React.string(handle)}
              </Ui.Text>
              {showPronouns
                ? <Ui.Text
                    emoji=true
                    testID="dmHeaderPronouns"
                    numberOfLines=1.0
                    style={Style.Array([
                      Ui.flexShrink,
                      Ui.textXs,
                      Style.Object(dict{"color": JsValue.toUnknown(t.palette->Header.contrast600)}),
                      Ui.web(Style.Object(dict{"unicodeBidi": JsValue.toUnknown("isolate")})),
                    ])}
                  >
                    {React.string(pronouns->Option.getOr(""))}
                  </Ui.Text>
                : React.null}
            </View>
          | _ => React.null
          }}
        </View>
      </Header.Link>,
      settings: React.jsx(
        ConvoMenu.\"ConvoMenu",
        {convo, profile, currentScreen: #conversation, blockInfo},
      ),
    },
  )
}

let \"ProfileHeaderReady" = React.component(\"ProfileHeaderReady")

type groupProps = {convo: Util.convoWithDetails}

let \"GroupHeaderReady" = (props: groupProps) => {
  let l = Lingui.useLingui().translate
  let convo = props.convo
  let details = convo->Util.groupDetails
  let disabled = details.lockStatus === "locked-permanently"
  let target = () =>
    disabled
      ? Header.Path("#")
      : Header.Route({screen: #MessagesConversationSettings, params: {conversation: convo.view.id}})
  React.jsx(
    \"Wrapper",
    {
      heading: <Header.Link
        label=details.name
        accessibilityHint={l(Lingui.msg({message: "Open group chat settings"}))}
        style={Style.Array([Ui.flexRow, Ui.gapMd, Header.flex1, Ui.justifyStart])}
        to={target()}
      >
        <Header.AvatarBubbles size=pfpSize profiles=convo.members />
        <View style={Style.Array([Ui.flexRow, Header.flex1, Ui.alignCenter])}>
          <Ui.Text
            style={Style.Array([Header.textLg, Ui.fontSemiBold, Ui.flexShrink])}
            numberOfLines=1.0
            emoji=true
          >
            {React.string(details.name)}
          </Ui.Text>
          {React.jsx(\"MuteStatus", {muted: convo.view->ConvoUi.muted})}
        </View>
      </Header.Link>,
      settings: <Header.Link
        to={target()}
        label={l(Lingui.msg({message: "Open group chat settings"}))}
        size=#small
        color=#secondary
        shape=#round
        variant=#ghost
        style={Style.Array([ConvoUi.transparent, Ui.justifyCenter])}
      >
        <ConvoUi.ButtonIcon icon={SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"} size=#md />
      </Header.Link>,
    },
  )
}

let \"GroupHeaderReady" = React.component(\"GroupHeaderReady")

let \"MessagesListHeader" = (props: props) => {
  let t = Ui.useTheme()
  let moderationOpts = Header.useModerationOpts()
  let {isWithinSplitView} = Header.useSplitView()
  <Header.Outer noBottomBorder=Header.glass>
    <View style={Style.Array([Ui.wFull, Ui.flexRow, Ui.gapXs, Header.alignStart])}>
      {isWithinSplitView
        ? React.null
        : <View style={Style.Array([minHeight, Ui.justifyCenter])}>
            {React.jsx(Header.BackButton.make, dict{})}
          </View>}
      {switch (props.convo, moderationOpts) {
      | (Some(Null.Value(convo)), Nullable.Value(moderationOpts)) =>
        convo.kind === #direct
          ? React.jsx(\"ProfileHeaderReady", {convo, moderationOpts})
          : React.jsx(\"GroupHeaderReady", {convo: convo})
      | _ =>
        <>
          <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd, Header.flex1])}>
            <View
              style={Style.Array([
                Style.Object(
                  dict{"width": JsValue.toUnknown(pfpSize), "height": JsValue.toUnknown(pfpSize)},
                ),
                Ui.roundedFull,
                Style.Object(t.atoms.bg_contrast_25),
              ])}
            />
            <View style={Ui.gapXs}>
              <View
                style={Style.Array([
                  Style.Object(
                    dict{"width": JsValue.toUnknown(150.0), "height": JsValue.toUnknown(16.0)},
                  ),
                  Header.roundedXs,
                  Style.Object(t.atoms.bg_contrast_25),
                  Ui.mtXs,
                ])}
              />
            </View>
          </View>
          {React.jsx(Header.Slot.make, {})}
        </>
      }}
    </View>
  </Header.Outer>
}

let \"MessagesListHeader" = React.component(\"MessagesListHeader")
