import {type View} from 'react-native'

export function Bleed(props: {children: React.ReactNode}): React.JSX.Element
export function useGalleryBleed(): {
  bleedRef: React.RefObject<React.ComponentRef<typeof View> | null>
}
