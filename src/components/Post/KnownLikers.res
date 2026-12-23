module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

type actors = {actors: Nullable.t<array<Profile.view>>}
type viewer = {knownLikers: Nullable.t<actors>}
type post = {uri: string, author: Profile.view, viewer: Nullable.t<viewer>}
type props = {post: post, feature: string, outerStyle: Style.t}
type moderatedActor = {actor: Profile.view, moderation: Profile.decision}
type name = {did: string, href: string, displayName: string}

/** Social proof for a post, restricted to visible known likers. */
let \"KnownLikers" = React.component((props: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let moderationOpts = PostUi.useModerationOpts()
  let ax = PostUi.useAnalytics()
  let knownLikersAndModeration = switch moderationOpts {
  | Nullable.Value(options) =>
    props.post.viewer
    ->Nullable.toOption
    ->Option.flatMap(viewer => viewer.knownLikers->Nullable.toOption)
    ->Option.flatMap(likers => likers.actors->Nullable.toOption)
    ->Option.getOr([])
    ->Array.map(actor => {actor, moderation: Profile.moderate(actor, options)})
    ->Array.filter(({moderation}) => !(Profile.ui(moderation, "profileList")->PostUi.filtered))
  | _ => []
  }
  if (
    knownLikersAndModeration->Array.length == 0 ||
      !(ax->PostUi.features->PostUi.enabled(props.feature))
  ) {
    React.null
  } else {
    let urip = props.post.uri->RescriptAtproto.AtUri.make
    let likesHref = PostUi.makeProfileLink(
      props.post.author,
      ["post", urip->RescriptAtproto.AtUri.rkey, "liked-by"],
    )
    let aviStackProfiles =
      knownLikersAndModeration->Array.slice(~start=0, ~end=3)->Array.map(({actor}) => actor)
    let names =
      knownLikersAndModeration
      ->Array.slice(~start=0, ~end=2)
      ->Array.map(({actor, moderation}) => {
        let displayName = switch actor->PostUi.displayName {
        | Nullable.Value(name) if Bindings.JsValue.isTruthy(name) => name
        | _ => actor->PostUi.handle
        }
        {
          did: Profile.did(actor),
          href: PostUi.makeProfileLink(actor, []),
          displayName: DisplayNames.sanitizeDisplayName(
            displayName,
            Nullable.make(PostUi.displayNameUi(moderation, #displayName)),
          ),
        }
      })
    let rowLabel =
      names->Array.length >= 2
        ? l(
            Lingui.msgTag`Liked by ${Lingui.Text(
              (names->Array.getUnsafe(0)).displayName,
            )} and ${Lingui.Text((names->Array.getUnsafe(1)).displayName)}`,
          )
        : l(Lingui.msgTag`Liked by ${Lingui.Text((names->Array.getUnsafe(0)).displayName)}`)
    let textStyle = Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])
    let nameStyle = Style.Array([
      Ui.textSm,
      Ui.fontMedium,
      Style.Object(t.atoms.text_contrast_medium),
    ])
    let nameLink = (name: name) =>
      <PostUi.ProfileHoverCard key={name.did} did={name.did} inline=true>
        <Ui.InlineLinkText
          to={name.href}
          label={l(Lingui.msgTag`Go to ${Lingui.Text(name.displayName)}'s profile`)}
          disableMismatchWarning=true
          emoji=true
          style=nameStyle
        >
          {React.string(name.displayName)}
        </Ui.InlineLinkText>
      </PostUi.ProfileHoverCard>
    <PostUi.Link
      to=likesHref
      label=rowLabel
      style={Style.Array([
        Ui.selfStart,
        Ui.maxWFull,
        Ui.flexRow,
        Ui.alignCenter,
        Ui.gapXs,
        Ui.flexShrink,
        props.outerStyle,
      ])}
      onPress={() => ax->PostUi.metric("post:likedBy:click", dict{})}
    >
      <AvatarStack
        profiles=aviStackProfiles
        size=16.0
        overlap=4.0
        borderWidth=0.5
        backgroundColor={t.atoms.bg_contrast_25->Ui.backgroundColor}
      />
      <Ui.Text testID="knownLikersStat" style={Style.Array([Ui.flexShrink, textStyle])}>
        {names->Array.length >= 2
          ? Lingui.trans(
              Lingui.msg({
                message: Lingui.macroElementTemplate`Liked by ${Lingui.Element(
                  nameLink(names->Array.getUnsafe(0)),
                )} and ${Lingui.Element(nameLink(names->Array.getUnsafe(1)))}`,
                comment: "Social proof below a post; the bolded names are people the viewer follows who liked the post",
              }),
            )
          : Lingui.trans(
              Lingui.msg({
                message: Lingui.macroElementTemplate`Liked by ${Lingui.Element(
                  nameLink(names->Array.getUnsafe(0)),
                )}`,
                comment: "Social proof below a post; the bolded name is a person the viewer follows who liked the post",
              }),
            )}
      </Ui.Text>
    </PostUi.Link>
  }
})

let make = \"KnownLikers"
