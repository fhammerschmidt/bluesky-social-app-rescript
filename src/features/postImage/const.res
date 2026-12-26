// The public app identifier is passed in the Instagram story link.
// The preview is one third of the exported 1080x1920 image.
let \"FACEBOOK_APP_ID" = "1462816708729552"
let \"STORY_WIDTH" = 360
let \"STORY_HEIGHT" = 640
let \"STORY_PIXEL_RATIO" = 3
let \"IMAGE_WIDTH" = \"STORY_WIDTH" * \"STORY_PIXEL_RATIO"
let \"IMAGE_HEIGHT" = \"STORY_HEIGHT" * \"STORY_PIXEL_RATIO"

type sky = [#day | #night]
type mode = [#story | #image]
type numbering = ThreadItemPostNumber.numbering

@obj
external makeNumbering: (
  ~opThreadPostIndex: Nullable.t<float>,
  ~opThreadPostCount: Nullable.t<float>,
) => numbering = ""
