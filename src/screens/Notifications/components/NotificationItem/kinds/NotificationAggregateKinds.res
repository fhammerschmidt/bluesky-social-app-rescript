module Style = NativeStyle
module PostView = RescriptAtproto.PostView
module Types = GroupedNotificationTypes

@module("../links") @variadic
external makePostLink: (PostView.t, array<string>) => string = "makePostLink"

@module("../links") external makeActivityListLink: array<string> => string = "makeActivityListLink"

type reaction = Like | Repost | LikeViaRepost | RepostViaRepost | GeneratorLike

let glyph = mode =>
  switch mode {
  | Like => #like
  | Repost => #repost
  | LikeViaRepost => #likeViaRepost
  | RepostViaRepost => #repostViaRepost
  | GeneratorLike => #like
  }

// Keep translator-owned placeholder names stable after compiler optimizations.
@inline(never)
let labelSingle = (mode, translate, name) =>
  switch mode {
  | Like => translate(Lingui.msgTag`${Lingui.Text(name)} liked your post`)
  | Repost => translate(Lingui.msgTag`${Lingui.Text(name)} reposted your post`)
  | LikeViaRepost => translate(Lingui.msgTag`${Lingui.Text(name)} liked your repost`)
  | RepostViaRepost => translate(Lingui.msgTag`${Lingui.Text(name)} reposted your repost`)
  | GeneratorLike => translate(Lingui.msgTag`${Lingui.Text(name)} liked your custom feed`)
  }

@inline(never)
let labelPair = (mode, translate, name, secondName) =>
  switch mode {
  | Like =>
    translate(Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(secondName)} liked your post`)
  | Repost =>
    translate(Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(secondName)} reposted your post`)
  | LikeViaRepost =>
    translate(Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(secondName)} liked your repost`)
  | RepostViaRepost =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(secondName)} reposted your repost`,
    )
  | GeneratorLike =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(secondName)} liked your custom feed`,
    )
  }

@inline(never)
let labelOthers = (mode, translate, name, others) =>
  switch mode {
  | Like =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )} liked your post`,
    )
  | Repost =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )} reposted your post`,
    )
  | LikeViaRepost =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )} liked your repost`,
    )
  | RepostViaRepost =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )} reposted your repost`,
    )
  | GeneratorLike =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} and ${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )} liked your custom feed`,
    )
  }

@inline(never)
let richSingle = (mode, actor) => {
  let descriptor = switch mode {
  | Like => Lingui.msg({message: "<0/> liked your post"})
  | Repost => Lingui.msg({message: "<0/> reposted your post"})
  | LikeViaRepost => Lingui.msg({message: "<0/> liked your repost"})
  | RepostViaRepost => Lingui.msg({message: "<0/> reposted your repost"})
  | GeneratorLike => Lingui.msg({message: "<0/> liked your custom feed"})
  }
  Lingui.transWithComponents(descriptor, dict{"0": <NotificationText.NameLink profile=actor />})
}

@inline(never)
let richPair = (mode, actor, second) => {
  let descriptor = switch mode {
  | Like => Lingui.msg({message: "<0/> and <1/> liked your post"})
  | Repost => Lingui.msg({message: "<0/> and <1/> reposted your post"})
  | LikeViaRepost => Lingui.msg({message: "<0/> and <1/> liked your repost"})
  | RepostViaRepost => Lingui.msg({message: "<0/> and <1/> reposted your repost"})
  | GeneratorLike => Lingui.msg({message: "<0/> and <1/> liked your custom feed"})
  }
  Lingui.transWithComponents(
    descriptor,
    dict{
      "0": <NotificationText.NameLink profile=actor />,
      "1": <NotificationText.NameLink profile=second />,
    },
  )
}

