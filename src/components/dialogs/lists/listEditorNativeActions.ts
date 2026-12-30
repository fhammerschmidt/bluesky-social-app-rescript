import {RichText as RichTextAPI} from '@bsky/sdk/richtext'

import {shortenLinks, stripInvalidMentions} from '#/lib/strings/richTextManip'
import {logger} from '#/logger'
import {type ImageMeta} from '#/state/ComposerImageState'
import {
  type useListCreateMutation,
  type useListMetadataMutation,
} from '#/state/queries/listQueries'
import {type useAppviewClient} from '#/state/session'
import {type DialogControlProps} from '#/components/Dialog'
import * as Toast from '#/components/Toast'
import {type app} from '#/lexicons'

type SaveArgs = {
  list: app.bsky.graph.defs.ListView | undefined
  activePurpose: string
  displayName: string
  descriptionRt: RichTextAPI
  newListAvatar: ImageMeta | null | undefined
  appviewClient: ReturnType<typeof useAppviewClient>
  createListMutation: ReturnType<typeof useListCreateMutation>['mutateAsync']
  updateListMutation: ReturnType<typeof useListMetadataMutation>['mutateAsync']
  control: DialogControlProps
  onSave: ((uri: string) => void) | undefined
  setImageError: (message: string) => void
  setDisplayNameTooShort: (short: boolean) => void
  messages: () => {updatedMessage: string; createdMessage: string}
}

// Keep one native async transaction. ReScript cannot inspect arbitrary JS
// throws without normalization; String(e) and native settlement timing matter.
export async function saveList({
  list,
  activePurpose,
  displayName,
  descriptionRt,
  newListAvatar,
  appviewClient,
  createListMutation,
  updateListMutation,
  control,
  onSave,
  setImageError,
  setDisplayNameTooShort,
  messages,
}: SaveArgs) {
  setImageError('')
  setDisplayNameTooShort(false)
  const {updatedMessage, createdMessage} = messages()
  try {
    if (displayName.length === 0) {
      setDisplayNameTooShort(true)
      return
    }

    let richText = new RichTextAPI(
      {text: descriptionRt.text.trimEnd()},
      {cleanNewlines: true},
    )
    await richText.detectFacets(appviewClient)
    richText = shortenLinks(richText)
    richText = stripInvalidMentions(richText)

    if (list) {
      await updateListMutation({
        uri: list.uri,
        name: displayName,
        description: richText.text,
        descriptionFacets: richText.facets,
        avatar: newListAvatar,
      })
      Toast.show(updatedMessage)
      control.close(() => onSave?.(list.uri))
    } else {
      const {uri} = await createListMutation({
        purpose: activePurpose,
        name: displayName,
        description: richText.text,
        descriptionFacets: richText.facets,
        avatar: newListAvatar,
      })
      Toast.show(createdMessage)
      control.close(() => onSave?.(uri))
    }
  } catch (e) {
    logger.error('Failed to create/edit list', {message: String(e)})
  }
}
