module Style = NativeStyle
module Post = RescriptAtproto.PostView
module Video = RescriptAtproto.VideoView

module HiderOuter = {
  let make = Hider.\"Outer"
}

module HiderMask = {
  let make = Hider.\"Mask"
}

module HiderContent = {
  let make = Hider.\"Content"
}

module Button = {
  type props = {
    label: string,
    size?: [#small],
    variant?: [#solid],
    color?: [#secondary_inverted],
    style?: Style.t,
    accessibilityHint?: string,
    testID?: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module RenderButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module AuthorLink = {
  type route = {screen: [#Profile], params: {name: string}}
  type props = {label: string, to: route, style: Style.t, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

type replyParams = {
  replyTo: {
    uri: string,
    cid: string,
    text: string,
    author: ProfileModeration.view,
    embed: unknown,
    langs: Nullable.t<array<string>>,
  },
  logContext: [#PostReply],
}

type composer = {openComposer: replyParams => unknown}

@module("#/lib/hooks/useOpenComposer")
external useOpenComposer: unit => composer = "useOpenComposer"

let whiteBorder = Style.Object(dict{"borderColor": JsValue.toUnknown("white")})

module Placeholder = {
  @react.component
  let make = (~embed: Video.t, ~style=?, ~blur=false) => {
    let {bottom} = NativeSafeArea.useInsets()
    switch Video.thumbnail(embed) {
    | Some(src) if src !== "" =>
      let contentFit = if (
        blur ||
        VideoFeedPlayback.isTallAspectRatio(Video.aspectRatioOrAbsent(embed)->Nullable.fromOption)
      ) {
        #cover
      } else {
        #contain
      }
      <ExpoImage.Thumbnail
        accessibilityIgnoresInvertColors=true
        source={{uri: Nullable.make(src)}}
        style={Style.Array([
          RescriptUi.absolute,
          blur
            ? RescriptUi.inset0
            : Style.Object(
                dict{
                  "top": JsValue.toUnknown(0),
                  "left": JsValue.toUnknown(0),
                  "right": JsValue.toUnknown(0),
                  "bottom": JsValue.toUnknown(
                    bottom + VideoFeedScrubber.\"VIDEO_PLAYER_BOTTOM_INSET",
                  ),
                },
              ),
          style->Option.getOr(Style.Undefined),
        ])}
        contentFit
        blurRadius={blur ? 100. : 0.}
      />
    | _ => React.null
    }
  }
}

module ModerationOverlay = {
  @react.component
  let make = (~embed, ~onPressShow) => {
    let {translate} = Lingui.useLingui()
    let hider = Hider.useHider()
    let {bottom} = NativeSafeArea.useInsets()
    let onShow = React.useCallback2(() => {
      hider.setIsContentVisible(true)
      onPressShow()
    }, (hider, onPressShow))
    <NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, RescriptUi.z20])}>
      <Placeholder blur=true embed />
      <NativeView
        style={Style.Array([
          RescriptUi.absolute,
          RescriptUi.inset0,
          RescriptUi.z20,
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          Style.Object(dict{"backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.8)")}),
        ])}
      >
        <NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapSm])}>
          {React.jsx(
            SvgIconEyeSlash.\"EyeSlash_Stroke2_Corner0_Rounded",
            dict{"width": JsValue.toUnknown(36), "fill": JsValue.toUnknown("white")},
          )}
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textCenter, RescriptUi.leadingSnug, RescriptUi.pbXs])}
          >
            {Lingui.trans(Lingui.msgTag`Hidden by your moderation settings.`)}
          </RescriptUi.Text>
          <Button
            label={translate(Lingui.msgTag`Show anyway`)}
            size=#small
            variant=#solid
            color=#secondary_inverted
            onPress=onShow
          >
            <ButtonText>{Lingui.trans(Lingui.msgTag`Show anyway`)}</ButtonText>
          </Button>
        </NativeView>
        <NativeView
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.inset0,
            RescriptUi.pxXl,
            RescriptUi.pt4xl,
            Style.Object(
              dict{"top": JsValue.toUnknown("auto"), "paddingBottom": JsValue.toUnknown(bottom)},
            ),
          ])}
        >
          <ExpoLinearGradient.Simple
            colors={["rgba(0,0,0,0)", "rgba(0,0,0,0.4)"]}
            style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
          />
          <Divider style=whiteBorder />
          <NativeView>
            <RenderButton
              label={translate(Lingui.msgTag`View details`)}
              onPress={() => hider.showInfoDialog()}
              style={Style.Array([
                RescriptUi.wFull,
                Style.Object(dict{"height": JsValue.toUnknown(60)}),
              ])}
            >
              {({pressed}: RescriptUi.interaction) =>
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textSm,
                    RescriptUi.fontSemiBold,
                    RescriptUi.textCenter,
                    Style.Object(dict{"opacity": JsValue.toUnknown(pressed ? 0.5 : 1.)}),
                  ])}
                >
                  {Lingui.trans(Lingui.msgTag`View details`)}
                </RescriptUi.Text>}
            </RenderButton>
          </NativeView>
        </NativeView>
      </NativeView>
    </NativeView>
  }
}

