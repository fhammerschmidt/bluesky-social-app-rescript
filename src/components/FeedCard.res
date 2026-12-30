module Style = NativeStyle
module FeedView = RescriptAtproto.FeedView
module Profile = ProfileModeration

// Named card components mirror the original public API, with JSX-friendly
// aliases for ReScript callers.
type savedFeedAction = [#save | #unsave | #pin | #unpin]
type savedFeedChange = savedFeedAction => unit
type hrefProps = {feed: FeedView.t}

let createProfileFeedHref = ({feed}: hrefProps) => {
  let uri = RescriptAtproto.AtUri.make(feed->FeedView.uri)
  let creator = feed->FeedView.creator
  let handle = creator->FeedView.creatorHandle
  let handleOrDid = JsValue.isTruthy(handle) ? handle : creator->FeedView.creatorDid
  `/profile/${handleOrDid}/feed/${uri->RescriptAtproto.AtUri.rkey}`
}

@get external linkView: dict<unknown> => FeedView.t = "view"
@get external linkChildren: dict<unknown> => unknown = "children"

let \"Link" = React.component(props => {
  let view = linkView(props)
  let children = linkChildren(props)
  let rest = JsObject.omitOwnEnumerable(props, ["view", "children"])
  let queryClient = ReactQuery.useQueryClient()
  let href = React.useMemo1(() => createProfileFeedHref({feed: view}), [view])
  React.useEffect2(() => {
    FeedSourceInfo.precacheFeedFromGeneratorView(queryClient, view)
    None
  }, (view, queryClient))
  React.jsx(
    RescriptUi.rawLink,
    dict{
      "label": JsValue.toUnknown(view->FeedView.displayName),
      "to": JsValue.toUnknown(href),
      "style": JsValue.toUnknown([RescriptUi.flexCol]),
      ...rest,
      "children": children,
    },
  )
})

type childrenProps = {children: React.element}

let \"Outer" = React.component(({children}: childrenProps) =>
  <NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.gapSm])}>{children}</NativeView>
)

module CardOuter = {
  let make = \"Outer"
}

let \"Header" = React.component(({children}: childrenProps) =>
  <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}>
    {children}
  </NativeView>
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
  <NativeView
    style={Style.Array([
      Style.Object(t.atoms.bg_contrast_25),
      Style.Object(
        dict{
          "width": JsValue.toUnknown(size),
          "height": JsValue.toUnknown(size),
          "borderRadius": JsValue.toUnknown(8),
        },
      ),
    ])}
  />
})

type titleProps = {title: string, creator?: Profile.view, uri?: string}

@get external creatorValue: titleProps => Nullable.t<Profile.view> = "creator"

let \"TitleAndByline" = React.component((props: titleProps) => {
  let {title, ?uri} = props
  let creator = creatorValue(props)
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
  <NativeView style={Style.Array([RescriptUi.flex1])}>
    {switch uri {
    | Some(uri) if JsValue.isTruthy(uri) && activeLiveEvents->Set.has(uri) =>
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gap2xs])}
      >
        {React.jsx(
          SvgIconLive.\"Live_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("xs"),
            "fill": JsValue.toUnknown(liveColor),
          },
        )}
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.text2Xs,
            RescriptUi.fontMedium,
            RescriptUi.leadingSnug,
            Style.Object(dict{"color": JsValue.toUnknown(liveColor)}),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Happening now"}))}
        </RescriptUi.Text>
      </NativeView>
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
  </NativeView>
})

module Byline = {
  let make = \"TitleAndByline"
}

type titlePlaceholderProps = {creator?: bool}

let \"TitleAndBylinePlaceholder" = React.component(({?creator}: titlePlaceholderProps) => {
  let t = RescriptUi.useTheme()
  <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
    <NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(
          dict{
            "width": JsValue.toUnknown("60%"),
            "height": JsValue.toUnknown(14),
          },
        ),
      ])}
    />
    {creator->Option.getOr(false)
      ? <NativeView
          style={Style.Array([
            RescriptUi.roundedXs,
            Style.Object(t.atoms.bg_contrast_25),
            Style.Object(
              dict{
                "width": JsValue.toUnknown("40%"),
                "height": JsValue.toUnknown(10),
              },
            ),
          ])}
        />
      : React.null}
  </NativeView>
})

@get external description: dict<unknown> => option<string> = "description"
@module("#/components/RichText") external rawRichText: React.component<dict<unknown>> = "RichText"

let \"Description" = React.component(props => {
  let description = description(props)
  let rest = JsObject.omitOwnEnumerable(props, ["description"])
  let rt = React.useMemo1(() =>
    switch description {
    | Some(description) if JsValue.isTruthy(description) =>
      let rt = SdkRichText.makeText({text: description})
      rt->SdkRichText.detectFacetsWithoutResolution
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
        "value": JsValue.toUnknown(rt),
        "disableLinks": JsValue.toUnknown(true),
        ...rest,
      },
    )
  }
})

