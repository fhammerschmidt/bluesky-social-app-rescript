module Landing = JoinRequestUi
module Invite = ChatInviteUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings

let getBackgroundImage = (themeName, gtMobile) =>
  switch themeName {
  | "dark" => gtMobile ? Landing.desktopDarkBg : Landing.mobileDarkBg
  | "dim" => gtMobile ? Landing.desktopDimBg : Landing.mobileDimBg
  | _ => gtMobile ? Landing.desktopLightBg : Landing.mobileLightBg
  }

type props = {setScreenState: Landing.screenState => unit}
type wrapperProps = {children: React.element}

let \"Wrapper" = (props: wrapperProps) => {
  let t = Ui.useTheme()
  let isDarkMode = t->Landing.themeName != "light"
  <>
    <Landing.Logo
      width=136.0
      fill=t.palette.primary_500
      style={Style.Array([Ui.absolute, Style.Object(dict{"top": JsValue.toUnknown(40.0)})])}
    />
    <View
      style={Style.Array([
        Landing.zoomFadeIn,
        Ui.alignCenter,
        Landing.gapLg,
        RequestUi.p2xl,
        Landing.pt4xl,
        Style.Object(t.atoms.bg),
        Style.Object(t.atoms->Landing.shadowXl),
        isDarkMode
          ? Style.Array([Ui.border, Style.Object(t.atoms.border_contrast_low)])
          : Style.Null,
        Style.Object(
          dict{
            "borderRadius": JsValue.toUnknown(48.0),
            "maxWidth": JsValue.toUnknown(320.0),
            "width": JsValue.toUnknown("90%"),
          },
        ),
      ])}
    >
      {props.children}
    </View>
  </>
}

let \"Wrapper" = React.component(\"Wrapper")

module Wrapper = {
  let make = \"Wrapper"
}

let \"ActionButtons" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let isDarkMode = t->Landing.themeName != "light"
  <View style={Style.Array([Ui.wFull, Ui.gapMd])}>
    <Landing.Button
      testID="signInButton"
      onPress={() => props.setScreenState(Landing.login)}
      label={l(Lingui.msg({message: "Sign in"}))}
      accessibilityHint={l(
        Lingui.msg({message: "Opens flow to sign in to your existing Bluesky account"}),
      )}
      size=#large
      color=#primary
      style={Style.Array([Ui.wFull])}
    >
      <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Sign in"}))}</BadgeUi.ButtonText>
    </Landing.Button>
    <Landing.Button
      testID="createAccountButton"
      onPress={() => props.setScreenState(Landing.createAccount)}
      label={l(Lingui.msg({message: "Create new account"}))}
      accessibilityHint={l(Lingui.msg({message: "Opens flow to create a new Bluesky account"}))}
      size=#large
      color={isDarkMode ? #secondary_inverted : #secondary}
      style={Style.Array([Ui.wFull])}
    >
      <BadgeUi.ButtonText>
        {Lingui.trans(Lingui.msg({message: "Create account"}))}
      </BadgeUi.ButtonText>
    </Landing.Button>
  </View>
}

let \"ActionButtons" = React.component(\"ActionButtons")

