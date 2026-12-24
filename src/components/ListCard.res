module Style = Bindings.NativeStyle
module Graph = RescriptAtproto.Graph
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

// The list card deliberately shares the original FeedCard building blocks.
type avatarProps = {src: Nullable.t<string>, size?: float}
type avatarPlaceholderProps = {size?: float}
type descriptionProps = {description: Nullable.t<string>}
type childrenProps = {children: React.element}
type saveButtonProps = {view: Graph.listView, pin?: bool}
type titlePlaceholderProps = {creator?: bool}

module Feed = {
  module Avatar = {
    @module("#/components/FeedCard") external make: React.component<avatarProps> = "Avatar"
  }

  module AvatarPlaceholder = {
    @module("#/components/FeedCard")
    external make: React.component<avatarPlaceholderProps> = "AvatarPlaceholder"
  }

  module Description = {
    @module("#/components/FeedCard")
    external make: React.component<descriptionProps> = "Description"
  }

  module Header = {
    @module("#/components/FeedCard") external make: React.component<childrenProps> = "Header"
  }

  module Outer = {
    @module("#/components/FeedCard") external make: React.component<childrenProps> = "Outer"
  }

  module SaveButton = {
    @module("#/components/FeedCard") external make: React.component<saveButtonProps> = "SaveButton"
  }

  module TitleAndBylinePlaceholder = {
    @module("#/components/FeedCard")
    external make: React.component<titlePlaceholderProps> = "TitleAndBylinePlaceholder"
  }
}

let \"Avatar" = Feed.Avatar.make
let \"AvatarPlaceholder" = Feed.AvatarPlaceholder.make
let \"Description" = Feed.Description.make
let \"Header" = Feed.Header.make
let \"Outer" = Feed.Outer.make
let \"SaveButton" = Feed.SaveButton.make
let \"TitleAndBylinePlaceholder" = Feed.TitleAndBylinePlaceholder.make

let curateList = "app.bsky.graph.defs#curatelist"
let modList = "app.bsky.graph.defs#modlist"

type hrefProps = {list: Graph.listView}

let createProfileListHref = ({list}: hrefProps) => {
  let uri = RescriptAtproto.AtUri.make(list->Graph.listUri)
  let creator = list->Graph.listCreator
  let handle = creator->Graph.creatorHandle
  let handleOrDid = Bindings.JsValue.isTruthy(handle) ? handle : creator->Graph.creatorDid
  `/profile/${handleOrDid}/lists/${uri->RescriptAtproto.AtUri.rkey}`
}

@module("#/state/queries/feed")
external precacheList: (Bindings.ReactQuery.client, Graph.listView) => unit = "precacheList"

// Link accepts the original open LinkProps (including children as a render
// callback and enumerable symbol props); retain native object-rest semantics.
@get external linkView: dict<unknown> => Graph.listView = "view"
@get external linkChildren: dict<unknown> => unknown = "children"

let \"Link" = React.component(props => {
  let view = linkView(props)
  let children = linkChildren(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["view", "children"])
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let href = React.useMemo1(() => createProfileListHref({list: view}), [view])
  React.useEffect2(() => {
    precacheList(queryClient, view)
    None
  }, (view, queryClient))
  React.jsx(
    RescriptUi.rawLink,
    dict{
      "label": Bindings.JsValue.toUnknown(view->Graph.listName),
      "to": Bindings.JsValue.toUnknown(href),
      ...rest,
      "children": children,
    },
  )
})

module HiderOuter = {
  type props = {
    modui: Nullable.t<Profile.ui>,
    isContentVisibleInitialState: Nullable.t<bool>,
    allowOverride: Nullable.t<bool>,
    children: React.element,
  }

  @module("#/components/moderation/Hider") external make: React.component<props> = "Outer"
}

type titleProps = {
  title: string,
  creator: Nullable.t<Profile.view>,
  purpose?: string,
  modUi: Nullable.t<Profile.ui>,
}

let \"TitleAndByline" = React.component(({title, creator, ?purpose, modUi}: titleProps) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {currentAccount} = StarterPackCardUi.useSession()
  let isSelf = switch creator {
  | Nullable.Value(creator) =>
    Nullable.make(
      switch currentAccount {
      | Value(account) => account.did == creator->Profile.did
      | _ => false
      },
    )
  | Null => Nullable.null
  | Undefined => Nullable.undefined
  }
  <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
    <HiderOuter modui=modUi isContentVisibleInitialState=isSelf allowOverride=isSelf>
      <LiveViewerUi.Hider.Mask>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.fontSemiBold,
            RescriptUi.leadingSnug,
            RescriptUi.italic,
          ])}
          numberOfLines=1.0
        >
          {Lingui.trans(Lingui.msg({message: "Hidden list"}))}
        </RescriptUi.Text>
      </LiveViewerUi.Hider.Mask>
      <LiveViewerUi.Hider.Content>
        <RescriptUi.Text
          emoji=true
          style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
          numberOfLines=1.0
        >
          {React.string(title)}
        </RescriptUi.Text>
      </LiveViewerUi.Hider.Content>
    </HiderOuter>
    {switch creator {
    | Value(creator) =>
      <RescriptUi.Text
        emoji=true
        style={Style.Array([RescriptUi.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
        numberOfLines=1.0
      >
        {React.string(
          purpose->Option.getOr(curateList) == modList
            ? l(
                Lingui.msg({
                  message: Lingui.macroTemplate`Moderation list by ${Lingui.Text(
                    Handles.sanitizeHandle(creator->Profile.handle, Some("@"), None),
                  )}`,
                }),
              )
            : l(
                Lingui.msg({
                  message: Lingui.macroTemplate`List by ${Lingui.Text(
                    Handles.sanitizeHandle(creator->Profile.handle, Some("@"), None),
                  )}`,
                }),
              ),
        )}
      </RescriptUi.Text>
    | _ => React.null
    }}
  </Bindings.NativeView>
})

module Byline = {
  let make = \"TitleAndByline"
}

type props = {view: Graph.listView, showPinButton?: bool}

let \"Default" = React.component((props: props) => {
  let view = props.view
  let showPinButton = props.showPinButton
  let moderationOpts = PostUi.useModerationOpts()
  let moderation = switch moderationOpts {
  | Nullable.Value(options) => Nullable.make(Profile.moderateUserList(view, options))
  | _ => Nullable.undefined
  }
  React.jsx(
    \"Link",
    dict{
      ...Bindings.JsObject.omitOwnEnumerable(props, []),
      "children": Bindings.JsValue.toUnknown(
        <Feed.Outer>
          <Feed.Header>
            <Feed.Avatar src={view->Graph.listAvatar} />
            <Byline
              title={view->Graph.listName}
              creator={Nullable.make(Profile.listCreatorProfile(view))}
              purpose={view->Graph.listPurpose}
              modUi={switch moderation {
              | Nullable.Value(decision) => Nullable.make(decision->Profile.ui("contentView"))
              | _ => Nullable.undefined
              }}
            />
            {showPinButton->Option.getOr(false) && view->Graph.listPurpose == curateList
              ? <Feed.SaveButton view pin=true />
              : React.null}
          </Feed.Header>
          <Feed.Description description={view->Graph.listDescription} />
        </Feed.Outer>,
      ),
    },
  )
})

let make = \"Default"
