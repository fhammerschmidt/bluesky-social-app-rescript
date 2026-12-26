import {type PropsWithChildren} from 'react'
import {Text as MockText} from 'react-native'
import {render} from '@testing-library/react-native'

import {type Props as SVGIconProps} from '#/components/icons/common'
import {Panel, PanelText} from './Panel'

const mockTheme = {
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    bg_contrast_50: {backgroundColor: 'white'},
  },
  palette: {primary_50: 'lightblue'},
}
const mockIcon = jest.fn<void, [SVGIconProps]>()
jest.mock('#/alf', () => ({
  atoms: {},
  tokens: {borderRadius: {xs: 3, md: 8}, space: {_2xl: 24, md: 8}},
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))

function Icon(props: SVGIconProps) {
  mockIcon(props)
  return null
}

it('retains the active context and icon rendering when only panel adjacency changes', () => {
  const child = <PanelText icon={Icon}>Label</PanelText>
  const view = render(<Panel adjacent="leading">{child}</Panel>)
  try {
    expect(mockIcon).toHaveBeenCalledTimes(1)
    view.rerender(<Panel adjacent="trailing">{child}</Panel>)
    expect(mockIcon).toHaveBeenCalledTimes(1)
    view.rerender(
      <Panel active adjacent="trailing">
        {child}
      </Panel>,
    )
    expect(mockIcon).toHaveBeenCalledTimes(2)
    expect(mockIcon).toHaveBeenLastCalledWith(
      expect.objectContaining({
        size: 'md',
        style: [mockTheme.atoms.text, undefined],
      }),
    )
  } finally {
    view.unmount()
  }
})
