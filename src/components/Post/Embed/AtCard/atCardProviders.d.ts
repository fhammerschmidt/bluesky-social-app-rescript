import {type IconWithSvgMeta} from '#/components/icons/TEMPLATE'
export function getAtCardProvider(uri: string):
  | {
      name: string
      matches: (uri: string | undefined) => boolean
      Icon: IconWithSvgMeta
      CtaIcon: IconWithSvgMeta
      backgroundColor: string
      hoverColor: string
    }
  | undefined
