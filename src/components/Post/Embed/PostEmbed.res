module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
module Lex = LexiconBindings
module Lingui = Bindings.Lingui

type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type embedProps = {
  embed?: unknown,
  moderation?: Profile.decision,
  onOpen?: unit => unit,
  style?: Style.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
}

type quoteProps = {
  embed: PostEmbedUi.quote,
  moderation?: Profile.decision,
  onOpen?: unit => unit,
  style?: Style.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
  linkDisabled?: bool,
}

type detachedEmbed = {view: Post.postDetached}
type detachedProps = {embed: detachedEmbed}
@get external detachedUri: Post.postDetached => string = "uri"

let \"PostDetachedEmbed" = React.component(({embed}: detachedProps) => {
  let {?currentAccount} = BadgeUi.useSession()
  let owner = switch currentAccount {
  | Some(account) if JsValue.isTruthy(account) && JsValue.isTruthy(account.did) =>
    detachedUri(embed.view)->String.includes(account.did)
  | _ => false
  }
  React.jsx(
    PostPlaceholder.\"PostPlaceholder",
    {
      children: owner
        ? Lingui.trans(Lingui.msgTag`Removed by you`)
        : Lingui.trans(Lingui.msgTag`Removed by author`),
    },
  )
})

@get external normalizedEmbed: dict<unknown> => Post.embed = "embed"
@get external viewContextFor: dict<unknown> => option<viewContext> = "viewContext"
@get external styleFor: dict<unknown> => Style.t = "style"
@get external withinQuote: dict<unknown> => option<bool> = "isWithinQuote"
@get external nestedQuotes: dict<unknown> => option<bool> = "allowNestedQuotes"
@get external quoteStyle: quoteProps => Style.t = "style"
@get external openQuoteCallback: quoteProps => Nullable.t<unit => unit> = "onOpen"
@get @return(nullable) external quotePost: quoteProps => option<RescriptAtproto.PostView.t> = "post"
@get @return(nullable) external withinQuoteDefault: quoteProps => option<bool> = "isWithinQuote"

@module("#/components/Post/Embed/PostMediaEmbed")
external rawMedia: React.component<dict<unknown>> = "MediaEmbed"

@module("#/components/Post/Embed/FeedEmbed")
external rawFeed: React.component<dict<unknown>> = "ModeratedFeedEmbed"

@module("#/components/Post/Embed/ListEmbed")
external rawList: React.component<dict<unknown>> = "ModeratedListEmbed"

@module("#/components/StarterPack/StarterPackCard")
external rawStarterPack: React.component<dict<unknown>> = "Embed"

// The open raw props below originate in the typed Embed props and preserve
// the original spreads. Guard the variant before narrowing the known shape.
external quotePropsFromSpread: dict<unknown> => quoteProps = "%identity"
external detachedPropsFromSpread: dict<unknown> => detachedProps = "%identity"

// Preserve the complete SDK-owned record, including enumerable extension keys.
external quoteFields: Post.postRecord => dict<unknown> = "%identity"
external quoteFromFields: dict<unknown> => RescriptAtproto.PostView.t = "%identity"
@get external quoteValue: Post.postRecord => unknown = "value"
@get external quoteEmbeds: Post.postRecord => Nullable.t<array<unknown>> = "embeds"
@get external editedAtValue: Post.postRecord => option<string> = "editedAt"
@get external quoteCid: Post.postRecord => string = "cid"
@get external quoteIndexedAt: RescriptAtproto.PostView.t => string = "indexedAt"

type postRecord = {text: string, facets: option<array<Bindings.RichText.facet>>, embed: unknown}
type strongRef = {cid: string}
type recordEmbed = {record: strongRef}
type recordWithMediaEmbed = {record: recordEmbed}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: Lex.schema<postRecord> = "post"

@module("#/lexicons") @scope(("app", "bsky", "embed"))
external recordSchema: Lex.schema<recordEmbed> = "record"

@module("#/lexicons") @scope(("app", "bsky", "embed"))
external recordWithMediaSchema: Lex.schema<recordWithMediaEmbed> = "recordWithMedia"

let getQuotedCid = record =>
  switch Lex.asType(postSchema, record) {
  | Nullable.Value(record) =>
    switch Lex.asType(recordSchema, record.embed) {
    | Nullable.Value(embed) => Some(embed.record.cid)
    | _ =>
      switch Lex.asType(recordWithMediaSchema, record.embed) {
      | Nullable.Value(embed) => Some(embed.record.record.cid)
      | _ => None
      }
    }
  | _ => None
  }

