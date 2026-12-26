import {type PropsWithChildren} from 'react'
import {Text as MockText} from 'react-native'
import {fireEvent, render} from '@testing-library/react-native'

import {Group, Item, useItemContext} from './index'

const mockToggle = jest.fn()
jest.mock('#/lib/haptics', () => ({useHaptics: () => ({toggle: mockToggle})}))
jest.mock('#/alf', () => ({
  atoms: {},
  native: (value: unknown) => value,
  platform: (value: unknown) => value,
  useTheme: () => ({atoms: {}, palette: {}}),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))

it('shares radio selection and checkbox limits with existing items', () => {
  const onChange = jest.fn()
  const items = (
    <>
      <Item name="a" label="A">
        <MockText>A</MockText>
      </Item>
      <Item name="b" label="B">
        <MockText>B</MockText>
      </Item>
    </>
  )
  const view = render(
    <Group type="radio" values={['a', 'b']} label="Group" onChange={onChange}>
      {items}
    </Group>,
  )
  expect(view.getByRole('radio', {name: 'A', selected: true})).toBeTruthy()
  expect(view.getByRole('radio', {name: 'B', selected: false})).toBeTruthy()
  fireEvent.press(view.getByRole('radio', {name: 'B'}))
  expect(onChange).toHaveBeenLastCalledWith(['b'])
  view.rerender(
    <Group values={['a']} maxSelections={1} label="Group" onChange={onChange}>
      {items}
    </Group>,
  )
  expect(view.getByRole('checkbox', {name: 'B'})).toBeDisabled()
  fireEvent.press(view.getByRole('checkbox', {name: 'B'}))
  expect(onChange).toHaveBeenCalledTimes(1)
  fireEvent.press(view.getByRole('checkbox', {name: 'A'}))
  expect(onChange).toHaveBeenLastCalledWith([])
  expect(mockToggle.mock.calls).toEqual([[true], [false]])
})

it('provides the same item state to render children and context consumers', () => {
  const Consumer = () => {
    const {name, selected, disabled} = useItemContext()
    return <MockText>{[name, selected, disabled].join(':')}</MockText>
  }
  const child = ({
    name,
    selected,
    disabled,
  }: ReturnType<typeof useItemContext>) => (
    <>
      <MockText>{[name, selected, disabled].join('-')}</MockText>
      <Consumer />
    </>
  )
  const view = render(
    <Group values={['a']} label="Group" disabled onChange={jest.fn()}>
      <Item name="a" label="A">
        {child}
      </Item>
    </Group>,
  )
  expect(view.getByText('a-true-true')).toBeTruthy()
  expect(view.getByText('a:true:true')).toBeTruthy()
  view.rerender(
    <Group values={[]} label="Group" onChange={jest.fn()}>
      <Item name="a" label="A">
        {child}
      </Item>
    </Group>,
  )
  expect(view.getByText('a-false-false')).toBeTruthy()
  expect(view.getByText('a:false:false')).toBeTruthy()
})
