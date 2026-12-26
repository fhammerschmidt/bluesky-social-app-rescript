module U = AltTextUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module V = JsValue
module Lingui = Bindings.Lingui
type image = dict<unknown>
type imageSource = {path: string, width: float, height: float}
@get external alt: image => string = "alt"
@get external getSource: image => imageSource = "source"
@get external transformed: image => Nullable.t<imageSource> = "transformed"

type props = {
  control: BadgeUi.dialogControl,
  image: image,
  onChange: image => unit,
  sourceViewTag?: float,
}

module Inner = {
  @react.component
  let make = (~onChangeText, ~control, ~image) => {
    let (altText, setAltText) = U.useStringState(image->alt)
    let {translate: l, i18n} = Lingui.useLingui()
    let t = Ui.useTheme()
    let source = switch image->transformed {
    | Nullable.Value(source) => source
    | _ => image->getSource
    }
    let imageStyle = Style.Object(
      dict{
        "width": V.toUnknown("100%"),
        "aspectRatio": V.toUnknown(U.max(1., source.width /. source.height)),
        "borderRadius": V.toUnknown(8.),
      },
    )
    <U.ScrollableInner label={l(Lingui.msg({message: "Add alt text"}))}>
      <View>
        {AddMembersFlowUi.isWeb
          ? <Ui.Text
              style={Style.Array([
                U.text2xl,
                Ui.fontSemiBold,
                Ui.leadingTight,
                InitiateChatFlowUi.pbSm,
              ])}
            >
              {Lingui.trans(Lingui.msg({message: "Add alt text"}))}
            </Ui.Text>
          : React.null}
        <View
          style={Style.Array([
            Style.Object(t.atoms->U.bgContrast50),
            Lists.roundedSm,
            Ui.overflowHidden,
          ])}
        >
          <U.Image
            style=imageStyle
            source={{
              uri: (
                switch image->transformed {
                | Nullable.Value(source) => source
                | _ => image->getSource
                }
              ).path,
            }}
            contentFit=#contain
            accessible=true
            accessibilityIgnoresInvertColors=true
            enableLiveTextInteraction=true
            autoplay=false
          />
        </View>
      </View>
      <View style={Style.Array([Ui.mtMd, Ui.gapMd])}>
        <View style={Style.Array([Ui.gapSm])}>
          <View
            style={Style.Array([Ui.relative, Style.Object(dict{"width": V.toUnknown("100%")})])}
          >
            <U.LabelText>{Lingui.trans(Lingui.msg({message: "Descriptive alt text"}))}</U.LabelText>
            <U.Root>
              <U.Input
                label={l(Lingui.msg({message: "Alt text"}))}
                onChangeText={text => {
                  setAltText(text)
                  onChangeText(text)
                }}
                value=altText
                multiline=true
                autoFocus=true
                scrollEnabled=false
                onKeyPress={e => U.handleAltKey(e, control, false)}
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
              disabled={altText === image->alt}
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
      {React.jsx(U.dialogClose, dict{})}
    </U.ScrollableInner>
  }
}

let \"ImageAltTextDialog" = ({control, image, onChange, ?sourceViewTag}: props) => {
  let editedAltText = React.useRef(Null.null)
  <U.ImageOuter
    control
    onClose={() =>
      switch editedAltText.current {
      | Null.Value(text) =>
        onChange(dict{...image, "alt": V.toUnknown(U.enforceLen(text, U.\"MAX_ALT_TEXT", true))})
        editedAltText.current = Null.null
      | Null.Null => ()
      }}
    nativeOptions={{fullHeight: true, sourceViewTag}}
  >
    {React.jsx(U.dialogHandle, dict{})}
    <Inner control image onChangeText={text => editedAltText.current = Null.make(text)} />
  </U.ImageOuter>
}

let \"ImageAltTextDialog" = React.component(\"ImageAltTextDialog")

let make = \"ImageAltTextDialog"