let \"JoinRequest" = (props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {gtMobile, gtTablet} = Landing.useBreakpoints()
  let moderationOpts = GroupChatJoinUi.useModerationOpts()
  React.useEffect1(() => {
    ax->PostUi.metric("groupchat:landingPage:view", dict{"hasSession": JsValue.toUnknown(false)})
    None
  }, [ax])
  let contextJoinRequest = Landing.useActiveGroupChatJoinRequest()
  let code = contextJoinRequest->Nullable.toOption->Option.flatMap(landing => landing.code)
  let {data, error} = Landing.useJoinLinkPreviewsQuery({
    codes: JsValue.isTruthy(code) ? code->Option.map(code => [code]) : None,
    hasSession: false,
  })
  let background = getBackgroundImage(t->Landing.themeName, gtMobile)
  let rawPreview =
    data->Nullable.toOption->Option.flatMap(data => data.joinLinkPreviews->Array.get(0))
  <View
    style={Style.Array([Landing.utilScreenOuter, Ui.wFull, Style.Object(t.atoms.bg_contrast_25)])}
  >
    <Landing.ImageBackground
      source=background
      style={Style.Array([Landing.utilScreenOuter, Ui.wFull, Ui.flex1, Ui.justifyCenter])}
      contentFit={gtTablet ? #contain : #cover}
    >
      <View
        style={Style.Array([Landing.utilScreenOuter, Ui.wFull, Ui.justifyCenter, Ui.alignCenter])}
      >
        {if (
          JsValue.isTruthy(error) ||
          (JsValue.isTruthy(data) && !Lex.isType(Invite.previewSchema, rawPreview))
        ) {
          <Wrapper>
            {React.jsx(
              SvgIconChainLink.\"ChainLinkBroken_Stroke2_Corner0_Rounded",
              dict{
                "fill": JsValue.toUnknown(t.palette.primary_500),
                "size": JsValue.toUnknown("3xl"),
              },
            )}
            <Ui.Text
              style={Style.Array([
                Landing.mbSm,
                Ui.textCenter,
                Invite.textLg,
                Ui.fontSemiBold,
                Style.Object(t.atoms.text),
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Chat invite link no longer available"}))}
            </Ui.Text>
            {React.jsx(\"ActionButtons", props)}
          </Wrapper>
        } else {
          switch (data, moderationOpts) {
          | (Nullable.Value(_), Nullable.Value(moderationOpts)) =>
            switch Lex.asType(Invite.previewSchema, rawPreview) {
            | Nullable.Value(joinLinkPreview) =>
              <Wrapper>
                {React.jsx(
                  AvatarBubbles.\"AvatarBubbles",
                  {
                    AvatarBubbles.profiles: [joinLinkPreview.owner],
                    count: joinLinkPreview.memberCount,
                    size: 135.0,
                  },
                )}
                <View style={Style.Array([Ui.gap2xs])}>
                  <View
                    style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.justifyCenter, Ui.gapSm])}
                  >
                    <Ui.Text
                      style={Style.Array([
                        Ui.textCenter,
                        Ui.textXs,
                        Ui.leadingSnug,
                        Style.Object(t.atoms.text_contrast_medium),
                      ])}
                    >
                      {Lingui.trans(Lingui.msg({message: "Group chat"}))}
                    </Ui.Text>
                    <View style={Style.Array([Ui.flexRow, Ui.alignCenter])}>
                      {React.jsx(
                        SvgIconPerson.\"PersonGroup_Stroke2_Corner2_Rounded",
                        dict{
                          "size": JsValue.toUnknown("xs"),
                          "style": JsValue.toUnknown(
                            Style.Array([
                              Landing.mr2xs,
                              Style.Object(t.atoms.text_contrast_medium),
                            ]),
                          ),
                        },
                      )}
                      <Ui.Text
                        style={Style.Array([
                          Ui.textCenter,
                          Ui.textXs,
                          Ui.leadingSnug,
                          Style.Object(t.atoms.text_contrast_medium),
                        ])}
                      >
                        {Lingui.trans(
                          Lingui.msg({
                            message: Lingui.macroTemplate`${Lingui.Number(
                              joinLinkPreview.memberCount,
                            )}/${Lingui.Number(joinLinkPreview.memberLimit)}`,
                            context: "group-chat-member-count",
                            comment: "The number of active group chat members out of the total number allowed.",
                          }),
                        )}
                      </Ui.Text>
                    </View>
                  </View>
                  <Ui.Text
                    style={Style.Array([
                      Ui.textCenter,
                      Landing.text4xl,
                      Ui.leadingTight,
                      Invite.fontBold,
                      Style.Object(t.atoms.text),
                    ])}
                  >
                    {React.string(joinLinkPreview.name)}
                  </Ui.Text>
                </View>
                <View style={Style.Array([Ui.wFull])}>
                  <View
                    style={Style.Array([
                      Ui.flexRow,
                      Ui.gapXs,
                      Ui.alignCenter,
                      Ui.justifyCenter,
                      Landing.mbXs,
                    ])}
                  >
                    <Ui.Text
                      style={Style.Array([
                        Ui.textCenter,
                        Ui.textSm,
                        Ui.leadingSnug,
                        Ui.fontSemiBold,
                        Style.Object(t.atoms.text),
                        Ui.maxWFull,
                      ])}
                    >
                      {Lingui.trans(
                        Lingui.msg({
                          message: Lingui.macroTemplate`By ${Lingui.Text(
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
                          )}`,
                          comment: "The owner (creator) of a group chat.",
                        }),
                      )}
                    </Ui.Text>
                    <ProfileBadges profile=joinLinkPreview.owner size=#sm />
                  </View>
                  <Ui.Text
                    style={Style.Array([
                      Ui.textCenter,
                      Ui.textXs,
                      Ui.leadingSnug,
                      Ui.fontMedium,
                      Style.Object(t.atoms.text_contrast_medium),
                      Ui.maxWFull,
                    ])}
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
                <Ui.Text
                  style={Style.Array([
                    Ui.textCenter,
                    Ui.textSm,
                    Ui.leadingSnug,
                    Style.Object(t.atoms.text_contrast_high),
                  ])}
                >
                  {React.string(
                    joinLinkPreview.requireApproval
                      ? l(Lingui.msg({message: "Sign in to request access to this group chat."}))
                      : l(Lingui.msg({message: "Sign in to accept invite."})),
                  )}
                  {React.string(" ")}
                  {joinLinkPreview.joinRule == "followedByOwner"
                    ? React.string(
                        l(
                          Lingui.msgTag`Only people ${Lingui.Text(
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
                          )} follows can join.`,
                        ),
                      )
                    : React.null}
                </Ui.Text>
                {React.jsx(\"ActionButtons", props)}
              </Wrapper>
            | _ => React.null
            }
          | _ => React.null
          }
        }}
      </View>
    </Landing.ImageBackground>
  </View>
}

let \"JoinRequest" = React.component(\"JoinRequest")