module ExpandableRichText = {
  @react.component
  let make = (~value, ~authorHandle=?) => {
    let screenHeight = NativeSafeArea.useFrame().height
    let (expanded, setExpanded) = React.useState(() => false)
    let (hasBeenExpanded, setHasBeenExpanded) = ReactState.useBoolState(false)
    let (constrained, setConstrained) = ReactState.useBoolState(false)
    let (contentHeight, setContentHeight) = ReactState.useFloatState(0.)
    let {translate} = Lingui.useLingui()
    let {screenReaderEnabled} = RescriptUi.useA11y()
    if expanded && !hasBeenExpanded {
      setHasBeenExpanded(true)
    }
    <NativeControls.ScrollView
      scrollEnabled=expanded
      onContentSizeChange={(_width, height) => {
        if hasBeenExpanded {
          NativeApi.LayoutAnimation.configureNextSpring({
            duration: 500.,
            update: {kind: #spring, springDamping: 0.6},
          })
        }
        setContentHeight(height)
      }}
      style={Style.Object(
        dict{"height": JsValue.toUnknown(Math.min(contentHeight, screenHeight * 0.5))},
      )}
      contentContainerStyle={Style.Array([
        RescriptUi.pySm,
        RescriptUi.gapXs,
        expanded ? Style.Array([RescriptUi.alignStart]) : RescriptUi.flexRow,
      ])}
    >
      <RichText
        value={SdkRichText.valueOfRichText(value)}
        style={Style.Array([RescriptUi.textSm, RescriptUi.flex1, RescriptUi.leadingRelaxed])}
        ?authorHandle
        enableTags=true
        numberOfLines=?{if expanded || screenReaderEnabled {
          None
        } else {
          Some(2.)
        }}
        onTextLayout={event => {
          if !constrained && event.nativeEvent["lines"]->Array.length > 1 {
            setConstrained(true)
          }
        }}
      />
      {if constrained && !screenReaderEnabled {
        <NativePressable.LabeledAction
          accessibilityHint={translate(Lingui.msgTag`Expands or collapses post text`)}
          accessibilityLabel={expanded
            ? translate(Lingui.msgTag`Read less`)
            : translate(Lingui.msgTag`Read more`)}
          hitSlop=RescriptUi.hitSlop20
          onPress={() => setExpanded(previous => !previous)}
          style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        />
      } else {
        ReactElements.falseNode
      }}
    </NativeControls.ScrollView>
  }
}

let following = profile =>
  switch ProfileModeration.viewer(profile) {
  | Nullable.Value(viewer) => JsValue.isTruthy(ProfileModeration.following(viewer))
  | _ => false
  }

type threadParams = {name: string, rkey: string}

type overlayProps = {
  player?: ExpoVideo.player,
  post: Post.t,
  embed: Video.t,
  active: bool,
  scrollGesture: GestureHandler.nativeGesture,
  moderation: ProfileModeration.decision,
}

@react.componentWithProps
let make = ({?player, post, embed, active, scrollGesture, moderation}: overlayProps) => {
  let {translate} = Lingui.useLingui()
  let theme = RescriptUi.useTheme()
  let {openComposer} = useOpenComposer()
  let {currentAccount} = SessionContexts.useSession()
  let navigation = ReactNavigation.useNavigation()
  let seekingAnimationSV = Reanimated.useSharedValue(0.)
  let author = PostModeration.author(post)
  let profile = ProfileShadow.useProfileShadow(author)
  let (queueFollow, queueUnfollow) = ProfileMutations.useProfileFollowMutationQueue(
    profile,
    #ImmersiveVideo,
    None,
    None,
  )
  let rkey = RescriptAtproto.AtUri.rkey(RescriptAtproto.AtUri.make(Post.uri(post)))
  let record =
    LexiconBindings.asType(PostPresentationUi.postSchema, Post.record(post))->Nullable.toOption
  let text = record->Option.mapOr("", record => record.text)
  let richText = SdkRichText.make({text, facets: record->Option.flatMap(record => record.facets)})
  let handle = Handles.sanitizeHandle(ProfileModeration.handle(author), Some("@"), None)
  let displayName = switch ProfileModeration.displayName(author) {
  | Some(name) if name !== "" => name
  | _ => ProfileModeration.handle(author)
  }
  let animatedStyle = Reanimated.useAnimatedStyle(@directive("'worklet'") () => Style.Object(
    dict{"opacity": JsValue.toUnknown(1. - seekingAnimationSV->Reanimated.get)},
  ))
  let onPressShow = React.useCallback1(() => {
    player->Option.forEach(player => {
      VideoFeedPlayback.markUserStartedPlayback(player)
      ExpoVideo.play(player)
    })
  }, [player])
  let mergedModui = React.useMemo1(
    () => VideoModeration.mergeUi(moderation, "contentView"),
    [moderation],
  )
  let onPressReply = React.useCallback3(() => {
    openComposer({
      replyTo: {
        uri: Post.uri(post),
        cid: Post.cid(post),
        text,
        author,
        embed: Post.embed(post),
        langs: record->Option.mapOr(Nullable.undefined, record => record.langs),
      },
      logContext: #PostReply,
    })->ignore
  }, (openComposer, post, record))
  <HiderOuter modui={Nullable.make(mergedModui)}>
    <HiderMask>
      <ModerationOverlay embed onPressShow />
    </HiderMask>
    <HiderContent>
      <NativeView style={Style.Array([RescriptUi.absolute, RescriptUi.inset0, RescriptUi.z20])}>
        <NativeView style={Style.Array([RescriptUi.flex1])}>
          {switch player {
          | Some(player) => <VideoFeedPlayback.TapArea player post />
          | None => ReactElements.undefined
          }}
        </NativeView>
        <ExpoLinearGradient
          colors={["rgba(0,0,0,0)", "rgba(0,0,0,0.7)", "rgba(0,0,0,0.95)", "rgba(0,0,0,0.95)"]}
          style={Style.Array([RescriptUi.wFull, RescriptUi.ptMd])}
        >
          <Reanimated.View style={Style.Array([RescriptUi.pxMd, animatedStyle])}>
            <NativeView
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.gapMd,
              ])}
            >
              <AuthorLink
                label={translate(
                  Lingui.msgTag`View ${Lingui.Text(
                    DisplayNames.sanitizeDisplayName(displayName, Nullable.undefined),
                  )}'s profile`,
                )}
                to={{screen: #Profile, params: {name: ProfileModeration.did(author)}}}
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.flexRow,
                  RescriptUi.gapMd,
                  RescriptUi.alignCenter,
                ])}
              >
                <UserAvatar
                  kind=#user
                  avatar=?{ReactElements.optionalNullProp(ProfileModeration.avatar(author))}
                  size=32.
                />
                <NativeView style={Style.Array([RescriptUi.flex1])}>
                  <RescriptUi.Text
                    style={Style.Array([RescriptUi.textMd, RescriptUi.fontBold])}
                    emoji=true
                    numberOfLines=1.
                  >
                    {React.string(
                      DisplayNames.sanitizeDisplayName(displayName, Nullable.undefined),
                    )}
                  </RescriptUi.Text>
                  <RescriptUi.Text
                    style={Style.Array([
                      RescriptUi.textSm,
                      Style.Object(theme.atoms.text_contrast_high),
                    ])}
                    numberOfLines=1.
                  >
                    {React.string(handle)}
                  </RescriptUi.Text>
                </NativeView>
              </AuthorLink>
              {if (
                Some(ProfileModeration.did(author)) !==
                  currentAccount->Option.map(account => account.did) && !following(author)
              ) {
                let isFollowing = following(profile)
                <Button
                  label={isFollowing
                    ? translate(Lingui.msgTag`Following ${Lingui.Text(handle)}`)
                    : translate(Lingui.msgTag`Follow ${Lingui.Text(handle)}`)}
                  accessibilityHint={isFollowing
                    ? translate(Lingui.msgTag`Unfollows the user`)
                    : ""}
                  size=#small
                  variant=#solid
                  color=#secondary_inverted
                  style={Style.Array([RescriptUi.mbXs])}
                  onPress={() =>
                    if isFollowing {
                      queueUnfollow()->ignore
                    } else {
                      queueFollow()->ignore
                    }}
                >
                  {if isFollowing {
                    <ButtonIcon icon={SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"} />
                  } else {
                    ReactElements.falseNode
                  }}
                  <ButtonText>
                    {if isFollowing {
                      Lingui.trans(Lingui.msgTag`Following`)
                    } else {
                      Lingui.trans(Lingui.msgTag`Follow`)
                    }}
                  </ButtonText>
                </Button>
              } else {
                ReactElements.falseNode
              }}
            </NativeView>
            {if text->String.trim !== "" {
              <ExpandableRichText value=richText authorHandle={ProfileModeration.handle(author)} />
            } else {
              React.null
            }}
            {switch record {
            | Some(record) =>
              <NativeView style={Style.Array([Style.Object(dict{"left": JsValue.toUnknown(-5)})])}>
                <PostControls
                  richText
                  post
                  record
                  logContext=#FeedItem
                  forceGoogleTranslate=true
                  onPressReply={() =>
                    ReactNavigation.navigateWithParams(
                      navigation,
                      "PostThread",
                      ({name: ProfileModeration.did(author), rkey}: threadParams),
                    )}
                  big=true
                />
              </NativeView>
            | None => ReactElements.undefined
            }}
          </Reanimated.View>
          <VideoFeedScrubber active ?player seekingAnimationSV scrollGesture>
            <ThreadComposePrompt
              onPressCompose=onPressReply style={Style.Array([RescriptUi.ptMd, RescriptUi.pbSm])}
            />
          </VideoFeedScrubber>
        </ExpoLinearGradient>
      </NativeView>
    </HiderContent>
  </HiderOuter>
}

