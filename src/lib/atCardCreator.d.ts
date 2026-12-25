import {type app} from '#/lexicons'
export function withCreator(
  external: app.bsky.embed.external.External,
  creator: string | undefined,
): app.bsky.embed.external.External & {creator?: string}
export function getEmbedCreator(
  record: unknown,
  uri: string,
): string | undefined
