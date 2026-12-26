module Style = NativeStyle

type appearance

@obj
external glyph: (
  ~icon: TEMPLATE.icon,
  ~color: string,
  ~gradient: (string, string)=?,
  ~outline: bool=?,
  ~scale: float,
  ~center: (float, float),
  unit,
) => appearance = ""

@obj external imageAppearance: (~image: NativeControls.AssetImage.source) => appearance = ""
@val external requireAsset: string => NativeControls.AssetImage.source = "require"
@get external image: appearance => NativeControls.AssetImage.source = "image"
@get external icon: appearance => TEMPLATE.icon = "icon"
@get external color: appearance => string = "color"
@get external gradient: appearance => Nullable.t<(string, string)> = "gradient"
@get external outline: appearance => Nullable.t<bool> = "outline"
@get external scale: appearance => float = "scale"
@get external center: appearance => (float, float) = "center"
@get_index external appearanceFor: (dict<appearance>, ShareCatalogUi.id) => appearance = ""

/*
 * Logos differ a lot in how much of their 24x24 box they fill, and in how
 * heavy they are: a solid bubble (Messenger) reads bigger than an outline
 * (WhatsApp) with the same bounds. Measured from each logo as the app draws
 * it:
 *
 * - scale: sized so every logo has the same visual weight, taken as the
 *   geometric mean of its bounding box area and its ink area. That shrinks
 *   solid shapes and grows outlines. The longest side is capped at 72% of the
 *   circle so tall or wide shapes don't crowd the edge. The overall size
 *   (about half the circle) is a design call; scale every value to change it.
 * - center: 75% bounding box center, 25% ink centroid, so lopsided shapes
 *   (the WhatsApp and Messenger bubble tails) look centered.
 *
 * Re-measure if a logo changes. Discord and Signal are drawn about 15% under
 * their measured size, Facebook about 25% under and X about 40% under, since
 * at the measured size they read as too big.
 */
let appearances = dict{
  "messages": glyph(
    ~icon=SharePlatformGlyphs.\"MessagesBubble",
    ~color="#34C759",
    ~scale=0.537,
    ~center=(11.83, 12.17),
    (),
  ),
  "whatsapp": glyph(
    ~icon=SvgIconCommunityWhatsApp.\"WhatsApp",
    ~color="#25D366",
    ~scale=0.556,
    ~center=(11.85, 12.18),
    (),
  ),
  "discord": glyph(
    ~icon=SvgIconCommunityDiscord.\"Discord",
    ~color="#5865F2",
    ~scale=0.564,
    ~center=(12.0, 12.0),
    (),
  ),
  "telegram": glyph(
    ~icon=SvgIconCommunityTelegram.\"Telegram",
    ~color="#26A5E4",
    ~scale=0.96,
    ~center=(11.63, 12.45),
    (),
  ),
  "signal": glyph(
    ~icon=SvgIconCommunitySignal.\"Signal",
    ~color="#3A76F0",
    ~scale=0.502,
    ~center=(11.9, 12.18),
    (),
  ),
  "germ": imageAppearance(~image=requireAsset("../../../assets/icons/community/germ_logo.webp")),
  "email": glyph(
    ~icon=SharePlatformGlyphs.\"MailEnvelope",
    ~color="#1E6CF0",
    ~gradient=("#21C4FF", "#1E6CF0"),
    ~scale=0.613,
    ~center=(11.92, 12.01),
    (),
  ),
  "gmail": glyph(
    ~icon=SharePlatformGlyphs.\"GmailColor",
    ~color="#FFFFFF",
    ~outline=true,
    ~scale=0.543,
    ~center=(12.06, 12.0),
    (),
  ),
  "facebook": glyph(
    ~icon=SvgIconCommunityFacebook.\"Facebook",
    ~color="#0866FF",
    ~scale=0.7,
    ~center=(12.0, 14.04),
    (),
  ),
  "messenger": glyph(
    ~icon=SvgIconCommunityMessenger.\"Messenger",
    ~color="#0866FF",
    ~scale=0.506,
    ~center=(11.97, 11.94),
    (),
  ),
  "line": glyph(
    ~icon=SvgIconCommunityLine.\"Line",
    ~color="#06C755",
    ~scale=0.494,
    ~center=(11.91, 11.6),
    (),
  ),
  "snapchat": glyph(
    ~icon=SharePlatformGlyphs.\"SnapchatGhost",
    ~color="#FFFC00",
    ~scale=0.494,
    ~center=(11.99, 12.09),
    (),
  ),
  "reddit": glyph(
    ~icon=SvgIconCommunityReddit.\"Reddit",
    ~color="#FF4500",
    ~scale=0.67,
    ~center=(12.08, 11.86),
    (),
  ),
  "x": glyph(
    ~icon=SvgIconCommunityX.\"X",
    ~color="#000000",
    ~outline=true,
    ~scale=0.44,
    ~center=(11.96, 12.1),
    (),
  ),
  "threads": glyph(
    ~icon=SvgIconCommunityThreads.\"Threads",
    ~color="#000000",
    ~outline=true,
    ~scale=0.525,
    ~center=(11.97, 12.03),
    (),
  ),
}

