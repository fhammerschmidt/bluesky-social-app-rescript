module Types = ActivityRowTypes
module Style = NativeStyle

module Avatar = {
  type props = {
    @as("type") kind: [#user],
    size: float,
    profile: ProfileModeration.view,
    moderation: option<ProfileModeration.ui>,
    onBeforePress: unit => unit,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

@get external articleProvider: AtmosphereContent.articleView => option<string> = "providerId"
@get external galleryProvider: AtmosphereContent.galleryView => option<string> = "providerId"

let getActivityApp = (collection, content) =>
  switch (collection, content) {
  | (#"site.standard.document", AtmosphereContent.Article({view})) =>
    AtmosphereProviders.getAtmosphereProvider(articleProvider(view))
  | (#"social.grain.gallery", Gallery({view})) =>
    AtmosphereProviders.getAtmosphereProvider(galleryProvider(view))
  | _ => None
  }

let stackOverlap = AtmosphereActivityConstants.headerAvatarSize / 3.0
let stackRing = 1.0

let avatarModeration = (actor, moderationOpts) =>
  moderationOpts->Option.map(opts =>
    ProfileModeration.ui(ProfileModeration.moderate(actor, opts), "avatar")
  )

module ActorAvatarStack = {
  @react.component
  let make = (~actors) => {
    let theme = RescriptUi.useTheme()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let logProfilePress = AtmosphereMetricsContext.useLogProfilePress(#activityHeader)
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
      {actors
      ->Array.mapWithIndex((actor, index) =>
        <NativeView
          key={ProfileModeration.did(actor)}
          style={Style.Array([
            RescriptUi.roundedFull,
            Style.Object(theme.atoms.bg_contrast_25),
            Style.Object(
              dict{
                "marginLeft": JsValue.toUnknown(index === 0 ? 0.0 : -stackOverlap),
                "borderWidth": JsValue.toUnknown(stackRing),
                "borderColor": JsValue.toUnknown(RescriptUi.backgroundColor(theme.atoms.bg)),
                "zIndex": JsValue.toUnknown(Array.length(actors) - index),
              },
            ),
          ])}
        >
          <Avatar
            kind=#user
            size={AtmosphereActivityConstants.headerAvatarSize - stackRing * 2.0}
            profile=actor
            moderation={avatarModeration(actor, moderationOpts)}
            onBeforePress={() => logProfilePress(ProfileModeration.did(actor))}
          />
        </NativeView>
      )
      ->React.array}
    </NativeView>
  }
}

module ActorName = {
  @react.component
  let make = (~actor) => {
    let theme = RescriptUi.useTheme()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let logProfilePress = AtmosphereMetricsContext.useLogProfilePress(#activityHeader)
    let name = switch ProfileModeration.displayName(actor) {
    | Some(name) if JsValue.isTruthy(name) => name
    | _ => Handles.sanitizeHandle(ProfileModeration.handle(actor), None, None)
    }
    let name = DisplayNames.sanitizeDisplayName(
      name,
      moderationOpts
      ->Option.map(opts =>
        ProfileModeration.ui(ProfileModeration.moderate(actor, opts), "displayName")
      )
      ->Nullable.fromOption,
    )
    <PostUi.ProfileHoverCard did={ProfileModeration.did(actor)} inline=true>
      <ActivitySentence.InlineLinkText
        to={PostUi.makeProfileLink(actor, [])}
        label=name
        onPress={() => logProfilePress(ProfileModeration.did(actor))}
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.fontMedium,
          Style.Object(theme.atoms.text),
        ])}
      >
        {React.string(name)}
      </ActivitySentence.InlineLinkText>
    </PostUi.ProfileHoverCard>
  }
}

@inline(never)
let elapsedWithApp = (app, timeElapsed, appName) =>
  Lingui.transWithComponents(
    Lingui.msg({
      message: Lingui.macroElementTemplate`${Lingui.Element(
        React.string(timeElapsed),
      )} on <0>${Lingui.Element(React.string(appName))}</0>`,
      comment: "When and on which app the activity happened, e.g. \"6h ago on pckt\". {timeElapsed} is already translated. The app name includes its icon. You can reorder the time and app name, e.g. \"<0>{appName}</0>で{timeElapsed}\".",
    }),
    dict{"0": <AppName app>{React.null}</AppName>},
  )

@react.component
let make = (~row, ~position) => {
  let theme = RescriptUi.useTheme()
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let logProfilePress = AtmosphereMetricsContext.useLogProfilePress(#activityHeader)
  switch row {
  | Types.Warning(_) => React.null
  | Card({actor, actors, collection, content, indexedAt}) =>
    let secondActor = actors->Array.get(1)
    let app = getActivityApp(collection, content)
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignStart, RescriptUi.gapSm])}>
      {if Array.length(actors) > 1 {
        <ActorAvatarStack actors />
      } else {
        <Avatar
          kind=#user
          size=AtmosphereActivityConstants.headerAvatarSize
          profile=actor
          moderation={avatarModeration(actor, moderationOpts)}
          onBeforePress={() => logProfilePress(ProfileModeration.did(actor))}
        />
      }}
      <NativeView style=RescriptUi.flex1>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          <ActivitySentence
            row
            position
            actor={<ActorName actor />}
            secondActor=?{secondActor->Option.map(actor => <ActorName actor />)}
          />
        </RescriptUi.Text>
        <TimeElapsed timestamp=indexedAt timeToString=UseTimeAgo.formatTimeAgo>
          {({timeElapsed}) =>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {switch app {
              | Some(app) => elapsedWithApp(app, timeElapsed, app.name)
              | None => React.string(timeElapsed)
              }}
            </RescriptUi.Text>}
        </TimeElapsed>
      </NativeView>
    </NativeView>
  }
}