@inline(never)
let richOthers = (mode, actor, others) => {
  let descriptor = switch mode {
  | Like =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> and <1>${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )}</1> liked your post`,
    })
  | Repost =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> and <1>${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )}</1> reposted your post`,
    })
  | LikeViaRepost =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> and <1>${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )}</1> liked your repost`,
    })
  | RepostViaRepost =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> and <1>${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )}</1> reposted your repost`,
    })
  | GeneratorLike =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> and <1>${Lingui.Text(
        Lingui.pluralText(others, {one: "# other", other: "# others"}),
      )}</1> liked your custom feed`,
    })
  }
  Lingui.transWithComponents(
    descriptor,
    dict{
      "0": <NotificationText.NameLink profile=actor />,
      "1": <NotificationText.StrongText>{React.null}</NotificationText.StrongText>,
    },
  )
}

let sentence = (mode, translate, names) =>
  switch Group.audience(names) {
  | Single({actor, name}) => (labelSingle(mode, translate, name), richSingle(mode, actor))
  | Pair({actor, name, second, secondName}) => (
      labelPair(mode, translate, name, secondName),
      richPair(mode, actor, second),
    )
  | Others({actor, name, others}) => (
      labelOthers(mode, translate, name, others),
      richOthers(mode, actor, others),
    )
  }

let groupId = notification =>
  switch notification {
  | Types.GroupLike({id}) => "like-" ++ id
  | GroupRepost({id}) => "repost-" ++ id
  | GroupLikeViaRepost({id}) => "likeViaRepost-" ++ id
  | GroupRepostViaRepost({id}) => "repostViaRepost-" ++ id
  | GroupGeneratorLike({id}) => "generatorLike-" ++ id
  | GroupFollow({id}) => "follow-" ++ id
  | GroupSubscribedPost({id}) => "subscribedPost-" ++ id
  }

let groupDate = notification =>
  switch notification {
  | Types.GroupLike({indexedAt})
  | GroupRepost({indexedAt})
  | GroupLikeViaRepost({indexedAt})
  | GroupRepostViaRepost({indexedAt})
  | GroupGeneratorLike({indexedAt})
  | GroupFollow({indexedAt})
  | GroupSubscribedPost({indexedAt}) => indexedAt
  }

module TrailingMedia = {
  @react.component
  let make = (~embed: unknown, ~hasThumbnails, ~mediaBlurred) =>
    hasThumbnails
      ? <Root.TrailingView>
          <Media.InlineImagesView embed size=60.0 blurred=mediaBlurred />
        </Root.TrailingView>
      : ReactElements.falseNode
}

module PostReactionRow = {
  @react.component
  let make = (
    ~notification: Types.groupNotification,
    ~post: PostView.t,
    ~glyph: Avatar.glyph,
    ~label,
    ~children,
  ) => {
    let embed = PostView.embed(post)
    let hasThumbnails = !Array.isEmpty(Media.getPostThumbnails(embed))
    let mediaBlurred = Media.usePostMediaBlurred(post)
    <Group
      notification
      href={makePostLink(post, [])}
      label
      testID={"notification-" ++ groupId(notification)}
    >
      <Avatar.GlyphView glyph />
      <Root.ContentView>
        <Group.AvatarRowView />
        {children}
        <Aggregate.PostPreviewView post />
        <NotificationText.TimestampText date={groupDate(notification)} />
      </Root.ContentView>
      <TrailingMedia embed hasThumbnails mediaBlurred />
    </Group>
  }
}

module ReactionRow = {
  @react.component
  let make = (~notification: Types.groupNotification, ~mode: reaction) => {
    let {translate} = Lingui.useLingui()
    let names = Group.useGroupNames(notification)
    let (label, rich) = sentence(mode, translate, names)
    switch notification {
    | GroupLike({post})
    | GroupRepost({post})
    | GroupLikeViaRepost({post})
    | GroupRepostViaRepost({post}) =>
      <PostReactionRow notification post glyph={glyph(mode)} label>
        <NotificationText.Primary>{rich}</NotificationText.Primary>
      </PostReactionRow>
    | _ => React.null
    }
  }
}

module LikeRow = {
  @react.component
  let make = (~notification: Types.groupNotification) => <ReactionRow notification mode=Like />
}

let \"LikeNotification" = LikeRow.make

module RepostRow = {
  @react.component
  let make = (~notification: Types.groupNotification) => <ReactionRow notification mode=Repost />
}

let \"RepostNotification" = RepostRow.make

module LikeViaRepostRow = {
  @react.component
  let make = (~notification: Types.groupNotification) =>
    <ReactionRow notification mode=LikeViaRepost />
}

let \"LikeViaRepostNotification" = LikeViaRepostRow.make

module RepostViaRepostRow = {
  @react.component
  let make = (~notification: Types.groupNotification) =>
    <ReactionRow notification mode=RepostViaRepost />
}

let \"RepostViaRepostNotification" = RepostViaRepostRow.make

type multiReaction =
  | MultiPostLikeMode
  | MultiPostRepostMode
  | MultiPostLikeViaRepostMode
  | MultiPostRepostViaRepostMode

type multiData = {
  id: string,
  isRead: bool,
  indexedAt: string,
  count: float,
  actor: ProfileModeration.view,
  posts: Types.nonEmptyArray<PostView.t>,
  postUris: array<string>,
  kind: string,
}

let multiData = notification =>
  switch notification {
  | Types.MultiPostLike({id, isRead, indexedAt, count, actor, posts, postUris}) =>
    Some({id, isRead, indexedAt, count, actor, posts, postUris, kind: "multiPostLike"})
  | Types.MultiPostRepost({id, isRead, indexedAt, count, actor, posts, postUris}) =>
    Some({id, isRead, indexedAt, count, actor, posts, postUris, kind: "multiPostRepost"})
  | Types.MultiPostLikeViaRepost({id, isRead, indexedAt, count, actor, posts, postUris}) =>
    Some({id, isRead, indexedAt, count, actor, posts, postUris, kind: "multiPostLikeViaRepost"})
  | Types.MultiPostRepostViaRepost({id, isRead, indexedAt, count, actor, posts, postUris}) =>
    Some({id, isRead, indexedAt, count, actor, posts, postUris, kind: "multiPostRepostViaRepost"})
  | _ => None
  }

let multiGlyph = mode =>
  switch mode {
  | MultiPostLikeMode => #like
  | MultiPostRepostMode => #repost
  | MultiPostLikeViaRepostMode => #likeViaRepost
  | MultiPostRepostViaRepostMode => #repostViaRepost
  }

@inline(never)
let multiLabel = (mode, translate, name, count) =>
  switch mode {
  | MultiPostLikeMode =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} liked ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "post", other: "posts"}),
      )}`,
    )
  | MultiPostRepostMode =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} reposted ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "post", other: "posts"}),
      )}`,
    )
  | MultiPostLikeViaRepostMode =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} liked ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "repost", other: "reposts"}),
      )}`,
    )
  | MultiPostRepostViaRepostMode =>
    translate(
      Lingui.msgTag`${Lingui.Text(name)} reposted ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "repost", other: "reposts"}),
      )}`,
    )
  }

