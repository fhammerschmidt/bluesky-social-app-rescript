module View = Bindings.NativeView
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
// Expo Metro treats this unused typed import exactly like the original CSS
// side-effect import. No stylesheet exports are accessed.
@module("react-image-crop/dist/ReactCrop.css") external stylesheet: unknown = "default"
let _ = stylesheet

type image = ImageAltTextDialog.image

type props = {
  control: BadgeUi.dialogControl,
  image?: image,
  onChange: image => unit,
  aspectRatio?: float,
  circularCrop?: bool,
}

type source = {id: string, path: string, width: float, height: float}
type cropArea = {originX: float, originY: float, width: float, height: float}
type transform = {crop: option<cropArea>}
type percentCrop = {@as("unit") unit_: [#"%"], x: float, y: float, width: float, height: float}
type save = {save: unit => promise<unit>}
@get external source: image => source = "source"
@get external manips: image => Nullable.t<transform> = "manips"

@module("#/state/gallery")
external manipulateImage: (image, transform) => promise<image> = "manipulateImage"

@module("react") external useBoolState: bool => (bool, bool => unit) = "useState"

@module("react")
external useCropState: option<percentCrop> => (option<percentCrop>, percentCrop => unit) =
  "useState"

@module("react")
external useSaveHandle: (
  React.ref<Null.t<save>>,
  unit => save,
  array<unit => promise<unit>>,
) => unit = "useImperativeHandle"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@module("#/alf") @scope("atoms") external mxAuto: Style.t = "mx_auto"
@module("#/alf") @scope("atoms") external border: Style.t = "border"
@module("#/alf") @scope("atoms") external roundedXs: Style.t = "rounded_xs"
@module("#/alf") @scope("atoms") external overflowHidden: Style.t = "overflow_hidden"
@module("#/alf") @scope("atoms") external fixed: Style.t = "fixed"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
@module("#/alf") @scope("atoms") external textMd: Style.t = "text_md"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module DialogOuter = {
  type options = {alignCenter: bool}
  type props = {control: BadgeUi.dialogControl, webOptions: options, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogInner = {
  type props = {label: string, header: React.element, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "Inner"
}

module Header = {
  type props = {
    renderLeft: unit => React.element,
    renderRight: unit => React.element,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Header"
}

module HeaderText = {
  type props = {children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "HeaderText"
}

module ButtonText = {
  type props = {children: React.element, style: Style.t}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module Button = {
  type props<'a> = {
    label: string,
    disabled: bool,
    onPress: unit => 'a,
    size: [#small],
    color: [#primary],
    variant: [#ghost],
    style: Style.t,
    testID: string,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'a>> = "Button"
}

module Crop = {
  type props = {
    crop: option<percentCrop>,
    aspect: option<float>,
    circularCrop: bool,
    onChange: (unknown, percentCrop) => unit,
    className: string,
    onDragStart: unit => unit,
    onDragEnd: unit => unit,
    children: React.element,
  }

  @module("react-image-crop") external make: React.component<props> = "default"
}

let initialCrop = (source: source, manips: Nullable.t<transform>) =>
  switch manips->Nullable.toOption->Option.flatMap(m => m.crop) {
  | Some(area) if V.isTruthy(area) =>
    Some({
      unit_: #"%",
      x: area.originX /. source.width *. 100.,
      y: area.originY /. source.height *. 100.,
      width: area.width /. source.width *. 100.,
      height: area.height /. source.height *. 100.,
    })
  | _ => None
  }

module EditInner = {
  @react.component
  let make = (~image, ~onChange, ~saveRef, ~circularCrop=false, ~aspectRatio=?) => {
    let t = Ui.useTheme()
    let (dragging, setDragging) = useBoolState(false)
    let control = useDialogContext()
    let source = image->source
    let (crop, setCrop) = useCropState(initialCrop(source, image->manips))
    let onPressSubmit = React.useCallback5(async () => {
      let cropArea = switch crop {
      | Some(crop) if (V.isTruthy(crop.width) ? crop.width : crop.height) != 0. =>
        Some({
          originX: crop.x *. source.width /. 100.,
          originY: crop.y *. source.height /. 100.,
          width: crop.width *. source.width /. 100.,
          height: crop.height *. source.height /. 100.,
        })
      | _ => None
      }
      let result = await manipulateImage(image, {crop: cropArea})
      control->BadgeUi.closeThen(() => onChange(result))
    }, (crop, image, source, control, onChange))
    useSaveHandle(saveRef, () => {save: onPressSubmit}, [onPressSubmit])
    <View
      style={Style.Array([
        mxAuto,
        border,
        Style.Object(t.atoms.border_contrast_low),
        roundedXs,
        overflowHidden,
        Ui.alignCenter,
      ])}
    >
      <Crop
        crop
        aspect=aspectRatio
        circularCrop
        onChange={(_, percentCrop) => setCrop(percentCrop)}
        className="ReactCrop--no-animate"
        onDragStart={() => setDragging(true)}
        onDragEnd={() => setDragging(false)}
      >
        <img src={source.path} style={{maxHeight: "50vh"}} />
      </Crop>
      {dragging ? <View style={Style.Array([fixed, inset0])} /> : React.null}
    </View>
  }
}

module Inner = {
  @react.component
  let make = (~control, ~image=?, ~onChange, ~circularCrop=?, ~aspectRatio=?) => {
    let l = Lingui.useLingui().translate
    let (pending, setPending) = useBoolState(false)
    let saveRef = React.useRef(Null.null)
    let cancelButton = React.useCallback3(() =>
      <Button
        label={l(Lingui.msg({message: "Cancel"}))}
        disabled=pending
        onPress={() => control->BadgeUi.close}
        size=#small
        color=#primary
        variant=#ghost
        style={Style.Array([Ui.roundedFull])}
        testID="cropImageCancelBtn"
      >
        <ButtonText style={Style.Array([textMd])}>
          {Lingui.trans(Lingui.msg({message: "Cancel"}))}
        </ButtonText>
      </Button>
    , (control, l, pending))
    let saveButton = React.useCallback2(() =>
      <Button
        label={l(Lingui.msg({message: "Save"}))}
        onPress={async () => {
          setPending(true)
          // Await even when no editor is mounted, matching optional save's asynchronous boundary.
          await (
            switch saveRef.current {
            | Null.Value(value) => value.save()
            | _ => Promise.resolve()
            }
          )

          setPending(false)
        }}
        disabled=pending
        size=#small
        color=#primary
        variant=#ghost
        style={Style.Array([Ui.roundedFull])}
        testID="cropImageSaveBtn"
      >
        <ButtonText style={Style.Array([textMd])}>
          {Lingui.trans(Lingui.msg({message: "Save"}))}
        </ButtonText>
        {pending ? <SubtitleUi.ButtonIcon icon=loaderIcon /> : React.null}
      </Button>
    , (l, pending))
    <DialogInner
      label={l(Lingui.msg({message: "Edit image"}))}
      header={<Header renderLeft=cancelButton renderRight=saveButton>
        <HeaderText>{Lingui.trans(Lingui.msg({message: "Edit image"}))}</HeaderText>
      </Header>}
    >
      {switch image {
      | Some(image) if V.isTruthy(image) =>
        <EditInner key={(image->source).id} image onChange saveRef ?circularCrop ?aspectRatio />
      | _ => React.null
      }}
    </DialogInner>
  }
}

let \"EditImageDialog" = (props: props) =>
  <DialogOuter control={props.control} webOptions={{alignCenter: true}}>
    {React.jsx(AltTextUi.dialogHandle, dict{})}
    <Inner
      control={props.control}
      image=?{props.image}
      onChange={props.onChange}
      circularCrop=?{props.circularCrop}
      aspectRatio=?{props.aspectRatio}
    />
  </DialogOuter>

let \"EditImageDialog" = React.component(\"EditImageDialog")
