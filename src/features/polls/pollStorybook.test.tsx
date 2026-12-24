import {type ComponentType, type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {fireEventAsync, renderAsync} from '@testing-library/react-native'

import {type PollCard} from './PollCard'

type CardProps = Parameters<typeof PollCard>[0]
const mockCards = jest.fn((_props: CardProps, _mount: number) => {})
let mockMount = 0
const mockTheme = {
  atoms: {
    border_contrast_low: {borderColor: '#dddddd'},
    text_contrast_medium: {color: '#444444'},
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Typography', () => ({
  H3: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/features/polls/PollCard', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const Card = (props: CardProps) => {
    'use no memo'
    const [mount] = React.useState(() => ++mockMount)
    mockCards(props, mount)
    return (
      <MockPressable testID="story-card" onPress={() => props.onVote?.(1)} />
    )
  }
  return {PollCard: Card, make: Card}
})

const moduleTime = Date.UTC(2026, 6, 1, 10)
const mountTime = moduleTime + 10 * 60000
let port: ComponentType
beforeAll(() => {
  jest.spyOn(Date, 'now').mockReturnValue(moduleTime)
  port =
    jest.requireActual<typeof import('./PollStorybook')>(
      './PollStorybook',
    ).PollCardStorybook
})
afterAll(() => jest.restoreAllMocks())

function initialPolls() {
  return mockCards.mock.calls.map(([props]) => props.poll)
}

async function exercise(Story: ComponentType) {
  jest.spyOn(Date, 'now').mockReturnValue(mountTime)
  mockCards.mockClear()
  const tree = await renderAsync(<Story />)
  const initial = initialPolls()
  const liveMount = mockCards.mock.calls[22][1]
  expect(initial).toHaveLength(24)
  expect(initial[0].endsAt).toBe(
    new Date(moduleTime + 48.5 * 3600000).toISOString(),
  )
  expect(initial[22].endsAt).toBe(
    new Date(mountTime + 48.5 * 3600000).toISOString(),
  )
  expect(initial[23].endsAt).toBe(new Date(mountTime + 60000).toISOString())
  expect(initial[0].viewer).toStrictEqual({isCreator: false})
  expect(initial[0]).not.toHaveProperty('closedAt')
  expect(initial[0]).not.toHaveProperty('theme')
  expect(initial[1].viewer.votedOption).toBe(1)
  expect(initial[5].totalVotes).toBe(0)
  expect(initial[7].options).toHaveLength(6)
  expect(initial[7].options[2].text).toBe('مرحبا بالعالم')
  expect(initial[9].theme).toBe('red')
  expect(initial[10].viewer.votedOption).toBe(1)
  expect(initial[21].theme).toBe('teal')
  mockCards.mockClear()
  await fireEventAsync.press(tree.getAllByTestId('story-card')[0])
  expect(mockCards).not.toHaveBeenCalled()
  await fireEventAsync.press(tree.getAllByTestId('story-card')[22])
  const [voted, votedMount] = mockCards.mock.calls.at(-1)!
  expect(votedMount).toBe(liveMount)
  expect(voted.poll.totalVotes).toBe(initial[22].totalVotes + 1)
  expect(voted.poll.options[1].voteCount).toBe(
    initial[22].options[1].voteCount + 1,
  )
  expect(voted.poll.viewer.votedOption).toBe(1)
  jest.spyOn(Date, 'now').mockReturnValue(mountTime + 60000)
  mockCards.mockClear()
  await fireEventAsync.press(tree.getByLabelText('Reset'))
  const [reset, resetMount] = mockCards.mock.calls.at(-1)!
  expect(resetMount).not.toBe(liveMount)
  expect(reset.poll.totalVotes).toBe(initial[22].totalVotes)
  expect(reset.poll.viewer).toStrictEqual({isCreator: false})
  expect(reset.poll.endsAt).toBe(
    new Date(mountTime + 60000 + 48.5 * 3600000).toISOString(),
  )
  await tree.unmountAsync()
  return {initial, voted: voted.poll, reset: reset.poll}
}

it('preserves every state fixture and remounts the live card on reset', async () => {
  await exercise(port)
})
