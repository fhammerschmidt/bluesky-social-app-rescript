module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module View = Bindings.NativeView

type props = {
  author: Profile.view,
  moderation: Nullable.t<Profile.decision>,
  postHref: string,
  postUri: string,
  timestamp: string,
  editedAt?: string,
  topic?: string,
  linkDisabled?: bool,
  showAvatar?: bool,
  avatarSize?: float,
  onOpenAuthor?: unit => unit,
  style: Style.t,
}

type queryClient
@module("@tanstack/react-query") external useQueryClient: unit => queryClient = "useQueryClient"

@module("#/state/queries/profile")
external unstableCacheProfileView: (queryClient, Profile.view) => unit = "unstableCacheProfileView"

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => Profile.view = "useProfileShadow"

@module("#/lib/strings/time") external niceDate: (Lingui.i18n, string) => string = "niceDate"
@module("#/lib/strings/constants") external nonBreakingSpace: string = "NON_BREAKING_SPACE"
@module("#/analytics") @scope("Features") external topicsEnable: string = "TopicsEnable"
type actorStatus = {isActive: bool}

@module("#/features/liveNow")
external useActorStatus: Profile.view => actorStatus = "useActorStatus"

module ProfileBadges = {
  type props = {profile: Profile.view, size: [#sm], style: Style.t}
  @module("#/components/ProfileBadges") external make: React.component<props> = "ProfileBadges"
}

module PreviewableUserAvatar = {
  type props = {
    size: float,
    profile: Profile.view,
    moderation: option<Profile.ui>,
    @as("type") kind: [#labeler | #user],
    live: bool,
    hideLiveBadge: bool,
    disableNavigation: option<bool>,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module MetaText = {
  type props = {style: Style.t, children: React.element, numberOfLines?: float, accessible?: bool}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

type metaLinkProps = {
  style: Style.t,
  children: React.element,
  numberOfLines?: float,
  to: string,
  label: string,
  title?: string,
  disableMismatchWarning: bool,
  disableUnderline?: bool,
  onPress: option<unit => unit>,
}

@module("#/components/Typography") external plainText: React.component<metaLinkProps> = "Text"

@module("#/components/Link")
external webOnlyLink: React.component<metaLinkProps> = "WebOnlyInlineLinkText"

let moderationUi = (decision, kind) =>
  decision->Nullable.toOption->Option.map(decision => Profile.ui(decision, kind))

let isBlurred = (decision, kind) =>
  moderationUi(decision, kind)->Option.map(PostUi.blurred)->Option.getOr(false)

let \"PostMeta" = React.component((opts: props) => {
  let t = Ui.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let topic = switch opts.topic {
  | Some(topic)
    if JsValue.isTruthy(topic) &&
    ax->PostUi.features->PostUi.enabled(topicsEnable) &&
    !isBlurred(opts.moderation, "contentList") &&
    !isBlurred(opts.moderation, "contentView") =>
    Some(topic)
  | _ => None
  }
  let author = useProfileShadow(opts.author)
  let displayName = switch author->PostUi.displayName {
  | Nullable.Value(name) if JsValue.isTruthy(name) => name
  | _ => author->PostUi.handle
  }
  let handle = author->PostUi.handle
  let profileLink = PostUi.makeProfileLink(author, [])
  let queryClient = useQueryClient()
  let onOpenAuthor = opts.onOpenAuthor
  let onBeforePressAuthor = React.useCallback3(() => {
    unstableCacheProfileView(queryClient, author)
    onOpenAuthor->Option.forEach(f => f())
    ()
  }, (queryClient, author, onOpenAuthor))
  let onBeforePressPost = React.useCallback2(() => {
    unstableCacheProfileView(queryClient, author)
    ()
  }, (queryClient, author))
  let timestampLabel = niceDate(i18n, opts.timestamp)
  let {isActive: live} = useActorStatus(author)
  let linkDisabled = opts.linkDisabled->Option.getOr(false)
  let maybeLinkText = linkDisabled ? plainText : webOnlyLink
  let bylineStyle = Style.Array([Ui.flexRow, Ui.alignEnd, Ui.flexShrink])
  let nameStyle = Style.Array([
    Ui.textMd,
    Ui.fontSemiBold,
    Style.Object(t.atoms.text),
    Ui.leadingTight,
    Ui.flexShrink0,
    Style.Object(dict{"maxWidth": JsValue.toUnknown("70%")}),
    Ui.web(
      Style.Object(
        dict{"direction": JsValue.toUnknown("ltr"), "unicodeBidi": JsValue.toUnknown("isolate")},
      ),
    ),
  ])
  let authorPress = linkDisabled ? None : Some(onBeforePressAuthor)
  let byline =
    <View style=bylineStyle>
      <PostUi.ProfileHoverCard did={Profile.did(author)}>
        <View style=bylineStyle>
          {React.jsx(
            maybeLinkText,
            {
              numberOfLines: 1.0,
              to: profileLink,
              label: l(Lingui.msg({message: "View profile"})),
              disableMismatchWarning: true,
              onPress: authorPress,
              style: nameStyle,
              children: React.string(
                Bidi.forceLTR(
                  DisplayNames.sanitizeDisplayName(
                    displayName,
                    opts.moderation
                    ->Nullable.toOption
                    ->Option.map(decision => PostUi.displayNameUi(decision, #displayName))
                    ->Nullable.fromOption,
                  ),
                ),
              ),
            },
          )}
          <ProfileBadges profile=author size=#sm style={Style.Array([Ui.pl2xs, Ui.selfCenter])} />
          {React.jsx(
            maybeLinkText,
            {
              numberOfLines: 1.0,
              to: profileLink,
              label: l(Lingui.msg({message: "View profile"})),
              disableMismatchWarning: true,
              disableUnderline: true,
              onPress: authorPress,
              style: Style.Array([
                Ui.textMd,
                Style.Object(t.atoms.text_contrast_medium),
                Ui.leadingTight,
                Style.Object(dict{"flexShrink": JsValue.toUnknown(10.0)}),
              ]),
              children: React.string(
                nonBreakingSpace ++ Handles.sanitizeHandle(handle, Some("@"), None),
              ),
            },
          )}
        </View>
      </PostUi.ProfileHoverCard>
      <TimeElapsed timestamp={opts.timestamp}>
        {({timeElapsed}: TimeElapsed.elapsed) =>
          React.jsx(
            maybeLinkText,
            {
              to: opts.postHref,
              label: timestampLabel,
              title: timestampLabel,
              disableMismatchWarning: true,
              disableUnderline: true,
              onPress: linkDisabled ? None : Some(onBeforePressPost),
              style: Style.Array([
                Ui.plXs,
                Ui.textMd,
                Ui.leadingTight,
                Style.Object(t.atoms.text_contrast_medium),
                Ui.web(Style.Object(dict{"whiteSpace": JsValue.toUnknown("nowrap")})),
              ]),
              children: <>
                <MetaText
                  style={Style.Array([
                    Ui.textMd,
                    Ui.leadingTight,
                    Style.Object(t.atoms.text_contrast_medium),
                  ])}
                  accessible=false
                >
                  {React.string("·")}
                  {React.string(" ")}
                </MetaText>
                {React.string(timeElapsed)}
              </>,
            },
          )}
      </TimeElapsed>
      {opts.editedAt->Option.map(JsValue.isTruthy)->Option.getOr(false)
        ? React.jsx(
            Edited.\"EditedIcon",
            {post: {author, uri: opts.postUri}, linkDisabled: ?opts.linkDisabled},
          )
        : React.null}
    </View>
  <View
    style={Style.Array([
      Ui.flex1,
      Ui.flexRow,
      Ui.alignCenter,
      Ui.pbXs,
      Ui.gapXs,
      Ui.z20,
      opts.style,
    ])}
  >
    {opts.showAvatar->Option.getOr(false)
      ? <View style={Style.Array([topic->Option.isSome ? Ui.selfStart : Ui.selfCenter, Ui.mr2xs])}>
          <PreviewableUserAvatar
            size={switch opts.avatarSize {
            | Some(size) if JsValue.isTruthy(size) => size
            | _ => 16.0
            }}
            profile=author
            moderation={moderationUi(opts.moderation, "avatar")}
            kind={PostUi.avatarKind(author)}
            live
            hideLiveBadge=true
            disableNavigation={opts.linkDisabled}
          />
        </View>
      : React.null}
    {switch topic {
    | Some(value) =>
      <View style={Style.Array([Ui.flexShrink, Ui.gap2xs])}>
        {byline}
        <PostTopic value />
      </View>
    | None => byline
    }}
  </View>
})

let \"PostMeta" = React.memo(\"PostMeta")
let make = \"PostMeta"
