module U = InviteLinkUi
module Style = NativeStyle
module Ui = RescriptUi
module View = NativeView
module Profile = ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Handle = AfterReportUi.Handle
module Close = AfterReportUi.Close

type step = Info | Generate | Manage | ConfirmDisable
type props = DmInfoPanelUi.inviteLinkProps
type joinOption = {name: string, owner: string, member: string}

let joinLinkToKey = (link: U.link) =>
  `${link.joinRule}${link.requireApproval ? ":requireApproval" : ""}`

let keyToJoinLink = (key): GroupChatQueryTypes.updateRule => {
  let parts = key->String.split(":")
  {
    GroupChatQueryTypes.joinRule: parts->Array.getUnsafe(0),
    requireApproval: parts->Array.get(1) == Some("requireApproval"),
  }
}

let s = React.string

let \"InviteLinkDialog" = (props: props) => {
  let {convo, control, owner, isOwner, moderationOpts} = props
  let t = Ui.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let convoId = convo.view.id
  let ownerName = CreateSanitizedDisplayName.createSanitizedDisplayName(
    owner,
    Some(false),
    Nullable.make(
      owner->Profile.moderate(moderationOpts)->ConvoHeaderUi.displayNameModeration(#displayName),
    ),
  )
  let details = convo->U.details
  let joinLink = details.joinLink->Nullable.toOption
  let defaultStep = joinLink->Option.isSome ? Manage : Info
  let defaultWhoCanJoin = joinLink->Option.map(joinLinkToKey)->Option.getOr("anyone")
  let (step, setStep) = U.useState(defaultStep)
  let (whoCanJoin, setWhoCanJoin) = U.useState(defaultWhoCanJoin)
  let joinLinkRuleKey = joinLink->Option.map(joinLinkToKey)->Null.fromOption
  let (prevKey, setPrevKey) = U.useState(joinLinkRuleKey)
  if joinLinkRuleKey !== prevKey {
    setStep(JsValue.isTruthy(joinLinkRuleKey) ? Manage : Info)
    setWhoCanJoin(joinLinkRuleKey->Null.toOption->Option.getOr("anyone"))
    setPrevKey(joinLinkRuleKey)
  }
  let {openComposer} = UseOpenComposer.useOpenComposer()
  let metric = name => ax->PostUi.metric(name, dict{"convoId": JsValue.toUnknown(convoId)})
  let shareMetric = method =>
    ax->PostUi.metric(
      "groupchat:inviteLink:shareButton:press",
      dict{"convoId": JsValue.toUnknown(convoId), "method": JsValue.toUnknown(method)},
    )
  let {mutate: createJoinLink, isPending: isCreating} = U.useCreate(
    Some(convoId),
    {
      onSuccess: _ => {
        metric("groupchat:owner:inviteLink:create")
        setStep(Manage)
      },
      onError: _ =>
        DmMessageActionUi.toastWithOptions(
          l(Lingui.msg({message: "Failed to create invite link"})),
          {kind: #error},
        ),
    },
  )
  let {mutate: editJoinLink, isPending: isEditing} = U.useEdit(
    Some(convoId),
    {
      onSuccess: _ => setStep(Manage),
      onError: _ =>
        DmMessageActionUi.toastWithOptions(
          l(Lingui.msg({message: "Failed to edit invite link"})),
          {kind: #error},
        ),
    },
  )
  let {mutate: disableJoinLink, isPending: isDisabling} = U.useDisable(
    Some(convoId),
    {
      onSuccess: _ => metric("groupchat:owner:inviteLink:disable"),
      onError: _ =>
        DmMessageActionUi.toastWithOptions(
          l(Lingui.msg({message: "Failed to disable invite link"})),
          {kind: #error},
        ),
    },
  )
  let {mutate: enableJoinLink, isPending: isEnabling} = U.useEnable(
    Some(convoId),
    {
      onError: _ =>
        DmMessageActionUi.toastWithOptions(
          l(Lingui.msg({message: "Failed to enable invite link"})),
          {kind: #error},
        ),
    },
  )
  let isSaving = isCreating || isEditing
  let whoCanJoinOptions = [
    {
      name: "anyone",
      owner: l(Lingui.msg({message: "Anyone can join instantly"})),
      member: l(Lingui.msg({message: "Anyone can join instantly"})),
    },
    {
      name: "anyone:requireApproval",
      owner: l(Lingui.msg({message: "Anyone can request to join"})),
      member: l(Lingui.msg({message: "Anyone can request to join"})),
    },
    {
      name: "followedByOwner",
      owner: l(Lingui.msg({message: "People I follow can join instantly"})),
      member: l(Lingui.msgTag`People ${Lingui.Text(ownerName)} follows can join instantly`),
    },
    {
      name: "followedByOwner:requireApproval",
      owner: l(Lingui.msg({message: "People I follow can request to join"})),
      member: l(Lingui.msgTag`People ${Lingui.Text(ownerName)} follows can request to join`),
    },
  ]
  let enabledStatus = joinLink->Option.map(link => link.enabledStatus)
  let linkEnabled = enabledStatus == Some("enabled")
  let linkDisabled = enabledStatus == Some("disabled")
  let (header, image, content) = switch step {
  | Info => (
      s(l(Lingui.msg({message: "Invite link"}))),
      <U.Image
        source=U.infoImage
        style={Style.Array([
          Ui.web(Ui.roundedMd),
          Ui.native(Ui.roundedXl),
          U.mbLg,
          Ui.wFull,
          Style.Object(dict{"aspectRatio": JsValue.toUnknown(706. /. 418.)}),
          Ui.web(Style.Object(dict{"marginTop": JsValue.toUnknown(4.)})),
          Ui.native(Style.Object(dict{"marginTop": JsValue.toUnknown(-8.)})),
        ])}
        accessibilityIgnoresInvertColors=true
      />,
      <>
        <View style={Style.Array([U.gapLg])}>
          <Ui.Text style={Style.Array([Ui.textMd, Ui.leadingSnug])}>
            {Lingui.trans(
              Lingui.msg({
                message: "An invite link lets people join this group chat without being added directly. You control who can join the chat. You can disable the link at any time.",
              }),
            )}
          </Ui.Text>
          <Ui.Text style={Style.Array([Ui.textMd, Ui.leadingSnug])}>
            {Lingui.trans(
              Lingui.msg({
                message: `Group chats can only have a maximum of ${U.pluralOtherText(
                    details.memberLimit,
                    {other: "# people"},
                  )}.`,
              }),
            )}
          </Ui.Text>
          <Ui.Text style={Style.Array([Ui.textMd, Ui.leadingSnug])}>
            {Lingui.trans(
              Lingui.msg({
                message: "Your name, avatar, the name of the group chat, and the number of members will be visible to everyone.",
              }),
            )}
          </Ui.Text>
        </View>
        <View style={Style.Array([U.mt4xl])}>
          <U.Button
            label={l(Lingui.msg({message: "Get started"}))}
            color=#primary
            size=#large
            onPress={() => setStep(Generate)}
          >
            <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Get started"}))}</U.ButtonText>
            <U.ButtonIcon icon={SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"} />
          </U.Button>
        </View>
      </>,
    )
  | Generate =>
    let linkHasChanged = linkEnabled && joinLinkRuleKey !== Null.make(whoCanJoin)
    let label = () =>
      linkEnabled
        ? (
            linkHasChanged
              ? l(Lingui.msg({message: "Update invite link"}))
              : l(Lingui.msg({message: "Back"}))
          )
        : l(Lingui.msg({message: "Generate invite link"}))
    (
      s(
        linkEnabled
          ? l(Lingui.msg({message: "Update invite link"}))
          : l(Lingui.msg({message: "Generate invite link"})),
      ),
      React.null,
      <>
        <Ui.Text style={Style.Array([Ui.textMd])}>
          {Lingui.trans(Lingui.msg({message: "Choose who can join this group chat and how."}))}
        </Ui.Text>
        <View style={Style.Array([U.mtLg])}>
          <U.ToggleGroup
            label={l(Lingui.msg({message: "Who can join this group chat and how"}))}
            kind=#radio
            values={[whoCanJoin]}
            onChange={values => setWhoCanJoin(values->Array.getUnsafe(0))}
          >
            <View style={Style.Array([Ui.gapXs])}>
              {React.array(
                whoCanJoinOptions->Array.map(option =>
                  <U.ToggleItem
                    key=option.name
                    highlightRow=true
                    label={isOwner ? option.owner : option.member}
                    name=option.name
                    style={Style.Array([Ui.flex1])}
                  >
                    {({U.ToggleItem.selected: selected}) =>
                      <U.RadioWithLabel label={isOwner ? option.owner : option.member} selected />}
                  </U.ToggleItem>
                ),
              )}
            </View>
          </U.ToggleGroup>
        </View>
        <View style={Style.Array([U.mt4xl])}>
          <U.Button
            label={label()}
            color={linkEnabled && !linkHasChanged ? #secondary : #primary}
            size=#large
            disabled=isSaving
            onPress={() => {
              let params = keyToJoinLink(whoCanJoin)
              if linkEnabled {
                if !linkHasChanged {
                  setStep(Manage)
                } else {
                  editJoinLink(params)
                }
              } else {
                createJoinLink(params)
              }
            }}
          >
            <U.ButtonText>{s(label())}</U.ButtonText>
            {linkHasChanged
              ? <U.ButtonIcon
                  icon={isSaving
                    ? GroupChatJoinUi.loaderIcon
                    : SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded"}
                />
              : React.null}
          </U.Button>
        </View>
      </>,
    )
  | Manage =>
    let code = joinLink->Option.map(link => link.code)
    let joinLinkURI = JsValue.isTruthy(code)
      ? `https://bsky.app/chat/${code->Option.getOr("")}`
      : "https://bsky.app/"
    let createdAt = joinLink->Option.map(link => U.dateFromString(link.createdAt))
    let currentOption =
      whoCanJoinOptions
      ->Array.find(option => Some(option.name) == joinLink->Option.map(joinLinkToKey))
      ->Option.getOr(whoCanJoinOptions->Array.getUnsafe(0))
    let ownerValue = currentOption.owner
    let memberValue = currentOption.member
    (
      s(
        linkEnabled
          ? l(Lingui.msg({message: "Invite link"}))
          : l(Lingui.msg({message: "Invite link disabled"})),
      ),
      React.null,
      <>
        <View style={Style.Array([Ui.native(U.mtLg)])}>
          {React.jsx(
            CopyTextButton.\"CopyTextButton",
            dict{
              "disabled": JsValue.toUnknown(linkDisabled || !JsValue.isTruthy(code)),
              "label": JsValue.toUnknown(l(Lingui.msg({message: "Invite link"}))),
              "value": JsValue.toUnknown(joinLinkURI),
              "onPress": JsValue.toUnknown(() => shareMetric("copy")),
              "children": JsValue.toUnknown(
                <Ui.Text
                  numberOfLines=1.
                  style={Style.Array([
                    GroupChatJoinUi.mrXs,
                    Ui.textMd,
                    Style.Object(linkDisabled ? t.atoms->U.lowContrast : t.atoms.text),
                  ])}
                >
                  {s(joinLinkURI)}
                </Ui.Text>,
              ),
            },
          )}
          {switch createdAt {
          | Some(createdAt) =>
            <Ui.Text
              style={Style.Array([
                DmInfoPanelUi.mtXs,
                Ui.textXs,
                Style.Object(t.atoms.text_contrast_medium),
              ])}
            >
              {Lingui.trans(
                Lingui.msgTag`Created ${Lingui.Text(
                  U.formatDateTime(i18n, createdAt, {dateStyle: "long", timeStyle: "short"}),
                )}`,
              )}
            </Ui.Text>
          | None => React.null
          }}
        </View>
        {linkEnabled
          ? (
              isOwner
                ? <View style={Style.Array([U.mtLg])}>
                    {React.jsx(
                      EditTextButton.\"EditTextButton",
                      dict{
                        "label": JsValue.toUnknown(l(Lingui.msg({message: "Edit link settings"}))),
                        "value": JsValue.toUnknown(ownerValue),
                        "onPress": JsValue.toUnknown(() => setStep(Generate)),
                        "children": JsValue.toUnknown(
                          <View style={Style.Array([Ui.flex1])}>
                            <Ui.Text style={Style.Array([Ui.textSm])}>{s(ownerValue)}</Ui.Text>
                          </View>,
                        ),
                      },
                    )}
                  </View>
                : <Ui.Text style={Style.Array([U.mtSm, U.mbSm, Ui.textSm])}>
                    {s(memberValue)}
                  </Ui.Text>
            )
          : React.null}
        {linkEnabled
          ? <View
              style={Style.Array([Ui.flexRow, InviteTextButtonUi.justifyBetween, Ui.gapSm, U.mtLg])}
            >
              {isOwner
                ? <U.StackedButton
                    label={l(Lingui.msg({message: "Disable"}))}
                    icon={SvgIconChainLink.\"ChainLinkBroken_Stroke2_Corner0_Rounded"}
                    color=#negative_subtle
                    style={Style.Array([Ui.flex1, Ui.roundedFull])}
                    onPress={() => setStep(ConfirmDisable)}
                  >
                    {Lingui.trans(Lingui.msg({message: "Disable"}))}
                  </U.StackedButton>
                : React.null}
              <U.StackedButton
                disabled=linkDisabled
                label={l(Lingui.msg({message: "Post link"}))}
                icon={SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded"}
                color=#primary_subtle
                style={Style.Array([Ui.flex1, Ui.roundedFull])}
                onPress={() => {
                  shareMetric("post")
                  control->BadgeUi.closeThen(() =>
                    openComposer({text: joinLinkURI, logContext: #Other})
                  )
                }}
              >
                {Lingui.trans(Lingui.msg({message: "Post link"}))}
              </U.StackedButton>
              <U.StackedButton
                disabled=linkDisabled
                label={l(Lingui.msg({message: "Share"}))}
                icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
                color=#primary_subtle
                style={Style.Array([Ui.flex1, Ui.roundedFull])}
                onPress={() => {
                  shareMetric("native")
                  Sharing.shareUrl(joinLinkURI)->ignore
                }}
              >
                {Lingui.trans(Lingui.msg({message: "Share"}))}
              </U.StackedButton>
            </View>
          : <View style={Style.Array([Ui.gapMd, U.mtLg])}>
              <U.Button
                disabled={isEnabling || isDisabling}
                label={l(Lingui.msg({message: "Re-enable invite link"}))}
                color=#primary
                size=#large
                onPress={() => enableJoinLink()}
              >
                <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Re-enable link"}))}</U.ButtonText>
                {isEnabling ? <U.ButtonIcon icon=GroupChatJoinUi.loaderIcon /> : React.null}
              </U.Button>
              <U.Button
                disabled={isEnabling || isDisabling}
                label={l(Lingui.msg({message: "Generate new invite link"}))}
                color=#secondary
                size=#large
                onPress={() => setStep(Generate)}
              >
                <U.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Generate new link"}))}
                </U.ButtonText>
              </U.Button>
            </View>}
      </>,
    )
  | ConfirmDisable => (
      React.null,
      React.null,
      <>
        <View style={Style.Array([Ui.alignCenter, Ui.justifyCenter, U.mbLg])}>
          {React.jsx(
            SvgIconChainLink.\"ChainLinkBroken_Stroke2_Corner0_Rounded",
            dict{
              "fill": JsValue.toUnknown(t.palette->U.negative500),
              "size": JsValue.toUnknown("3xl"),
            },
          )}
        </View>
        <Ui.Text
          style={Style.Array([
            Ui.flex1,
            InviteTextButtonUi.padBottomSm,
            Ui.textCenter,
            U.textLg,
            DmInfoPanelUi.fontBold,
            Ui.leadingSnug,
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Disable this invite link?"}))}
        </Ui.Text>
        <Ui.Text style={Style.Array([U.pb2xl, Ui.textCenter, Ui.textSm, Ui.leadingSnug])}>
          {Lingui.trans(
            Lingui.msg({
              message: "Anyone who has it will no longer be able to join or request to join. You can always create a new one.",
            }),
          )}
        </Ui.Text>
        <View style={Style.Array([Ui.wFull, Ui.gapMd, Ui.justifyEnd])}>
          <U.Button
            color=#negative
            disabled=isDisabling
            size=#large
            label={l(Lingui.msg({message: "Disable link"}))}
            onPress={() => {
              disableJoinLink()
              setStep(Manage)
            }}
          >
            <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Disable link"}))}</U.ButtonText>
          </U.Button>
          <U.Button
            color=#secondary
            size=#large
            label={l(Lingui.msg({message: "Cancel"}))}
            onPress={() => setStep(Manage)}
          >
            <U.ButtonText>{s(l(Lingui.msg({message: "Cancel"})))}</U.ButtonText>
          </U.Button>
        </View>
      </>,
    )
  }
  let (header, content) = if !isOwner && (joinLink->Option.isNone || linkDisabled) {
    (
      s(l(Lingui.msg({message: "Invite link"}))),
      <>
        <View style={Style.Array([U.mtLg])}>
          <Ui.Text style={Style.Array([Ui.textSm])}>
            {Lingui.trans(Lingui.msg({message: "There is no invite link for this group chat."}))}
          </Ui.Text>
        </View>
        <View style={Style.Array([Ui.gapMd, U.mtLg])}>
          <U.Button
            label={l(Lingui.msg({message: "Close"}))}
            color=#primary
            size=#large
            onPress={() => control->BadgeUi.close}
          >
            <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</U.ButtonText>
          </U.Button>
        </View>
      </>,
    )
  } else {
    (header, content)
  }
  <U.Outer
    control
    onClose={() => {
      setStep(defaultStep)
      setWhoCanJoin(defaultWhoCanJoin)
    }}
    nativeOptions={{preventExpansion: true}}
  >
    {React.jsx(Handle.make, dict{})}
    <U.Inner
      header={<View>
        <View
          style={Style.Array([
            U.isWeb
              ? Style.Array([GroupChatJoinUi.px2xl, U.ptXl])
              : Style.Object(dict{"paddingTop": JsValue.toUnknown(10.)}),
          ])}
        >
          {image}
          <Ui.Text style={Style.Array([DmInfoPanelUi.fontBold, DmInfoPanelUi.text2xl, U.mbSm])}>
            {header}
          </Ui.Text>
        </View>
        {React.jsx(Close.make, dict{})}
      </View>}
      label={l(Lingui.msg({message: "Group chat invite link dialog"}))}
      style={Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400.)}))}
      contentContainerStyle={Ui.web(U.pt0)}
    >
      {content}
    </U.Inner>
  </U.Outer>
}

let \"InviteLinkDialog" = React.component(\"InviteLinkDialog")

let make = \"InviteLinkDialog"
