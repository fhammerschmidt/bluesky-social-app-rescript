module Types = GroupedNotificationTypes
module Style = NativeStyle

type labelTarget = [#account | #profile | #post | #embed]
type groupPosition = [#first | #among]
type row = {title: string, subtitle?: string, notification: Types.notificationView}
type labelSubject = {authorDid: string, uri: string}

let hiddenReplyUris: Set.t<string> = Set.make()

let bystander = (handle, displayName) =>
  Mock.profileViewBasic({handle, displayName, viewer: Mock.actorViewerState({})})

let carol = bystander("carol.test", "Carol Carlson")
let dave = bystander("dave.test", "Dave Davidson")
let erin = bystander("erin.test", "Erin Ericsson")
let nonEmpty = values => values->Types.toNonEmpty->Option.getOrThrow
let row = (title, ~subtitle=?, notification): row => {title, ?subtitle, notification}

let createMockNotifications = (
  ~target: Mock.profile,
  ~targetPost: Mock.postView,
  ~viewer: Mock.profile,
  ~groupPosition: groupPosition,
  ~labelsFor: (labelTarget, labelSubject) => option<array<Mock.label>>,
) => {
  let indexedAt = Date.make()->Date.toISOString
  let actor = Mock.asProfile(target)
  let carolActor = Mock.asProfile(carol)
  let daveActor = Mock.asProfile(dave)
  let (pair, group) = switch groupPosition {
  | #first => ([actor, carolActor], [actor, carolActor, daveActor])
  | #among => ([carolActor, actor], [carolActor, actor, daveActor])
  }
  let actorDids = (actors, ~unresolved=0) =>
    Array.concat(
      actors->Array.map(ProfileModeration.did),
      Array.fromInitializer(~length=unresolved, i => "did:plc:unresolved" ++ Int.toString(i + 1)),
    )
  let postLabels = (on, author: Mock.profile, rkey) =>
    labelsFor(on, {authorDid: author.did, uri: `at://${author.did}/app.bsky.feed.post/${rkey}`})
  let likedPost = Mock.postView({
    rkey: "liked",
    record: Mock.post({text: "A post of yours, with an image"}),
    author: viewer,
    embed: (Mock.imagesView() :> Mock.viewEmbed),
    labels: ?postLabels(#post, viewer, "liked"),
  })->Mock.asPost
  let otherLikedPost = Mock.postView({
    rkey: "liked-2",
    record: Mock.post({text: "Another post of yours"}),
    author: viewer,
  })->Mock.asPost
  let repostedPost = Mock.postView({
    rkey: "reposted",
    record: Mock.post({text: "A post by Erin that you reposted"}),
    author: erin,
    embed: (Mock.imagesView() :> Mock.viewEmbed),
    labels: ?postLabels(#post, erin, "reposted"),
  })->Mock.asPost
  let viaRepost = `at://${viewer.did}/app.bsky.feed.repost/fake`
  let parentPost = Mock.postView({
    rkey: "parent",
    record: Mock.post({text: "A post of yours that got a reply"}),
    author: viewer,
  })->Mock.asPost
  let quotingPost = {
    ...targetPost,
    embed: Some(
      Mock.RecordWithMedia({
        media: Mock.imagesView(),
        record: Mock.embedRecordView({
          rkey: "quoted",
          record: Mock.post({text: ""}),
          author: viewer,
          labels: ?postLabels(#embed, viewer, "quoted"),
          embeds: [Mock.imagesView()],
        }),
      }),
    ),
  }->Mock.asPost
  let targetPost = Mock.asPost(targetPost)
  let targetItem: Types.subscribedItem = {actor, post: targetPost}
  let carolItem: Types.subscribedItem = {
    actor: carolActor,
    post: Mock.postView({
      rkey: "subscribed",
      record: Mock.post({text: "A new post from Carol"}),
      author: carol,
    })->Mock.asPost,
  }
  let daveItem: Types.subscribedItem = {
    actor: daveActor,
    post: Mock.postView({
      rkey: "subscribed",
      record: Mock.post({text: "A new post from Dave"}),
      author: dave,
    })->Mock.asPost,
  }
  let generator =
    Mock.generatorView({creator: viewer, displayName: "Your custom feed"})->Mock.asGenerator
  let starterPack =
    Mock.starterPackViewBasic({creator: viewer, name: "Your starter pack"})->Mock.asStarterPack
  let likedPosts = [likedPost, otherLikedPost]
  let repostedPosts = [repostedPost, otherLikedPost]
  let postUris = posts => posts->Array.map(RescriptAtproto.PostView.uri)
  let single = Types.singleton(actor)
  let singleDids = [target.did]
  let pairDids = actorDids(pair)
  let groupDids = actorDids(group)
  let sparseDids = actorDids(group, ~unresolved=17)
  let pair = nonEmpty(pair)
  let group = nonEmpty(group)
  let subscribedUris = postUris([targetItem.post, carolItem.post, daveItem.post])
  let items = nonEmpty(
    switch groupPosition {
    | #first => [targetItem, carolItem, daveItem]
    | #among => [carolItem, targetItem, daveItem]
    },
  )
  [
    row(
      "Like",
      ~subtitle="single actor",
      Types.Like({
        id: "like",
        isRead: false,
        indexedAt,
        count: 1.,
        post: likedPost,
        actors: single,
        actorDids: singleDids,
      }),
    ),
    row(
      "Like",
      ~subtitle="two people, named",
      Like({
        id: "like-pair",
        isRead: false,
        indexedAt,
        count: 2.,
        post: likedPost,
        actors: pair,
        actorDids: pairDids,
      }),
    ),
    row(
      "Like",
      ~subtitle="multiple actors",
      Like({
        id: "like-group",
        isRead: false,
        indexedAt,
        count: 3.,
        post: likedPost,
        actors: group,
        actorDids: groupDids,
      }),
    ),
    row(
      "Like",
      ~subtitle="large group, few profiles resolved",
      Like({
        id: "like-sparse",
        isRead: false,
        indexedAt,
        count: 20.,
        post: likedPost,
        actors: group,
        actorDids: sparseDids,
      }),
    ),
    row(
      "Repost",
      ~subtitle="single actor",
      Repost({
        id: "repost",
        isRead: false,
        indexedAt,
        count: 1.,
        post: likedPost,
        actors: single,
        actorDids: singleDids,
      }),
    ),
    row(
      "Repost",
      ~subtitle="multiple actors",
      Repost({
        id: "repost-group",
        isRead: false,
        indexedAt,
        count: 3.,
        post: likedPost,
        actors: group,
        actorDids: groupDids,
      }),
    ),
    row(
      "Like via repost",
      ~subtitle="multiple actors",
      LikeViaRepost({
        id: "like-via-repost",
        isRead: false,
        indexedAt,
        count: 3.,
        post: repostedPost,
        viaRepost,
        actors: group,
        actorDids: groupDids,
      }),
    ),
    row(
      "Repost via repost",
      ~subtitle="multiple actors",
      RepostViaRepost({
        id: "repost-via-repost",
        isRead: false,
        indexedAt,
        count: 3.,
        post: repostedPost,
        viaRepost,
        actors: group,
        actorDids: groupDids,
      }),
    ),
    row(
      "Multi-post like",
      ~subtitle="one actor, two posts",
      MultiPostLike({
        id: "multi-post-like",
        isRead: false,
        indexedAt,
        count: 2.,
        actor,
        posts: nonEmpty(likedPosts),
        postUris: postUris(likedPosts),
      }),
    ),
    row(
      "Multi-post repost",
      ~subtitle="one actor, two posts",
      MultiPostRepost({
        id: "multi-post-repost",
        isRead: false,
        indexedAt,
        count: 2.,
        actor,
        posts: nonEmpty(likedPosts),
        postUris: postUris(likedPosts),
      }),
    ),
    row(
      "Multi-post like via repost",
      ~subtitle="one actor, two posts",
      MultiPostLikeViaRepost({
        id: "multi-post-like-via-repost",
        isRead: false,
        indexedAt,
        count: 2.,
        actor,
        posts: nonEmpty(repostedPosts),
        postUris: postUris(repostedPosts),
      }),
    ),
    row(
      "Multi-post repost via repost",
      ~subtitle="one actor, two posts",
      MultiPostRepostViaRepost({
        id: "multi-post-repost-via-repost",
        isRead: false,
        indexedAt,
        count: 2.,
        actor,
        posts: nonEmpty(repostedPosts),
        postUris: postUris(repostedPosts),
      }),
    ),
    row(
      "Feed like",
      ~subtitle="multiple actors",
      GeneratorLike({
        id: "generator-like",
        isRead: false,
        indexedAt,
        count: 3.,
        generator,
        actors: group,
        actorDids: groupDids,
      }),
    ),
    row(
      "Subscribed post",
      ~subtitle="single post",
      SubscribedPost({
        id: "subscribed-post",
        isRead: false,
        indexedAt,
        count: 1.,
        items: Types.singleton(targetItem),
        postUris: postUris([targetPost]),
      }),
    ),
    row(
      "Subscribed post",
      ~subtitle="multiple authors",
      SubscribedPost({
        id: "subscribed-post-group",
        isRead: false,
        indexedAt,
        count: 3.,
        items,
        postUris: subscribedUris,
      }),
    ),
    row(
      "Reply",
      ~subtitle="to your post",
      Reply({
        id: "reply",
        isRead: false,
        indexedAt,
        count: 1.,
        post: targetPost,
        parent: Post({post: parentPost}),
      }),
    ),
    row(
      "Reply",
      ~subtitle="to a blocked post",
      Reply({
        id: "reply-blocked-parent",
        isRead: false,
        indexedAt,
        count: 1.,
        post: targetPost,
        parent: Blocked({}),
      }),
    ),
    row(
      "Reply",
      ~subtitle="to a deleted post",
      Reply({
        id: "reply-not-found-parent",
        isRead: false,
        indexedAt,
        count: 1.,
        post: targetPost,
        parent: NotFound({}),
      }),
    ),
    row(
      "Quote",
      ~subtitle="of your post",
      Quote({id: "quote", isRead: false, indexedAt, count: 1., post: quotingPost}),
    ),
    row("Mention", Mention({id: "mention", isRead: false, indexedAt, count: 1., post: targetPost})),
    row(
      "Follow",
      ~subtitle="single actor",
      Follow({
        id: "follow",
        isRead: false,
        indexedAt,
        count: 1.,
        actors: single,
        actorDids: singleDids,
      }),
    ),
    row(
      "Follow",
      ~subtitle="two people, named",
      Follow({
        id: "follow-pair",
        isRead: false,
        indexedAt,
        count: 2.,
        actors: pair,
        actorDids: pairDids,
      }),
    ),
    row(
      "Follow",
      ~subtitle="multiple actors",
      Follow({
        id: "follow-group",
        isRead: false,
        indexedAt,
        count: 3.,
        actors: group,
        actorDids: groupDids,
      }),
    ),
    row("Follow back", FollowBack({id: "follow-back", isRead: false, indexedAt, count: 1., actor})),
    row(
      "Verified",
      ~subtitle="by the target",
      Verified({id: "verified", isRead: false, indexedAt, count: 1., actor}),
    ),
    row(
      "Unverified",
      ~subtitle="by the target",
      Unverified({id: "unverified", isRead: false, indexedAt, count: 1., actor}),
    ),
    row(
      "Starter pack joined",
      StarterPackJoined({
        id: "starter-pack-joined",
        isRead: false,
        indexedAt,
        count: 1.,
        actor,
        starterPack,
      }),
    ),
    row(
      "Contact match",
      ContactMatch({id: "contact-match", isRead: false, indexedAt, count: 1., actor}),
    ),
  ]
}

let atom = name => Alf.atoms->Dict.getUnsafe(name)

module Row = {
  @react.component
  let make = (~title, ~subtitle=?, ~notification, ~moderationOpts) => {
    let theme = Alf.useTheme(None)
    let listed = Moderate.moderateNotification(
      notification,
      {moderationOpts: Some(moderationOpts), hiddenReplyUris},
    )
    let border = Style.Array([atom("border"), Style.Object(theme.atoms.border_contrast_low)])
    let notice = Style.Array([
      Style.Object(theme.atoms.bg_contrast_25),
      atom("px_lg"),
      atom("py_md"),
    ])
    <NativeView style={Style.Array([atom("gap_sm")])}>
      <Typography.TextView style={Style.Array([atom("text_md"), atom("font_semi_bold")])}>
        {React.string(title)}
        {switch subtitle {
        | Some(subtitle) if subtitle !== "" =>
          <Typography.TextView
            style={Style.Array([atom("text_md"), Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {React.string(" ")}
            {React.string(subtitle)}
          </Typography.TextView>
        | _ => React.null
        }}
      </Typography.TextView>
      {switch listed {
      | None =>
        <Typography.Paragraph style=notice>
          {React.string("Filtered from the list")}
        </Typography.Paragraph>
      | Some(result) if result !== notification =>
        <Typography.Paragraph style=notice>
          {React.string("The list trims the target from this group")}
        </Typography.Paragraph>
      | _ => React.null
      }}
      <NativeView style=border>
        <NotificationItem notification />
      </NativeView>
      {switch listed {
      | Some(result) if result !== notification =>
        <>
          <Typography.TextView
            style={Style.Array([atom("text_sm"), Style.Object(theme.atoms.text_contrast_medium)])}
          >
            {React.string("As shown in the list")}
          </Typography.TextView>
          <NativeView style=border>
            <NotificationItem notification=result />
          </NativeView>
        </>
      | _ => React.null
      }}
    </NativeView>
  }
}

type props = {
  profile: Mock.profile,
  post: Mock.postView,
  moderationOpts: ProfileModeration.options,
  labelTarget: option<labelTarget>,
  label: string,
  isSelfLabel: bool,
}

@react.componentWithProps
let make = ({profile, post, moderationOpts, labelTarget, label, isSelfLabel}: props) => {
  let theme = Alf.useTheme(None)
  let {SessionAccount.currentAccount: currentAccount} = SessionContexts.useSession()
  let (groupPosition, setGroupPosition) = ReactState.useVariantState((#first: groupPosition))
  let viewer = Mock.profileViewBasic({
    handle: currentAccount->Option.map(account => account.handle)->Option.getOr("alice.test"),
    displayName: "You",
    viewer: Mock.actorViewerState({}),
  })
  let viewer = switch currentAccount {
  | Some(account) => {...viewer, did: account.did}
  | None => viewer
  }
  let notifications = createMockNotifications(
    ~target=profile,
    ~targetPost=post,
    ~viewer,
    ~groupPosition,
    ~labelsFor=(on, {authorDid, uri}) =>
      if labelTarget === Some(on) {
        Some([Mock.label({value: label, uri, src: ?{isSelfLabel ? Some(authorDid) : None}})])
      } else {
        None
      },
  )
  let noteStyle = Style.Array([atom("text_sm"), Style.Object(theme.atoms.text_contrast_medium)])
  <NativeView style={Style.Array([atom("gap_xl")])}>
    <NativeView style={Style.Array([atom("gap_sm")])}>
      <Typography.Paragraph style=noteStyle>
        {React.string(
          "Actor kinds (likes, reposts, follows and the rest): the target is the actor. Post labels go on the post the row previews.",
        )}
      </Typography.Paragraph>
      <Typography.Paragraph style=noteStyle>
        {React.string(
          "Post kinds (replies, quotes, mentions and subscribed posts): the target wrote the post. Embed labels go on the quoted post.",
        )}
      </Typography.Paragraph>
      <Typography.Paragraph style=noteStyle>
        {React.string(
          "Groups add Carol, and Dave in groups of three or more, who are never moderated, so hiding the target trims the group rather than dropping it.",
        )}
      </Typography.Paragraph>
      {if Some(profile.did) === currentAccount->Option.map(account => account.did) {
        <Typography.Paragraph style=noteStyle>
          {React.string(
            "The target is you. The real list never shows you as an actor, since hydration drops the viewer, but the rows still show how moderation treats your own account.",
          )}
        </Typography.Paragraph>
      } else {
        React.null
      }}
    </NativeView>
    <ToggleButton.GroupView
      label="Target position in groups"
      values=[groupPosition :> string]
      onChange={values =>
        switch values->Array.get(0) {
        | Some("first") => setGroupPosition(#first)
        | Some("among") => setGroupPosition(#among)
        | _ => ()
        }}
    >
      <ToggleButton.ButtonView name="first" label="Target first">
        <ToggleButton.TextView>{React.string("Target first")}</ToggleButton.TextView>
      </ToggleButton.ButtonView>
      <ToggleButton.ButtonView name="among" label="Target among others">
        <ToggleButton.TextView>{React.string("Target among others")}</ToggleButton.TextView>
      </ToggleButton.ButtonView>
    </ToggleButton.GroupView>
    {notifications
    ->Array.map(({title, ?subtitle, notification}) =>
      <Row
        key={GroupedNotificationSelect.id(notification)} title ?subtitle notification moderationOpts
      />
    )
    ->React.array}
  </NativeView>
}

let \"GroupedNotifications" = make
