module Style = Bindings.NativeStyle
module FeedView = RescriptAtproto.FeedView
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

// Named card components mirror the original public API, with JSX-friendly
// aliases for ReScript callers.
type savedFeedAction = [#save | #unsave | #pin | #unpin]
type savedFeedChange = savedFeedAction => unit
type hrefProps = {feed: FeedView.t}

let createProfileFeedHref = ({feed}: hrefProps) => {
  let uri = RescriptAtproto.AtUri.make(feed->FeedView.uri)
  let creator = feed->FeedView.creator
  let handle = creator->FeedView.creatorHandle
  let handleOrDid = Bindings.JsValue.isTruthy(handle) ? handle : creator->FeedView.creatorDid
  `/profile/${handleOrDid}/feed/${uri->RescriptAtproto.AtUri.rkey}`
}

@module("#/state/queries/feed")
external precacheFeed: (Bindings.ReactQuery.client, FeedView.t) => unit =
  "precacheFeedFromGeneratorView"

@get external linkView: dict<unknown> => FeedView.t = "view"
@get external linkChildren: dict<unknown> => unknown = "children"

let \"Link" = React.component(props => {
  let view = linkView(props)
  let children = linkChildren(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["view", "children"])
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let href = React.useMemo1(() => createProfileFeedHref({feed: view}), [view])
  React.useEffect2(() => {
    precacheFeed(queryClient, view)
    None
  }, (view, queryClient))
  React.jsx(
    RescriptUi.rawLink,
    dict{
      "label": Bindings.JsValue.toUnknown(view->FeedView.displayName),
      "to": Bindings.JsValue.toUnknown(href),
      "style": Bindings.JsValue.toUnknown([RescriptUi.flexCol]),
      ...rest,
      "children": children,
    },
  )
})

type childrenProps = {children: React.element}

let \"Outer" = React.component(({children}: childrenProps) =>
  <Bindings.NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.gapSm])}>
    {children}
  </Bindings.NativeView>
)

module CardOuter = {
  let make = \"Outer"
}

let \"Header" = React.component(({children}: childrenProps) =>
  <Bindings.NativeView
    style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}
  >
    {children}
  </Bindings.NativeView>
)

module CardHeader = {
  let make = \"Header"
}

module UserAvatar = {
  type props = {@as("type") kind: [#algo], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

type avatarProps = {src: Nullable.t<string>, size?: float}

let \"Avatar" = React.component(({src, ?size}: avatarProps) =>
  <UserAvatar kind=#algo size={size->Option.getOr(40.0)} avatar=src />
)

module CardAvatar = {
  let make = \"Avatar"
}

type avatarPlaceholderProps = {size?: float}

let \"AvatarPlaceholder" = React.component(({?size}: avatarPlaceholderProps) => {
  let size = size->Option.getOr(40.0)
  let t = RescriptUi.useTheme()
  <Bindings.NativeView
    style={Style.Array([
      Style.Object(t.atoms.bg_contrast_25),
      Style.Object(
        dict{
          "width": Bindings.JsValue.toUnknown(size),
          "height": Bindings.JsValue.toUnknown(size),
          "borderRadius": Bindings.JsValue.toUnknown(8),
        },
      ),
    ])}
  />
})

type titleProps = {title: string, creator: Nullable.t<Profile.view>, uri?: string}

let \"TitleAndByline" = React.component(({title, creator, ?uri}: titleProps) => {
  let t = RescriptUi.useTheme()
  let activeLiveEvents = LiveEventContext.useActiveLiveEventFeedUris()
  let liveColor = React.useMemo1(() =>
    RescriptUi.selectThemeColor(
      t->RescriptUi.themeName,
      {
        dark: t.palette->RescriptUi.negative600,
        dim: t.palette->RescriptUi.negative600,
        light: t.palette->RescriptUi.negative500,
      },
    )
  , [t])
  <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
    {switch uri {
    | Some(uri) if Bindings.JsValue.isTruthy(uri) && activeLiveEvents->Set.has(uri) =>
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gap2xs])}
      >
        {React.jsx(
          SvgIconLive.\"Live_Stroke2_Corner0_Rounded",
          dict{
            "size": Bindings.JsValue.toUnknown("xs"),
            "fill": Bindings.JsValue.toUnknown(liveColor),
          },
        )}
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text2Xs,
            RescriptUi.fontMedium,
            RescriptUi.leadingSnug,
            Style.Object(dict{"color": Bindings.JsValue.toUnknown(liveColor)}),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Happening now"}))}
        </RescriptUi.Text>
      </Bindings.NativeView>
    | _ => React.null
    }}
    <RescriptUi.Text
      emoji=true
      style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
      numberOfLines=1.0
    >
      {React.string(title)}
    </RescriptUi.Text>
    {switch creator {
    | Nullable.Value(creator) =>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
        numberOfLines=1.0
      >
        {Lingui.trans(
          Lingui.msg({
            message: Lingui.macroTemplate`Feed by ${Lingui.Text(
              Handles.sanitizeHandle(creator->Profile.handle, Some("@"), None),
            )}`,
          }),
        )}
      </RescriptUi.Text>
    | _ => React.null
    }}
  </Bindings.NativeView>
})