module EndMessageView = {
  @react.component
  let make = () => {
    let navigation = ReactNavigation.useNavigation()
    let {translate} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.gap3xl,
        RescriptUi.pxLg,
        RescriptUi.mxAuto,
        RescriptUi.alignCenter,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(350)}),
      ])}
    >
      <NativeView
        style={Style.Array([
          Style.Object(dict{"height": JsValue.toUnknown(100), "width": JsValue.toUnknown(100)}),
          RescriptUi.roundedFull,
          Style.Object(RescriptUi.bgContrast700(theme.atoms)),
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
        ])}
      >
        {React.jsx(
          SvgIconLeaf.\"Leaf_Stroke2_Corner0_Rounded",
          dict{"width": JsValue.toUnknown(64), "fill": JsValue.toUnknown("black")},
        )}
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.wFull, RescriptUi.gapMd])}>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.text3xl, RescriptUi.textCenter, RescriptUi.fontBold])}
        >
          {Lingui.trans(Lingui.msgTag`That's everything!`)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textLg,
            RescriptUi.textCenter,
            Style.Object(theme.atoms.text_contrast_high),
            RescriptUi.leadingSnug,
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`You've run out of videos to watch. Maybe it's a good time to take a break?`,
          )}
        </RescriptUi.Text>
      </NativeView>
      <Button
        testID="videoFeedGoBackButton"
        onPress={() => {
          if ReactNavigation.canGoBack(navigation) {
            ReactNavigation.goBack(navigation)
          } else {
            ReactNavigation.dispatch(
              navigation,
              ProfileHeaderShellUi.getHomeNavigationAction(
                ReactNavigation.getState(navigation),
                #navigate,
              ),
            )
          }
        }}
        variant=#solid
        color=#secondary_inverted
        size=#small
        label={translate(Lingui.msgTag`Go back`)}
        accessibilityHint={translate(Lingui.msgTag`Returns to previous page`)}
      >
        <ButtonIcon icon={SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded"} />
        <ButtonText>{Lingui.trans(Lingui.msgTag`Go back`)}</ButtonText>
      </Button>
    </NativeView>
  }
}

let \"Overlay" = make
let \"VideoItemPlaceholder" = Placeholder.make
let \"EndMessage" = EndMessageView.make
