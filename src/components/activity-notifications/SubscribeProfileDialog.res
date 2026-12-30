module Style = NativeStyle

type preference = Disabled | Posts | PostsAndReplies | RepliesOnly

let fromSubscription = (sub: ProfileModeration.activitySubscription) =>
  switch (sub.post, sub.reply) {
  | (false, false) => Disabled
  | (true, false) => Posts
  | (true, true) => PostsAndReplies
  | (false, true) => RepliesOnly
  }

let rawSubscription = (preference): ProfileModeration.activitySubscription =>
  switch preference {
  | Disabled => {post: false, reply: false}
  | Posts => {post: true, reply: false}
  | PostsAndReplies => {post: true, reply: true}
  | RepliesOnly => {post: false, reply: true}
  }

let initialPreference = profile =>
  switch ProfileModeration.viewer(profile)
  ->Nullable.toOption
  ->Option.flatMap(viewer => ProfileModeration.activitySubscription(viewer)->Nullable.toOption) {
  | Some(subscription) => fromSubscription(subscription)
  | None => Disabled
  }

let updatePreference = (previous, values) => {
  let post = values->Array.includes("post")
  let reply = values->Array.includes("reply")
  switch (previous, post, reply) {
  | (Disabled | Posts, _, true) => PostsAndReplies
  | (Posts | PostsAndReplies, false, _) => Disabled
  | (_, false, false) => Disabled
  | (_, true, false) => Posts
  | (_, true, true) => PostsAndReplies
  | (_, false, true) => RepliesOnly
  }
}

type request = {subject: string, activitySubscription: ProfileModeration.activitySubscription}
type response = {subject: string, activitySubscription?: ProfileModeration.activitySubscription}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external putActivitySubscription: RescriptAtproto.Client.method<request, response> =
  "putActivitySubscription"

let removeSubscription = (queryClient, did) =>
  ReactQuery.updateQueryData(
    queryClient,
    ActivitySubscriptionsQueries.\"RQKEY_getActivitySubscriptions",
    (old: Nullable.t<ReactQuery.infiniteData<ProfileRelationCache.subscriptionsPage>>) =>
      switch old {
      | Nullable.Value(data) =>
        Nullable.make(
          ObjectSpread.copyUpdate(data, () => {
            let pages = data.pages->Array.map(
              page =>
                ObjectSpread.copyUpdate(
                  page,
                  () =>
                    dict{
                      "subscriptions": JsValue.toUnknown(
                        page.subscriptions->Array.filter(
                          item => ProfileModeration.did(item) !== did,
                        ),
                      ),
                    },
                ),
            )
            dict{"pages": JsValue.toUnknown(pages)}
          }),
        )
      | _ => old
      },
  )->ignore

let atom = name => Alf.atoms->Dict.getUnsafe(name)

type props = {
  control: DialogTypes.control,
  profile: ProfileModeration.view,
  moderationOpts: ProfileModeration.options,
  includeProfile?: bool,
}

type buttonProps = {
  label: string,
  color: Button.color,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  disabled?: bool,
}

module Inner = {
  type props = {
    profile: ProfileModeration.view,
    moderationOpts: ProfileModeration.options,
    includeProfile?: bool,
  }

