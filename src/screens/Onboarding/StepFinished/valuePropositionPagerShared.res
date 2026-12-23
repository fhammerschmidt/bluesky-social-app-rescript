module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

type props = {step: int, setStep: int => unit, avatarUri?: string}
type text = {title: string, description: string, alt: string}

let useValuePropText = step => {
  let {translate: l} = Lingui.useLingui()
  [
    {
      title: l(Lingui.msgTag`Free your feed`),
      description: l(
        Lingui.msgTag`No more doomscrolling junk-filled algorithms. Find feeds that work for you, not against you.`,
      ),
      alt: l(
        Lingui.msgTag`A collection of popular feeds you can find on Bluesky, including News, Booksky, Game Dev, Blacksky, and Fountain Pens`,
      ),
    },
    {
      title: l(Lingui.msgTag`Find your people`),
      description: l(
        Lingui.msgTag`Ditch the trolls and clickbait. Find real people and conversations that matter to you.`,
      ),
      alt: l(
        Lingui.msgTag`Your profile picture surrounded by concentric circles of other users' profile pictures`,
      ),
    },
    {
      title: l(Lingui.msgTag`Forget the noise`),
      description: l(
        Lingui.msgTag`No ads, no invasive tracking, no engagement traps. Bluesky respects your time and attention.`,
      ),
      alt: l(
        Lingui.msgTag`An illustration of several Bluesky posts alongside repost, like, and comment icons`,
      ),
    },
  ]->Array.getUnsafe(step)
}

@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@get external themeName: Ui.theme => [#light | #dim | #dark] = "name"
type asset = Bindings.ExpoImage.asset
@module("./images") external prop1: dict<asset> = "PROP_1"
@module("./images") external prop2: dict<asset> = "PROP_2"
@module("./images") external prop3: dict<asset> = "PROP_3"

let images = (theme: Ui.theme) => {
  let name = (themeName(theme) :> string)
  [prop1->Dict.getUnsafe(name), prop2->Dict.getUnsafe(name), prop3->Dict.getUnsafe(name)]
}

module Dot = {
  type props = {active: bool}

  let make = React.component(({active}: props) => {
    let t = Ui.useTheme()
    <View
      style={Style.Array([
        Ui.roundedFull,
        Style.Object(dict{"width": V.toUnknown(8), "height": V.toUnknown(8)}),
        active
          ? Style.Object(dict{"backgroundColor": V.toUnknown(t.palette.primary_500)})
          : Style.Object(bgContrast50(t.atoms)),
      ])}
    />
  })
}

@module("#/alf") @scope("atoms") external relative: Style.t = "relative"
@module("#/alf") @scope("atoms") external pointerEventsNone: Style.t = "pointer_events_none"
@module("#/alf") @scope("atoms") external aspectSquare: Style.t = "aspect_square"
@module("#/alf") @scope("atoms") external mt4xl: Style.t = "mt_4xl"
@module("#/alf") @scope("atoms") external gap2xl: Style.t = "gap_2xl"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"
@module("#/alf") @scope("atoms") external text3xl: Style.t = "text_3xl"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope(("tokens", "space")) external spaceXl: float = "xl"

let pictureStyle = () => Style.Array([
  relative,
  Ui.alignCenter,
  Ui.justifyCenter,
  pointerEventsNone,
])

let avatarStyle = () => {
  let size = Float.toString(80. /. 393. *. 100.) ++ "%"
  Style.Array([
    Ui.z10,
    Ui.absolute,
    Ui.roundedFull,
    Style.Object(dict{"width": V.toUnknown(size), "height": V.toUnknown(size)}),
  ])
}

let textStyle = () => Style.Array([fontBold, text3xl, Ui.textCenter])

let descriptionStyle = (theme: Ui.theme) => Style.Array([
  Style.Object(theme.atoms.text_contrast_medium),
  Ui.textMd,
  Ui.leadingSnug,
  Ui.textCenter,
])

let dots = step =>
  <View style={Style.Array([Ui.flexRow, Ui.gapSm])}>
    <Dot active={step == 0} />
    <Dot active={step == 1} />
    <Dot active={step == 2} />
  </View>
