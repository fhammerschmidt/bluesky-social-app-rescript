type outcome = [#success | #no_image | #metadata_error | #thumbnail_error | #error]

type telemetry = {
  startMetadata: unit => unit,
  finishMetadata: bool => unit,
  startThumbnail: unit => unit,
  finish: outcome => unit,
}

// External-preview spans intentionally omit URLs, account IDs and bodies.
let createLinkPreviewTelemetry = (): telemetry => {
  let preview = SentrySpan.inactive({
    name: "link.preview",
    op: "link.preview",
    attributes: {"surface": "composer"},
  })
  let phase = ref(None)
  let finished = ref(false)
  let finishPhase = () => {
    phase.contents->Option.forEach(SentrySpan.end)
    phase := None
  }
  let startPhase = name => {
    if !finished.contents {
      finishPhase()
      let name = "link.preview." ++ name
      phase := SentrySpan.withActive(preview, () => SentrySpan.inactive({name, op: name}))
    }
  }
  {
    startMetadata: () => startPhase("metadata"),
    finishMetadata: hasImage => {
      SentrySpan.setAttribute(preview, "metadata.has_image", hasImage)
      finishPhase()
    },
    startThumbnail: () => startPhase("thumbnail"),
    finish: outcome => {
      if !finished.contents {
        SentrySpan.setAttribute(preview, "outcome", outcome)
        finished := true
        finishPhase()
        SentrySpan.end(preview)
      }
    },
  }
}
