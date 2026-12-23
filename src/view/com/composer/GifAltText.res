module U = AltTextUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
type props = {gif: GifPickerTypes.gif, altText: string, onSubmit: string => unit}

type loadedProps = {
  vendorAltText: string,
  altText: string,
  onSubmit: string => unit,
  params: EmbedPlayer.params,
  thumb: option<string>,
}

type thumbSource = {path: string}
type thumb = {source: thumbSource}
type resolved = {description: Nullable.t<string>, uri: string, thumb: Nullable.t<thumb>}
type resolveResult = {data: Nullable.t<resolved>}

@module("#/state/queries/resolve-link")
external useResolveGifQuery: GifPickerTypes.gif => resolveResult = "useResolveGifQuery"

module Inner = {
  @react.component
  let make = (
    ~vendorAltText,
    ~initialAltText,
    ~onChange,
    ~control,
    ~params,
    ~thumb: option<string>,
  ) => {
    let (altText, setAltText) = U.useStringState(initialAltText)
    let t = Ui.useTheme()
    let {translate: l, i18n} = Lingui.useLingui()
    <U.ScrollableInner label={l(Lingui.msg({message: "Add alt text"}))}>
      <View style={U.flexColReverse}>
        <View style={Style.Array([Ui.mtMd, Ui.gapMd])}>
          <View style={Style.Array([Ui.gapSm])}>
            <View style={Style.Array([Ui.relative])}>
              <U.LabelText>
                {Lingui.trans(Lingui.msg({message: "Descriptive alt text"}))}
              </U.LabelText>
              <U.Root>
                <U.Input
                  label={l(Lingui.msg({message: "Alt text"}))}
                  placeholder=vendorAltText
                  onChangeText={text => {
                    setAltText(text)
                    onChange(text)
                  }}
                  value=altText
                  multiline=true
                  autoFocus=true
                  scrollEnabled=false
                  onKeyPress={e => U.handleAltKey(e, control, true)}
                />
              </U.Root>
            </View>
            {Int.toFloat(altText->String.length) > U.\"MAX_ALT_TEXT"
              ? U.truncationWarning(t, i18n)
              : React.null}
          </View>
          {React.jsx(
            AltTextCounterWrapper.\"AltTextCounterWrapper",
            {
              altText,
              children: <U.SaveButton
                label={l(Lingui.msg({message: "Save"}))}
                size=#large
                color=#primary
                variant=#solid
                onPress={() => control->BadgeUi.close}
                style={Style.Array([DmProfilePickerUi.flexGrow])}
              >
                <DmRequestListUi.ButtonText>
                  {Lingui.trans(Lingui.msg({message: "Save"}))}
                </DmRequestListUi.ButtonText>
              </U.SaveButton>,
            },
          )}
        </View>
        <View>
          <Ui.Text
            style={Style.Array([
              U.text2xl,
              Ui.fontSemiBold,
              Ui.leadingTight,
              InitiateChatFlowUi.pbSm,
            ])}
          >
            {Lingui.trans(Lingui.msg({message: "Add alt text"}))}
          </Ui.Text>
          <U.GifEmbed
            thumb altText isPreferredAltText=true params hideAlt=true minMobileAspectRatio=1.
          />
        </View>
      </View>
      {React.jsx(U.dialogClose, dict{})}
    </U.ScrollableInner>
  }
}

let \"GifAltTextDialogLoaded" = (
  {vendorAltText, altText, onSubmit, params, thumb}: loadedProps,
) => {
  let control = BadgeUi.useDialogControl()
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let editedAltText = React.useRef(Null.null)
  let initialAltText = altText != "" ? altText : vendorAltText
  <>
    <U.Touchable
      testID="altTextButton"
      accessibilityRole=#button
      accessibilityLabel={l(Lingui.msg({message: "Add alt text"}))}
      accessibilityHint=""
      hitSlop=U.hitslop10
      onPress={control->U.rawOpen}
      style={Style.Array([
        Ui.absolute,
        Style.Object(dict{"top": V.toUnknown(8.), "left": V.toUnknown(8.)}),
        Style.Object(dict{"borderRadius": V.toUnknown(6.)}),
        U.plXs,
        Ui.prSm,
        U.py2xs,
        Ui.flexRow,
        Ui.gapXs,
        Ui.alignCenter,
        Style.Object(dict{"backgroundColor": V.toUnknown("rgba(0, 0, 0, 0.75)")}),
      ])}
    >
      {altText != ""
        ? React.jsx(
            SvgIconCheck.\"Check_Stroke2_Corner0_Rounded",
            dict{
              "size": V.toUnknown("xs"),
              "fill": V.toUnknown(t.palette->U.white),
              "style": V.toUnknown(DmProfilePickerUi.mlXs),
            },
          )
        : React.jsx(
            SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded",
            dict{"size": V.toUnknown("sm"), "fill": V.toUnknown(t.palette->U.white)},
          )}
      <U.AccessibleText
        style={Style.Array([
          Ui.fontSemiBold,
          Style.Object(dict{"color": V.toUnknown(t.palette->U.white)}),
        ])}
        accessible=false
      >
        {Lingui.trans(Lingui.msg({message: "ALT"}))}
      </U.AccessibleText>
    </U.Touchable>
    <U.Admonition kind=#info style={Style.Array([U.mtSm])}>
      {Lingui.trans(
        Lingui.msg({
          message: "Alt text describes images for blind and low-vision users, and helps give context to everyone.",
        }),
      )}
    </U.Admonition>
    <U.Outer
      control
      onClose={() => {
        let next = editedAltText.current->Null.toOption->Option.getOr(initialAltText)
        editedAltText.current = Null.null
        onSubmit(U.enforceLen(next, U.\"MAX_ALT_TEXT", true))
      }}
      nativeOptions={{fullHeight: true}}
    >
      {React.jsx(U.dialogHandle, dict{})}
      <Inner
        vendorAltText
        initialAltText
        onChange={text => editedAltText.current = Null.make(text)}
        thumb
        control
        params
      />
    </U.Outer>
  </>
}

let \"GifAltTextDialogLoaded" = React.component(\"GifAltTextDialogLoaded")

let \"GifAltTextDialog" = ({gif, altText, onSubmit}: props) => {
  let {data} = useResolveGifQuery(gif)
  let vendorAltText = GifDescription.parseAltFromGIFDescription(
    data
    ->Nullable.toOption
    ->Option.flatMap(data => data.description->Nullable.toOption)
    ->Option.getOr(""),
  ).alt
  switch data {
  | Nullable.Value(data) =>
    switch EmbedPlayer.parseEmbedPlayerFromUrl(data.uri) {
    | Some(params) =>
      React.jsx(
        \"GifAltTextDialogLoaded",
        {
          altText,
          vendorAltText,
          thumb: data.thumb->Nullable.toOption->Option.map(thumb => thumb.source.path),
          params,
          onSubmit,
        },
      )
    | None => React.null
    }
  | _ => React.null
  }
}

let \"GifAltTextDialog" = React.component(\"GifAltTextDialog")
