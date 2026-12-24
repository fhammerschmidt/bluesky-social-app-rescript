type PreviewOutcome =
  'success' | 'no_image' | 'metadata_error' | 'thumbnail_error' | 'error'
export function createLinkPreviewTelemetry(): {
  startMetadata(): void
  finishMetadata(hasImage: boolean): void
  startThumbnail(): void
  finish(outcome: PreviewOutcome): void
}
