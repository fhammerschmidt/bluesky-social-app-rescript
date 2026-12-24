type gradientOptions = {colors: array<string>, start: (float, float), end: (float, float)}
type gradient = {@as("type") kind: [#linear], options: gradientOptions}
type outerEye = {borderRadius: float, color: string}
type innerEye = {color: string}
type eyes<'eye> = {topLeft: 'eye, topRight: 'eye, bottomLeft: 'eye}
type uri = {uri: string}

// Metro's native static asset IDs are numbers; an SVG image can also receive
// a URL source object. These constructors leave their JavaScript values intact.
@unboxed
type href = Uri(uri) | Asset(float)

@val external requireAsset: string => float = "require"

type logo = {hidePieces: bool, padding: float, scale: float, href: href}

type props = {
  data: string,
  style: NativeStyle.t,
  pieceSize: float,
  padding: float,
  pieceBorderRadius: float,
  gradient: gradient,
  outerEyesOptions: eyes<outerEye>,
  innerEyesOptions: eyes<innerEye>,
  logo: logo,
}

@module("react-native-qrcode-styled") external make: React.component<props> = "default"

type piece = {x: float, y: float, pieceSize: float, bitMatrix: array<array<float>>}

module Custom = {
  type props = {
    data: string,
    style: NativeStyle.t,
    onChangeSize: float => unit,
    viewBox: string,
    pieceSize: float,
    errorCorrectionLevel: [#Q],
    gradient: gradient,
    renderCustomPieceItem: piece => React.element,
  }

  @module("react-native-qrcode-styled") external make: React.component<props> = "default"
}

// The styled QR library also accepts four corner radii and a simple,
// unshaded eye configuration without a gradient.
module Rounded = {
  type outerEye = {borderRadius: array<float>, color: string}
  type innerEyes = {borderRadius: float}
  type area = {x: float, y: float, width: float, height: float}

  type logo = {
    href: href,
    onChange?: Nullable.t<area> => unit,
    padding: float,
    scale?: float,
    hidePieces: bool,
  }

  type props = {
    data: string,
    style: NativeStyle.t,
    pieceSize: float,
    padding: float,
    pieceBorderRadius: float,
    outerEyesOptions: eyes<outerEye>,
    innerEyesOptions: innerEyes,
    logo: logo,
  }

  @module("react-native-qrcode-styled") external make: React.component<props> = "default"
}
