module Style = NativeStyle
module PostView = RescriptAtproto.PostView
module Record = RescriptAtproto.PostRecord

let atom = name => Alf.atoms->Dict.getUnsafe(name)

let postRecord = value =>
  LexiconBindings.asMatch(LexiconBindings.feedPostRecordWithFacets, value)->Nullable.toOption

let rec getAltTexts = (embed: Post.embed) =>
  switch embed {
  | Images({view}) => view.images->Array.map(image => image.alt)
  | Gallery({view}) =>
    view.items->Array.map(item =>
      switch Post.asGalleryImage(item) {
      | Nullable.Value(image) => image.alt
      | _ => ""
      }
    )
  | Video({view}) => [Post.videoAlt(view)->Option.getOr("")]
  | PostWithMedia({media}) => getAltTexts(media)
  | _ => []
  }

let altTextsEqual = (before, after) => {
  let before = getAltTexts(Post.parseEmbed(before))
  let after = getAltTexts(Post.parseEmbed(after))
  before->Array.length === after->Array.length &&
    before->Array.everyWithIndex((alt, index) => alt === after->Array.getUnsafe(index))
}

let languages = record =>
  record
  ->Option.mapOr([], record => Record.langs(record)->Nullable.toOption->Option.getOr([]))
  ->Array.join(",")

type metric = {uri: string, authorDid: string, versionCount: int, isAuthor: bool}

let useViewMetric = versions => {
  let analytics = Analytics.useAnalytics()
  let {currentAccount} = SessionContexts.useSession()
  let hasLogged = React.useRef(false)
  let first = versions->Array.get(0)
  let uri = first->Option.map(PostView.uri)
  let author = first->Option.map(PostView.authorDid)
  let accountDid = currentAccount->Option.map(account => account.did)
  let versionCount = versions->Array.length
  React.useEffect5(() => {
    switch (uri, author) {
    | (Some(uri), Some(authorDid))
      if !hasLogged.current && JsValue.isTruthy(uri) && JsValue.isTruthy(authorDid) =>
      hasLogged.current = true
      analytics.metric(
        "post:editHistory:view",
        (
          {
            uri,
            authorDid,
            versionCount,
            isAuthor: Some(authorDid) === accountDid,
          }: metric
        ),
        None,
      )
    | _ => ()
    }
    None
  }, (analytics, uri, author, versionCount, accountDid))
}

module ChangeBadge = {
  @react.component
  let make = (~text, ~overlay=false) => {
    let theme = Alf.useTheme(None)
    <NativeView
      style={Style.Array([
        atom("px_sm"),
        overlay
          ? Style.Array([
              Style.Object(theme.atoms.bg_contrast_25),
              Style.Object(dict{"opacity": JsValue.toUnknown(0.9)}),
            ])
          : Style.Object(theme.atoms.bg_contrast_50),
        Style.Object(
          dict{"paddingVertical": JsValue.toUnknown(6), "borderRadius": JsValue.toUnknown(6)},
        ),
      ])}
    >
      <Typography
        style={Style.Array([atom("text_xs"), atom("font_medium"), Style.Object(theme.atoms.text)])}
      >
        {React.string(text)}
      </Typography>
    </NativeView>
  }
}

type count = {key: string, icon: React.component<NativeSvg.props>, count: float, label: string}

