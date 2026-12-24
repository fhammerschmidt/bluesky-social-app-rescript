module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  isLoading?: bool,
  href: string,
  title: Nullable.t<string>,
  avatar: Nullable.t<string>,
  isOwner: Nullable.t<bool>,
  purpose: Nullable.t<string>,
  creator: Nullable.t<AvatarPreviewUi.profileLink>,
  avatarType: [#user | #algo | #list | #labeler | #"starter-pack"],
  children?: React.element,
}

let \"ProfileSubpageHeader" = React.component((
  {?isLoading, href, title, avatar, isOwner, purpose, creator, avatarType, ?children}: props,
) => {
  let navigation = Bindings.ReactNavigation.useNavigation()
  let l = Lingui.useLingui().translate
  let {isMobile} = ProfileSubpageHeaderUi.useWebMediaQueries()
  let {openLightbox} = ProfileHeaderShellUi.useLightboxControls()
  let pal = ProfileSubpageHeaderUi.usePalette("default")
  let canGoBack = navigation->Bindings.ReactNavigation.canGoBack
  let aviRef = Bindings.Reanimated.useViewAnimatedRef()
  let onPressAvi = React.useCallback3(() =>
    switch avatar {
    // TODO && !(view.moderation.avatar.blur && view.moderation.avatar.noOverride)
    | Nullable.Value(avatar) if Bindings.JsValue.isTruthy(avatar) =>
      openLightbox({
        images: [
          {
            uri: avatar,
            thumbUri: avatar,
            thumbRect: Null.null,
            thumbRef: aviRef,
            // It's fine if it's actually smaller but we know it's 1:1.
            dimensions: {height: 1000., width: 1000.},
            thumbDimensions: Null.null,
            kind: #"rect-avi",
          },
        ],
        index: 0,
      })
    | _ => ()
    }
  , (openLightbox, avatar, aviRef))
  let isLoading = isLoading->Option.getOr(false)
  <>
    <LayoutHeaderUi.Outer>
      {canGoBack
        ? <LayoutHeaderUi.BackButton />
        : React.jsx(LayoutHeaderUi.MenuButton.make, dict{})}
      <LayoutHeaderUi.Content />
      {children->Option.getOr(Bindings.ReactElements.undefined)}
    </LayoutHeaderUi.Outer>
    <Bindings.NativeView
      style={Style.Object(
        dict{
          "flexDirection": Bindings.JsValue.toUnknown("row"),
          "alignItems": Bindings.JsValue.toUnknown("flex-start"),
          "gap": Bindings.JsValue.toUnknown(10),
          "paddingTop": Bindings.JsValue.toUnknown(14),
          "paddingBottom": Bindings.JsValue.toUnknown(14),
          "paddingHorizontal": Bindings.JsValue.toUnknown(isMobile ? 12 : 14),
        },
      )}
    >
      <Bindings.Reanimated.BareRefView ref=aviRef collapsable=false>
        <Bindings.NativePressable.Image
          testID={Some("headerAviButton")}
          onPress={Some(onPressAvi)}
          accessibilityRole=#image
          accessibilityLabel={Some(l(Lingui.msgTag`View the avatar`))}
          accessibilityHint=""
          style={Style.Object(dict{"width": Bindings.JsValue.toUnknown(58)})}
        >
          {switch avatarType {
          | #"starter-pack" =>
            React.jsx(
              SvgIconStarterPack.\"StarterPackMultiPathLarge",
              dict{
                "width": Bindings.JsValue.toUnknown(58),
                "gradient": Bindings.JsValue.toUnknown("sky"),
              },
            )
          | (#user | #algo | #list | #labeler) as kind =>
            <ProfileSubpageHeaderUi.UserAvatar kind size=58. avatar />
          }}
        </Bindings.NativePressable.Image>
      </Bindings.Reanimated.BareRefView>
      <Bindings.NativeView
        style={Style.Object(
          dict{
            "flex": Bindings.JsValue.toUnknown(1),
            "gap": Bindings.JsValue.toUnknown(4),
          },
        )}
      >
        {isLoading
          ? <LoadingPlaceholder
              width={Number(200.)}
              height={Number(32.)}
              style={Style.Object(dict{"marginVertical": Bindings.JsValue.toUnknown(6)})}
            />
          : <ProfileSubpageHeaderUi.TextLink
              testID="headerTitle"
              kind=#"title-xl"
              href
              style={Style.Array([
                pal.text,
                Style.Object(dict{"fontWeight": Bindings.JsValue.toUnknown("600")}),
              ])}
              text={title->Nullable.toOption->Option.getOr("")}
              onPress=ProfileSubpageHeaderUi.emitSoftReset
              numberOfLines=4.
            />}
        {switch creator {
        | Nullable.Value(creator) if !isLoading =>
          let owner = Bindings.JsValue.isTruthy(isOwner)
          let creatorLink = () =>
            <ProfileSubpageHeaderUi.TextLink
              text={Handles.sanitizeHandle(
                Bindings.JsValue.isTruthy(creator.handle) ? creator.handle : "",
                Some("@"),
                None,
              )}
              href={AvatarPreviewUi.makeProfileLink(creator)}
              style={pal.textLight}
            />
          <ProfileSubpageHeaderUi.Text
            kind=#lg style={Style.Array([pal.textLight])} numberOfLines=1.
          >
            {switch purpose {
            | Nullable.Value("app.bsky.graph.defs#curatelist") =>
              owner
                ? React.string(l(Lingui.msgTag`List by you`))
                : Lingui.transWithComponents(
                    Lingui.msg({message: "List by <0/>"}),
                    dict{"0": creatorLink()},
                  )
            | Value("app.bsky.graph.defs#modlist") =>
              owner
                ? React.string(l(Lingui.msgTag`Moderation list by you`))
                : Lingui.transWithComponents(
                    Lingui.msg({message: "Moderation list by <0/>"}),
                    dict{"0": creatorLink()},
                  )
            | Value("app.bsky.graph.defs#referencelist") =>
              owner
                ? React.string(l(Lingui.msgTag`Starter Pack by you`))
                : Lingui.transWithComponents(
                    Lingui.msg({message: "Starter Pack by <0/>"}),
                    dict{"0": creatorLink()},
                  )
            | _ => React.null
            }}
          </ProfileSubpageHeaderUi.Text>
        | _ => <LoadingPlaceholder width={Number(50.)} height={Number(8.)} />
        }}
      </Bindings.NativeView>
    </Bindings.NativeView>
  </>
})

let make = \"ProfileSubpageHeader"
