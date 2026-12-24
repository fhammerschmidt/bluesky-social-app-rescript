module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration
module View = Bindings.NativeView

type appClipMessage = {
  action: [#present | #store],
  keyToStoreAs?: string,
  jsonToStore?: string,
}

let postAppClipMessage = (message: appClipMessage) =>
  Bindings.BrowserAppClip.postMessage(
    Bindings.JsObject.stringify(Bindings.JsValue.toUnknown(message)),
  )

module AnimatedPressable = {
  let make = Bindings.Reanimated.createAnimatedLayoutPressable(Bindings.Reanimated.pressable)
}

module ClipOverlay = {
  @react.component
  let make = (~visible, ~setIsVisible) =>
    if !visible {
      Bindings.ReactElements.undefined
    } else {
      <AnimatedPressable
        accessibilityRole=#button
        style={Style.Array([
          Ui.absolute,
          Ui.inset0,
          Style.Object(
            dict{
              "backgroundColor": Bindings.JsValue.toUnknown("rgba(0, 0, 0, 0.95)"),
              "zIndex": Bindings.JsValue.toUnknown(1),
            },
          ),
        ])}
        entering=Bindings.Reanimated.fadeIn
        exiting=Bindings.Reanimated.fadeOut
        onPress={() => setIsVisible(BadgeUi.Value(false))}
      >
        <View
          style={Style.Array([
            Ui.flex1,
            Ui.pxLg,
            Style.Object(dict{"marginTop": Bindings.JsValue.toUnknown(250)}),
          ])}
        >
          {/* Webkit needs this to have a zindex of 2. */}
          <View
            style={Style.Array([
              Ui.gapMd,
              Style.Object(dict{"zIndex": Bindings.JsValue.toUnknown(2)}),
            ])}
          >
            <Ui.Text
              style={Style.Array([
                Ui.fontSemiBold,
                Ui.text4xl,
                Style.Object(
                  dict{
                    "lineHeight": Bindings.JsValue.toUnknown(40),
                    "color": Bindings.JsValue.toUnknown("white"),
                  },
                ),
              ])}
            >
              {React.string("Download Bluesky to get started!")}
            </Ui.Text>
            <Ui.Text
              style={Style.Array([
                Ui.textLg,
                Style.Object(dict{"color": Bindings.JsValue.toUnknown("white")}),
              ])}
            >
              {React.string(
                "We’ll remember the Starter Pack you chose and use it when you create an account in the app.",
              )}
            </Ui.Text>
          </View>
        </View>
      </AnimatedPressable>
    }
}

let \"AppClipOverlay" = ClipOverlay.make

module LandingScreenLoaded = {
  @react.component
  let make = (
    ~starterPack: StarterPackQueryContext.pack,
    ~starterPackRecord: LexiconBindings.starterPackRecord,
    ~setScreenState,
    ~moderationOpts,
  ) => {
    let record = starterPackRecord
    let creator = Pack.creator(starterPack)
    let listItemsSample = Pack.listItemsSample(starterPack)
    let feeds = Pack.feeds(starterPack)
    let {translate, i18n} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let t = Ui.useTheme()
    let activeStarterPack = StarterPackLandingUi.useActiveStarterPack()
    let setActiveStarterPack = StarterPackLandingUi.useSetActiveStarterPack()
    let {isTabletOrDesktop} = ProfileStarterPacksUi.useWebMediaQueries()
    let androidDialogControl = BadgeUi.useDialogControl()
    let description = record.description->Nullable.toOption->Option.getOr("")
    let (descriptionRt, _) = StarterPackLandingUi.useRichText(description)
    let (appClipOverlayVisible, setAppClipOverlayVisible) = BadgeUi.useBoolState(false)
    let listItemsCount =
      Pack.list(starterPack)
      ->Nullable.toOption
      ->Option.flatMap(list => list.listItemCount->Nullable.toOption)
      ->Option.getOr(0.)
    let isClip = activeStarterPack->Option.flatMap(pack => pack.isClip)
    let onContinue = () => setScreenState(JoinRequestUi.createAccount)
    let onJoinPress = () => {
      if Bindings.JsValue.isTruthy(isClip) {
        setAppClipOverlayVisible(BadgeUi.Value(true))
        postAppClipMessage({action: #present})
      } else if StarterPackLandingUi.isWebMobileAndroid {
        BadgeUi.openDialog(androidDialogControl)
      } else {
        onContinue()
      }
      PostUi.metric(
        ax,
        "starterPack:ctaPress",
        dict{"starterPack": Bindings.JsValue.toUnknown(Pack.uri(starterPack))},
      )
    }
    let onJoinWithoutPress = () =>
      if isClip == Some(true) {
        setAppClipOverlayVisible(BadgeUi.Value(true))
        postAppClipMessage({action: #present})
      } else {
        setActiveStarterPack(None)
        setScreenState(JoinRequestUi.createAccount)
      }
    let white = Style.Object(dict{"color": Bindings.JsValue.toUnknown("white")})
    let pointerNone = Style.Object(dict{"pointerEvents": Bindings.JsValue.toUnknown("none")})
    let borderLow = Style.Object(t.atoms.border_contrast_low)
    let listStyle = isTabletOrDesktop
      ? Style.Array([Ui.border, Ui.roundedMd, borderLow])
      : Style.False
    let itemStyle = i => [
      Ui.pyLg,
      Ui.pxMd,
      !isTabletOrDesktop || i != 0 ? Ui.borderT : Style.False,
      borderLow,
    ]
    <View style={Style.Array([Ui.flex1])}>
      <StarterPackLandingUi.Content ignoreTabletLayoutOffset=true>
        <ProfileStarterPacksUi.Gradient
          style={Style.Array([
            Ui.alignCenter,
            Ui.gapSm,
            Ui.pxLg,
            Ui.py2xl,
            isTabletOrDesktop ? Style.Array([Ui.mt2xl, Ui.roundedMd]) : Style.False,
            switch isClip {
            | Some(true) => Style.Object(dict{"paddingTop": Bindings.JsValue.toUnknown(100)})
            | Some(false) => Style.False
            | None => Style.Undefined
            },
          ])}
        >
          <View style={Style.Array([Ui.flexRow, Ui.gapMd, Ui.pbSm])}>
            <StarterPackShareUi.Logo allowVariants=false width=76. fill="white" />
          </View>
          <Ui.Text
            style={Style.Array([
              Ui.fontSemiBold,
              Ui.text4xl,
              Ui.textCenter,
              Ui.leadingTight,
              white,
            ])}
          >
            {React.string(record.name)}
          </Ui.Text>
          <Ui.Text style={Style.Array([Ui.textCenter, Ui.fontSemiBold, Ui.textMd, white])}>
            {Lingui.trans(Lingui.msgTag`Starter Pack by @${Lingui.Text(Profile.handle(creator))}`)}
          </Ui.Text>
        </ProfileStarterPacksUi.Gradient>
        <View style={Style.Array([Ui.gap2xl, Ui.mxLg, Ui.my2xl])}>
          {if description != "" {
            <ProfileListMenuUi.RichText value=descriptionRt style={Style.Array([Ui.textMd])} />
          } else {
            React.null
          }}
          <View style={Style.Array([Ui.gapSm])}>
            <StarterPackLandingUi.Button
              label={translate(Lingui.msgTag`Join Bluesky`)}
              onPress=onJoinPress
              color=#primary
              size=#large
            >
              <BadgeUi.StyledButtonText style={Style.Array([Ui.textLg])}>
                {Lingui.trans(Lingui.msgTag`Join Bluesky`)}
              </BadgeUi.StyledButtonText>
            </StarterPackLandingUi.Button>
            <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs])}>
              {React.jsx(
                SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
                dict{
                  "width": Bindings.JsValue.toUnknown(16),
                  "style": Bindings.JsValue.toUnknown(
                    dict{"color": Ui.color(t.atoms.text_contrast_medium)},
                  ),
                },
              )}
              <Ui.Text
                style={Style.Array([
                  Ui.fontSemiBold,
                  Ui.textSm,
                  Style.Object(t.atoms.text_contrast_medium),
                ])}
                numberOfLines=1.
              >
                {Lingui.trans(
                  Lingui.msgTag`${Lingui.Text(
                    TopicPickerUi.formatCount(i18n, StarterPackLandingUi.joinedThisWeek),
                  )} joined this week`,
                )}
              </Ui.Text>
            </View>
          </View>
          <View style={Style.Array([Ui.gap3xl])}>
            {switch listItemsSample {
            | Nullable.Value(sample) if sample->Array.length > 0 =>
              <View style={Style.Array([Ui.gapMd])}>
                <Ui.Text style={Style.Array([Ui.fontBold, Ui.textLg])}>
                  {listItemsCount <= 8.
                    ? Lingui.trans(Lingui.msgTag`You'll follow these people right away`)
                    : Lingui.trans(
                        Lingui.msgTag`You'll follow these people and ${Lingui.Number(
                          listItemsCount - 8.,
                        )} others`,
                      )}
                </Ui.Text>
                <View style=listStyle>
                  {sample
                  ->Array.filter(item =>
                    !(
                      Profile.associated(item.subject)->Option.mapOr(false, a =>
                        Bindings.JsValue.isTruthy(a.labeler)
                      )
                    )
                  )
                  ->Array.slice(~start=0, ~end=8)
                  ->Array.mapWithIndex((item, i) =>
                    <View
                      key={Profile.did(item.subject)}
                      style={Style.Array([...itemStyle(i), pointerNone])}
                    >
                      <StarterPackLandingUi.ProfileCard profile={item.subject} moderationOpts />
                    </View>
                  )
                  ->React.array}
                </View>
              </View>
            | _ => Bindings.ReactElements.falseNode
            }}
            {switch feeds {
            | Nullable.Value(feeds) if feeds->Array.length > 0 =>
              <View style={Style.Array([Ui.gapMd])}>
                <Ui.Text style={Style.Array([Ui.fontBold, Ui.textLg])}>
                  {Lingui.trans(Lingui.msgTag`You'll stay updated with these feeds`)}
                </Ui.Text>
                <View style={Style.Array([pointerNone, listStyle])}>
                  {feeds
                  ->Array.mapWithIndex((feed, i) =>
                    <View
                      style={Style.Array(itemStyle(i))} key={RescriptAtproto.FeedView.uri(feed)}
                    >
                      <FeedCard view=feed />
                    </View>
                  )
                  ->React.array}
                </View>
              </View>
            | _ => React.null
            }}
          </View>
          <StarterPackLandingUi.Button
            label={translate(Lingui.msgTag`Create an account without using this Starter Pack`)}
            variant=#solid
            color=#secondary
            size=#large
            style={Style.Array([Ui.pyLg])}
            onPress=onJoinWithoutPress
          >
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Create an account without using this Starter Pack`)}
            </BadgeUi.ButtonText>
          </StarterPackLandingUi.Button>
        </View>
      </StarterPackLandingUi.Content>
      <ClipOverlay visible=appClipOverlayVisible setIsVisible=setAppClipOverlayVisible />
      <DraftUi.Prompt.Outer control=androidDialogControl>
        <DraftUi.Prompt.Content>
          <DraftUi.Prompt.Title>
            {Lingui.trans(Lingui.msgTag`Download Bluesky`)}
          </DraftUi.Prompt.Title>
          <DraftUi.Prompt.Description>
            {Lingui.trans(
              Lingui.msgTag`The experience is better in the app. Download Bluesky now and we'll pick back up where you left off.`,
            )}
          </DraftUi.Prompt.Description>
        </DraftUi.Prompt.Content>
        <DraftUi.Prompt.Actions>
          <DraftUi.Prompt.Action
            cta="Download on Google Play"
            color=#primary
            onPress={() => {
              let rkey =
                Pack.uri(starterPack)->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkey
              if rkey != "" {
                switch StarterPack.createStarterPackGooglePlayUri(
                  Nullable.make(Profile.handle(creator)),
                  Nullable.make(rkey),
                ) {
                | Null.Value(uri) =>
                  Bindings.BrowserLocation.setHref(Bindings.BrowserLocation.location, uri)
                | Null.Null => ()
                }
              }
            }}
          />
          <DraftUi.Prompt.Action cta="Continue on web" color=#secondary onPress=onContinue />
        </DraftUi.Prompt.Actions>
      </DraftUi.Prompt.Outer>
      {StarterPackLandingUi.isWeb
        ? <meta
            name="apple-itunes-app"
            content="app-id=xyz.blueskyweb.app, app-clip-bundle-id=xyz.blueskyweb.app.AppClip, app-clip-display=card"
          />
        : Bindings.ReactElements.falseNode}
    </View>
  }
}

