module Style = NativeStyle

let atom = name => Alf.atoms->Dict.getUnsafe(name)

type aboutProps = {icon: React.element, iconBackground: string, title: string, description: string}

module AboutTopicRow = {
  @react.componentWithProps
  let make = ({icon, iconBackground, title, description}: aboutProps) => {
    let theme = Alf.useTheme(None)
    <NativeView style={Style.Array([atom("flex_row"), atom("gap_md")])}>
      <NativeView
        style={Style.Array([
          atom("align_center"),
          atom("justify_center"),
          atom("rounded_full"),
          Style.Object(
            dict{
              "width": JsValue.toUnknown(36),
              "height": JsValue.toUnknown(36),
              "backgroundColor": JsValue.toUnknown(iconBackground),
            },
          ),
        ])}
      >
        {icon}
      </NativeView>
      <NativeView style={Style.Array([atom("flex_1"), atom("gap_2xs")])}>
        <Typography
          style={Style.Array([atom("text_md"), atom("font_semi_bold"), atom("leading_snug")])}
        >
          {React.string(title)}
        </Typography>
        <Typography
          style={Style.Array([
            atom("text_sm"),
            atom("leading_snug"),
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {React.string(description)}
        </Typography>
      </NativeView>
    </NativeView>
  }
}

// The menu supplies real platform-specific host props (refs and event/ARIA
// handlers). Keep their spread over the ordinary typed Button defaults.
let renderSortButton = (
  theme: AlfSdk.theme,
  label,
  sortLabel,
  control: DialogTypes.control,
  host,
) => {
  let openStyle = switch control.isOpen {
  | Some(true) => Style.Object(theme.atoms.bg_contrast_50)
  | Some(false) => Style.False
  | None => Style.Undefined
  }
  let defaults: Button.nodeProps = {
    testID: "topicSortButton",
    label,
    size: #small,
    variant: #ghost,
    color: #secondary,
    style: Style.Array([atom("px_sm"), openStyle]),
    children: React.array([
      <Button.Text>{React.string(sortLabel)}</Button.Text>,
      React.jsx(
        SvgIconTinyChevronBottom.\"TinyChevronBottom_Stroke2_Corner0_Rounded",
        dict{
          "aria-hidden": JsValue.toUnknown(true),
          "size": JsValue.toUnknown("2xs"),
          "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_high)),
        },
      ),
    ]),
  }
  React.jsx(Button.make, ObjectSpread.copyUpdate(defaults, () => host))
}

module Feed = {
  type props = {topic: string, trending?: bool}

  @react.componentWithProps
  let make = ({topic, ?trending}: props) => {
    let {translate: l, i18n} = Lingui.useLingui()
    let theme = Alf.useTheme(None)
    let {currentAccount} = SessionContexts.useSession()
    let profile = ProfileQueries.useProfileQuery({
      did: currentAccount->Option.map(account => account.did),
    })->ReactQuery.fullData
    let {openComposer} = UseOpenComposer.useOpenComposer()
    let queryClient = ReactQuery.useQueryClient()
    let (sort, setSort) = ReactState.useVariantState(#top)
    let aboutControl = Dialog.useDialogControl()
    let results = SearchPostsV2.useSearchPostsV2Query({query: "", topic, sort, enabled: true})
    let topicInfo = RecentTopics.useRecentTopic(topic)
    let totalCount = topicInfo->Option.map(topic => topic.postCount)
    let recentCount = topicInfo->Option.map(topic => topic.postCountWindow)
    let trending = trending->Option.getOr(false)
    let composeLabel = l(Lingui.msgTag`Post about ${Lingui.Text(topic)}`)
    let topLabel = l(Lingui.msgTag`Top`)
    let latestLabel = l(Lingui.msgTag`Latest`)
    let sortLabel = sort === #top ? topLabel : latestLabel
    let sortButtonLabel = l(Lingui.msgTag`Sort topic posts: ${Lingui.Text(sortLabel)}`)
    let onShare = _ =>
      Sharing.shareUrl(
        Url.makeWithBase(SearchResultsUi.makeTopicLink(topic), "https://bsky.app")->Url.toString,
      )->ignore
    let onCompose = (media: option<ComposerPromptMediaActions.mediaOptions>) => {
      let media: ComposerPromptMediaActions.mediaOptions = media->Option.getOr({})
      openComposer({
        imageUris: ?media.imageUris,
        openGallery: ?media.openGallery,
        topic: {value: topic},
        onPostSuccess: _ =>
          queryClient
          ->ReactQuery.invalidateQueries({
            queryKey: SearchPostsV2.searchPostsV2QueryKey({
              query: "",
              sort: (sort :> string),
              topic,
            }),
          })
          ->ignore,
      })
    }
    let avatar = profile->Option.mapOr(Nullable.undefined, ProfileModeration.avatar)
    let avatarKind = switch profile->Option.flatMap(ProfileModeration.associated) {
    | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
    | _ => #user
    }
    <Layout.ScreenView>
      <Layout.CenterView style={atom("z_10")}>
        <LayoutHeader.OuterView>
          <LayoutHeader.BackButtonView />
          <LayoutHeader.ContentView align=#left>
            <Pressable
              testID="topicAboutButton"
              accessibilityRole=#button
              accessibilityLabel={trending
                ? l(Lingui.msgTag`About trending topic ${Lingui.Text(topic)}`)
                : l(Lingui.msgTag`About ${Lingui.Text(topic)}`)}
              accessibilityHint={l(Lingui.msgTag`Explains what topic feeds are`)}
              style={NativePressable.Array([
                atom("self_start"),
                atom("max_w_full"),
                atom("flex_row"),
                atom("align_center"),
                atom("gap_2xs"),
              ])}
              onPress={_ => DialogTypes.openControl(aboutControl)}
            >
              {trending
                ? React.jsx(
                    SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
                    dict{
                      "aria-hidden": JsValue.toUnknown(true),
                      "size": JsValue.toUnknown("sm"),
                      "fill": JsValue.toUnknown(theme.palette.primary_500),
                      "style": JsValue.toUnknown(atom("flex_shrink_0")),
                    },
                  )
                : ReactElements.falseNode}
              <LayoutHeader.TitleTextView style={atom("flex_shrink")}>
                {React.string(topic)}
              </LayoutHeader.TitleTextView>
            </Pressable>
            {switch (recentCount, totalCount) {
            | (Some(recentCount), _) if recentCount > 0. =>
              <LayoutHeader.SubtitleTextView>
                {React.string(
                  Lingui.pluralText(
                    recentCount,
                    {
                      one: "# recent post",
                      other: `${Format.formatCount(i18n, recentCount)} recent posts`,
                    },
                  ),
                )}
              </LayoutHeader.SubtitleTextView>
            | (_, Some(totalCount)) =>
              <LayoutHeader.SubtitleTextView>
                {React.string(
                  Lingui.pluralText(
                    totalCount,
                    {one: "# post", other: `${Format.formatCount(i18n, totalCount)} posts`},
                  ),
                )}
              </LayoutHeader.SubtitleTextView>
            | _ => React.null
            }}
          </LayoutHeader.ContentView>
          <LayoutHeader.SlotView>
            <Button
              label={l(Lingui.msgTag`Share topic`)}
              size=#small
              variant=#ghost
              color=#secondary
              shape=#round
              hitSlop=RescriptUi.hitSlop10Input
              onPress=onShare
            >
              <Button.Icon icon=SvgIconArrow.\"ArrowShareRight_Stroke2_Corner2_Rounded" size=#md />
            </Button>
          </LayoutHeader.SlotView>
          <NativeView style={atom("z_50")}>
            <InlineMenu.RootView>
              <InlineMenu.TriggerView label=sortButtonLabel>
                {trigger =>
                  switch trigger {
                  | MenuTypes.Native({control, props}) =>
                    renderSortButton(theme, sortButtonLabel, sortLabel, control, props)
                  | Web({control, props}) =>
                    renderSortButton(theme, sortButtonLabel, sortLabel, control, props)
                  }}
              </InlineMenu.TriggerView>
              <InlineMenu.OuterView>
                <InlineMenu.ItemView
                  label=topLabel
                  accessibilityState={{selected: sort === #top}}
                  onPress={() => setSort(#top)}
                >
                  <InlineMenu.ItemTextView>{topLabel}</InlineMenu.ItemTextView>
                  <InlineMenu.ItemRadioView selected={sort === #top} />
                </InlineMenu.ItemView>
                <InlineMenu.ItemView
                  label=latestLabel
                  accessibilityState={{selected: sort === #latest}}
                  onPress={() => setSort(#latest)}
                >
                  <InlineMenu.ItemTextView>{latestLabel}</InlineMenu.ItemTextView>
                  <InlineMenu.ItemRadioView selected={sort === #latest} />
                </InlineMenu.ItemView>
              </InlineMenu.OuterView>
            </InlineMenu.RootView>
          </NativeView>
        </LayoutHeader.OuterView>
        {currentAccount->Option.isSome
          ? <NativeView
              style={Style.Array([
                atom("flex_row"),
                atom("align_center"),
                atom("w_full"),
                atom("pr_md"),
                atom("border_b"),
                Style.Object(theme.atoms.border_contrast_low),
                Style.Object(theme.atoms.bg),
              ])}
            >
              <Pressable
                testID="topicComposePrompt"
                accessibilityRole=#button
                accessibilityLabel=composeLabel
                style={NativePressable.Callback(
                  ({pressed, ?hovered}) => {
                    let background = if pressed {
                      Style.Object(theme.atoms.bg_contrast_50)
                    } else {
                      switch hovered {
                      | Some(true) => Style.Object(theme.atoms.bg_contrast_50)
                      | Some(false) => Style.False
                      | None => Style.Undefined
                      }
                    }
                    Style.Array([
                      atom("flex_1"),
                      atom("flex_row"),
                      atom("align_center"),
                      atom("pr_md"),
                      atom("py_sm"),
                      background,
                      Style.Object(
                        dict{
                          "columnGap": JsValue.toUnknown(10),
                          "paddingLeft": JsValue.toUnknown(PostCard.\"POST_AVATAR_INSET"),
                        },
                      ),
                    ])
                  },
                )}
                onPress={_ => onCompose(None)}
              >
                <UserAvatar
                  size=42. avatar=?{ReactElements.optionalNullProp(avatar)} kind=avatarKind
                />
                <Typography
                  numberOfLines=1.
                  style={Style.Array([
                    atom("flex_shrink"),
                    atom("text_md"),
                    Style.Object(theme.atoms.text_contrast_low),
                  ])}
                >
                  {React.string(l(Lingui.msgTag`Post to this topic`))}
                </Typography>
              </Pressable>
              <ComposerPromptMediaActions onOpenComposer={media => onCompose(Some(media))} />
            </NativeView>
          : ReactElements.falseNode}
      </Layout.CenterView>
      <NativeView style={atom("flex_1")}>
        <TopicPostList key={sort :> string} results hideTopic=true />
      </NativeView>
      {currentAccount->Option.isSome
        ? <ProfileListScreenUi.Fab
            testID="topicComposeFAB"
            onPress={() => onCompose(None)}
            icon={React.jsx(
              SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
              dict{"size": JsValue.toUnknown("lg"), "fill": JsValue.toUnknown(theme.palette.white)},
            )}
            accessibilityRole=#button
            accessibilityLabel=composeLabel
            accessibilityHint=""
          />
        : ReactElements.falseNode}
      <Dialog.OuterView control=aboutControl nativeOptions={{preventExpansion: true}}>
        <Dialog.HandleView />
        <Dialog.ScrollableInnerView
          label={l(Lingui.msgTag`About ${Lingui.Text(topic)}`)}
          style=?{Alf.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}))}
        >
          <NativeView style={atom("gap_xl")}>
            {React.jsx(
              Typography.\"H2",
              {
                accessibilityRole: "header",
                style: Style.Array([
                  atom("text_2xl"),
                  atom("font_semi_bold"),
                  atom("leading_snug"),
                  AlfSdk.webStyle(atom("pr_4xl")),
                ]),
                children: React.string(topic),
              },
            )}
            <AboutTopicRow
              icon={React.jsx(
                SvgIconArrow.\"ArrowCornerDownRight_Stroke2_Corner3_Rounded",
                dict{
                  "aria-hidden": JsValue.toUnknown(true),
                  "width": JsValue.toUnknown(18),
                  "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text)),
                },
              )}
              iconBackground={RescriptUi.backgroundColor(theme.atoms.bg_contrast_50)}
              title={l(Lingui.msgTag`This is a topic feed`)}
              description={l(
                Lingui.msgTag`Topics bring together posts about the same subject, so you can follow a conversation without following everyone in it. When you post here, your post is added to this topic.`,
              )}
            />
            {trending
              ? <AboutTopicRow
                  icon={React.jsx(
                    SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
                    dict{
                      "aria-hidden": JsValue.toUnknown(true),
                      "width": JsValue.toUnknown(18),
                      "fill": JsValue.toUnknown(theme.palette.primary_500),
                    },
                  )}
                  iconBackground=theme.palette.primary_50
                  title={l(Lingui.msgTag`It’s trending`)}
                  description={l(
                    Lingui.msgTag`Lots of people are posting about this topic right now. Trending topics change throughout the day as conversations pick up and slow down.`,
                  )}
                />
              : ReactElements.falseNode}
            <Button
              label={l(Lingui.msgTag`Got it`)}
              size=#large
              color=#primary
              onPress={_ => DialogTypes.closeControl(aboutControl)}
            >
              <Button.Text>{React.string(l(Lingui.msgTag`Got it`))}</Button.Text>
            </Button>
          </NativeView>
          <Dialog.CloseView />
        </Dialog.ScrollableInnerView>
      </Dialog.OuterView>
    </Layout.ScreenView>
  }
}

type props = {route: {params?: {value?: string}}}

@react.componentWithProps
let make = ({route}: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = Analytics.useAnalytics()
  let topic = route.params->Option.flatMap(params => params.value)
  if !ax.features.enabled(FeatureKeys.all->Dict.getUnsafe("TopicsEnable")) {
    <NotFound />
  } else {
    switch topic {
    | Some(topic) if JsValue.isTruthy(topic) && TopicPickerUi.matches({value: topic}) =>
      <Feed key=topic topic />
    | _ =>
      <Layout.ScreenView>
        <Layout.CenterView>
          <LayoutHeader.OuterView>
            <LayoutHeader.BackButtonView />
            <LayoutHeader.ContentView>
              <LayoutHeader.TitleTextView>
                {React.string(l(Lingui.msgTag`Topic`))}
              </LayoutHeader.TitleTextView>
            </LayoutHeader.ContentView>
          </LayoutHeader.OuterView>
          <Typography style={atom("p_lg")}>
            {React.string(l(Lingui.msgTag`This topic is unavailable.`))}
          </Typography>
        </Layout.CenterView>
      </Layout.ScreenView>
    }
  }
}

let default = make
