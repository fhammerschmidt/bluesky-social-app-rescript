module Style = NativeStyle

let completeViewCountHint: PostViewCountUi.completion = {
  id: PostViewCountUi.postViewCountHint,
  completed: true,
  data: None,
}

let isCompletingViewCountHint = (
  mutation: ReactQuery.pendingMutation<PostViewCountUi.completion>,
) => mutation.state.variables === Nullable.make(completeViewCountHint)

type props = {post: RescriptAtproto.PostView.t}

let \"PostViewCount" = React.component(({post}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let navigation = ReactNavigation.useNavigation()
  let {currentAccount} = PostPresentationUi.useSession()
  let ageAssurance = ModerationScreenUi.useAgeAssurance()
  let flags = PostViewCountUi.ageFlags(ageAssurance)
  let state = PostViewCountUi.ageState(ageAssurance)
  let control = DraftUi.usePromptControl()
  let {data: preferences} = ContentAndMediaSettings.usePreferencesQuery()
  let hideMutation = ContentAndMediaSettings.useSetHidePostViewCountsMutation()
  let setHidePostViewCounts = ReactQuery.callbackMutate(hideMutation)
  let isPending = ReactQuery.callbackMutationPending(hideMutation)
  let nuxResult = PostViewCountUi.useNux(PostViewCountUi.postViewCountHint)
  let nux = PostViewCountUi.nuxData(nuxResult)
  let nuxStatus = PostViewCountUi.nuxStatus(nuxResult)
  let {mutate: saveNux} = PostViewCountUi.useSaveNux()
  let savingHint = ReactQuery.useIsMutating({
    mutationKey: PostViewCountUi.saveNuxMutationKey,
    predicate: isCompletingViewCountHint,
  })
  // Hide the hint even when a second post mounts before preferences refetch.
  let showHint =
    nuxStatus == #ready &&
    !(
      switch nux {
      | Nullable.Value(nux) => nux.completed
      | _ => false
      }
    ) &&
    savingHint == 0.0
  let formatCount = PostControlUtils.useFormatPostStatCount()
  let count = RescriptAtproto.PostView.viewCount(post)
  let showViewCounts = switch preferences {
  | Nullable.Value(prefs) => prefs.bskyAppState.hidePostViewCounts !== Nullable.make(true)
  | _ => true
  }
  let onPressViewCount = () => {
    if showHint {
      saveNux(completeViewCountHint)
    }
    BadgeUi.openDialog(control)
  }
  let onShowViewCountsChange = show => {
    PostUi.metric(
      analytics,
      show ? "postViewCounts:show" : "postViewCounts:hide",
      dict{"context": JsValue.toUnknown("interstitial")},
    )
    setHidePostViewCounts(
      !show,
      {
        onError: error => {
          ContentAndMediaSettings.showToast(
            translate(Lingui.msgTag`There was an issue saving your preference. Please try again.`),
          )
          if !ContentAndMediaSettings.isNetworkError(JsValue.toUnknown(error)) {
            ContentAndMediaSettings.logError(
              ContentAndMediaSettings.analyticsLogger(analytics),
              "Failed to save post view count preference",
              {safeMessage: JsValue.toUnknown(error)},
            )
          }
        },
      },
    )
  }
  let onOpenSettings = () =>
    BadgeUi.closeThen(control, () =>
      ReactNavigation.navigate(navigation, "ContentAndMediaSettings")
    )
  if (
    currentAccount->Nullable.toOption->Option.map(account => account.did) !==
      Some(RescriptAtproto.PostView.authorDid(post)) ||
    PostViewCountUi.isLoading(state) ||
    !PostViewCountUi.hasDeclaredAge(flags) ||
    flags.isDeclaredUnderAdultAge
  ) {
    React.null
  } else {
    switch count {
    | Some(count) if JsValue.isSafeInteger(count) && count >= 1.0 =>
      <>
        {if !JsValue.isTruthy(preferences) {
          ReactElements.FalsyChild.make(JsValue.toUnknown(preferences))
        } else if !showViewCounts {
          ReactElements.falseNode
        } else {
          <PostViewCountUi.Button
            testID="postViewCount"
            label={translate(
              Lingui.msg({
                message: Lingui.pluralText(count, {one: "# view", other: "# views"}),
                comment: "Post view count.",
              }),
            )}
            accessibilityHint={translate(Lingui.msgTag`Opens view count information and settings`)}
            onPress=onPressViewCount
            style=RescriptUi.gapXs
          >
            {({hovered}) => {
              let color = hovered ? theme.atoms.text : theme.atoms.text_contrast_medium
              <>
                <RescriptUi.Text style={Style.Array([RescriptUi.textSm, Style.Object(color)])}>
                  {Lingui.transWithComponents(
                    Lingui.msg({
                      message: Lingui.macroTemplate`<0>${Lingui.Text(
                        formatCount(count),
                      )}</0> ${Lingui.Text(
                        Lingui.pluralText(count, {one: "view", other: "views"}),
                      )}`,
                      comment: "Post view count. The number is bold and may use compact notation, such as 1.8K.",
                    }),
                    dict{
                      "0": <RescriptUi.TextSlot
                        style={Style.Array([
                          RescriptUi.textSm,
                          RescriptUi.fontSemiBold,
                          Style.Object(color),
                        ])}
                      />,
                    },
                  )}
                </RescriptUi.Text>
                {showHint ? <PostViewCountUi.Dot inline=true /> : ReactElements.falseNode}
              </>
            }}
          </PostViewCountUi.Button>
        }}
        <PostViewCountUi.PromptOuter control testID="postViewCountDialog">
          <DraftUi.Prompt.Content>
            <DraftUi.Prompt.Title>
              {Lingui.trans(Lingui.msgTag`Post view count`)}
            </DraftUi.Prompt.Title>
            <DraftUi.Prompt.Description>
              {Lingui.trans(
                Lingui.msgTag`An estimate of how many times people saw your post on Bluesky. No one else can see this number.`,
              )}
              {React.string("\n\n")}
              {Lingui.transWithComponents(
                Lingui.msgTag`If you like, you can disable view counts below. You can re-enable them at any time from your <0>content and media</0> settings.`,
                dict{
                  "0": <PostViewCountUi.InlineLinkText
                    to={{screen: "ContentAndMediaSettings"}}
                    label={translate(Lingui.msgTag`Content and media`)}
                    style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}
                    onPress={PostViewCountUi.createStaticClickIfUnmodified(onOpenSettings).onPress}
                  />,
                },
              )}
            </DraftUi.Prompt.Description>
            <ProfileSectionUi.Divider />
            <SettingsScreenUi.Toggle.Item
              name="show_post_view_counts"
              testID="postViewCountDialogToggle"
              label={translate(Lingui.msgTag`See view counts on your posts`)}
              value=showViewCounts
              disabled={!JsValue.isTruthy(preferences) || isPending}
              onChange=onShowViewCountsChange
              style={Style.Array([RescriptUi.wFull, RescriptUi.pyLg])}
            >
              <SettingsScreenUi.Toggle.LabelText
                style={Style.Array([RescriptUi.flex1, RescriptUi.textMd, RescriptUi.fontNormal])}
              >
                {Lingui.trans(Lingui.msgTag`See view counts on your posts`)}
              </SettingsScreenUi.Toggle.LabelText>
              <SettingsScreenUi.Toggle.Platform />
            </SettingsScreenUi.Toggle.Item>
            <ProfileSectionUi.Divider style={Style.Array([RescriptUi.mbLg])} />
          </DraftUi.Prompt.Content>
          <DraftUi.Prompt.Actions>
            <PostViewCountUi.CloseButton
              label={translate(Lingui.msgTag`Got it`)}
              size=#large
              color=#primary
              onPress={() => PostViewCountUi.closeResult(control)}
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Got it`)}</BadgeUi.ButtonText>
            </PostViewCountUi.CloseButton>
          </DraftUi.Prompt.Actions>
        </PostViewCountUi.PromptOuter>
      </>
    | _ => React.null
    }
  }
})

let make = \"PostViewCount"
