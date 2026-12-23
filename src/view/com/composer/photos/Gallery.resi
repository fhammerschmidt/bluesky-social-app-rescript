type image = ImageAltTextDialog.image

@tag("type")
type action =
  | @as("embed_update_image") UpdateImage({image: image})
  | @as("embed_remove_image") RemoveImage({image: image})

type props = {images: array<image>, dispatch: action => unit}
let \"Gallery": React.component<props>
