import {isEditableTarget} from '#/components/Gallery/domUtils'
import {tween} from '#/components/Gallery/tween'
import {FakeElement, installFakeDom} from './fakeDom'

test('editable target traversal retains the getter and receiver of optional getAttribute', () => {
  const parent = new FakeElement('DIV')
  parent.attributes.role = 'slider'
  const child = parent.append(new FakeElement('BUTTON'))
  const reads: string[] = []
  Object.defineProperty(child, 'getAttribute', {
    get() {
      reads.push('get')
      return function (this: FakeElement, name: string) {
        expect(this).toBe(child)
        reads.push(name)
        return null
      }
    },
  })
  expect(isEditableTarget(child as unknown as EventTarget)).toBe(true)
  expect(reads).toEqual(['get', 'role'])
  expect(isEditableTarget(null)).toBe(false)
  expect(
    isEditableTarget({
      tagName: 'BUTTON',
      parentElement: null,
    } as unknown as EventTarget),
  ).toBe(false)
  expect(isEditableTarget({tagName: 'INPUT'} as unknown as EventTarget)).toBe(
    true,
  )
})

test('tween retains the native frame ID, endpoint and optional callback', () => {
  const dom = installFakeDom()
  try {
    const values: number[] = []
    const done = jest.fn()
    const stop = tween(10, 110, 700)(value => values.push(value), done)
    expect(dom.frames).toHaveLength(1)
    dom.flushFrames()
    expect(values[0]).toBe(10)
    // The original treats the first timestamp of zero as unset on the next frame.
    expect(values[1]).toBe(10)
    expect(values.at(-1)).toBe(110)
    expect(done).toHaveBeenCalledTimes(1)
    stop()
    expect(globalThis.cancelAnimationFrame).toHaveBeenLastCalledWith(
      dom.frames.length,
    )
    const reverse: number[] = []
    const cancel = tween(110, 10, 700)(value => reverse.push(value))
    cancel()
    dom.flushFrames()
    expect(reverse).toEqual([])
  } finally {
    dom.restore()
  }
})
