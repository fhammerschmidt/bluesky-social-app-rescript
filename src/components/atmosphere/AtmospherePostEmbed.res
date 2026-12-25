module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings

type externalEmbed = Post.externalView
@get external dataValue: externalEmbed => unknown = "data"
@get external externalLinkValue: externalEmbed => PublicationUtils.externalLink = "external"

let usable = (schema, data) =>
  Lex.isType(schema, data) ? Lex.asMatch(schema, data) : Nullable.undefined

let getAtmospherePostEmbedContent = (input: externalEmbed) => {
  let data = dataValue(input)
  let external_ = externalLinkValue(input)
  switch usable(AtmosphereContent.articleSchema, data) {
  | Nullable.Value(view) =>
    Some(AtmosphereContent.PostArticle({view: PublicationUtils.withPostLinkThumb(view, external_)}))
  | _ =>
    switch usable(AtmosphereContent.publicationSchema, data) {
    | Nullable.Value(view) => Some(AtmosphereContent.PostPublication({view: view}))
    | _ =>
      switch usable(AtmosphereContent.gallerySchema, data) {
      | Nullable.Value(view)
        if Bindings.JsValue.isTruthy(AtmosphereContent.getGalleryImage(view)) &&
        Bindings.JsValue.isTruthy(
          AtmosphereContent.getAssociatedProfile(view.associatedProfiles),
        ) =>
        Some(AtmosphereContent.PostGallery({view: view}))
      | _ => None
      }
    }
  }
}

module ContentHider = {
  type props = {modui: Profile.ui, activeStyle: Style.t, children: React.element}

  @module("#/components/moderation/ContentHider")
  external make: React.component<props> = "ContentHider"
}

module EventStopper = {
  type props = {onKeyDown: bool, style: Style.t, children: React.element}
  @module("#/view/com/util/EventStopper") external make: React.component<props> = "EventStopper"
}

module Document = {
  type props = {view: AtmosphereContent.articleView, onPressCallback: option<unit => unit>}

  @module("#/components/atmosphere/standardSite/Document")
  external make: React.component<props> = "Document"
}

module PublicationCard = {
  type props = {view: AtmosphereContent.publicationView, onPressCallback: option<unit => unit>}

  @module("#/components/atmosphere/standardSite/PublicationCard")
  external make: React.component<props> = "PublicationCard"
}

module PhotoCard = {
  type props = {view: AtmosphereContent.galleryView, onPressCallback: option<unit => unit>}
  @module("#/components/atmosphere/PhotoCard") external make: React.component<props> = "PhotoCard"
}

type props = {
  content: AtmosphereContent.postContent,
  @as("external") external_: Bindings.PostModeration.externalView,
  moderation?: Profile.decision,
  onOpen?: unit => unit,
  style?: Style.t,
}

@get external styleValue: props => Style.t = "style"
@get @return(nullable) external moderationValue: props => option<Profile.decision> = "moderation"

let \"AtmospherePostEmbed" = React.component((props: props) => {
  let {content, external_, ?onOpen} = props
  let moderation = moderationValue(props)
  let opts = PostUi.useModerationOpts()
  let decision = switch opts {
  | Nullable.Value(opts) if Bindings.JsValue.isTruthy(opts) =>
    let contentDecision = AtmosphereModeration.moderatePostContent(content, opts)
    let externalDecision = switch Bindings.PostModeration.externalLabels(external_) {
    | Some(labels) if labels->Array.length > 0 =>
      Some(Bindings.PostModeration.moderateExternal(external_, opts))
    | _ => None
    }
    Some(Profile.merge([Some(contentDecision), externalDecision]))
  | _ => None
  }
  let modui = Profile.mergeUi([
    moderation->Option.map(m => Profile.ui(m, "contentMedia")),
    decision->Option.map(d => Profile.ui(d, "contentList")),
    decision->Option.map(d => Profile.ui(d, "contentMedia")),
  ])
  <ContentHider modui activeStyle={Style.Array([RescriptUi.mtSm])}>
    {/* Keep card presses from opening the containing post. */}
    <EventStopper
      onKeyDown=false
      style={Style.Array([
        RescriptUi.mtSm,
        RescriptUi.web(Style.Object(dict{"cursor": Bindings.JsValue.toUnknown("default")})),
        styleValue(props),
      ])}
    >
      {switch content {
      | AtmosphereContent.PostArticle({view}) => <Document view onPressCallback=onOpen />
      | PostPublication({view}) => <PublicationCard view onPressCallback=onOpen />
      | PostGallery({view}) => <PhotoCard view onPressCallback=onOpen />
      }}
    </EventStopper>
  </ContentHider>
})

let make = \"AtmospherePostEmbed"
