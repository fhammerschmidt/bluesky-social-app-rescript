import {wait} from '#/lib/async/wait'
import {logger} from '#/logger'
import * as Toast from '#/components/Toast'
import {type app} from '#/lexicons'

type ListItem = app.bsky.graph.defs.ListItemView

// Keep the original one native await/catch boundary so arbitrary JS
// rejections reach the logger by identity, and close after the same settlement.
export async function finishConversion({
  skip,
  loadItems,
  onSuccess,
  errorMessage,
  close,
}: {
  skip: () => boolean
  loadItems: () => Promise<ListItem[]>
  onSuccess: (items: ListItem[]) => void
  errorMessage: () => string
  close: () => void
}) {
  if (skip()) {
    close()
    return
  }
  try {
    const listItems = await wait(3000, loadItems())
    onSuccess(listItems)
  } catch (e) {
    logger.error('Failed to add members to list', {safeMessage: e})
    Toast.show(errorMessage(), {type: 'error'})
  }
  close()
}
