import {act, createElement} from 'react'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {JSDOM} from 'jsdom'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type SortablePills} from '../SortablePills'

const Port = jest.requireActual<typeof import('../SortablePills')>(
  '../SortablePills.web.res.js',
).SortablePills
const dom = new JSDOM('<!doctype html><html><body></body></html>')
let createRoot: (typeof import('react-dom/client'))['createRoot']
let rowWidth = 145
const observations: {
  callback: () => void
  observed: Element[]
  disconnected: boolean
}[] = []
class ResizeObserver {
  record: {callback: () => void; observed: Element[]; disconnected: boolean}
  constructor(callback: () => void) {
    this.record = {callback, observed: [], disconnected: false}
    observations.push(this.record)
  }
  observe(el: Element) {
    this.record.observed.push(el)
  }
  disconnect() {
    this.record.disconnected = true
  }
}
const globals = {
  window: dom.window,
  document: dom.window.document,
  navigator: dom.window.navigator,
  HTMLElement: dom.window.HTMLElement,
  Node: dom.window.Node,
  Event: dom.window.Event,
  ResizeObserver,
  IS_REACT_ACT_ENVIRONMENT: true,
}
const old = Object.keys(globals).map(
  key => [key, Object.getOwnPropertyDescriptor(globalThis, key)] as const,
)
const size = (el: HTMLElement) =>
  el.style.width === '100%'
    ? rowWidth
    : el.getAttribute('role') === 'group'
      ? 60
      : 30