  @react.componentWithProps
  let make = ({profile, moderationOpts, ?includeProfile}: props) => {
    let ax = Analytics.useAnalytics()
    let {translate: l} = Lingui.useLingui()
    let theme = Alf.useTheme(None)
    let client = SessionContexts.useAppviewClient()
    let control = Dialog.useDialogContext()
    let queryClient = ReactQuery.useQueryClient()
    let initialState = initialPreference(profile)
    let (state, dispatch) = ReactState.useDataDispatchState(initialState)
    let updateState = ReactState.dispatchUpdate(dispatch)
    let values = React.useMemo1(() =>
      switch state {
      | Disabled => []
      | Posts => ["post"]
      | PostsAndReplies => ["post", "reply"]
      | RepliesOnly => ["reply"]
      }
    , [state])
    let onChange = values => updateState(previous => updatePreference(previous, values))
    let {
      mutate: saveChanges,
      isPending: isSaving,
      error,
    } = ReactQuery.useMutationWithVariableCallbacks({
      mutationFn: async activitySubscription => {
        let _ = await client->RescriptAtproto.Client.call(
          putActivitySubscription,
          {subject: ProfileModeration.did(profile), activitySubscription},
        )
      },
      onSuccess: (_, activitySubscription) => {
        control.close(
          Some(
            () => {
              ProfileShadow.updateProfileShadow(
                queryClient,
                ProfileModeration.did(profile),
                {activitySubscription: Nullable.make(activitySubscription)},
              )
              switch fromSubscription(activitySubscription) {
              | Disabled =>
                Analytics.metricEvent(
                  ax :> Analytics.baseContext,
                  MetricEvent.activitySubscriptionDisable,
                  {},
                  None,
                )
                Toast.showText(
                  l(
                    Lingui.msgTag`You will no longer receive notifications for ${Lingui.Text(
                      Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None),
                    )}`,
                  ),
                  {kind: #success},
                )
                removeSubscription(queryClient, ProfileModeration.did(profile))
              | preference =>
                Analytics.metricEvent(
                  ax :> Analytics.baseContext,
                  MetricEvent.activitySubscriptionEnable,
                  {
                    setting: preference === PostsAndReplies || preference === RepliesOnly
                      ? #posts_and_replies
                      : #posts,
                  },
                  None,
                )
                if initialState === Disabled {
                  Toast.showText(
                    l(
                      Lingui.msgTag`You'll start receiving notifications for ${Lingui.Text(
                        Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None),
                      )}!`,
                    ),
                    {kind: #success},
                  )
                } else {
                  Toast.showText(l(Lingui.msgTag`Changes saved`), {kind: #success})
                }
              }
            },
          ),
        )
      },
      onError: (reason, _) =>
        ax.logger.error(
          LoggerTypes.Text("Could not save activity subscription"),
          Some(dict{"message": JsValue.toUnknown(reason)}),
        ),
    })
    let button = React.useMemo6((): buttonProps => {
      if state !== initialState {
        {
          label: l(Lingui.msgTag`Save changes`),
          color: state === Disabled ? #negative : #primary,
          onPress: _ => saveChanges(rawSubscription(state)),
          disabled: isSaving,
        }
      } else if AppEnv.isWeb {
        {label: l(Lingui.msgTag`Save changes`), color: #secondary, disabled: true}
      } else {
        {label: l(Lingui.msgTag`Cancel`), color: #secondary, onPress: _ => control.close(None)}
      }
    }, (state, initialState, control, l, isSaving, saveChanges))
    let name = CreateSanitizedDisplayName.createSanitizedDisplayName(
      profile,
      Some(false),
      Nullable.undefined,
    )
    let rowStyle = () => Style.Array([
      atom("flex_1"),
      atom("py_xs"),
      AlfSdk.platformStyle({
        native: Style.Array([atom("justify_between")]),
        web: Style.Array([atom("flex_row_reverse"), atom("gap_sm")]),
      }),
    ])
    let titleStyle = Style.Array([
      Style.Object(theme.atoms.text),
      atom("font_normal"),
      atom("text_md"),
      atom("flex_1"),
    ])
    <Dialog.ScrollableInnerView
      style=?{Alf.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}))}
      label={l(Lingui.msgTag`Get notified of new posts from ${Lingui.Text(name)}`)}
    >
      <NativeView style={Style.Array([atom("gap_lg")])}>
        <NativeView style={Style.Array([atom("gap_xs")])}>
          <Typography style={Style.Array([atom("font_bold"), atom("text_2xl")])}>
            {Lingui.trans(Lingui.msgTag`Keep me posted`)}
          </Typography>
          <Typography
            style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), atom("text_md")])}
          >
            {Lingui.trans(Lingui.msgTag`Get notified of this account’s activity`)}
          </Typography>
        </NativeView>
        {includeProfile->Option.getOr(false)
          ? <ProfileCardMain.HeaderView>
              <ProfileCardMain.AvatarView profile moderationOpts disabledPreview=true />
              <ProfileCardMain.NameAndHandleView profile moderationOpts />
            </ProfileCardMain.HeaderView>
          : ReactElements.falseNode}
        <ToggleGroup label={l(Lingui.msgTag`Subscribe to account activity`)} values onChange>
          <NativeView style={Style.Array([atom("gap_sm")])}>
            <ToggleItem
              label={l(Lingui.msgTag`Posts`)}
              name="post"
              style={rowStyle()}
              children={ReactElements.RenderChild.node(
                React.array([
                  <ToggleChoice.LabelTextView style=titleStyle>
                    {Lingui.trans(Lingui.msgTag`Posts`)}
                  </ToggleChoice.LabelTextView>,
                  <ToggleSwitch />,
                ]),
              )}
            />
            <ToggleItem
              label={l(Lingui.msgTag`Replies`)}
              name="reply"
              style={rowStyle()}
              children={ReactElements.RenderChild.node(
                React.array([
                  <ToggleChoice.LabelTextView style=titleStyle>
                    {Lingui.trans(Lingui.msgTag`Replies`)}
                  </ToggleChoice.LabelTextView>,
                  <ToggleSwitch />,
                ]),
              )}
            />
          </NativeView>
        </ToggleGroup>
        {switch error {
        | Nullable.Value(error) if JsValue.isTruthy(error) =>
          <Admonition kind=#error>
            {Lingui.trans(
              Lingui.msgTag`Could not save changes: ${Lingui.Text(
                SettingsUtilityUi.cleanError(error),
              )}`,
            )}
          </Admonition>
        | _ => ReactElements.falseNode
        }}
        <Button
          label=button.label
          color=button.color
          onPress=?button.onPress
          disabled=?button.disabled
          size=#large
          variant=#solid
        >
          <Button.Text>{React.string(button.label)}</Button.Text>
          {isSaving ? <Button.Icon icon=Loader.make /> : ReactElements.falseNode}
        </Button>
      </NativeView>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  }
}

@react.componentWithProps
let make = ({control, profile, moderationOpts, ?includeProfile}: props) =>
  <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
    <Dialog.HandleView />
    <Inner profile moderationOpts ?includeProfile />
  </Dialog.OuterView>

let \"SubscribeProfileDialog" = make
