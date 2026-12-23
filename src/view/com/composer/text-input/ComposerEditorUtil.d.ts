import {type RichText} from '@bsky/sdk/richtext'
import {type getSchema} from '@tiptap/core'
import {type JSONContent} from '@tiptap/react'

export function richTextToEditorJson(
  richtext: RichText,
  extensions: Parameters<typeof getSchema>[0],
): JSONContent
export function editorJsonToText(
  json: JSONContent,
  isLastDocumentChild?: boolean,
): string
export function getImageOrVideoFromUri(
  items: DataTransferItemList,
  callback: (uri: string) => void,
): void