module Byline = {
  let make = \"TitleAndByline"
}

type titlePlaceholderProps = {creator?: bool}

let \"TitleAndBylinePlaceholder" = React.component(({?creator}: titlePlaceholderProps) => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(
          dict{
            "width": Bindings.JsValue.toUnknown("60%"),
            "height": Bindings.JsValue.toUnknown(14),
          },
        ),
      ])}
    />
    {creator->Option.getOr(false)
      ? <Bindings.NativeView
          style={Style.Array([
            RescriptUi.roundedXs,
            Style.Object(t.atoms.bg_contrast_25),
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown("40%"),
                "height": Bindings.JsValue.toUnknown(10),
              },
            ),
          ])}
        />
      : React.null}
  </Bindings.NativeView>
})

@get external description: dict<unknown> => option<string> = "description"
@module("#/components/RichText") external rawRichText: React.component<dict<unknown>> = "RichText"

let \"Description" = React.component(props => {
  let description = description(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["description"])
  let rt = React.useMemo1(() =>
    switch description {
    | Some(description) if Bindings.JsValue.isTruthy(description) =>
      let rt = Bindings.RichText.makeText({text: description})
      rt->Bindings.RichText.detectFacetsWithoutResolution
      Some(rt)
    | _ => None
    }
  , [description])
  switch rt {
  | None => React.null
  | Some(rt) =>
    React.jsx(
      rawRichText,
      dict{
        "value": Bindings.JsValue.toUnknown(rt),
        "disableLinks": Bindings.JsValue.toUnknown(true),
        ...rest,
      },
    )
  }
})

type emptyProps = {}

let \"DescriptionPlaceholder" = React.component((_: emptyProps) => {
  let t = RescriptUi.useTheme()
  <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        RescriptUi.wFull,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(dict{"height": Bindings.JsValue.toUnknown(12)}),
      ])}
    />
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        RescriptUi.wFull,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(dict{"height": Bindings.JsValue.toUnknown(12)}),
      ])}
    />
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(
          dict{"height": Bindings.JsValue.toUnknown(12), "width": Bindings.JsValue.toUnknown(100)},
        ),
      ])}
    />
  </Bindings.NativeView>
})

type likesProps = {count: float}

let \"Likes" = React.component(({count}: likesProps) => {
  let t = RescriptUi.useTheme()
  <RescriptUi.Text
    style={Style.Array([
      RescriptUi.textSm,
      Style.Object(t.atoms.text_contrast_medium),
      RescriptUi.fontSemiBold,
    ])}
  >
    {Lingui.trans(
      Lingui.msg({
        message: `Liked by ${Lingui.pluralText(
            Bindings.JsValue.isTruthy(count) ? count : 0.0,
            {one: "# user", other: "# users"},
          )}`,
      }),
    )}
  </RescriptUi.Text>
})