module VersionCounts = {
  @react.component
  let make = (~post) => {
    let theme = Alf.useTheme(None)
    let formatCount = PostControlUtils.useFormatPostStatCount()
    let replyCount = PostView.replyCount(post)->Nullable.toOption->Option.getOr(0.)
    let repostCount = PostView.repostCount(post)->Nullable.toOption->Option.getOr(0.)
    let likeCount = PostView.likeCount(post)->Nullable.toOption->Option.getOr(0.)
    let counts: array<count> = [
      {
        key: "reply",
        icon: SvgIconReply.\"Reply_Stroke2_Corner0_Rounded",
        count: replyCount,
        label: Lingui.pluralText(replyCount, {one: "# reply", other: "# replies"}),
      },
      {
        key: "repost",
        icon: SvgIconRepost.\"Repost_Stroke2_Corner3_Rounded",
        count: repostCount,
        label: Lingui.pluralText(repostCount, {one: "# repost", other: "# reposts"}),
      },
      {
        key: "like",
        icon: SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
        count: likeCount,
        label: Lingui.pluralText(likeCount, {one: "# like", other: "# likes"}),
      },
    ]->Array.filter(count => count.count > 0.)
    if counts->Array.length === 0 {
      React.null
    } else {
      <NativeView
        style={Style.Array([atom("flex_row"), atom("align_center"), atom("gap_xl"), atom("pt_sm")])}
      >
        {counts
        ->Array.map(count =>
          <NativeView
            key=count.key
            accessible=true
            accessibilityLabel=count.label
            accessibilityHint=""
            style={Style.Array([
              atom("flex_row"),
              atom("align_center"),
              atom("gap_xs"),
              Style.Object(dict{"minWidth": JsValue.toUnknown(43)}),
            ])}
          >
            {React.jsx(
              count.icon,
              dict{
                "width": JsValue.toUnknown(18),
                "fill": JsValue.toUnknown(theme.palette.contrast_500),
              },
            )}
            <Typography
              style={Style.Array([
                atom("text_xs"),
                atom("font_medium"),
                Style.Object(dict{"color": JsValue.toUnknown(theme.palette.contrast_500)}),
              ])}
            >
              {React.string(formatCount(count.count))}
            </Typography>
          </NativeView>
        )
        ->React.array}
      </NativeView>
    }
  }
}

module PostVersion = {
  @react.component
  let make = (~post, ~previous=?, ~labelText) => {
    let theme = Alf.useTheme(None)
    let {translate: l} = Lingui.useLingui()
    let moderation =
      ModerationOptions.useModerationOpts()->Option.map(opts =>
        PostModeration.moderatePost(post, opts)
      )
    let record = postRecord(PostView.record(post))
    let richText = record->Option.map(record =>
      SdkRichText.make({
        text: Record.text(record),
        facets: Record.facets(record)->Nullable.toOption,
      })
    )
    let author = PostModeration.author(post)
    let uri = PostView.uri(post)
    let postHref = PostUi.makeProfileLink(
      author,
      ["post", RescriptAtproto.AtUri.make(uri)->RescriptAtproto.AtUri.rkey],
    )
    let embed = PostView.embed(post)
    let altTextEdited =
      previous->Option.mapOr(false, previous => !altTextsEqual(PostView.embed(previous), embed))
    let languageChanged =
      previous->Option.mapOr(false, previous =>
        languages(postRecord(PostView.record(previous))) !== languages(record)
      )
    let kind = switch ProfileModeration.associated(author) {
    | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
    | _ => #user
    }
    let timestamp =
      PostView.editedAt(post)->Nullable.toOption->Option.getOr(PostView.indexedAt(post))
    <NativeView
      style={Style.Array([
        atom("gap_md"),
        atom("py_md"),
        atom("pl_md"),
        atom("pr_lg"),
        atom("border_b"),
        Style.Object(theme.atoms.border_contrast_low),
      ])}
    >
      <Typography style={Style.Array([atom("text_md"), atom("font_bold")])}>{labelText}</Typography>
      <NativeView style={Style.Array([atom("flex_row"), atom("align_start"), atom("gap_sm")])}>
        <AvatarPreviewUi.Previewable
          size=42.
          profile=author
          moderation=?{moderation->Option.map(value => ProfileModeration.ui(value, "avatar"))}
          kind
        />
        <NativeView style={Style.Array([atom("flex_1")])}>
          <PostMeta
            author moderation={Nullable.fromOption(moderation)} timestamp postHref postUri=uri
          />
          <ContentHider
            modui={Nullable.fromOption(
              moderation->Option.map(value => ProfileModeration.ui(value, "contentView")),
            )}
          >
            {ReactElements.RenderChild.node(
              <>
                {switch moderation {
                | Some(moderation) =>
                  <PostAlerts
                    post
                    modui={ProfileModeration.ui(moderation, "contentView")}
                    style={Style.Array([atom("pb_xs")])}
                  />
                | None => ReactElements.undefined
                }}
                {switch richText {
                | Some(richText) if JsValue.isTruthy(SdkRichText.text(richText)) =>
                  <RichText
                    enableTags=true
                    value={SdkRichText.valueOfRichText(richText)}
                    style={Style.Array([atom("flex_1"), atom("text_md")])}
                    authorHandle={ProfileModeration.handle(author)}
                    shouldProxyLinks=true
                  />
                | _ => React.null
                }}
                {if JsValue.isTruthy(embed) {
                  <NativeView>
                    <PostEmbed embed ?moderation viewContext=#Feed post />
                    {altTextEdited
                      ? <NativeView
                          pointerEvents=#none
                          style={Style.Array([
                            atom("absolute"),
                            Style.Object(
                              dict{
                                "top": JsValue.toUnknown(AlfSdk.space.sm + 8.),
                                "left": JsValue.toUnknown(8),
                              },
                            ),
                          ])}
                        >
                          <ChangeBadge text={l(Lingui.msgTag`ALT text edited`)} overlay=true />
                        </NativeView>
                      : ReactElements.falseNode}
                  </NativeView>
                } else {
                  React.null
                }}
                {languageChanged
                  ? <NativeView style={Style.Array([atom("flex_row"), atom("mt_sm")])}>
                      <ChangeBadge text={l(Lingui.msgTag`Language changed`)} />
                    </NativeView>
                  : ReactElements.falseNode}
              </>,
            )}
          </ContentHider>
          <VersionCounts post />
        </NativeView>
      </NativeView>
    </NativeView>
  }
}

