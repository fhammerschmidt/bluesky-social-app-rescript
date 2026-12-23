import {type Props as SVGIconProps} from '#/components/icons/common'
export function ChatFooter(
  props: React.PropsWithChildren<{
    heading: string
    subheading?: string
    icon: React.ComponentType<SVGIconProps>
  }>,
): React.ReactNode
