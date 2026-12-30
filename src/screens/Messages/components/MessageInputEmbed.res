module Composer = ComposerEmbedUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Lex = LexiconBindings
module Profile = ProfileModeration
module AtUri = RescriptAtproto.AtUri
module PostView = RescriptAtproto.PostView

@tag("type")
type messageEmbedState =
  | @as("post") Post({uri: string, fromShareMenu?: bool, shareSource?: Composer.shareSource})
  | @as("invite") Invite({code: string})

@module("react")
external useEmbedState: option<messageEmbedState> => (
  option<messageEmbedState>,
  option<messageEmbedState> => unit,
) = "useState"

type embedControl = {embed: option<messageEmbedState>, setEmbed: option<string> => unit}

let useMessageEmbed = () => {
  let route = Composer.useRoute()
  let navigation = Composer.useNavigation()
  let embedFromParams = route.params.embed
  let embedFromParamsState = switch embedFromParams {
  | Some(uri) if JsValue.isTruthy(uri) =>
    Some(Post({uri, fromShareMenu: true, shareSource: ?route.params.embedSource}))
  | _ => None
  }
  let (embed, setEmbed) = useEmbedState(embedFromParamsState)
  switch (embedFromParamsState, embed) {
  | (Some(_), Some(Post(_))) | (None, _) => ()
  | (Some(_), _) => setEmbed(embedFromParamsState)
  }
  {
    embed,
    setEmbed: React.useCallback2(embedUrl => {
      switch embedUrl {
      | url if !JsValue.isTruthy(url) =>
        navigation->Composer.setParams({embed: Some(""), embedSource: None})
        setEmbed(None)
      | Some(_) if JsValue.isTruthy(embedFromParams) => ()
      | Some(url) if UrlHelpers.isBskyChatInviteUrl(url) =>
        switch UrlHelpers.getChatInviteCodeFromUrl(url) {
        | Some(code) if code != "" => setEmbed(Some(Invite({code: code})))
        | _ => ()
        }
      | Some(url) if UrlHelpers.isBskyPostUrl(url) =>
        let parts =
          UrlHelpers.convertBskyAppUrlIfNeeded(url)
          ->String.split("/")
          ->Array.filter(JsValue.isTruthy)
        let user = parts->Array.getUnsafe(1)
        let rkey = parts->Array.getUnsafe(3)
        let uri =
          UrlHelpers.makeRecordUri(user, "app.bsky.feed.post", rkey)->AtUri.uriStringToString
        setEmbed(Some(Post({uri: uri})))
      | _ => ()
      }
    }, (embedFromParams, navigation)),
  }
}

let useExtractEmbedFromFacets = (message, setEmbed) => {
  let rt = SdkRichText.makeText({text: message})
  rt->SdkRichText.detectFacetsWithoutResolution
  let uriFromFacet = ref(None)
  for facet of rt->SdkRichText.facets->Option.getOr([]) {
    for feature of facet.features {
      switch Lex.asType(Lex.link, feature) {
      | Nullable.Value(link) =>
        let uri = link.uri->RescriptAtproto.Identifiers.uriToString
        if UrlHelpers.isBskyPostUrl(uri) || UrlHelpers.isBskyChatInviteUrl(uri) {
          uriFromFacet := Some(uri)
          break
        }
      | _ => ()
      }
    }
  }
  let uriFromFacet = uriFromFacet.contents
  React.useEffect2(() => {
    if JsValue.isTruthy(uriFromFacet) {
      setEmbed(uriFromFacet)
    }
    None
  }, (uriFromFacet, setEmbed))
}

type simpleProps = {children: React.element, onRemove?: unit => unit}

let removeIcon = (t: Ui.theme) =>
  React.jsx(
    SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded",
    dict{
      "size": JsValue.toUnknown("xs"),
      "style": JsValue.toUnknown(t.atoms.text_contrast_high),
    },
  )

let \"SimpleContainer" = (props: simpleProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  <View
    style={Style.Array([
      Ui.flex1,
      Composer.numericStyle("minHeight", 80.0),
      Ui.justifyCenter,
      Ui.alignCenter,
      Style.Object(t.atoms->Composer.borderContrastHigh),
      Ui.roundedMd,
      Ui.border,
      Composer.mtSm,
      Composer.mxSm,
    ])}
  >
    {props.children}
    {switch props.onRemove {
    | Some(onRemove) =>
      <Composer.Button
        label={l(Lingui.msg({message: "Remove embed"}))}
        onPress=onRemove
        style={Composer.removeButtonStyle()}
        hitSlop=Ui.hitSlop20
      >
        {removeIcon(t)}
      </Composer.Button>
    | None => React.null
    }}
  </View>
}

let \"SimpleContainer" = React.component(\"SimpleContainer")

let borderStyle = (t: Ui.theme) => Style.Array([
  Ui.flex1,
  Style.Object(t.atoms->Composer.borderContrastHigh),
  Ui.roundedMd,
  Ui.border,
  Composer.pSm,
  Composer.mtSm,
  Composer.mxSm,
])

type postProps = {uri: string, onRemove: unit => unit}
type richRecord = {rt: option<SdkRichText.t>, record: option<Composer.record>}

