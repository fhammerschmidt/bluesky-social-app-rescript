module Style = Bindings.NativeStyle
module Graph = RescriptAtproto.Graph
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui

// Share the actual FeedCard component functions and named exports.
let \"Avatar" = FeedCard.\"Avatar"
let \"AvatarPlaceholder" = FeedCard.\"AvatarPlaceholder"
let \"Description" = FeedCard.\"Description"
let \"Header" = FeedCard.\"Header"
let \"Outer" = FeedCard.\"Outer"
let \"SaveButton" = FeedCard.\"SaveButton"
let \"TitleAndBylinePlaceholder" = FeedCard.\"TitleAndBylinePlaceholder"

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
    FeedSourceInfo.precacheList(queryClient, view)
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
  creator?: Profile.view,
  purpose?: string,
  modUi?: Profile.ui,
}

@get external bylineCreator: titleProps => Nullable.t<Profile.view> = "creator"
@get external bylineModeration: titleProps => Nullable.t<Profile.ui> = "modUi"

let \"TitleAndByline" = React.component((props: titleProps) => {
  let {title, ?purpose} = props
  let creator = bylineCreator(props)
  let modUi = bylineModeration(props)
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

type props = {view: Graph.listView, showPinButton?: bool, style?: Style.t}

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
        <FeedCard.CardOuter>
          <FeedCard.CardHeader>
            <FeedCard.CardAvatar src={view->Graph.listAvatar} />
            <Byline
              title={view->Graph.listName}
              creator={Profile.listCreatorProfile(view)}
              purpose={view->Graph.listPurpose}
              modUi=?{switch moderation {
              | Nullable.Value(decision) => Some(decision->Profile.ui("contentView"))
              | _ => None
              }}
            />
            {showPinButton->Option.getOr(false) && view->Graph.listPurpose == curateList
              ? React.jsx(
                  FeedCard.\"SaveButton",
                  dict{
                    "view": Bindings.JsValue.toUnknown(view),
                    "pin": Bindings.JsValue.toUnknown(true),
                  },
                )
              : React.null}
          </FeedCard.CardHeader>
          {React.jsx(
            FeedCard.\"Description",
            dict{"description": Bindings.JsValue.toUnknown(view->Graph.listDescription)},
          )}
        </FeedCard.CardOuter>,
      ),
    },
  )
})

let make = \"Default"