module ThreadNumber = {
  type props = {value: Post.postRecord, inline?: bool}

  @module("#/screens/PostThread/components/ThreadItemPostNumber")
  external make: React.component<props> = "ThreadItemPostNumber"

  @module("#/screens/PostThread/components/ThreadItemPostNumber")
  external hasNumber: Post.postRecord => bool = "useHasThreadItemPostNumber"

  @module("#/screens/PostThread/components/ThreadItemPostNumber")
  external inlineOffset: float = "POST_NUMBER_INLINE_OFFSET"
}

module Alerts = {
  type props = {post: RescriptAtproto.PostView.t, modui: Profile.ui, style: Style.t}
  @module("#/components/moderation/PostAlerts") external make: React.component<props> = "PostAlerts"
}

module RichTextDisplay = {
  type props = {
    value: Bindings.RichText.t,
    style: Style.t,
    numberOfLines: float,
    disableLinks: bool,
    suffixOffset: float,
    suffix: option<React.element>,
  }

  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module QuoteHider = {
  type props = {
    modui: option<Profile.ui>,
    style: Style.t,
    activeStyle: Style.t,
    childContainerStyle: Style.t,
    children: {active: bool} => React.element,
  }

  @module("#/components/moderation/ContentHider")
  external make: React.component<props> = "ContentHider"
}

module SubtleHover = {
  type props = {native: bool, hover: bool, style: Style.t}
  @module("#/components/SubtleHover") external make: React.component<props> = "SubtleHover"
}

module QuoteLink = {
  type props = {
    style: Style.t,
    hoverStyle: RescriptUi.colorAtom,
    href: string,
    title: string,
    onBeforePress: unit => unit,
    onPressIn: unit => unit,
    onPressOut: unit => unit,
    children: React.element,
  }