@inline(never)
let multiViewAllLabel = (mode, translate, name) =>
  switch mode {
  | MultiPostLikeMode => translate(Lingui.msgTag`View all posts ${Lingui.Text(name)} liked`)
  | MultiPostRepostMode => translate(Lingui.msgTag`View all posts ${Lingui.Text(name)} reposted`)
  | MultiPostLikeViaRepostMode =>
    translate(Lingui.msgTag`View all reposts ${Lingui.Text(name)} liked`)
  | MultiPostRepostViaRepostMode =>
    translate(Lingui.msgTag`View all reposts ${Lingui.Text(name)} reposted`)
  }

@inline(never)
let multiRich = (mode, actor, count) => {
  let descriptor = switch mode {
  | MultiPostLikeMode =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> liked ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "post", other: "posts"}),
      )}`,
    })
  | MultiPostRepostMode =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> reposted ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "post", other: "posts"}),
      )}`,
    })
  | MultiPostLikeViaRepostMode =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> liked ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "repost", other: "reposts"}),
      )}`,
    })
  | MultiPostRepostViaRepostMode =>
    Lingui.msg({
      message: Lingui.macroTemplate`<0/> reposted ${Lingui.Number(count)} of your ${Lingui.Text(
        Lingui.pluralText(count, {one: "repost", other: "reposts"}),
      )}`,
    })
  }
  Lingui.transWithComponents(descriptor, dict{"0": <NotificationText.NameLink profile=actor />})
}

module MultiPostRow = {
  @react.component
  let make = (~data: multiData, ~mode: multiReaction) => {
    let {translate} = Lingui.useLingui()
    let {actor, posts, postUris, count} = data
    let name = NotificationText.useDisplayName(actor)
    let post = Types.asArray(posts)[0]->Option.getOrThrow
    let href = makeActivityListLink(postUris)
    let embed = PostView.embed(post)
    let hasThumbnails = !Array.isEmpty(Media.getPostThumbnails(embed))
    let mediaBlurred = Media.usePostMediaBlurred(post)
    <Root
      href
      isRead=data.isRead
      label={multiLabel(mode, translate, name, count)}
      testID={"notification-" ++ data.kind ++ "-" ++ data.id}
    >
      <Avatar.GlyphView glyph={multiGlyph(mode)} />
      <Root.ContentView>
        <Group.AvatarRowView actor />
        <NotificationText.Primary>{multiRich(mode, actor, count)}</NotificationText.Primary>
        <Aggregate.PostPreviewView post />
        <NotificationText.TimestampText date=data.indexedAt />
        <Aggregate.AllLink href label={multiViewAllLabel(mode, translate, name)} />
      </Root.ContentView>
      <TrailingMedia embed hasThumbnails mediaBlurred />
    </Root>
  }
}

module MultiPostLikeRow = {
  @react.component
  let make = (~notification: Types.notificationView) =>
    switch multiData(notification) {
    | Some(data) => <MultiPostRow data mode=MultiPostLikeMode />
    | None => React.null
    }
}

let \"MultiPostLikeNotification" = MultiPostLikeRow.make

module MultiPostRepostRow = {
  @react.component
  let make = (~notification: Types.notificationView) =>
    switch multiData(notification) {
    | Some(data) => <MultiPostRow data mode=MultiPostRepostMode />
    | None => React.null
    }
}

let \"MultiPostRepostNotification" = MultiPostRepostRow.make

module MultiPostLikeViaRepostRow = {
  @react.component
  let make = (~notification: Types.notificationView) =>
    switch multiData(notification) {
    | Some(data) => <MultiPostRow data mode=MultiPostLikeViaRepostMode />
    | None => React.null
    }
}

let \"MultiPostLikeViaRepostNotification" = MultiPostLikeViaRepostRow.make

module MultiPostRepostViaRepostRow = {
  @react.component
  let make = (~notification: Types.notificationView) =>
    switch multiData(notification) {
    | Some(data) => <MultiPostRow data mode=MultiPostRepostViaRepostMode />
    | None => React.null
    }
}

let \"MultiPostRepostViaRepostNotification" = MultiPostRepostViaRepostRow.make

module GeneratorLikeRow = {
  @react.component
  let make = (~notification: Types.groupNotification) => {
    let {translate} = Lingui.useLingui()
    let names = Group.useGroupNames(notification)
    let (label, rich) = sentence(GeneratorLike, translate, names)
    switch notification {
    | GroupGeneratorLike({generator}) =>
      let feedUri = RescriptAtproto.AtUri.make(RescriptAtproto.FeedView.uri(generator))
      <Group
        notification
        href={ModuleHeaderUi.makeCustomFeedLink(
          RescriptAtproto.AtUri.host(feedUri),
          RescriptAtproto.AtUri.rkey(feedUri),
        )}
        label
        testID={"notification-" ++ groupId(notification)}
      >
        <Avatar.GlyphView glyph=#like />
        <Root.ContentView style=RescriptUi.gapSm>
          <NativeView style={Style.Array([RescriptUi.gapXs])}>
            <Group.AvatarRowView />
            <NotificationText.Primary>{rich}</NotificationText.Primary>
          </NativeView>
          <Media.FeedCardView generator />
          <NotificationText.TimestampText date={groupDate(notification)} />
        </Root.ContentView>
      </Group>
    | _ => React.null
    }
  }
}

let \"GeneratorLikeNotification" = GeneratorLikeRow.make

@inline(never)
let subscriptionLabelPair = (translate, name, secondName) =>
  translate(Lingui.msgTag`New posts from ${Lingui.Text(name)} and ${Lingui.Text(secondName)}`)

@inline(never)
let subscriptionLabelOthers = (translate, name, others) =>
  translate(
    Lingui.msgTag`New posts from ${Lingui.Text(name)} and ${Lingui.Text(
      Lingui.pluralText(others, {one: "# other", other: "# others"}),
    )}`,
  )

@inline(never)
let subscriptionLabelSingle = (translate, name, count, hasReply) =>
  hasReply
    ? translate(Lingui.msgTag`New reply from ${Lingui.Text(name)}`)
    : translate(
        Lingui.msgTag`New ${Lingui.Text(
          Lingui.pluralText(count, {one: "post", other: "posts"}),
        )} from ${Lingui.Text(name)}`,
      )

@inline(never)
let subscriptionRich = (names: Group.groupNames, count, hasReply) =>
  switch Group.audience(names) {
  | Pair({actor, second}) =>
    Lingui.transWithComponents(
      Lingui.msg({message: "New posts from <0/> and <1/>"}),
      dict{
        "0": <NotificationText.NameLink profile=actor />,
        "1": <NotificationText.NameLink profile=second />,
      },
    )
  | Others({actor, others}) =>
    Lingui.transWithComponents(
      Lingui.msg({
        message: Lingui.macroTemplate`New posts from <0/> and <1>${Lingui.Text(
          Lingui.pluralText(others, {one: "# other", other: "# others"}),
        )}</1>`,
      }),
      dict{
        "0": <NotificationText.NameLink profile=actor />,
        "1": <NotificationText.StrongText>{React.null}</NotificationText.StrongText>,
      },
    )
  | Single({actor}) =>
    Lingui.transWithComponents(
      hasReply
        ? Lingui.msg({message: "New reply from <0/>"})
        : Lingui.msg({
            message: Lingui.macroTemplate`New ${Lingui.Text(
              Lingui.pluralText(count, {one: "post", other: "posts"}),
            )} from <0/>`,
          }),
      dict{"0": <NotificationText.NameLink profile=actor />},
    )
  }

@inline(never)
let subscriptionViewAll = (translate, name, others) =>
  others > 0.0
    ? translate(Lingui.msgTag`View all new posts`)
    : translate(Lingui.msgTag`View all new posts from ${Lingui.Text(name)}`)

module SubscribedPostRow = {
  @react.component
  let make = (~notification: Types.groupNotification) => {
    let {translate} = Lingui.useLingui()
    let names = Group.useGroupNames(notification)
    switch notification {
    | GroupSubscribedPost({items, count, postUris}) =>
      let {post, ?parent} = Types.asArray(items)[0]->Option.getOrThrow
      let replyParent = count === 1.0 ? parent : None
      let hasReply = replyParent->Option.isSome
      let isOnePost = Array.length(postUris) === 1
      let isOneAuthor = names.others === 0.0
      let href = isOnePost ? makePostLink(post, []) : makeActivityListLink(postUris)
      let embed = PostView.embed(post)
      let hasThumbnails = !Array.isEmpty(Media.getPostThumbnails(embed))
      let mediaBlurred = Media.usePostMediaBlurred(post)
      let label = switch Group.audience(names) {
      | Pair({name, secondName}) => subscriptionLabelPair(translate, name, secondName)
      | Others({name, others}) => subscriptionLabelOthers(translate, name, others)
      | Single({name}) => subscriptionLabelSingle(translate, name, count, hasReply)
      }
      <Group notification href label testID={"notification-" ++ groupId(notification)}>
        {isOneAuthor
          ? <Avatar
              profile=names.actor
              icon=SvgIconNotification.\"NotificationActivitySmall_Filled_Corner0_Rounded"
              tone=#activity
            />
          : <Avatar.GlyphView glyph=#activity />}
        <Root.ContentView>
          {!isOneAuthor ? <Group.AvatarRowView /> : ReactElements.falseNode}
          <NotificationText.Primary>
            {subscriptionRich(names, count, hasReply)}
          </NotificationText.Primary>
          {switch replyParent {
          | Some(parent) => <NotificationPost.ReplyContextView parent />
          | None => ReactElements.undefined
          }}
          <Aggregate.PostPreviewView post />
          <NotificationText.TimestampText date={groupDate(notification)} />
          {!isOnePost
            ? <Aggregate.AllLink
                href label={subscriptionViewAll(translate, names.name, names.others)}
              />
            : ReactElements.falseNode}
        </Root.ContentView>
        <TrailingMedia embed hasThumbnails mediaBlurred />
      </Group>
    | _ => React.null
    }
  }
}

let \"SubscribedPostNotification" = SubscribedPostRow.make
