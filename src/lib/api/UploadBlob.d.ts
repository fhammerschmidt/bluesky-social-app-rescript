import {type BlobRef, type Client} from '@atproto/lex'

export function uploadBlob(
  client: Client,
  input: string | Blob,
  encoding?: string,
): Promise<{blob: BlobRef}>
