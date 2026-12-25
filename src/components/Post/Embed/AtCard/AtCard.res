module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

@module("#/env") external isNative: bool = "IS_NATIVE"
let attieAccountDid = "did:plc:v7lt2fu7igydcjszoexxrvl2"

type queryOptions = {did: option<string>}

@module("#/state/queries/profile")
external useProfileQuery: queryOptions => AfterReportUi.query = "useProfileQuery"

module Avatar = {
  type props = {avatar: Nullable.t<string>, size: float, @as("type") kind: [#user]}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module CardLink = {
  type props = {
    testID: string,
    shouldProxy: bool,
    to: string,
    label: string,
    onPress: unit => unit,
    onLongPress: option<unit => bool>,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

type props = {
  view: PostEmbedUi.link,
  authorDid?: string,
  preview?: bool,
  onEmbedInteractionCallback?: unit => unit,
  style?: Style.t,
}

@get external styleValue: props => Style.t = "style"

let nonempty = value => value->Option.filter(Bindings.JsValue.isTruthy)

let \"AtCard" = React.component((props: props) => {
  let {view, ?authorDid, ?preview, ?onEmbedInteractionCallback} = props
  let style = styleValue(props)
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {gtPhone} = RescriptUi.useBreakpoints()
  let haptics = ProfileLinkDialogUi.useHaptics()
  let {data: authorProfile, isError: authorLookupFailed} = useProfileQuery({did: authorDid})
  let showAttieAccount =
    !Bindings.JsValue.isTruthy(authorDid) ||
    (authorLookupFailed && !Bindings.JsValue.isTruthy(authorProfile))
  let {data: attieProfile} = useProfileQuery({did: showAttieAccount ? Some(attieAccountDid) : None})
  let displayedProfile = showAttieAccount ? attieProfile : authorProfile
  let name = displayedProfile->Nullable.toOption->Option.flatMap(Profile.displayName)->nonempty
  let displayedName = showAttieAccount
    ? Some(name->Option.getOr("Attie"))
    : switch name {
      | Some(_) => name
      | None =>
        displayedProfile
        ->Nullable.toOption
        ->Option.map(Profile.handle)
        ->nonempty
        ->Option.orElse(authorDid)
      }
  let displayedHandle = showAttieAccount
    ? Some(
        displayedProfile
        ->Nullable.toOption
        ->Option.map(Profile.handle)
        ->nonempty
        ->Option.getOr("attie.ai"),
      )
    : displayedProfile->Nullable.toOption->Option.map(Profile.handle)
  switch AtCardProviders.getAtCardProvider(view.uri) {
  | None => React.null
  | Some(provider) =>
    let onPress = () => {
      haptics.tap()
      onEmbedInteractionCallback->Option.forEach(callback => callback())
    }
    let onLongPress = isNative
      ? Some(
          () => {
            haptics.longPress()
            InviteLinkUi.shareUrl(view.uri)->ignore
            false
          },
        )
      : None
    <CardLink
      testID="atCard"
      shouldProxy=true
      to=view.uri
      label={Bindings.JsValue.isTruthy(view.title)
        ? l(Lingui.msgTag`Visit ${Lingui.Text(view.title)} on ${Lingui.Text(provider.name)}`)
        : l(Lingui.msgTag`Visit site on ${Lingui.Text(provider.name)}`)}
      onPress
      onLongPress
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.roundedLg,
        RescriptUi.border,
        Style.Object(t.atoms.border_contrast_low),
        switch preview {
        | Some(true) => RescriptUi.pointerEventsNone
        | Some(false) => Style.False
        | None => Style.Undefined
        },
        style,
      ])}
    >
      {({hovered, focused, pressed}) => {
        let active = hovered || focused || pressed
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.roundedLg,
            RescriptUi.overflowHidden,
            Style.Object(active ? t.atoms.bg_contrast_25 : t.atoms.bg),
          ])}
        >
          {switch view.thumb {
          | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
            <Bindings.ExpoImage.LazyThumbnail
              style=RescriptUi.aspectCard
              source={{uri: uri}}
              accessibilityIgnoresInvertColors=true
              loading=#lazy
              useAppleWebpCodec=true
            />
          | Some(uri) => React.string(uri)
          | None => Bindings.ReactElements.undefined
          }}
          <Bindings.NativeView style={Style.Array([RescriptUi.pMd, RescriptUi.gapXs])}>
            <RescriptUi.Text
              emoji=true
              numberOfLines=3.0
              style={Style.Array([RescriptUi.textLg, RescriptUi.fontBold, RescriptUi.leadingSnug])}
            >
              {React.string(view.title)}
            </RescriptUi.Text>
            {Bindings.JsValue.isTruthy(view.description)
              ? <RescriptUi.Text
                  emoji=true
                  numberOfLines={Bindings.JsValue.isTruthy(view.thumb) ? 3.0 : 4.0}
                  style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
                >
                  {React.string(view.description)}
                </RescriptUi.Text>
              : React.string(view.description)}
          </Bindings.NativeView>
          <Divider />
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.alignCenter,
              RescriptUi.justifyBetween,
              RescriptUi.pMd,
              RescriptUi.gapMd,
              gtPhone ? Style.Array([RescriptUi.flexRow, RescriptUi.gapSm]) : Style.False,
            ])}
          >
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.wFull,
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.gapSm,
                RescriptUi.pointerEventsNone,
                gtPhone ? RescriptUi.flex1 : Style.False,
              ])}
            >
              <Avatar
                avatar={switch displayedProfile {
                | Nullable.Value(p) => Profile.avatar(p)
                | _ => Nullable.undefined
                }}
                size=32.0
                kind=#user
              />
              <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
                <RescriptUi.Text
                  emoji=true
                  numberOfLines=1.0
                  style={Style.Array([
                    RescriptUi.textSm,
                    RescriptUi.fontMedium,
                    RescriptUi.leadingTight,
                    Style.Object(t.atoms.text),
                  ])}
                >
                  {displayedName->Option.mapOr(Bindings.ReactElements.undefined, React.string)}
                </RescriptUi.Text>
                <RescriptUi.Text
                  numberOfLines=1.0
                  style={Style.Array([
                    RescriptUi.textXs,
                    RescriptUi.leadingTight,
                    Style.Object(t.atoms.text_contrast_medium),
                  ])}
                >
                  {Bindings.JsValue.isTruthy(displayedHandle)
                    ? React.string(l(Lingui.optionalTextMsgTag`@${displayedHandle}`))
                    : authorDid->Option.mapOr(Bindings.ReactElements.undefined, React.string)}
                </RescriptUi.Text>
              </Bindings.NativeView>
            </Bindings.NativeView>
            <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
                RescriptUi.gapSm,
                RescriptUi.roundedFull,
                RescriptUi.pxMd,
                RescriptUi.pySm,
                Style.Object(
                  dict{
                    "backgroundColor": Bindings.JsValue.toUnknown(
                      active ? provider.hoverColor : provider.backgroundColor,
                    ),
                  },
                ),
                gtPhone ? Style.False : RescriptUi.wFull,
              ])}
            >
              {React.jsx(
                provider.ctaIcon,
                dict{
                  "size": Bindings.JsValue.toUnknown("md"),
                  "fill": Bindings.JsValue.toUnknown("#ffffff"),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.fontBold,
                  Style.Object(dict{"color": Bindings.JsValue.toUnknown("#ffffff")}),
                ])}
              >
                {React.string(l(Lingui.msgTag`Visit site`))}
              </RescriptUi.Text>
            </Bindings.NativeView>
          </Bindings.NativeView>
        </Bindings.NativeView>
      }}
    </CardLink>
  }
})

let make = \"AtCard"
