import {type NewPostsPillAuthor} from '#/components/NewPostsPill'
export function PrependPill(props: {
  visible: boolean
  count: number
  authors: NewPostsPillAuthor[]
  onPress: () => void
}): React.JSX.Element