type props = {route: {params: {name: string, rkey: string}}}

@react.componentWithProps
let make = ({route}: props) => {
  let {translate: l} = Lingui.useLingui()
  let {name, rkey} = route.params
  let uri =
    UrlHelpers.makeRecordUri(
      name,
      "app.bsky.feed.post",
      rkey,
    )->RescriptAtproto.AtUri.uriStringToString
  let {data, error, isLoading, refetch} = PostVersionsQuery.usePostVersionsQuery(Some(uri))
  let versions = data->Nullable.toOption->Option.mapOr([], data => data.PostVersionsQuery.versions)
  PostThreadUi.useSetPostTitle(
    versions->Array.get(0)->Option.map(PostModeration.author)->Nullable.fromOption,
  )
  useViewMetric(versions)
  let notFound = PostVersionsQuery.isNotFound(JsValue.toUnknown(error))
  <Layout.ScreenView testID="postEditHistoryScreen">
    <LayoutHeader.OuterView>
      <LayoutHeader.BackButtonView />
      <LayoutHeader.ContentView>
        <LayoutHeader.TitleTextView>
          {Lingui.trans(Lingui.msgTag`Edit history`)}
        </LayoutHeader.TitleTextView>
      </LayoutHeader.ContentView>
      <LayoutHeader.SlotView />
    </LayoutHeader.OuterView>
    {if versions->Array.length === 0 {
      <Lists.Placeholder
        isLoading
        isError={JsValue.isTruthy(error) && !notFound}
        onRetry=refetch
        emptyTitle={Nullable.make(l(Lingui.msgTag`Post not found`))}
        emptyMessage={Nullable.make(l(Lingui.msgTag`The post may have been deleted.`))}
      />
    } else {
      let last = versions->Array.length - 1
      <Layout.ContentView>
        {versions
        ->Array.mapWithIndex((version, index) =>
          <PostVersion
            key={PostView.cid(version)}
            post=version
            previous=?{versions->Array.get(index + 1)}
            labelText={if index === last {
              Lingui.trans(Lingui.msgTag`Original`)
            } else if index === 0 {
              Lingui.trans(Lingui.msgTag`Edited`)
            } else {
              Lingui.trans(Lingui.msgTag`Previous edit`)
            }}
          />
        )
        ->React.array}
      </Layout.ContentView>
    }}
  </Layout.ScreenView>
}

let \"PostEditHistoryScreen" = make