// The Instagram Story tile isn't part of the platform catalog.
let \"INSTAGRAM_APPEARANCE" = imageAppearance(
  ~image=requireAsset("../../../assets/images/share_instagram.png"),
)

let useSharePlatformLabel = id => {
  let {translate} = Lingui.useLingui()
  switch id {
  | #messages =>
    ShareCatalogUi.isIos
      ? translate(
          Lingui.msg({
            message: "Messages",
            comment: "Share target that opens the iPhone’s Messages app",
            context: "share target",
          }),
        )
      : translate(
          Lingui.msg({
            message: "SMS",
            comment: "Share target on Android that opens the phone’s text messaging app",
          }),
        )
  | #email =>
    translate(
      Lingui.msg({
        message: "Email",
        comment: "Share target that opens the email app, i.e. “send by email”, not “email address”",
        context: "share target",
      }),
    )
  | _ => ShareCatalogUi.getPlatform(id).label
  }
}

type brandProps = {appearance: appearance, gradientId: string, size: float, pressed?: bool}
@get external brandPressed: brandProps => Nullable.t<bool> = "pressed"
type platformProps = {id: ShareCatalogUi.id, size: float, pressed?: bool}
@get external platformPressed: platformProps => Nullable.t<bool> = "pressed"

@obj
external brandProps: (
  ~appearance: appearance,
  ~gradientId: string,
  ~size: float,
  ~pressed: Nullable.t<bool>,
) => brandProps = ""

@obj external iconProps: (~width: float, ~fill: string, ~style: Style.t) => TEMPLATE.iconProps = ""

let \"BrandIcon" = React.component((props: brandProps) => {
  let appearance = props.appearance
  let gradientId = props.gradientId
  let size = props.size
  let pressed = JsValue.isTruthy(brandPressed(props))
  let theme = RescriptUi.useTheme()
  let opacity = pressed ? 0.8 : 1.0
  if JsObject.hasProperty(appearance, "image") {
    <NativeControls.AssetImage
      source={image(appearance)}
      accessibilityIgnoresInvertColors=true
      style={Style.Array([
        RescriptUi.roundedFull,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(size),
            "height": JsValue.toUnknown(size),
            "opacity": JsValue.toUnknown(opacity),
          },
        ),
      ])}
    />
  } else {
    let icon = icon(appearance)
    let color = color(appearance)
    let gradient = gradient(appearance)
    let outline = outline(appearance)
    let iconScale = scale(appearance)
    let center = center(appearance)
    let iconSize = 60.0 * iconScale
    let center = JsArray.babelPair(center)
    let cx = JsArray.pairFirst(center)
    let cy = JsArray.pairSecond(center)
    let border = switch outline {
    | Nullable.Value(true) =>
      Style.Array([RescriptUi.border, Style.Object(theme.atoms.border_contrast_medium)])
    | Value(false) => Style.False
    | Null => Style.Null
    | Undefined => Style.Undefined
    }
    <NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.roundedFull,
        border,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(size),
            "height": JsValue.toUnknown(size),
            "backgroundColor": JsValue.toUnknown(color),
            "opacity": JsValue.toUnknown(opacity),
          },
        ),
      ])}
    >
      {switch gradient {
      | Nullable.Value(gradient) if JsValue.isTruthy(gradient) =>
        <NativeSvg.GradientCanvas
          width=size height=size style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        >
          <NativeSvg.Defs>
            <NativeSvg.LinearGradient id=gradientId x1="0" y1="0" x2="0" y2="1">
              <NativeSvg.Stop
                offset={NativeSvg.Number(0.0)} stopColor={JsArray.pairFirst(gradient)}
              />
              <NativeSvg.Stop
                offset={NativeSvg.Number(1.0)} stopColor={JsArray.pairSecond(gradient)}
              />
            </NativeSvg.LinearGradient>
          </NativeSvg.Defs>
          <NativeSvg.ColoredCircle
            cx={size / 2.0} cy={size / 2.0} r={size / 2.0} fill={`url(#${gradientId})`}
          />
        </NativeSvg.GradientCanvas>
      | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(gradient))
      }}
      {React.jsx(
        icon,
        iconProps(
          ~width=iconSize,
          ~fill="#FFFFFF",
          ~style=Style.Object(
            dict{
              "transform": JsValue.toUnknown([
                dict{"translateX": (12.0 - cx) * iconSize / 24.0},
                dict{"translateY": (12.0 - cy) * iconSize / 24.0},
              ]),
            },
          ),
        ),
      )}
    </NativeView>
  }
})

let \"SharePlatformIcon" = React.component(@directive("'use memo'") (props: platformProps) => {
  let id = props.id
  let size = props.size
  let pressed = platformPressed(props)
  let pressed = pressed === Nullable.undefined ? Nullable.make(false) : pressed
  React.jsx(
    \"BrandIcon",
    brandProps(
      ~appearance=appearanceFor(appearances, id),
      ~gradientId=`share-platform-${(id :> string)}`,
      ~size,
      ~pressed,
    ),
  )
})

let make = \"SharePlatformIcon"

module Brand = {
  let make = \"BrandIcon"
}