let \"MessageInputPostEmbed" = (props: postProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let query = PostQueries.usePostQuery(Some(props.uri))
  let post = ReactQuery.fullDataOption(query)
  let moderationOpts = Composer.useModerationOpts()
  let moderation = React.useMemo2(() =>
    switch (moderationOpts, post) {
    | (Some(options), Some(post)) => Some(PostModeration.moderatePost(post, options))
    | _ => None
    }
  , (moderationOpts, post))
  let {rt, record} = React.useMemo1(() =>
    switch post {
    | Some(post) =>
      switch Lex.asType(Composer.postSchema, PostView.record(post)) {
      | Nullable.Value(record) => {
          rt: Some(SdkRichText.make({text: record.text, facets: record.facets})),
          record: Some(record),
        }
      | _ => {rt: None, record: None}
      }
    | None => {rt: None, record: None}
    }
  , [post])
  switch ReactQuery.fullStatusObserved(query) {
  | #pending =>
    React.jsx(
      \"SimpleContainer",
      {onRemove: props.onRemove, children: React.jsx(Composer.Loader.make, dict{})},
    )
  | #error =>
    React.jsx(
      \"SimpleContainer",
      {
        onRemove: props.onRemove,
        children: <Ui.Text
          style={Style.Array([
            Ui.textCenter,
            Style.Object(t.atoms.text_contrast_medium),
            Composer.italic,
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Could not fetch post"}))}
        </Ui.Text>,
      },
    )
  | #success =>
    let found = query->ReactQuery.fullDataOption->Option.getUnsafe
    let itemUrip = AtUri.make(PostView.uri(found))
    let itemHref = Composer.makePostLink(PostModeration.author(found), #post, itemUrip->AtUri.rkey)
    switch (post, moderation, rt, record) {
    | (Some(post), Some(moderation), Some(rt), Some(_)) =>
      <View style={borderStyle(t)}>
        <View style={Style.Array([Ui.flex1, Ui.flexRow, Ui.gapSm])}>
          <PostMeta
            author={PostModeration.author(post)}
            moderation={Nullable.make(moderation)}
            timestamp={PostView.indexedAt(post)}
            postHref=itemHref
            postUri={PostView.uri(post)}
            showAvatar=true
            linkDisabled=true
          />
          <Composer.Button
            label={l(Lingui.msg({message: "Remove embed"}))}
            onPress=props.onRemove
            style={Style.Array([Ui.px2xs, Composer.transformStyle("translateY", -2.0)])}
            hitSlop=Ui.hitSlop20
          >
            {removeIcon(t)}
          </Composer.Button>
        </View>
        <Composer.ContentHider modui={moderation->Profile.ui("contentView")}>
          <Composer.PostAlerts
            post=post modui={moderation->Profile.ui("contentView")} style=Composer.pyXs
          />
          {if rt->SdkRichText.text != "" {
            <Composer.RichTextView
              enableTags=true
              testID="postText"
              value=rt
              style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_high)])}
              authorHandle={PostModeration.author(post)->Profile.handle}
              numberOfLines=3.0
            />
          } else {
            React.null
          }}
          <Composer.MediaEmbed embed={Lex.postEmbedOption(post)} style=Composer.mtSm />
        </Composer.ContentHider>
      </View>
    | _ => React.null
    }
  }
}

let \"MessageInputPostEmbed" = React.component(\"MessageInputPostEmbed")

let \"MessageInputInviteEmbedBody" = (_props: dict<unknown>) =>
  switch ChatInvite.useChatInvite().status {
  | #loading =>
    React.jsx(
      ChatInvite.\"Loading",
      {ChatInviteLoading.style: Composer.numericStyle("minHeight", 64.0)},
    )
  | #available => React.jsx(ChatInvite.\"Card", {ChatInviteCard.size: #small})
  | _ =>
    React.jsx(
      ChatInvite.\"Unavailable",
      {ChatInviteUnavailable.style: Composer.numericStyle("minHeight", 64.0)},
    )
  }

let \"MessageInputInviteEmbedBody" = React.component(\"MessageInputInviteEmbedBody")
type inviteProps = {code: string, onRemove: unit => unit}

let \"MessageInputInviteEmbed" = (props: inviteProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  React.jsx(
    ChatInvite.\"Root",
    {
      ChatInviteRoot.code: props.code,
      hasFixedHeight: false,
      children: <View style={borderStyle(t)}>
        {React.jsx(\"MessageInputInviteEmbedBody", dict{})}
        <Composer.Button
          label={l(Lingui.msg({message: "Remove embed"}))}
          onPress=props.onRemove
          style={Composer.removeButtonStyle()}
          hitSlop=Ui.hitSlop20
        >
          {removeIcon(t)}
        </Composer.Button>
      </View>,
    },
  )
}

let \"MessageInputInviteEmbed" = React.component(\"MessageInputInviteEmbed")

type props = {embed: option<messageEmbedState>, setEmbed: option<string> => unit}

let \"MessageInputEmbed" = (props: props) => {
  let setEmbed = props.setEmbed
  let onRemove = React.useCallback1(() => {
    NativeApi.LayoutAnimation.configureNext(NativeApi.LayoutAnimation.easeInEaseOut)
    setEmbed(None)
  }, [setEmbed])
  switch props.embed {
  | Some(Post({uri})) => React.jsx(\"MessageInputPostEmbed", {uri, onRemove})
  | Some(Invite({code})) => React.jsx(\"MessageInputInviteEmbed", {code, onRemove})
  | None => React.null
  }
}

let \"MessageInputEmbed" = React.component(\"MessageInputEmbed")

let make = \"MessageInputEmbed"
