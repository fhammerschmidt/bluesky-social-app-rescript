module U = SubtitleUi
module Ui = RescriptUi
module V = Bindings.JsValue
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module A = AltTextUi
let \"MAX_ALT_TEXT" = U.maxAltTextValue
let maxNumCaptions = 1

type select = {value: string}
@get external target: JsxEvent.Form.t => select = "target"

module Row = {
  @react.component
  let make = (
    ~language,
    ~file: U.file,
    ~otherLanguages: array<U.language>,
    ~setCaptions: (array<U.track> => array<U.track>) => unit,
    ~style,
  ) => {
    let l = Lingui.useLingui().translate
    let t = Ui.useTheme()
    let handleValueChange = React.useCallback2(lang => {
      if V.isTruthy(lang) {
        setCaptions(subs =>
          subs->Array.map(
            (s: U.track) => s.lang == language ? {ComposerVideoTypes.lang, file: s.file} : s,
          )
        )
      }
    }, (setCaptions, language))
    <View
      style={Style.Array([
        Ui.flexRow,
        InviteTextButtonUi.justifyBetween,
        U.pyMd,
        U.pxLg,
        U.roundedMd,
        U.gapMd,
        style,
      ])}
    >
      <View style={Style.Array([Ui.flex1, Ui.gapXs, Ui.justifyCenter])}>
        <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
          {language == ""
            ? React.jsx(
                SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
                dict{
                  "style": V.toUnknown(Ui.flexShrink0),
                  "fill": V.toUnknown(t.palette->A.negative500),
                  "size": V.toUnknown("sm"),
                },
              )
            : React.jsx(
                SvgIconPageText.\"PageText_Stroke2_Corner0_Rounded",
                dict{
                  "style": V.toUnknown(Style.Array([Style.Object(t.atoms.text), Ui.flexShrink0])),
                  "size": V.toUnknown("sm"),
                },
              )}
          <Ui.Text
            style={Style.Array([Ui.flex1, Ui.leadingSnug, Ui.fontSemiBold, U.mb2xs])}
            numberOfLines=1.
          >
            {React.string(file->Bindings.ExpoFileSystem.browserName)}
          </Ui.Text>
          <select
            value=language
            onChange={evt => handleValueChange((evt->target).value)}
            style={U.selectStyle}
          >
            <option value="" disabled=true selected=true hidden=true>
              {Lingui.trans(Lingui.msg({message: "Select language..."}))}
            </option>
            {otherLanguages
            ->Array.map((lang: U.language) =>
              <option key={U.langCode(lang)} value={U.langCode(lang)}>
                {React.string(`${lang.name} (${U.langCode(lang)})`)}
              </option>
            )
            ->React.array}
          </select>
        </View>
      </View>
      <U.Button
        label={l(Lingui.msg({message: "Remove caption file"}))}
        size=#tiny
        shape=#round
        variant=#outline
        color=#secondary
        onPress={() => setCaptions(subs => subs->Array.filter((s: U.track) => s.lang != language))}
        style={Style.Array([U.mlSm])}
      >
        <U.ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
      </U.Button>
    </View>
  }
}

