module Profile = Bindings.ProfileModeration
@get external moderationView: AtmosphereContent.content => ModerateExternalView.view = "view"

@get
external postModerationView: AtmosphereContent.postContent => ModerateExternalView.view = "view"

@get
external publisher: AtmosphereContent.articleView => Nullable.t<ModerateExternalView.view> =
  "publisher"

let publisherDecision = (view, opts) =>
  switch publisher(view) {
  | Nullable.Value(publisher) if Bindings.JsValue.isTruthy(publisher) =>
    Some(ModerateExternalView.moderateExternalView(publisher, opts))
  | _ => None
  }

let moderateAtmosphereContent = (content, opts) => {
  let main = ModerateExternalView.moderateExternalView(moderationView(content), opts)
  let publisherDecision = switch content {
  | AtmosphereContent.Article({view}) => publisherDecision(view, opts)
  | _ => None
  }
  Profile.merge([Some(main), publisherDecision])
}

let moderatePostContent = (content, opts) => {
  let main = ModerateExternalView.moderateExternalView(postModerationView(content), opts)
  let publisherDecision = switch content {
  | AtmosphereContent.PostArticle({view}) => publisherDecision(view, opts)
  | _ => None
  }
  Profile.merge([Some(main), publisherDecision])
}

let isModerationHidden = moderation =>
  Profile.filter(moderation) || (Profile.blur(moderation) && Profile.noOverride(moderation))

let isActorHidden = (actor, opts) =>
  Profile.moderate(actor, opts)->Profile.ui("profileList")->isModerationHidden
