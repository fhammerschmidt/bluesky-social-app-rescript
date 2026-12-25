module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings
type reason
type repostReason
type pinReason
type props = {reason: reason, moderation?: Profile.decision, onOpenReposter?: unit => unit}
@module("#/lib/api/feed/types") external isReasonFeedSource: reason => bool = "isReasonFeedSource"
@get external sourceHref: reason => string = "href"
@get external sourceUri: reason => string = "uri"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external repostSchema: Lex.schema<repostReason> = "reasonRepost"

@module("#/lexicons") @scope(("app", "bsky", "feed", "defs"))
external pinSchema: Lex.schema<pinReason> = "reasonPin"

@get external by: repostReason => Profile.view = "by"
@get external didRaw: Profile.view => Nullable.t<string> = "did"
@get @return(nullable) external moderationValue: props => option<Profile.decision> = "moderation"
@get external onOpenReposterValue: props => option<unit => unit> = "onOpenReposter"
type account = {did: Nullable.t<string>}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

module FeedLink = {
  type props = {label: string, to: string, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

module RepostLink = {
  type props = {
    style: Style.t,
    to: string,
    label: string,
    onPress: option<unit => unit>,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

let styles = Bindings.NativeApi.StyleSheet.create(
  dict{
    "includeReason": Style.Object(
      dict{
        "flexDirection": Bindings.JsValue.toUnknown("row"),
        "alignItems": Bindings.JsValue.toUnknown("center"),
        "marginBottom": Bindings.JsValue.toUnknown(2.),
        "marginLeft": Bindings.JsValue.toUnknown(-16.),
      },
    ),
  },
)

let reasonIcon = (component, color) =>
  React.jsx(
    component,
    dict{
      "style": Bindings.JsValue.toUnknown(
        Style.Array([
          Style.Object(color),
          Style.Object(dict{"marginRight": Bindings.JsValue.toUnknown(3.)}),
        ]),
      ),
      "width": Bindings.JsValue.toUnknown(13.),
      "height": Bindings.JsValue.toUnknown(13.),
    },
  )

let reasonTextStyle = (theme: RescriptUi.theme) => Style.Array([
  Style.Object(theme.atoms.text_contrast_medium),
  RescriptUi.fontMedium,
  RescriptUi.leadingSnug,
])

let \"PostFeedReason" = React.component((props: props) => {
  let reason = props.reason
  let moderation = moderationValue(props)
  let onOpenReposter = onOpenReposterValue(props)
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let {currentAccount} = useSession()
  if isReasonFeedSource(reason) {
    <FeedLink label={translate(Lingui.msgTag`Go to feed`)} to={sourceHref(reason)}>
      <RescriptUi.Text
        style={Style.Array([
          Style.Object(theme.atoms.text_contrast_medium),
          RescriptUi.fontMedium,
          RescriptUi.leadingSnug,
          RescriptUi.leadingSnug,
        ])}
        numberOfLines=1.
      >
        {Lingui.transWithComponents(
          Lingui.msg({message: "From <0/>", context: "from-feed"}),
          dict{
            "0": <FeedInfoText
              uri={sourceUri(reason)}
              href={sourceHref(reason)}
              style={reasonTextStyle(theme)}
              numberOfLines=1.
            />,
          },
        )}
      </RescriptUi.Text>
    </FeedLink>
  } else {
    switch Lex.asType(repostSchema, reason) {
    | Nullable.Value(repost) =>
      let isOwner =
        didRaw(by(repost)) ===
          switch currentAccount {
          | Nullable.Value(account) => account.did
          | _ => Nullable.undefined
          }
      let reposter = CreateSanitizedDisplayName.createSanitizedDisplayName(
        by(repost),
        Some(false),
        switch moderation {
        | Some(moderation) => Nullable.make(PostUi.displayNameUi(moderation, #displayName))
        | None => Nullable.undefined
        },
      )
      <RepostLink
        style={styles->Dict.getUnsafe("includeReason")}
        to={PostUi.makeProfileLink(by(repost), [])}
        label={isOwner
          ? translate(Lingui.msgTag`Reposted by you`)
          : translate(Lingui.msgTag`Reposted by ${Lingui.Text(reposter)}`)}
        onPress=onOpenReposter
      >
        {reasonIcon(
          SvgIconRepost.\"Repost_Stroke2_Corner3_Rounded",
          theme.atoms.text_contrast_medium,
        )}
        <PostUi.ProfileHoverCard did={Profile.did(by(repost))}>
          <RescriptUi.Text style={reasonTextStyle(theme)} numberOfLines=1.>
            {isOwner
              ? Lingui.trans(Lingui.msgTag`Reposted by you`)
              : Lingui.trans(Lingui.msgTag`Reposted by ${Lingui.Text(reposter)}`)}
          </RescriptUi.Text>
        </PostUi.ProfileHoverCard>
      </RepostLink>
    | _ if Lex.isType(pinSchema, reason) =>
      <Bindings.NativeView style={styles->Dict.getUnsafe("includeReason")}>
        {reasonIcon(SvgIconPin.\"Pin_Stroke2_Corner0_Rounded", theme.atoms.text_contrast_medium)}
        <RescriptUi.Text style={reasonTextStyle(theme)} numberOfLines=1.>
          {Lingui.trans(Lingui.msgTag`Pinned`)}
        </RescriptUi.Text>
      </Bindings.NativeView>
    | _ => Bindings.ReactElements.undefined
    }
  }
})

let make = \"PostFeedReason"
