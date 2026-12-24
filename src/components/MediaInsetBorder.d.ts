import {type ViewStyleProp} from '#/alf'

export function MediaInsetBorder(
  props: {
    children?: React.ReactNode
    /**
     * Used where this border needs to match adjacent borders, such as in
     * external link previews
     */
    opaque?: boolean
  } & ViewStyleProp,
): React.JSX.Element
