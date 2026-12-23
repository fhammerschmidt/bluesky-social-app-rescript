type props = {
  control: BadgeUi.dialogControl,
  image?: ImageAltTextDialog.image,
  onChange: ImageAltTextDialog.image => unit,
  aspectRatio?: float,
  circularCrop?: bool,
}

let \"EditImageDialog": React.component<props>
