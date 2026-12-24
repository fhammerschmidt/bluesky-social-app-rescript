module Style = Bindings.NativeStyle

type kind = [#user | #algo | #list | #labeler]
type shape = [#circle | #square]

let finalShape = (kind, shape) =>
  switch shape {
  | Nullable.Value(shape) => shape
  | _ => kind == #user ? #circle : #square
  }

type fallbackProps = {@as("type") kind: kind, shape: Nullable.t<shape>, size: float}

let \"DefaultAvatar" = ({kind, shape, size}: fallbackProps) => {
  let shape = finalShape(kind, shape)
  let aviStyle = React.useMemo2(() =>
    shape == #square
      ? Some(
          Style.Object(
            dict{
              "borderRadius": Bindings.JsValue.toUnknown(size > 32. ? 8 : 3),
              "overflow": Bindings.JsValue.toUnknown("hidden"),
            },
          ),
        )
      : None
  , (shape, size))
  switch kind {
  | #algo =>
    // TODO: shape=circle
    // Font Awesome Pro 6.4.0 by @fontawesome -https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc.
    <Bindings.NativeSvg.IconRoot
      testID="userAvatarFallback"
      width=size
      height=size
      viewBox="0 0 32 32"
      fill="none"
      stroke="none"
      style=aviStyle
    >
      <Bindings.NativeSvg.StringRect width="32" height="32" rx="4" fill="#0070FF" />
      <Bindings.NativeSvg.StringPath
        d="M13.5 7.25C13.5 6.55859 14.0586 6 14.75 6C20.9648 6 26 11.0352 26 17.25C26 17.9414 25.4414 18.5 24.75 18.5C24.0586 18.5 23.5 17.9414 23.5 17.25C23.5 12.418 19.582 8.5 14.75 8.5C14.0586 8.5 13.5 7.94141 13.5 7.25ZM8.36719 14.6172L12.4336 18.6836L13.543 17.5742C13.5156 17.4727 13.5 17.3633 13.5 17.25C13.5 16.5586 14.0586 16 14.75 16C15.4414 16 16 16.5586 16 17.25C16 17.9414 15.4414 18.5 14.75 18.5C14.6367 18.5 14.5312 18.4844 14.4258 18.457L13.3164 19.5664L17.3828 23.6328C17.9492 24.1992 17.8438 25.1484 17.0977 25.4414C16.1758 25.8008 15.1758 26 14.125 26C9.63672 26 6 22.3633 6 17.875C6 16.8242 6.19922 15.8242 6.5625 14.9023C6.85547 14.1602 7.80469 14.0508 8.37109 14.6172H8.36719ZM14.75 9.75C18.8906 9.75 22.25 13.1094 22.25 17.25C22.25 17.9414 21.6914 18.5 21 18.5C20.3086 18.5 19.75 17.9414 19.75 17.25C19.75 14.4883 17.5117 12.25 14.75 12.25C14.0586 12.25 13.5 11.6914 13.5 11C13.5 10.3086 14.0586 9.75 14.75 9.75Z"
        fill="white"
      />
    </Bindings.NativeSvg.IconRoot>
  | #list =>
    // TODO: shape=circle
    // Font Awesome Pro 6.4.0 by @fontawesome -https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc.
    <Bindings.NativeSvg.IconRoot
      testID="userAvatarFallback"
      width=size
      height=size
      viewBox="0 0 32 32"
      fill="none"
      stroke="none"
      style=aviStyle
    >
      <Bindings.NativeSvg.StringPath
        d="M28 0H4C1.79086 0 0 1.79086 0 4V28C0 30.2091 1.79086 32 4 32H28C30.2091 32 32 30.2091 32 28V4C32 1.79086 30.2091 0 28 0Z"
        fill="#0070FF"
      />
      <Bindings.NativeSvg.StringPath
        d="M22.1529 22.3542C23.4522 22.4603 24.7593 22.293 25.9899 21.8629C26.0369 21.2838 25.919 20.7032 25.6497 20.1884C25.3805 19.6735 24.9711 19.2454 24.4687 18.9535C23.9663 18.6617 23.3916 18.518 22.8109 18.5392C22.2303 18.5603 21.6676 18.7454 21.1878 19.0731M22.1529 22.3542C22.1489 21.1917 21.8142 20.0534 21.1878 19.0741ZM10.8111 19.0741C10.3313 18.7468 9.7687 18.5619 9.18826 18.5409C8.60781 18.5199 8.03327 18.6636 7.53107 18.9554C7.02888 19.2472 6.61953 19.6752 6.35036 20.1899C6.08119 20.7046 5.96319 21.285 6.01001 21.8639C7.23969 22.2964 8.5461 22.4632 9.84497 22.3531M10.8111 19.0741C10.1851 20.0535 9.84865 21.1908 9.84497 22.3531ZM19.0759 10.077C19.0759 10.8931 18.7518 11.6757 18.1747 12.2527C17.5977 12.8298 16.815 13.154 15.9989 13.154C15.1829 13.154 14.4002 12.8298 13.8232 12.2527C13.2461 11.6757 12.922 10.8931 12.922 10.077C12.922 9.26092 13.2461 8.47828 13.8232 7.90123C14.4002 7.32418 15.1829 7 15.9989 7C16.815 7 17.5977 7.32418 18.1747 7.90123C18.7518 8.47828 19.0759 9.26092 19.0759 10.077ZM25.2299 13.154C25.2299 13.457 25.1702 13.7571 25.0542 14.0371C24.9383 14.3171 24.7683 14.5715 24.554 14.7858C24.3397 15.0001 24.0853 15.1701 23.8053 15.2861C23.5253 15.402 23.2252 15.4617 22.9222 15.4617C22.6191 15.4617 22.319 15.402 22.039 15.2861C21.759 15.1701 21.5046 15.0001 21.2903 14.7858C21.0761 14.5715 20.9061 14.3171 20.7901 14.0371C20.6741 13.7571 20.6144 13.457 20.6144 13.154C20.6144 12.5419 20.8576 11.9549 21.2903 11.5222C21.7231 11.0894 22.3101 10.8462 22.9222 10.8462C23.5342 10.8462 24.1212 11.0894 24.554 11.5222C24.9868 11.9549 25.2299 12.5419 25.2299 13.154ZM11.3835 13.154C11.3835 13.457 11.3238 13.7571 11.2078 14.0371C11.0918 14.3171 10.9218 14.5715 10.7075 14.7858C10.4932 15.0001 10.2388 15.1701 9.95886 15.2861C9.67887 15.402 9.37878 15.4617 9.07572 15.4617C8.77266 15.4617 8.47257 15.402 8.19259 15.2861C7.9126 15.1701 7.6582 15.0001 7.4439 14.7858C7.22961 14.5715 7.05962 14.3171 6.94365 14.0371C6.82767 13.7571 6.76798 13.457 6.76798 13.154C6.76798 12.5419 7.01112 11.9549 7.4439 11.5222C7.87669 11.0894 8.46367 10.8462 9.07572 10.8462C9.68777 10.8462 10.2748 11.0894 10.7075 11.5222C11.1403 11.9549 11.3835 12.5419 11.3835 13.154Z"
        fill="white"
      />
      <Bindings.NativeSvg.StringPath
        d="M22 22C22 25.3137 19.3137 25.5 16 25.5C12.6863 25.5 10 25.3137 10 22C10 18.6863 12.6863 16 16 16C19.3137 16 22 18.6863 22 22Z"
        fill="white"
      />
    </Bindings.NativeSvg.IconRoot>
  | #labeler =>
    <Bindings.NativeSvg.IconRoot
      testID="userAvatarFallback"
      width=size
      height=size
      viewBox="0 0 32 32"
      fill="none"
      stroke="none"
      style=aviStyle
    >
      {shape == #square
        ? <Bindings.NativeSvg.StringRect
            x="0" y="0" width="32" height="32" rx="3" fill=ProfileMediaUi.tempPurple
          />
        : <Bindings.NativeSvg.StringCircle cx="16" cy="16" r="16" fill=ProfileMediaUi.tempPurple />}
      <Bindings.NativeSvg.StringPath
        d="M24 9.75L16 7L8 9.75V15.9123C8 20.8848 12 23 16 25.1579C20 23 24 20.8848 24 15.9123V9.75Z"
        stroke="white"
        strokeWidth="2"
        strokeLinecap="square"
        strokeLinejoin="round"
      />
    </Bindings.NativeSvg.IconRoot>
  | _ =>
    // TODO: shape=square
    <Bindings.NativeSvg.IconRoot
      testID="userAvatarFallback"
      width=size
      height=size
      viewBox="0 0 24 24"
      fill="none"
      stroke="none"
      style=aviStyle
    >
      <Bindings.NativeSvg.StringCircle cx="12" cy="12" r="12" fill="#0070ff" />
      <Bindings.NativeSvg.StringCircle cx="12" cy="9.5" r="3.5" fill="#fff" />
      <Bindings.NativeSvg.StringPath
        strokeLinecap="round"
        strokeLinejoin="round"
        fill="#fff"
        d="M 12.058 22.784 C 9.422 22.784 7.007 21.836 5.137 20.262 C 5.667 17.988 8.534 16.25 11.99 16.25 C 15.494 16.25 18.391 18.036 18.864 20.357 C 17.01 21.874 14.64 22.784 12.058 22.784 Z"
      />
    </Bindings.NativeSvg.IconRoot>
  }
}

let \"DefaultAvatar" = React.memo(React.component(\"DefaultAvatar"))

module Fallback = {
  let make = \"DefaultAvatar"
}

type props = {
  @as("type") kind?: kind,
  shape: Nullable.t<shape>,
  size: float,
  avatar: Nullable.t<string>,
  moderation: Nullable.t<Bindings.ProfileModeration.ui>,
  usePlainRNImage?: bool,
  onLoad: option<unit => unit>,
  style: Style.t,
  live: Nullable.t<bool>,
  hideLiveBadge: Nullable.t<bool>,
  noBorder: Nullable.t<bool>,
  extraAviStyle: Nullable.t<dict<unknown>>,
}

let blurAmount = AvatarReadOnlyUi.isWeb ? 5. : 100.

// Smaller avatars are available on the CDN without changing lexicon URIs.
let thumbnailUri = (uri, size) =>
  size < 90. ? AvatarReadOnlyUi.convertCdnPreset(uri, #avatar_thumbnail) : uri

let falseLikeStyle = value =>
  switch value {
  | Nullable.Null => Style.Null
  | Undefined => Style.Undefined
  | Value(_) => Style.False
  }

let falseLikeNode = value =>
  switch value {
  | Nullable.Null => React.null
  | Undefined => Bindings.ReactElements.undefined
  | Value(_) => Bindings.ReactElements.falseNode
  }

let isBlurred = moderation =>
  switch moderation {
  | Nullable.Value(value) => value->Bindings.ProfileModeration.blur
  | _ => false
  }

let \"UserAvatar" = (
  {
    ?kind,
    shape,
    size,
    avatar,
    moderation,
    ?usePlainRNImage,
    onLoad,
    style,
    live,
    hideLiveBadge,
    noBorder,
    extraAviStyle,
  }: props,
) => {
  let kind = kind->Option.getOr(#user)
  let usePlainRNImage = usePlainRNImage->Option.getOr(false)
  let t = RescriptUi.useTheme()
  let shape = finalShape(kind, shape)
  let aviStyle = React.useMemo4(() => {
    let borderRadius = shape == #square ? (size > 32. ? 8. : 3.) : Math.floor(size /. 2.)
    let base = dict{
      "width": Bindings.JsValue.toUnknown(size),
      "height": Bindings.JsValue.toUnknown(size),
      "borderRadius": Bindings.JsValue.toUnknown(borderRadius),
      "backgroundColor": Bindings.JsValue.toUnknown(t.palette->RescriptUi.contrast25),
    }
    switch extraAviStyle {
    | Nullable.Value(extra) => dict{...base, ...extra}
    | _ => base
    }
  }, (shape, size, t, extraAviStyle))
  let borderStyle = React.useMemo4(() => Style.Array([
    Style.Object(dict{"borderRadius": aviStyle->Dict.getUnsafe("borderRadius")}),
    Bindings.JsValue.isTruthy(live)
      ? Style.Object(
          dict{
            "borderColor": Bindings.JsValue.toUnknown(t.palette->RescriptUi.negative500),
            "borderWidth": Bindings.JsValue.toUnknown(size > 16. ? 2 : 1),
            "opacity": Bindings.JsValue.toUnknown(1),
          },
        )
      : falseLikeStyle(live),
  ]), (aviStyle->Dict.getUnsafe("borderRadius"), live, t, size))
  let readAlert = () =>
    switch moderation {
    | Nullable.Value(value) => value->Bindings.ProfileModeration.alert
    | _ => Nullable.undefined
    }
  let alert = React.useMemo3(() =>
    !Bindings.JsValue.isTruthy(readAlert())
      ? React.null
      : <Bindings.NativeView
          style={Style.Array([
            RescriptUi.absolute,
            InterestTabsUi.right0,
            InterestTabsUi.bottom0,
            RescriptUi.roundedFull,
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(16),
                "height": Bindings.JsValue.toUnknown(16),
              },
            ),
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            Style.Object(
              dict{"backgroundColor": Bindings.JsValue.toUnknown(t.palette->AvatarReadOnlyUi.pink)},
            ),
            Style.Object(dict{"transform": Bindings.JsValue.toUnknown([{"scale": size /. 42.}])}),
          ])}
        >
          <Bindings.NativeControls.ScaledText
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.fontBold,
              RescriptUi.textCenter,
              Style.Object(
                dict{
                  "color": Bindings.JsValue.toUnknown(t.palette->RescriptUi.white),
                  "includeFontPadding": Bindings.JsValue.toUnknown(false),
                  "textAlignVertical": Bindings.JsValue.toUnknown("center"),
                },
              ),
            ])}
            minimumFontScale=1.
            maxFontSizeMultiplier=1.
          >
            {React.string("!")}
          </Bindings.NativeControls.ScaledText>
        </Bindings.NativeView>
  , (readAlert(), size, t))
  let containerStyle = React.useMemo2(
    () => Style.Array([
      Style.Object(
        dict{"width": Bindings.JsValue.toUnknown(size), "height": Bindings.JsValue.toUnknown(size)},
      ),
      style,
    ]),
    (size, style),
  )
  <Bindings.NativeView style=containerStyle>
    {switch avatar {
    | Nullable.Value(uri)
      if Bindings.JsValue.isTruthy(uri) && !(isBlurred(moderation) && ProfileMediaUi.isAndroid) =>
      usePlainRNImage
        ? <Bindings.NativeControls.AvatarImage
            accessibilityIgnoresInvertColors=true
            testID="userAvatarImage"
            style={Style.Object(aviStyle)}
            resizeMode=#cover
            source={{uri: thumbnailUri(uri, size)}}
            blurRadius={isBlurred(moderation) ? blurAmount : 0.}
            onLoad
          />
        : <Bindings.ExpoImage.Avatar
            testID="userAvatarImage"
            style={Style.Object(aviStyle)}
            contentFit=#cover
            source={{uri: thumbnailUri(uri, size)}}
            blurRadius={isBlurred(moderation) ? blurAmount : 0.}
            onLoad
            useAppleWebpCodec=true
          />
    | _ => <Fallback kind shape={Nullable.make(shape)} size />
    }}
    {!Bindings.JsValue.isTruthy(noBorder)
      ? <AvatarReadOnlyUi.MediaInsetBorder style=borderStyle />
      : Bindings.ReactElements.falseNode}
    {Bindings.JsValue.isTruthy(live)
      ? (
          size > 16. && !Bindings.JsValue.isTruthy(hideLiveBadge)
            ? <LiveIndicator size={size > 32. ? #small : #tiny} />
            : Bindings.ReactElements.falseNode
        )
      : falseLikeNode(live)}
    {alert}
  </Bindings.NativeView>
}

let \"UserAvatar" = React.memo(React.component(\"UserAvatar"))
