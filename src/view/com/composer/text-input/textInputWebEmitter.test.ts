import {EventEmitter} from 'eventemitter3'

import {textInputWebEmitter} from './textInputWebEmitter'

test('retains the original EventEmitter singleton and listener/payload identity', () => {
  expect(textInputWebEmitter).toBeInstanceOf(EventEmitter)
  const event = 'private-test-event'
  const first = jest.fn((_payload: {uri: string}) => {}),
    second = jest.fn((_payload: {uri: string}) => {})
  const payload = {uri: 'local:test'}
  textInputWebEmitter.addListener(event, first)
  textInputWebEmitter.addListener(event, second)
  try {
    expect(textInputWebEmitter.emit(event, payload)).toBe(true)
    expect(first.mock.lastCall?.[0]).toBe(payload)
    expect(second.mock.lastCall?.[0]).toBe(payload)
    textInputWebEmitter.removeListener(event, first)
    textInputWebEmitter.emit(event, payload)
    expect(first).toHaveBeenCalledTimes(1)
    expect(second).toHaveBeenCalledTimes(2)
  } finally {
    textInputWebEmitter.removeListener(event, first)
    textInputWebEmitter.removeListener(event, second)
  }
  expect(textInputWebEmitter.emit(event, payload)).toBe(false)
})