module LikeCount = {
  let make = \"Likes"
}

// SaveButton accepts the original list or generator record and an open set
// of ButtonProps. Only the URI is inspected here; the native catch seam is
// deliberately restricted to the async mutation transaction.
type saveView = {uri: string}
@get external saveView: dict<unknown> => saveView = "view"
@get external pin: dict<unknown> => option<bool> = "pin"
@get external text: dict<unknown> => option<bool> = "text"
@get external onSavedFeedChange: dict<unknown> => option<savedFeedChange> = "onSavedFeedChange"

@get
external savedFeeds: ProfileListScreenUi.preferences => Nullable.t<
  array<RescriptAtproto.SavedFeed.t>,
> = "savedFeeds"

type toggleArgs = {
  savedFeedConfig: option<RescriptAtproto.SavedFeed.t>,
  saveFeeds: array<RescriptAtproto.SavedFeed.input> => promise<unknown>,
  removeFeed: RescriptAtproto.SavedFeed.t => promise<unknown>,
  uri: string,
  @as("type") kind: [#feed | #list],
  pin: option<bool>,
  onSavedFeedChange: option<savedFeedChange>,
  successMessage: unit => string,
  failureMessage: unit => string,
}

@module("./feedCardNativeActions")
external toggleFeedSave: (toggleArgs, RescriptUi.gestureEvent) => promise<unit> = "toggleFeedSave"

@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module ButtonIcon = {
  type props = {size: [#md], icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module RemovePrompt = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    onConfirm: RescriptUi.gestureEvent => unit,
    confirmButtonCta: string,
    confirmButtonColor: [#negative],
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

let \"SaveButtonInner" = React.component(props => {
  let view = saveView(props)
  let pin = pin(props)
  let text = text(props)->Option.getOr(true)
  let onSavedFeedChange = onSavedFeedChange(props)
  let buttonProps = Bindings.JsObject.omitOwnEnumerable(
    props,
    ["view", "pin", "text", "onSavedFeedChange"],
  )
  let l = Lingui.useLingui().translate
  let {data: preferences} = ProfileListScreenUi.usePreferencesQuery()
  let {
    isPending: isAddSavedFeedPending,
    mutateAsync: saveFeeds,
  } = ProfileListMenuUi.useAddSavedFeedsMutation()
  let {
    isPending: isRemovePending,
    mutateAsync: removeFeed,
  } = ProfileListMenuUi.useRemoveFeedMutation()
  let uri = view.uri
  let kind = view.uri->String.includes("app.bsky.feed.generator") ? #feed : #list
  let feeds = switch preferences {
  | Nullable.Value(preferences) => savedFeeds(preferences)
  | _ => Nullable.undefined
  }
  let savedFeedConfig = React.useMemo2(() =>
    switch feeds {
    | Nullable.Value(feeds) =>
      feeds->Array.find(feed => feed->RescriptAtproto.SavedFeed.value == uri)
    | _ => None
    }
  , (feeds, uri))
  let removePromptControl = DraftUi.usePromptControl()
  let isPending = isAddSavedFeedPending || isRemovePending
  let toggleSave = Bindings.ReactState.useCallback8(e =>
    toggleFeedSave(
      {
        savedFeedConfig,
        saveFeeds,
        removeFeed,
        uri,
        kind,
        pin,
        onSavedFeedChange,
        successMessage: () => l(Lingui.msg({message: "Feeds updated!", context: "toast"})),
        failureMessage: () => l(Lingui.msg({message: "Failed to update feeds"})),
      },
      e,
    )
  , (l, pin, saveFeeds, removeFeed, uri, savedFeedConfig, kind, onSavedFeedChange))
  let onPromptRemoveFeed = React.useCallback1(e => {
    BadgeUi.preventDefault(e)
    RescriptUi.stopPropagation(e)
    BadgeUi.openDialog(removePromptControl)
  }, [removePromptControl])
  let saved = savedFeedConfig->Option.isSome
  <>
    {React.jsx(
      RescriptUi.rawButton,
      dict{
        "disabled": Bindings.JsValue.toUnknown(isPending),
        "label": Bindings.JsValue.toUnknown(
          l(Lingui.msg({message: "Add this feed to your feeds"})),
        ),
        "size": Bindings.JsValue.toUnknown("small"),
        "variant": Bindings.JsValue.toUnknown("solid"),
        "color": Bindings.JsValue.toUnknown(saved ? "secondary" : "primary"),
        "onPress": Bindings.JsValue.toUnknown(e =>
          saved ? onPromptRemoveFeed(e) : toggleSave(e)->ignore
        ),
        ...buttonProps,
        "children": Bindings.JsValue.toUnknown(
          saved
            ? <>
                {isPending
                  ? <ButtonIcon size=#md icon=loaderIcon />
                  : !text
                  ? <ButtonIcon size=#md icon={SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"} />
                  : React.null}
                {text
                  ? <BadgeUi.ButtonText>
                      {Lingui.trans(Lingui.msg({message: "Unpin feed"}))}
                    </BadgeUi.ButtonText>
                  : React.null}
              </>
            : <>
                <ButtonIcon
                  size=#md icon={isPending ? loaderIcon : SvgIconPin.\"Pin_Stroke2_Corner0_Rounded"}
                />
                {text
                  ? <BadgeUi.ButtonText>
                      {Lingui.trans(Lingui.msg({message: "Pin feed"}))}
                    </BadgeUi.ButtonText>
                  : React.null}
              </>,
        ),
      },
    )}
    <RemovePrompt
      control=removePromptControl
      title={l(Lingui.msg({message: "Remove from your feeds?"}))}
      description={l(
        Lingui.msg({message: "Are you sure you want to remove this from your feeds?"}),
      )}
      onConfirm={e => toggleSave(e)->ignore}
      confirmButtonCta={l(Lingui.msg({message: "Remove"}))}
      confirmButtonColor=#negative
    />
  </>
})

let \"SaveButton" = React.component(props => {
  let view = saveView(props)
  let pin = pin(props)
  let onSavedFeedChange = onSavedFeedChange(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["view", "pin", "onSavedFeedChange"])
  let {hasSession} = ProfileHeaderActionsUi.useSession()
  hasSession
    ? React.jsx(
        \"SaveButtonInner",
        dict{
          "view": Bindings.JsValue.toUnknown(view),
          "pin": Bindings.JsValue.toUnknown(pin),
          "onSavedFeedChange": Bindings.JsValue.toUnknown(onSavedFeedChange),
          ...rest,
        },
      )
    : React.null
})

type props = {view: FeedView.t, onPress?: unit => unit, onSavedFeedChange?: savedFeedChange}

let \"Default" = React.component((props: props) => {
  let view = props.view
  let onSavedFeedChange = props.onSavedFeedChange
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["view", "onSavedFeedChange"])
  React.jsx(
    \"Link",
    dict{
      "view": Bindings.JsValue.toUnknown(view),
      ...rest,
      "children": Bindings.JsValue.toUnknown(
        <CardOuter>
          <CardHeader>
            <CardAvatar src={view->FeedView.avatar} />
            <Byline
              title={view->FeedView.displayName}
              creator={Nullable.make(Profile.feedCreatorProfile(view))}
              uri={view->FeedView.uri}
            />
            {React.jsx(
              \"SaveButton",
              dict{
                "view": Bindings.JsValue.toUnknown(view),
                "pin": Bindings.JsValue.toUnknown(true),
                "onSavedFeedChange": Bindings.JsValue.toUnknown(onSavedFeedChange),
              },
            )}
          </CardHeader>
          {React.jsx(
            \"Description",
            dict{"description": Bindings.JsValue.toUnknown(view->FeedView.description)},
          )}
          <LikeCount
            count={switch view->FeedView.likeCount {
            | Nullable.Value(count) if Bindings.JsValue.isTruthy(count) => count
            | _ => 0.0
            }}
          />
        </CardOuter>,
      ),
    },
  )
})

let make = \"Default"
