import {useReducer} from 'react'
import {type GestureResponderEvent} from 'react-native'
import {act, renderHook} from '@testing-library/react-native'

import {
  type Action,
  FindContactsGoBackContext,
  type State,
  useFindContactsFlowState,
  useOnPressBackButton,
} from './contactsFlowState'
import {InvalidStateTransitionError} from './InvalidStateTransitionError'

jest.mock('react', () => {
  const actual = jest.requireActual<typeof import('react')>('react')
  return {...actual, useReducer: jest.fn(actual.useReducer)}
})

type Reducer = (state: State, action: Action) => State

function captureReducer() {
  const spy = jest.mocked(useReducer)
  spy.mockClear()
  const result = renderHook(() => useFindContactsFlowState())
  const reducer = spy.mock.calls.find(
    ([, initial]) =>
      typeof initial === 'object' && initial !== null && 'step' in initial,
  )?.[0]
  result.unmount()
  if (!reducer) throw new Error('No contacts reducer captured')
  return reducer as unknown as Reducer
}

const cases = [
  {step: '1: phone input'},
  {
    step: '2: verify number',
    phoneCountryCode: 'DE',
    phoneNumber: '123',
    lastSentAt: null,
  },
  {
    step: '3: get contacts',
    phoneCountryCode: 'DE',
    phoneNumber: '123',
    token: 'test-token',
  },
  {
    step: '4: view matches',
    contacts: [],
    matches: [],
    dismissedMatches: ['a', 'b', 'a'],
  },
] satisfies State[]

const actions = [
  {
    type: 'SUBMIT_PHONE_NUMBER',
    payload: {phoneCountryCode: 'AT', phoneNumber: '456'},
  },
  {type: 'RESEND_VERIFICATION_CODE'},
  {type: 'VERIFY_PHONE_NUMBER_SUCCESS', payload: {token: 'synthetic-token'}},
  {type: 'BACK'},
  {type: 'GET_CONTACTS_SUCCESS', payload: {contacts: []}},
  {type: 'SYNC_CONTACTS_SUCCESS', payload: {contacts: [], matches: []}},
  {type: 'DISMISS_MATCH', payload: {did: 'a'}},
  {type: 'DISMISS_MATCH_FAILED', payload: {did: 'a'}},
] satisfies Action[]

test('all 32 combinations enforce exact contact transitions and native error type', () => {
  jest.useFakeTimers().setSystemTime(new Date('2026-01-01'))
  try {
    const reduce = captureReducer()
    const allowed = [0, 1, 1, 1, 2, 2, 3, 3]
    const expected = [
      {
        step: '2: verify number',
        phoneCountryCode: 'AT',
        phoneNumber: '456',
        lastSentAt: null,
      },
      {...cases[1], lastSentAt: new Date('2026-01-01')},
      {
        step: '3: get contacts',
        token: 'synthetic-token',
        phoneCountryCode: 'DE',
        phoneNumber: '123',
      },
      {step: '1: phone input', phoneNumber: '123', phoneCountryCode: 'DE'},
      {...cases[2], contacts: []},
      {
        step: '4: view matches',
        contacts: [],
        matches: [],
        dismissedMatches: [],
      },
      {...cases[3], dismissedMatches: ['a', 'b', 'a']},
      {...cases[3], dismissedMatches: ['b']},
    ]
    for (const [i, state] of cases.entries())
      for (const [j, action] of actions.entries()) {
        if (allowed[j] === i) {
          const value = reduce(state, action)
          expect(value).toStrictEqual(expected[j])
          expect(Reflect.ownKeys(value)).toEqual(Reflect.ownKeys(expected[j]))
        } else {
          expect(() => reduce(state, action)).toThrow(
            InvalidStateTransitionError,
          )
          expect(() => reduce(state, action)).toThrow(
            'Invalid state transition: expecting ' +
              cases[allowed[j]].step +
              ', got ' +
              state.step,
          )
        }
      }
  } finally {
    jest.useRealTimers()
  }
})

test('open state spread preserves enumerable symbols, getters and contact identity', () => {
  const reduce = captureReducer()
  const trace: string[] = []
  const symbol = Symbol('extra')
  const shared = {synthetic: true}
  const rawState = {...cases[2], [symbol]: shared}
  Object.defineProperties(rawState, {
    extra: {
      enumerable: true,
      get() {
        trace.push('state.extra')
        return 42
      },
    },
    step: {
      enumerable: true,
      get() {
        trace.push('state.step')
        return cases[2].step
      },
    },
  })
  const payload = {contacts: []}
  const action: Action = {type: 'GET_CONTACTS_SUCCESS', payload}
  Object.defineProperty(action, 'payload', {
    enumerable: true,
    get() {
      trace.push('action.payload')
      return payload
    },
  })
  const next = reduce(rawState, action)
  expect(trace).toEqual([
    'state.step',
    'action.payload',
    'state.step',
    'state.extra',
  ])
  expect((next as Record<PropertyKey, unknown>)[symbol]).toBe(shared)
  expect((next as Record<string, unknown>).extra).toBe(42)
  expect(next.step === '3: get contacts' && next.contacts).toBe(
    payload.contacts,
  )
})

test('real reducer and back context preserve hook lifecycle and event ordering', () => {
  const state = renderHook(() => useFindContactsFlowState())
  expect(state.result.current[0]).toEqual({step: '1: phone input'})
  act(() => state.result.current[1](actions[0]))
  expect(state.result.current[0]).toEqual({
    step: '2: verify number',
    phoneCountryCode: 'AT',
    phoneNumber: '456',
    lastSentAt: null,
  })
  act(() => state.result.current[1](actions[3]))
  expect(state.result.current[0]).toEqual({
    step: '1: phone input',
    phoneCountryCode: 'AT',
    phoneNumber: '456',
  })
  state.unmount()

  const trace: string[] = []
  const absent = renderHook(useOnPressBackButton)
  expect(absent.result.current).toBeUndefined()
  absent.unmount()
  const active = renderHook(useOnPressBackButton, {
    wrapper: ({children}) => (
      <FindContactsGoBackContext.Provider value={() => trace.push('back')}>
        {children}
      </FindContactsGoBackContext.Provider>
    ),
  })
  active.result.current!({
    preventDefault: () => trace.push('prevent'),
  } as unknown as GestureResponderEvent)
  expect(trace).toEqual(['prevent', 'back'])
  active.unmount()
})