type emptyProps = {}

let \"DescriptionPlaceholder" = React.component((_: emptyProps) => {
  let t = RescriptUi.useTheme()
  <NativeView style={Style.Array([RescriptUi.gapXs])}>
    <NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        RescriptUi.wFull,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(dict{"height": JsValue.toUnknown(12)}),
      ])}
    />
    <NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        RescriptUi.wFull,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(dict{"height": JsValue.toUnknown(12)}),
      ])}
    />
    <NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(dict{"height": JsValue.toUnknown(12), "width": JsValue.toUnknown(100)}),
      ])}
    />
  </NativeView>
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

type toggleLog = {message: string, pin: option<bool>}

// Preserve the raw native error argument supplied by the existing logger API.
@module("#/logger") @scope("logger")
external logToggleError: (JsPromise.reason, toggleLog) => unit = "error"

let toggleFeedSave = (
  {
    savedFeedConfig,
    saveFeeds,
    removeFeed,
    uri,
    kind,
    pin,
    onSavedFeedChange,
    successMessage,
    failureMessage,
  }: toggleArgs,
  event,
) =>
  NativeControl.createSelectedAwaitGuard(() => {
    event->RescriptUi.preventDefault
    event->RescriptUi.stopPropagation
    let pinned = pin->Option.getOr(false)
    Some({
      start: () =>
        switch savedFeedConfig {
        | Some(config) => removeFeed(config)
        | None => saveFeeds([{kind, value: uri, pinned}])
        },
      onSuccess: () => {
        let action = switch (savedFeedConfig, pinned) {
        | (Some(_), true) => #unpin
        | (Some(_), false) => #unsave
        | (None, true) => #pin
        | (None, false) => #save
        }
        onSavedFeedChange->Option.forEach(callback => callback(action))
        ProfileListMenuUi.showToast(successMessage())
      },
      onFailure: reason => {
        logToggleError(reason, {message: "FeedCard: failed to update feeds", pin})
        ProfileListMenuUi.showErrorToast(failureMessage(), {kind: #error})
      },
    })
  })()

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
  let buttonProps = JsObject.omitOwnEnumerable(props, ["view", "pin", "text", "onSavedFeedChange"])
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
  let toggleSave = ReactState.useCallback8(e =>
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
        "disabled": JsValue.toUnknown(isPending),
        "label": JsValue.toUnknown(l(Lingui.msg({message: "Add this feed to your feeds"}))),
        "size": JsValue.toUnknown("small"),
        "variant": JsValue.toUnknown("solid"),
        "color": JsValue.toUnknown(saved ? "secondary" : "primary"),
        "onPress": JsValue.toUnknown(e => saved ? onPromptRemoveFeed(e) : toggleSave(e)->ignore),
        ...buttonProps,
        "children": JsValue.toUnknown(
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
  let rest = JsObject.omitOwnEnumerable(props, ["view", "pin", "onSavedFeedChange"])
  let {hasSession} = ProfileHeaderActionsUi.useSession()
  hasSession
    ? React.jsx(
        \"SaveButtonInner",
        dict{
          "view": JsValue.toUnknown(view),
          "pin": JsValue.toUnknown(pin),
          "onSavedFeedChange": JsValue.toUnknown(onSavedFeedChange),
          ...rest,
        },
      )
    : React.null
})

type props = {view: FeedView.t, onPress?: unit => unit, onSavedFeedChange?: savedFeedChange}

let \"Default" = React.component((props: props) => {
  let view = props.view
  let onSavedFeedChange = props.onSavedFeedChange
  let rest = JsObject.omitOwnEnumerable(props, ["view", "onSavedFeedChange"])
  React.jsx(
    \"Link",
    dict{
      "view": JsValue.toUnknown(view),
      ...rest,
      "children": JsValue.toUnknown(
        <CardOuter>
          <CardHeader>
            <CardAvatar src={view->FeedView.avatar} />
            <Byline
              title={view->FeedView.displayName}
              creator={Profile.feedCreatorProfile(view)}
              uri={view->FeedView.uri}
            />
            {React.jsx(
              \"SaveButton",
              dict{
                "view": JsValue.toUnknown(view),
                "pin": JsValue.toUnknown(true),
                "onSavedFeedChange": JsValue.toUnknown(onSavedFeedChange),
              },
            )}
          </CardHeader>
          {React.jsx(
            \"Description",
            dict{"description": JsValue.toUnknown(view->FeedView.description)},
          )}
          <LikeCount
            count={switch view->FeedView.likeCount {
            | Nullable.Value(count) if JsValue.isTruthy(count) => count
            | _ => 0.0
            }}
          />
        </CardOuter>,
      ),
    },
  )
})

let make = \"Default"