module Inner = {
  @react.component
  let make = (
    ~defaultAltText,
    ~saveAltText,
    ~captions: array<U.track>,
    ~setCaptions: (array<U.track> => array<U.track>) => unit,
  ) => {
    let control = U.useDialogContext()
    let l = Lingui.useLingui().translate
    let t = Ui.useTheme()
    let {primaryLanguage} = U.useLanguagePrefs()
    let (altText, setAltText) = A.useStringState(defaultAltText)
    let handleSelectFile = React.useCallback2(file =>
      setCaptions(subs =>
        [
          ...subs,
          {
            ComposerVideoTypes.lang: subs->Array.some((s: U.track) => s.lang == primaryLanguage)
              ? ""
              : primaryLanguage,
            file,
          },
        ]
      )
    , (setCaptions, primaryLanguage))
    let subtitleMissingLanguage = captions->Array.some(sub => sub.lang == "")
    let isOverMaxLength = U.isOverMaxGraphemeCount({text: altText, maxCount: \"MAX_ALT_TEXT"})
    <A.ScrollableInner label={l(Lingui.msg({message: "Video settings"}))}>
      <View style={U.gapMd}>
        <Ui.Text style={U.titleStyle}>{Lingui.trans(Lingui.msg({message: "Alt text"}))}</Ui.Text>
        <U.TextRoot isInvalid=isOverMaxLength>
          <U.DialogInput
            label={l(Lingui.msg({message: "Alt text"}))}
            placeholder={l(Lingui.msg({message: "Add alt text (optional)"}))}
            value=altText
            onChangeText=setAltText
            maxLength={\"MAX_ALT_TEXT" *. 10.}
            multiline=true
            style={Style.Object(dict{"maxHeight": V.toUnknown(300.)})}
            numberOfLines=3.
            onKeyPress={e => {
              let {A.nativeEvent: nativeEvent} = e
              if AddMembersFlowUi.isWeb && Ime.isIMEComposing(V.toUnknown(nativeEvent)) {
                ()
              } else if nativeEvent->A.key == "Escape" {
                control->BadgeUi.close
              } else if (
                AddMembersFlowUi.isWeb &&
                nativeEvent->A.key == "Enter" &&
                ((A.has(nativeEvent, "ctrlKey") && V.isTruthy(nativeEvent->A.ctrlKey)) ||
                  (A.has(nativeEvent, "metaKey") && V.isTruthy(nativeEvent->A.metaKey)))
              ) {
                e->A.preventDefault
                e->A.stopPropagation
                if !isOverMaxLength {
                  saveAltText(altText)
                  control->BadgeUi.close
                }
              }
            }}
          />
        </U.TextRoot>
        {isOverMaxLength
          ? <Ui.Text
              style={Style.Array([
                U.textMd,
                Style.Object(dict{"color": V.toUnknown(t.palette->A.negative500)}),
                Ui.leadingSnug,
                U.mtMd,
              ])}
            >
              {Lingui.trans(
                Lingui.msg({
                  message: U.pluralOther(
                    \"MAX_ALT_TEXT",
                    {other: "Alt text must be less than # characters."},
                  ),
                }),
              )}
            </Ui.Text>
          : React.null}
        {AddMembersFlowUi.isWeb
          ? <>
              <View
                style={Style.Array([U.borderT, U.wFull, t.atoms->U.borderContrastMedium, U.myMd])}
              />
              <Ui.Text style={U.titleStyle}>
                {Lingui.trans(Lingui.msg({message: "Captions (.vtt)"}))}
              </Ui.Text>
              {React.jsx(
                SubtitleFilePicker.\"SubtitleFilePicker",
                {
                  onSelectFile: handleSelectFile,
                  disabled: subtitleMissingLanguage || captions->Array.length >= maxNumCaptions,
                },
              )}
              <View>
                {captions
                ->Array.mapWithIndex((subtitle, i) =>
                  <Row
                    key={subtitle.lang}
                    language={subtitle.lang}
                    file={subtitle.file}
                    setCaptions
                    otherLanguages={U.languages->Array.filter(lang =>
                      U.langCode(lang) == subtitle.lang ||
                        !(captions->Array.some(s => s.lang == U.langCode(lang)))
                    )}
                    style={Style.Array([
                      i->Int.mod(2) == 0 ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
                    ])}
                  />
                )
                ->React.array}
              </View>
              {subtitleMissingLanguage
                ? <Ui.Text
                    style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])}
                  >
                    {Lingui.trans(
                      Lingui.msg({
                        message: "Ensure you have selected a language for each caption file.",
                      }),
                    )}
                  </Ui.Text>
                : React.null}
            </>
          : React.null}
        <View style={Ui.web(Style.Array([Ui.flexRow, U.justifyEnd]))}>
          <U.Button
            label={l(Lingui.msg({message: "Done"}))}
            size={AddMembersFlowUi.isWeb ? #small : #large}
            color=#primary
            variant=#solid
            onPress={() => {
              saveAltText(altText)
              control->BadgeUi.close
            }}
            style={U.mtLg}
            disabled=isOverMaxLength
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Done"}))}</BadgeUi.ButtonText>
          </U.Button>
        </View>
      </View>
      {React.jsx(A.dialogClose, dict{})}
    </A.ScrollableInner>
  }
}

let \"SubtitleDialogBtn" = (props: U.dialogProps) => {
  let control = BadgeUi.useDialogControl()
  let l = Lingui.useLingui().translate
  <View style={Style.Array([Ui.flexRow, U.myXs])}>
    <U.Button
      label={AddMembersFlowUi.isWeb
        ? l(Lingui.msg({message: "Captions & alt text"}))
        : l(Lingui.msg({message: "Alt text"}))}
      accessibilityHint={AddMembersFlowUi.isWeb
        ? l(Lingui.msg({message: "Opens captions and alt text dialog"}))
        : l(Lingui.msg({message: "Opens alt text dialog"}))}
      size=#small
      color=#secondary
      variant=#ghost
      onPress={() => {
        if Bindings.NativeApi.Keyboard.isVisible() {
          Bindings.NativeApi.Keyboard.dismiss()
        }
        control->BadgeUi.openDialog
      }}
    >
      <U.ButtonIcon icon={SvgIconCC.\"CC_Stroke2_Corner0_Rounded"} />
      <BadgeUi.ButtonText>
        {AddMembersFlowUi.isWeb
          ? Lingui.trans(Lingui.msg({message: "Captions & alt text"}))
          : Lingui.trans(Lingui.msg({message: "Alt text"}))}
      </BadgeUi.ButtonText>
    </U.Button>
    <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
      {React.jsx(A.dialogHandle, dict{})}
      <Inner
        defaultAltText={props.defaultAltText}
        saveAltText={props.saveAltText}
        captions={props.captions}
        setCaptions={props.setCaptions}
      />
    </BadgeUi.DialogOuter>
  </View>
}

let \"SubtitleDialogBtn" = React.component(\"SubtitleDialogBtn")