beforeAll(() => {
  for (const [key, value] of Object.entries(globals))
    Object.defineProperty(globalThis, key, {value, configurable: true})
  createRoot =
    jest.requireActual<typeof import('react-dom/client')>(
      'react-dom/client',
    ).createRoot
  Object.defineProperty(dom.window.HTMLElement.prototype, 'offsetWidth', {
    get(this: HTMLElement) {
      return size(this)
    },
    configurable: true,
  })
  Object.defineProperty(dom.window.HTMLElement.prototype, 'offsetHeight', {
    get() {
      return 20
    },
    configurable: true,
  })
  Object.defineProperty(
    dom.window.HTMLElement.prototype,
    'getBoundingClientRect',
    {
      value: function (this: HTMLElement) {
        const Rect = dom.window.DOMRect as typeof DOMRect
        return new Rect(
          100 + Number.parseFloat(this.style.left || '0'),
          200 + Number.parseFloat(this.style.top || '0'),
          size(this),
          20,
        )
      },
      configurable: true,
    },
  )
})
afterAll(() => {
  for (const [key, descriptor] of old) {
    if (descriptor) Object.defineProperty(globalThis, key, descriptor)
    else Reflect.deleteProperty(globalThis, key)
  }
  dom.window.close()
})
function pointer(
  target: EventTarget,
  type: string,
  x: number,
  y: number,
  id = 1,
) {
  const event = new dom.window.MouseEvent(type, {
    bubbles: true,
    cancelable: true,
    button: 0,
    clientX: x,
    clientY: y,
  })
  Object.defineProperty(event, 'pointerId', {value: id})
  act(() => {
    target.dispatchEvent(event)
  })
  return event
}
function cases(C: typeof SortablePills, locale: 'en' | 'de') {
  jest.useFakeTimers()
  observations.length = 0
  rowWidth = 145
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  const container = dom.window.document.createElement('div')
  dom.window.document.body.append(container)
  const root = createRoot(container)
  const trace: unknown[][] = []
  const onReorder = (keys: string[]) => trace.push(['reorder', keys])
  const onDragStateChange = (dragging: boolean) =>
    trace.push(['drag', dragging])
  const items = ['c', 'a', 'b'].map(key => ({
    key,
    label: key.toUpperCase(),
    node: createElement(
      'button',
      {onClick: () => trace.push(['click', key])},
      `node-${key}`,
    ),
    ghost: createElement('span', null, `ghost-${key}`),
  }))
  const view = (entries = items) => (
    <I18nProvider i18n={i18n}>
      <C
        items={entries}
        onReorder={onReorder}
        onDragStateChange={onDragStateChange}
        trailing={createElement('span', null, 'trailing')}
      />
    </I18nProvider>
  )
  try {
    act(() => root.render(view()))
    const groups = () =>
      Array.from(container.querySelectorAll<HTMLElement>('[role="group"]'))
    const group = (key: string) =>
      groups().find(el => el.textContent === `node-${key}`)!
    const a = group('a'),
      b = group('b'),
      c = group('c')
    expect(groups().map(el => el.textContent)).toEqual([
      'node-a',
      'node-b',
      'node-c',
    ])
    expect(a.style.left).toBe('68px')
    expect(c.style.left).toBe('0px')
    expect(b.style.top).toBe('28px')
    expect(observations).toHaveLength(1)
    expect(observations[0].observed).toHaveLength(5)
    const label = a.getAttribute('aria-label')
    expect(label).toBe(locale === 'en' ? 'Reorder A' : 'A neu anordnen')
    const button = a.querySelector('button')!
    // Grip starts immediately; browser window listeners receive movement and release.
    const down = pointer(a, 'pointerdown', 227, 210)
    expect(down.defaultPrevented).toBe(true)
    expect(trace).toEqual([['drag', true]])
    expect(container.textContent).toContain('ghost-a')
    expect(a.style.opacity).toBe('0')
    pointer(dom.window, 'pointermove', 115, 210)
    expect(c.style.transform).toBe('translate(68px, 0px)')
    pointer(dom.window, 'pointerup', 115, 210)
    expect(trace).toEqual([
      ['drag', true],
      ['drag', false],
      ['reorder', ['a', 'c', 'b']],
    ])
    expect(container.textContent).not.toContain('ghost-a')
    expect(group('a')).toBe(a)
    expect(group('b')).toBe(b)
    expect(group('c')).toBe(c)
    expect(a.style.left).toBe('0px')
    expect(c.style.left).toBe('68px')
    // The click produced by releasing a drag is suppressed only for that turn.
    expect(pointer(button, 'click', 115, 210).defaultPrevented).toBe(true)
    expect(trace).toHaveLength(3)
    act(() => jest.advanceTimersByTime(0))
    pointer(button, 'click', 115, 210)
    expect(trace.at(-1)).toEqual(['click', 'a'])
    const count = trace.length
    // Non-grip movement before the hold threshold cancels drag.
    pointer(b, 'pointerdown', 110, 238, 2)
    act(() => jest.advanceTimersByTime(249))
    pointer(b, 'pointermove', 119, 238, 2)
    act(() => jest.advanceTimersByTime(1))
    expect(trace).toHaveLength(count)
    pointer(b, 'pointerdown', 110, 238, 3)
    act(() => jest.advanceTimersByTime(249))
    expect(trace).toHaveLength(count)
    act(() => jest.advanceTimersByTime(1))
    expect(trace.at(-1)).toEqual(['drag', true])
    expect(container.textContent).toContain('ghost-b')
    pointer(dom.window, 'pointercancel', 110, 238, 3)
    expect(trace.at(-1)).toEqual(['drag', false])
    expect(container.textContent).not.toContain('ghost-b')
    // Parent's reorder and observer-driven resizing use the original DOM nodes.
    act(() => root.render(view([items[2], items[0], items[1]])))
    expect(group('a')).toBe(a)
    expect(observations[0].disconnected).toBe(true)
    rowWidth = 70
    act(() => observations.at(-1)!.callback())
    expect(group('b').style.top).toBe('0px')
    expect(group('a').style.top).toBe('56px')
    const out = {
      trace: [...trace],
      label,
      order: groups().map(el => el.textContent),
      styles: groups().map(el => el.style.cssText),
    }
    return out
  } finally {
    act(() => root.unmount())
    container.remove()
    jest.useRealTimers()
    expect(observations.at(-1)?.disconnected).toBe(true)
  }
}
test.each(['en', 'de'] as const)(
  'web DOM pointer/hold/reorder and observer lifecycle (%s)',
  locale => {
    cases(Port, locale)
  },
)