module Landing = {
  @react.component
  let make = (~setScreenState) => {
    let moderationOpts = ListQueryContext.useModerationOpts()
    let activeStarterPack = StarterPackLandingUi.useActiveStarterPack()
    let {data: starterPack, isError, isFetching} = StarterPackQueries.useStarterPackQuery({
      uri: activeStarterPack->Option.map(pack => pack.uri),
      did: None,
      rkey: None,
    })
    let isValid = switch starterPack {
    | Nullable.Null => Nullable.null
    | Undefined => Nullable.undefined
    | Value(pack) =>
      switch Pack.list(pack) {
      | Nullable.Null => Nullable.null
      | Undefined => Nullable.undefined
      | Value(_) =>
        Nullable.make(
          LexiconBindings.matches(LexiconBindings.starterPackView, pack) &&
          LexiconBindings.matches(LexiconBindings.starterPack, Pack.record(pack)),
        )
      }
    }
    React.useEffect4(() => {
      if (
        isError || (Bindings.JsValue.isTruthy(starterPack) && !Bindings.JsValue.isTruthy(isValid))
      ) {
        setScreenState(StarterPackLandingUi.loginOrCreateAccount)
      }
      None
    }, (isError, setScreenState, isValid, starterPack))
    switch (starterPack, moderationOpts, isValid) {
    | (Nullable.Value(pack), Nullable.Value(opts), Nullable.Value(true)) if !isFetching =>
      switch LexiconBindings.asType(LexiconBindings.starterPack, Pack.record(pack)) {
      | Nullable.Value(record) =>
        <LandingScreenLoaded
          starterPack=pack starterPackRecord=record setScreenState moderationOpts=opts
        />
      | _ => React.null
      }
    | _ => <Lists.Placeholder isLoading=true />
    }
  }
}

let \"LandingScreen" = Landing.make
