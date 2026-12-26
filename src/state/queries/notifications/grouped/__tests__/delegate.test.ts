import {flatMapDelegateGenerator} from '../../../../../../packages/bindings/src/NativeControlNative'

it('delegates next, return and throw without closing an unfinished iterator', () => {
  const next = jest
    .fn()
    .mockReturnValueOnce({done: false, value: 'first'})
    .mockReturnValueOnce({done: false, value: 'second'})
    .mockReturnValue({done: true, value: 'ignored'})
  const returned = jest.fn(() => ({done: false, value: 'still open'}))
  const thrown = jest.fn(() => ({done: false, value: 'handled'}))
  const reason = Symbol('reason')
  const sourceReturn = jest.fn()
  function* source() {
    try {
      yield 0
    } finally {
      sourceReturn()
    }
  }
  const iterator = flatMapDelegateGenerator(source, () => ({
    [Symbol.iterator]: () => ({next, return: returned, throw: thrown}),
  }))
  expect(iterator.next()).toEqual({done: false, value: 'first'})
  expect(iterator.next('sent')).toEqual({done: false, value: 'second'})
  expect(iterator.return(undefined)).toEqual({done: false, value: 'still open'})
  expect(sourceReturn).not.toHaveBeenCalled()
  expect(iterator.throw(reason)).toEqual({done: false, value: 'handled'})
  expect(sourceReturn).not.toHaveBeenCalled()
  expect(iterator.next('resumed')).toEqual({done: true, value: undefined})
  expect(next.mock.calls).toEqual([[undefined], ['sent'], ['resumed']])
  expect(returned).toHaveBeenCalledWith(undefined)
  expect(thrown).toHaveBeenCalledWith(reason)
  expect(sourceReturn).toHaveBeenCalledTimes(1)
})
