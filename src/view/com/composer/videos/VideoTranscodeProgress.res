module U = VideoComposerUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle

type props = {asset: U.asset, progress: float, clear: unit => unit}

let \"VideoTranscodeProgress" = ({asset, progress, clear}: props) => {
  let t = Ui.useTheme()
  <View style={Style.Array([U.ptXs])}>
    <U.ConstrainedImage aspectRatio={U.aspectRatio(asset)} minMobileAspectRatio={14. /. 9.}>
      <View style={Style.Array([Ui.flex1, t.atoms->U.bgContrast50, U.roundedMd, U.overflowHidden])}>
        {React.jsx(
          VideoTranscodeBackdrop.\"VideoTranscodeBackdrop",
          {uri: asset->Bindings.ExpoImagePicker.uri},
        )}
        <View
          style={Style.Array([
            Ui.flex1,
            Ui.alignCenter,
            Ui.justifyCenter,
            U.gapLg,
            U.absolute,
            U.inset0,
          ])}
        >
          <CharProgress.ProgressPie
            size=48.
            borderWidth=3.
            borderColor={t.atoms.text->Ui.color}
            color={t.atoms.text->Ui.color}
            progress
          />
        </View>
        <U.RemoveBtn onRemove=clear />
      </View>
    </U.ConstrainedImage>
  </View>
}

let \"VideoTranscodeProgress" = React.component(\"VideoTranscodeProgress")
