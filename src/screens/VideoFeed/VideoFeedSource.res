type authorFilter = [
  | #posts_with_replies
  | #posts_and_replies_only
  | #posts_no_replies
  | #posts_and_author_threads
  | #posts_with_media
  | #posts_with_video
]

@tag("type")
type t =
  | @as("feedgen")
  Feedgen({
      uri: string,
      sourceInterstitial: [#discover | #explore | #none],
      initialPostUri?: string,
      followingV2?: bool,
    })
  | @as("author") Author({did: string, filter: authorFilter, initialPostUri?: string})

@get external kind: t => string = "type"
// The header hides for any present value, including #none, on raw route input.
@get external sourceInterstitial: t => option<[#discover | #explore | #none]> = "sourceInterstitial"
