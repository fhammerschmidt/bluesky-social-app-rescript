module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

@get external embedValue: dict<unknown> => Post.embed = "embed"
@get external cardValue: dict<unknown> => React.component<dict<unknown>> = "Card"
@get @return(nullable) external moderation: dict<unknown> => option<Profile.decision> = "moderation"
@get external styleValue: dict<unknown> => Style.t = "style"
@get external styleOption: dict<unknown> => option<Style.t> = "style"
@get external onOpen: dict<unknown> => option<unit => unit> = "onOpen"
@get external post: dict<unknown> => option<RescriptAtproto.PostView.t> = "post"

@get @return(nullable)
external postForRecord: dict<unknown> => option<RescriptAtproto.PostView.t> = "post"

@get external externalLink: Post.externalView => PostEmbedUi.link = "external"

@get
external moderationExternal: Post.externalView => Bindings.PostModeration.externalView = "external"

@get external standardSiteView: Post.externalView => StandardSiteEmbedView.t = "external"
@get external atmosphereFlag: PostUi.features => string = "AtmosphereScreenEnable"

module ContentHider = {
  type props = {modui: option<Profile.ui>, activeStyle: Style.t, children: React.element}

  @module("#/components/moderation/ContentHider")
  external make: React.component<props> = "ContentHider"
}

@module("#/components/Post/Embed/ImageEmbed")
external rawImage: React.component<dict<unknown>> = "ImageEmbed"

@module("#/components/Post/Embed/VideoEmbed/VideoEmbed")
external rawVideo: React.component<dict<unknown>> = "VideoEmbed"

@module("#/components/atmosphere/AtmospherePostEmbed")
external rawAtmosphere: React.component<dict<unknown>> = "AtmospherePostEmbed"

@module("#/components/Post/Embed/AtCard/AtCard")
external rawAtCard: React.component<dict<unknown>> = "AtCard"

@module("#/components/Post/Embed/StandardSiteEmbed/StandardSiteEmbed")
external rawStandardCard: React.component<dict<unknown>> = "StandardSiteEmbed"

let mediaModeration = rest => moderation(rest)->Option.map(m => Profile.ui(m, "contentMedia"))

// This is a genuine open JSX spread, not a reconstruction of props. The
// native-rest helper retains enumerable symbols/getters and excludes only
// the destructured fields in the original component.
let externalCard = React.component(props => {
  let embed = embedValue(props)
  let card = cardValue(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["embed", "Card"])
  let postDecision = moderation(rest)
  let opts = PostUi.useModerationOpts()
  switch embed {
  | Post.Link({view}) =>
    let external_ = moderationExternal(view)
    let moduis = [postDecision->Option.map(m => Profile.ui(m, "contentMedia"))]
    switch opts {
    | Nullable.Value(opts)
      if JsValue.isTruthy(opts) &&
      Bindings.PostModeration.externalLabels(external_)->Option.mapOr(false, labels =>
        labels->Array.length > 0
      ) =>
      let decision = Bindings.PostModeration.moderateExternal(external_, opts)
      moduis->Array.push(Some(Profile.ui(decision, "contentView")))->ignore
      moduis->Array.push(Some(Profile.ui(decision, "contentMedia")))->ignore
    | _ => ()
    }
    let modui = Profile.mergeUi(moduis)
    let link = externalLink(view)
    let authorDid = AtCardCreator.getEmbedCreator(
      postForRecord(rest)
      ->Option.map(RescriptAtproto.PostView.record)
      ->Option.getOr(JsValue.toUnknown(None)),
      link.uri,
    )
    <ContentHider modui={Some(modui)} activeStyle={Style.Array([RescriptUi.mtSm])}>
      {React.jsx(
        card,
        dict{
          "view": JsValue.toUnknown(external_),
          "authorDid": JsValue.toUnknown(authorDid),
          "onEmbedInteractionCallback": JsValue.toUnknown(onOpen(rest)),
          "style": JsValue.toUnknown(Style.Array([RescriptUi.mtSm, styleValue(rest)])),
        },
      )}
    </ContentHider>
  | _ => React.null
  }
})

type props = {
  embed: Post.embed,
  moderation?: Profile.decision,
  onOpen?: unit => unit,
  style?: Style.t,
  viewContext?: [#ThreadHighlighted | #Feed | #ChatMessage],
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: RescriptAtproto.PostView.t,
  feedDescriptor?: string,
}

let \"MediaEmbed" = React.component((props: props) => {
  let embed = props.embed
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["embed"])
  let ax = PostUi.useAnalytics()
  switch embed {
  | Post.Images(_) | Gallery(_) =>
    <ContentHider modui={mediaModeration(rest)} activeStyle={Style.Array([RescriptUi.mtSm])}>
      {React.jsx(rawImage, dict{"embed": JsValue.toUnknown(embed), ...rest})}
    </ContentHider>
  | Link({view}) =>
    let features = PostUi.features(ax)
    let content = PostUi.enabled(features, atmosphereFlag(features))
      ? AtmospherePostEmbed.getAtmospherePostEmbedContent(view)
      : None
    switch content {
    | Some(content) =>
      React.jsx(
        rawAtmosphere,
        dict{
          ...rest,
          "content": JsValue.toUnknown(content),
          "external": JsValue.toUnknown(moderationExternal(view)),
        },
      )
    | None =>
      let link = externalLink(view)
      let atProvider = AtCardProviders.getAtCardProvider(link.uri)
      if (
        JsValue.isTruthy(atProvider) ||
        JsValue.isTruthy(StandardSiteEmbedUtils.isStandardSiteEmbed(standardSiteView(view)))
      ) {
        React.jsx(
          externalCard,
          dict{
            "embed": JsValue.toUnknown(embed),
            "Card": JsValue.toUnknown(JsValue.isTruthy(atProvider) ? rawAtCard : rawStandardCard),
            ...rest,
          },
        )
      } else {
        switch UrlHelpers.getChatInviteCodeFromUrl(link.uri) {
        | Some(code) if JsValue.isTruthy(code) =>
          <ContentHider modui={mediaModeration(rest)} activeStyle={Style.Array([RescriptUi.mtSm])}>
            {React.jsx(
              ChatInviteEmbed.\"ChatInviteEmbed",
              {code, link, onOpen: ?onOpen(rest), style: ?styleOption(rest)},
            )}
          </ContentHider>
        | _ =>
          <ContentHider modui={mediaModeration(rest)} activeStyle={Style.Array([RescriptUi.mtSm])}>
            <PostExternalEmbed
              link
              onOpen=?{onOpen(rest)}
              post=?{post(rest)}
              style={Style.Array([RescriptUi.mtSm, styleValue(rest)])}
            />
          </ContentHider>
        }
      }
    }
  | Video({view}) =>
    <ContentHider modui={mediaModeration(rest)} activeStyle={Style.Array([RescriptUi.mtSm])}>
      {React.jsx(
        rawVideo,
        dict{"embed": JsValue.toUnknown(view), "post": JsValue.toUnknown(post(rest))},
      )}
    </ContentHider>
  | _ => React.null
  }
})

let make = \"MediaEmbed"
