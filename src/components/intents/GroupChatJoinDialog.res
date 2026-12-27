module Join = GroupChatJoinUi
module Invite = ChatInviteUi
module Ui = RescriptUi
module Style = NativeStyle
module Profile = ProfileModeration
module Lex = LexiconBindings
module View = NativeView

type contentProps = {code: option<string>}

let icon = (icon, size, fill) =>
  React.jsx(icon, dict{"size": JsValue.toUnknown(size), "fill": JsValue.toUnknown(fill)})

let codeAction = (code, f) =>
  switch code {
  | Some(code) if JsValue.isTruthy(code) => f(code)
  | _ => ()
  }

let \"GroupChatJoinDialogContent" = (props: contentProps) => {
  let code = props.code
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let {groupChatJoinDialogControl: control} = Join.useIntentDialogs()
  let {hasSession} = Invite.useSession()
  let moderationOpts = Join.useModerationOpts()
  let navigation = Join.useNavigation()
  let queryClient = Join.useQueryClient()
  let ax = PostUi.useAnalytics()
  let logViewOnce = Join.useCallOnce()
  React.useEffect3(() => {
    logViewOnce(() =>
      ax->PostUi.metric(
        "groupchat:landingPage:view",
        dict{"hasSession": JsValue.toUnknown(hasSession)},
      )
    )
    None
  }, (ax, hasSession, logViewOnce))
  let {data, error, isLoading} = Join.useJoinLinkPreviewsQuery({
    codes: ?{JsValue.isTruthy(code) ? code->Option.map(code => [code]) : None},
    hasSession,
    staleTime: 0.0,
  })
  let {mutate: joinGroupChat, isPending: isJoinPending} = Join.useJoin(
    Some({
      onSuccess: data =>
        switch data.status {
        | "pending" =>
          codeAction(code, code => Join.setRequested(queryClient, code, true))
          ax->PostUi.metric("groupchat:inviteLink:redeem", dict{})
          control->BadgeUi.closeThen(() =>
            Join.toast(
              l(
                Lingui.msg({
                  message: "Access requested! The group owner will review your request.",
                }),
              ),
            )
          )
        | "joined" =>
          switch data.convo {
          | Nullable.Value(convo) if JsValue.isTruthy(convo.id) =>
            codeAction(code, code => Join.invalidate(queryClient, code)->ignore)
            ax->PostUi.metric("groupchat:inviteLink:redeem", dict{})
            control->BadgeUi.closeThen(() => {
              Join.toast(l(Lingui.msg({message: "Successfully joined the group chat!"})))
              navigation->Join.navigate(
                #MessagesConversation,
                {conversation: (data->Join.joinedConvo).id},
              )
            })
          | _ =>
            Join.warn(
              "Request to join group chat returned no convo ID",
              {
                status: data.status,
                convoId: data.convo->Nullable.toOption->Option.map(convo => convo.id),
              },
            )
          }
        | _ => ()
        },
      onError: reason => {
        let error = JsValue.toUnknown(reason)
        let defaultError = l(
          Lingui.msg({message: "Failed to join the group chat. Please try again."}),
        )
        let errorMessage = if Join.isNetworkError(error) {
          l(
            Lingui.msg({
              message: "There was a problem with your internet connection, please try again",
            }),
          )
        } else {
          switch Join.matchError(error, Join.requestJoin) {
          | Some("ConvoLocked") => l(Lingui.msg({message: "This conversation is locked."}))
          | Some("FollowRequired") =>
            l(Lingui.msg({message: "Only followers can join this group chat."}))
          | Some("InvalidCode") => l(Lingui.msg({message: "Invalid group chat code."}))
          | Some("LinkDisabled") => l(Lingui.msg({message: "This invite link has been disabled."}))
          | Some("MemberLimitReached") =>
            let text = l(Lingui.msg({message: "The member limit has been reached."}))
            let preview =
              data->Nullable.toOption->Option.flatMap(data => data.joinLinkPreviews->Array.get(0))
            switch Lex.asType(Invite.previewSchema, preview) {
            | Nullable.Value(preview) =>
              switch preview.convo {
              | Nullable.Value(convo) if JsValue.isTruthy(convo.id) =>
                ax->PostUi.metric(
                  "groupchat:join:memberLimitReached",
                  dict{"convoId": JsValue.toUnknown(convo.id)},
                )
              | _ => ()
              }
            | _ => ()
            }
            text
          | Some("UserKicked") =>
            l(
              Lingui.msg({
                message: "You have been previously removed from this group and can’t join it using this link.",
              }),
            )
          | _ => defaultError
          }
        }
        Join.toast(errorMessage)
      },
    }),
  )
  let {mutate: withdrawRequest, isPending: isWithdrawPending} = Join.useWithdraw(
    Some({
      onSuccess: _ => {
        codeAction(code, code => Join.setRequested(queryClient, code, false))
        control->BadgeUi.closeThen(() =>
          Join.toast(l(Lingui.msg({message: "Join request rescinded."})))
        )
      },
      onError: reason => {
        let error = JsValue.toUnknown(reason)
        let defaultError = l(
          Lingui.msg({message: "Failed to rescind your request. Please try again."}),
        )
        let errorMessage = if Join.isNetworkError(error) {
          l(
            Lingui.msg({
              message: "There was a problem with your internet connection, please try again",
            }),
          )
        } else if Join.matchError(error, Join.withdrawJoinRequest) == Some("InvalidJoinRequest") {
          l(Lingui.msg({message: "Invalid rescind request."}))
        } else {
          defaultError
        }
        Join.toast(errorMessage)
      },
    }),
  )
  let {
    state: interacted,
    onIn: onInteract,
    onOut: onInteractOut,
  } = UseInteractionState.useInteractionState()
  switch (data, moderationOpts) {
  | (Nullable.Value(data), Nullable.Value(moderationOpts)) if !isLoading =>
    if JsValue.isTruthy(error) {
      <>
        {icon(
          SvgIconChainLink.\"ChainLinkBroken_Stroke2_Corner0_Rounded",
          "3xl",
          t.palette.primary_500,
        )}
        <Ui.Text style={Style.Array([Ui.textCenter, Join.textLg, Ui.fontSemiBold])}>
          {Lingui.trans(Lingui.msg({message: "This invite link is invalid"}))}
        </Ui.Text>
        <Join.Button
          label={l(Lingui.msg({message: "Close this dialog"}))}
          accessibilityHint={l(Lingui.msg({message: "Close this dialog"}))}
          onPress={() => control->BadgeUi.close}
          color=#primary
          size=#large
          style={Style.Array([Ui.wFull])}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Close"}))}</BadgeUi.ButtonText>
        </Join.Button>
      </>
    } else {
      switch Lex.asType(Invite.previewSchema, data.joinLinkPreviews->Array.get(0)) {
      | Nullable.Value(joinLinkPreview) =>
        let convoId = joinLinkPreview.convoId
        let isFollowing =
          joinLinkPreview.owner
          ->Invite.ownerViewer
          ->Nullable.toOption
          ->Option.map(viewer => JsValue.isTruthy(viewer.followedBy))
          ->Option.getOr(false)
        let hasRequested =
          !JsValue.isTruthy(joinLinkPreview.convo) &&
          joinLinkPreview.viewer
          ->Nullable.toOption
          ->Option.map(viewer => viewer.requestedAt->Nullable.toOption->Option.isSome)
          ->Option.getOr(false)
        let defaultIcon =
          isJoinPending || isWithdrawPending
            ? Join.loaderIcon
            : SvgIconArrowBoxRight.\"ArrowBoxRight_Stroke2_Corner3_Rounded"
        let defaultText = joinLinkPreview.requireApproval
          ? l(Lingui.msg({message: "Request to join"}))
          : l(Lingui.msg({message: "Join"}))
        let (canJoin, buttonIconImage, buttonText, buttonColor) = if (
          joinLinkPreview.memberCount >= joinLinkPreview.memberLimit
        ) {
          (
            false,
            SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded",
            l(Lingui.msg({message: "This chat is full"})),
            #secondary,
          )
        } else if joinLinkPreview.joinRule == "followedByOwner" && !isFollowing {
          (
            false,
            SvgIconRaisingHand.\"RaisingHand4Finger_Stroke2_Corner2_Rounded",
            l(Lingui.msg({message: "Only people the chat owner follows can join"})),
            #secondary,
          )
        } else if hasRequested {
          (
            true,
            SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
            l(Lingui.msg({message: "Rescind request"})),
            #secondary,
          )
        } else {
          (true, defaultIcon, defaultText, #primary)
        }
        let handleJoin = () => codeAction(code, code => joinGroupChat({code: code}))
        let handleWithdraw = () =>
          if JsValue.isTruthy(convoId) {
            withdrawRequest({convoId: convoId})
          }
        <>
          <View style={Style.Array([Ui.wFull, Ui.pyLg, Ui.alignCenter])}>
            <AvatarBubbles
              profiles={[joinLinkPreview.owner]}
              count=joinLinkPreview.memberCount
              self=true
              size=135.0
            />
            <View style={Style.Array([Ui.wFull, Ui.gapSm, Ui.alignCenter, Join.mtLg])}>
              <View>
                <Ui.Text
                  style={Style.Array([
                    Join.mb2xs,
                    Ui.textCenter,
                    Ui.textSm,
                    Ui.fontMedium,
                    Style.Object(t.atoms.text_contrast_high),
                  ])}
                >
                  {Lingui.trans(Lingui.msg({message: "Group chat"}))}
                </Ui.Text>
                <Ui.Text style={Style.Array([Ui.textCenter, Join.text3xl, Invite.fontBold])}>
                  {React.string(joinLinkPreview.name)}
                </Ui.Text>
              </View>
              <View style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
                <Ui.Text style={Style.Array([Ui.textCenter, Ui.textXs, Ui.leadingSnug])}>
                  {Lingui.trans(
                    Lingui.msg({
                      message: Lingui.macroTemplate`${Lingui.Number(
                        joinLinkPreview.memberCount,
                      )}/${Lingui.Number(joinLinkPreview.memberLimit)} ${Lingui.Text(
                        Lingui.pluralText(
                          joinLinkPreview.memberLimit,
                          {one: "member", other: "members"},
                        ),
                      )}`,
                      comment: "The number of members in a group chat, in the format '{members}/{total} members'.",
                    }),
                  )}
                </Ui.Text>
                <View style={Style.Array([Ui.flexRow, Join.mlMd])}>
                  {React.jsx(
                    SvgIconPerson.\"PersonGroup_Stroke2_Corner2_Rounded",
                    dict{
                      "size": JsValue.toUnknown("xs"),
                      "style": JsValue.toUnknown(
                        Style.Array([Join.mrXs, Style.Object(t.atoms.text)]),
                      ),
                    },
                  )}
                </View>
                <Ui.Text style={Style.Array([Ui.textCenter, Ui.textXs, Ui.leadingSnug])}>
                  {React.string(
                    joinLinkPreview.joinRule == "followedByOwner"
                      ? l(Lingui.msg({message: "Followers can join"}))
                      : l(Lingui.msg({message: "Anyone can join"})),
                  )}
                </Ui.Text>
              </View>
              <View
                style={Style.Array([
                  Join.px2xl,
                  Ui.wFull,
                  Ui.flexRow,
                  Ui.gapXs,
                  Ui.alignCenter,
                  Ui.justifyCenter,
                ])}
              >
                <Ui.Text
                  emoji=true
                  style={Style.Array([
                    Ui.flexShrink,
                    Ui.textCenter,
                    Ui.textSm,
                    Ui.leadingSnug,
                    Ui.fontSemiBold,
                    Join.webStyle(dict{"minWidth": JsValue.toUnknown(0.0)}),
                  ])}
                  numberOfLines=1.0
                >
                  {Lingui.transWithComponents(
                    Lingui.msg({
                      message: Lingui.macroTemplate`By <0>${Lingui.Text(
                        CreateSanitizedDisplayName.createSanitizedDisplayName(
                          joinLinkPreview.owner,
                          Some(true),
                          Nullable.make(
                            Profile.moderate(
                              joinLinkPreview.owner,
                              moderationOpts,
                            )->ConvoHeaderUi.displayNameModeration(#displayName),
                          ),
                        ),
                      )}</0>`,
                      comment: "The group chat creator, in the format 'By {displayName}'.",
                    }),
                    dict{
                      "0": React.jsx(
                        Invite.inlineLinkText,
                        dict{
                          "label": JsValue.toUnknown(
                            `@${joinLinkPreview.owner->Invite.ownerHandle}`,
                          ),
                          "to": JsValue.toUnknown(Invite.makeProfileLink(joinLinkPreview.owner)),
                          "style": JsValue.toUnknown(
                            Style.Array([
                              Ui.flexShrink,
                              Ui.leadingSnug,
                              Ui.textSm,
                              Ui.fontSemiBold,
                              Style.Object(t.atoms.text),
                              interacted
                                ? Style.Object(
                                    dict{
                                      ...Join.webProps(
                                        dict{
                                          "outline": JsValue.toUnknown(0.0),
                                          "textDecorationLine": JsValue.toUnknown("underline"),
                                          "textDecorationColor": JsValue.toUnknown(
                                            t.palette->Join.contrast1000,
                                          ),
                                        },
                                      ),
                                    },
                                  )
                                : Style.False,
                            ]),
                          ),
                          ...Join.webProps(
                            dict{
                              "onMouseEnter": JsValue.toUnknown(() => onInteract()),
                              "onMouseLeave": JsValue.toUnknown(() => onInteractOut()),
                            },
                          ),
                        },
                      ),
                    },
                  )}
                </Ui.Text>
                <ProfileBadges profile=joinLinkPreview.owner size=#sm />
                <Ui.Text
                  style={Style.Array([
                    Ui.flexShrink,
                    Ui.textCenter,
                    Ui.leadingSnug,
                    Ui.textSm,
                    Style.Object(t.atoms.text_contrast_high),
                    Join.webStyle(dict{"minWidth": JsValue.toUnknown(0.0)}),
                  ])}
                  numberOfLines=1.0
                >
                  {React.string(
                    Handles.sanitizeHandle(
                      joinLinkPreview.owner->Invite.ownerHandle,
                      Some("@"),
                      None,
                    ),
                  )}
                </Ui.Text>
              </View>
            </View>
          </View>
          {if JsValue.isTruthy(joinLinkPreview.convo) {
            <Join.Button
              testID="openButton"
              onPress={() =>
                control->BadgeUi.closeThen(() =>
                  navigation->Join.navigate(#MessagesConversation, {conversation: convoId})
                )}
              label={l(Lingui.msg({message: "Open group chat"}))}
              accessibilityHint={l(Lingui.msg({message: "Open this group chat"}))}
              size=#large
              color=#primary
              disabled={!JsValue.isTruthy(code)}
              style={Style.Array([Ui.wFull])}
            >
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Open chat"}))}
              </BadgeUi.ButtonText>
              <Invite.ButtonIcon icon=SvgIconArrow.\"ArrowRight_Stroke2_Corner0_Rounded" />
            </Join.Button>
          } else {
            <Join.Button
              testID="joinButton"
              onPress={hasRequested ? handleWithdraw : handleJoin}
              label={joinLinkPreview.requireApproval
                ? l(Lingui.msg({message: "Request access to group chat"}))
                : l(Lingui.msg({message: "Join group chat"}))}
              accessibilityHint={joinLinkPreview.requireApproval
                ? l(Lingui.msg({message: "Tap to request access to join this group chat"}))
                : l(Lingui.msg({message: "Tap to join this group chat immediately"}))}
              size=#large
              color=buttonColor
              disabled={isJoinPending || isWithdrawPending || !JsValue.isTruthy(code) || !canJoin}
              style={Style.Array([Ui.wFull])}
            >
              <Invite.ButtonIcon icon=buttonIconImage />
              <BadgeUi.ButtonText>{React.string(buttonText)}</BadgeUi.ButtonText>
            </Join.Button>
          }}
        </>
      | _ =>
        <>
          <View style={Style.Array([Ui.pyLg, Ui.alignCenter])}>
            <View style={Style.Array([Ui.gapSm, Ui.alignCenter, Join.mtLg])}>
              {icon(
                SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
                "3xl",
                t.atoms.text_contrast_high->Ui.color,
              )}
              <Ui.Text
                style={Style.Array([
                  Join.mb2xs,
                  Ui.textCenter,
                  Join.textLg,
                  Ui.fontMedium,
                  Style.Object(t.atoms.text_contrast_high),
                ])}
              >
                {Lingui.trans(Lingui.msg({message: "Chat invite link no longer available"}))}
              </Ui.Text>
            </View>
          </View>
          <Join.Button
            testID="joinButton"
            onPress={() => control->BadgeUi.close}
            label={l(Lingui.msg({message: "Close this dialog"}))}
            accessibilityHint={l(Lingui.msg({message: "Close this dialog"}))}
            size=#large
            color=#secondary
            style={Style.Array([Ui.wFull])}
          >
            <BadgeUi.ButtonText>
              {React.string(l(Lingui.msg({message: "Close"})))}
            </BadgeUi.ButtonText>
          </Join.Button>
        </>
      }
    }
  | _ =>
    <View style={Style.Array([RequestUi.p2xl])}>
      <Join.Loader size=#xl />
    </View>
  }
}

let \"GroupChatJoinDialogContent" = React.component(\"GroupChatJoinDialogContent")

let \"GroupChatJoinDialogInner" = (props: contentProps) => {
  let l = Lingui.useLingui().translate
  <BadgeUi.DialogScrollableInner
    label={l(Lingui.msg({message: "Join group chat"}))}
    style={Style.Array([
      Join.webStyle(
        dict{"maxWidth": JsValue.toUnknown(400.0), "borderRadius": JsValue.toUnknown(36.0)},
      ),
    ])}
  >
    <View style={Style.Array([AfterReportUi.gap2xl, Ui.alignCenter])}>
      {React.jsx(\"GroupChatJoinDialogContent", {code: props.code})}
    </View>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </BadgeUi.DialogScrollableInner>
}

let \"GroupChatJoinDialogInner" = React.component(\"GroupChatJoinDialogInner")

@react.component
let make = () => {
  let {groupChatJoinDialogControl, groupChatJoinState} = Join.useIntentDialogs()
  <BadgeUi.DialogOuter control=groupChatJoinDialogControl nativeOptions={{preventExpansion: true}}>
    {React.jsx(AfterReportUi.Handle.make, dict{})}
    {React.jsx(
      \"GroupChatJoinDialogInner",
      {code: groupChatJoinState->Nullable.toOption->Option.flatMap(state => state.code)},
    )}
  </BadgeUi.DialogOuter>
}

let \"GroupChatJoinDialog" = make