  @module("#/view/com/util/Link") external make: React.component<props> = "Link"
}

let rec \"Embed" = (props: embedProps) => {
  let rawEmbed = props.embed
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["embed"])
  let embed = Post.parseEmbed(rawEmbed)
  switch embed {
  | Post.Images(_) | Gallery(_) | Link(_) | Video(_) =>
    React.jsx(rawMedia, dict{"embed": JsValue.toUnknown(embed), ...rest})
  | Feed(_)
  | List(_)
  | StarterPack(_)
  | Labeler(_)
  | Post(_)
  | PostNotFound(_)
  | PostBlocked(_)
  | PostDetached(_) =>
    React.jsx(React.component(\"RecordEmbed"), dict{"embed": JsValue.toUnknown(embed), ...rest})
  | PostWithMedia({view, media}) =>
    <Bindings.NativeView
      style={Style.Array([
        styleFor(rest),
        viewContextFor(rest) == Some(#ChatMessage) ? RescriptUi.gapSm : Style.False,
      ])}
    >
      {React.jsx(rawMedia, dict{"embed": JsValue.toUnknown(media), ...rest})}
      {React.jsx(React.component(\"RecordEmbed"), dict{"embed": JsValue.toUnknown(view), ...rest})}
    </Bindings.NativeView>
  | Unknown(_) => React.null
  }
}
and \"RecordEmbed" = (props: dict<unknown>) => {
  let embed = normalizedEmbed(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["embed"])
  switch embed {
  | Post.Feed(_) =>
    <Bindings.NativeView style=RescriptUi.mtSm>
      {React.jsx(rawFeed, dict{"embed": JsValue.toUnknown(embed), ...rest})}
    </Bindings.NativeView>
  | List(_) =>
    <Bindings.NativeView style=RescriptUi.mtSm>
      {React.jsx(rawList, dict{"embed": JsValue.toUnknown(embed)})}
    </Bindings.NativeView>
  | StarterPack({view}) =>
    <Bindings.NativeView style=RescriptUi.mtSm>
      {React.jsx(rawStarterPack, dict{"starterPack": JsValue.toUnknown(view)})}
    </Bindings.NativeView>
  | Labeler(_) => React.null
  | Post(_) =>
    if JsValue.isTruthy(withinQuote(rest)) && !JsValue.isTruthy(nestedQuotes(rest)) {
      React.null
    } else {
      React.jsx(
        React.component(\"QuoteEmbed"),
        quotePropsFromSpread(
          dict{
            ...rest,
            "embed": JsValue.toUnknown(embed),
            "viewContext": JsValue.toUnknown(viewContextFor(rest)),
            "isWithinQuote": JsValue.toUnknown(withinQuote(rest)),
            "allowNestedQuotes": JsValue.toUnknown(nestedQuotes(rest)),
          },
        ),
      )
    }
  | PostNotFound(_) =>
    React.jsx(PostPlaceholder.\"PostPlaceholder", {children: Lingui.trans(Lingui.msgTag`Deleted`)})
  | PostBlocked(_) =>
    React.jsx(PostPlaceholder.\"PostPlaceholder", {children: Lingui.trans(Lingui.msgTag`Blocked`)})
  | PostDetached(_) =>
    React.jsx(
      \"PostDetachedEmbed",
      detachedPropsFromSpread(dict{"embed": JsValue.toUnknown(embed)}),
    )
  | _ => React.null
  }
}
and \"QuoteEmbed" = (props: quoteProps) => {
  let {
    embed,
    ?linkDisabled,
    isWithinQuote: ?parentIsWithinQuote,
    allowNestedQuotes: ?parentAllowNestedQuotes,
    ?viewContext,
  } = props
  let style = quoteStyle(props)
  let onOpen = openQuoteCallback(props)
  let opts = PostUi.useModerationOpts()
  let quote = React.useMemo1(() => {
    let view = embed.view
    quoteFromFields(
      dict{
        ...quoteFields(view),
        "$type": JsValue.toUnknown("app.bsky.feed.defs#postView"),
        "record": JsValue.toUnknown(quoteValue(view)),
        "embed": JsValue.toUnknown(
          quoteEmbeds(view)->Nullable.toOption->Option.flatMap(embeds => embeds->Array.get(0)),
        ),
      },
    )
  }, [embed])
  let moderation = React.useMemo2(() =>
    switch opts {
    | Nullable.Value(opts) if JsValue.isTruthy(opts) =>
      Some(Bindings.PostModeration.moderatePost(quote, opts))
    | _ => None
    }
  , (quote, opts))
  let t = RescriptUi.useTheme()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let uri = RescriptAtproto.PostView.uri(quote)
  let itemUrip = RescriptAtproto.AtUri.make(uri)
  let author = Bindings.PostModeration.author(quote)
  let itemHref = PostUi.makeProfileLink(author, ["post", RescriptAtproto.AtUri.rkey(itemUrip)])
  let itemTitle = `Post by ${Profile.handle(author)}`
  let postNumbering = embed.view
  let editedAt = editedAtValue(embed.view)
  let quotedCid = getQuotedCid(
    quotePost(props)
    ->Option.map(RescriptAtproto.PostView.record)
    ->Option.getOr(JsValue.toUnknown(None)),
  )
  let isEditedSinceQuoted =
    JsValue.isTruthy(editedAt) &&
    JsValue.isTruthy(quotedCid) &&
    quotedCid != Some(quoteCid(embed.view))
  let showPostNumber = ThreadNumber.hasNumber(embed.view)
  let record = RescriptAtproto.PostView.record(quote)
  let richText = React.useMemo1(() =>
    switch Lex.asType(postSchema, record) {
    | Nullable.Value(record) if JsValue.isTruthy(String.trim(record.text)) =>
      Some(Bindings.RichText.make({text: record.text, facets: record.facets}))
    | _ => None
    }
  , [record])
  let onBeforePress = React.useCallback3(() => {
    UnstableProfileCache.unstableCacheProfileView(queryClient, author)
    onOpen->Nullable.toOption->Option.forEach(f => f())
  }, (queryClient, author, onOpen))
  let {
    state: hover,
    onIn: onPointerEnter,
    onOut: onPointerLeave,
  } = UseInteractionState.useInteractionState()
  let {
    state: pressed,
    onIn: onPressIn,
    onOut: onPressOut,
  } = UseInteractionState.useInteractionState()
  let contents = React.jsxsKeyed(
    ReportDialogMetadataContext.\"Provider",
    {
      children: Some(
        React.array([
          <PostMeta
            author
            moderation={Nullable.fromOption(moderation)}
            showAvatar=true
            postHref=itemHref
            postUri=uri
            timestamp={quoteIndexedAt(quote)}
            editedAt=?editedAt
            linkDisabled=true
          />,
          switch moderation {
          | Some(moderation) =>
            <Alerts
              post=quote
              modui={Profile.ui(moderation, "contentView")}
              style={Style.Array([RescriptUi.pyXs])}
            />
          | None => React.null
          },
          switch richText {
          | Some(value) if JsValue.isTruthy(Bindings.RichText.text(value)) =>
            <RichTextDisplay
              value
              style=RescriptUi.textMd
              numberOfLines=20.0
              disableLinks=true
              suffixOffset=ThreadNumber.inlineOffset
              suffix={showPostNumber ? Some(<ThreadNumber value=postNumbering />) : None}
            />
          | _ => <ThreadNumber inline=false value=postNumbering />
          },
          if JsValue.isTruthy(RescriptAtproto.PostView.embed(quote)) {
            React.jsx(
              React.component(\"Embed"),
              {
                embed: RescriptAtproto.PostView.embed(quote),
                ?moderation,
                ?viewContext,
                isWithinQuote: withinQuoteDefault(props)->Option.getOr(true),
                allowNestedQuotes: ?(
                  JsValue.isTruthy(parentIsWithinQuote) ? Some(false) : parentAllowNestedQuotes
                ),
                post: quote,
              },
            )
          } else {
            Bindings.ReactElements.FalsyChild.make(RescriptAtproto.PostView.embed(quote))
          },
          isEditedSinceQuoted
            ? <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.ptSm,
                  RescriptUi.textSm,
                  Style.Object(t.atoms.text_contrast_medium),
                ])}
              >
                {Lingui.trans(Lingui.msgTag`Post was edited after being quoted`)}
              </RescriptUi.Text>
            : Bindings.ReactElements.falseNode,
        ]),
      ),
    },
    ~key=uri,
    (),
  )
  React.jsx(
    ImageGallery.\"GalleryBleed",
    {
      children: <Bindings.NativeView.Interactive
        style={Style.Array([viewContext != Some(#ChatMessage) ? RescriptUi.mtSm : Style.False])}
        onPointerEnter=?{JsValue.isTruthy(linkDisabled) ? None : Some(onPointerEnter)}
        onPointerLeave=?{JsValue.isTruthy(linkDisabled) ? None : Some(onPointerLeave)}
      >
        <QuoteHider
          modui={moderation->Option.map(m => Profile.ui(m, "contentList"))}
          style={Style.Array([
            RescriptUi.roundedMd,
            RescriptUi.border,
            Style.Object(t.atoms.border_contrast_low),
            style,
          ])}
          activeStyle={Style.Array([RescriptUi.pMd, RescriptUi.ptSm])}
          childContainerStyle={Style.Array([RescriptUi.ptSm])}
        >
          {({active}) => <>
            {!active && !JsValue.isTruthy(linkDisabled)
              ? <SubtleHover
                  native=true hover={hover || pressed} style={Style.Array([RescriptUi.roundedMd])}
                />
              : Bindings.ReactElements.falseNode}
            {
              let contentStyle = Style.Array([
                !active ? RescriptUi.pMd : Style.False,
                !active && isEditedSinceQuoted ? RescriptUi.pbSm : Style.False,
              ])
              JsValue.isTruthy(linkDisabled)
                ? <Bindings.NativeView style=contentStyle pointerEvents=#none>
                    {contents}
                  </Bindings.NativeView>
                : <QuoteLink
                    style=contentStyle
                    hoverStyle={t.atoms->RescriptUi.borderContrastHigh}
                    href=itemHref
                    title=itemTitle
                    onBeforePress
                    onPressIn
                    onPressOut
                  >
                    {contents}
                  </QuoteLink>
            }
          </>}
        </QuoteHider>
      </Bindings.NativeView.Interactive>,
    },
  )
}

let \"Embed" = React.component(\"Embed")
let \"QuoteEmbed" = React.component(\"QuoteEmbed")
let make = \"Embed"

type viewContexts = {
  @as("ThreadHighlighted") highlighted: viewContext,
  @as("Feed") feed: viewContext,
  @as("ChatMessage") chatMessage: viewContext,
}

@module("./types") external viewContexts: viewContexts = "PostEmbedViewContext"
let \"PostEmbedViewContext" = viewContexts
