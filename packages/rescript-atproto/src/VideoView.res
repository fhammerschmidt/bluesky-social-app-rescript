// Open app.bsky.embed.video.View. The lexicon allows future presentation strings.
type t
@get external cid: t => string = "cid"
@get external playlist: t => string = "playlist"
@get external alt: t => option<string> = "alt"
@get external thumbnail: t => option<string> = "thumbnail"
@get external presentation: t => option<string> = "presentation"
type aspectRatio = {width: float, height: float}
@get external aspectRatio: t => option<aspectRatio> = "aspectRatio"
@get @return(nullable) external aspectRatioOrAbsent: t => option<aspectRatio> = "aspectRatio"

@get @return(nullable) external aspectWidth: aspectRatio => option<float> = "width"
@get @return(nullable) external aspectHeight: aspectRatio => option<float> = "height"
