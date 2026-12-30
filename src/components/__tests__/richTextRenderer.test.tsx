import {createElement, isValidElement} from 'react'
import {StyleSheet} from 'react-native'
import {RichText as SDK} from '@bsky/sdk/richtext'
import {render} from '@testing-library/react-native'

import {RichText} from '#/components/RichText'
import {type TextProps} from '#/components/Typography'

const mockText = jest.fn((_props: TextProps) => null)
jest.mock('#/env', () => ({IS_NATIVE: true}))
jest.mock('#/alf', () => ({
  atoms: {text_sm: {fontSize: 14}},
  flatten: (style: Parameters<typeof StyleSheet.flatten>[0]) =>
    jest
      .requireActual<typeof import('react-native')>('react-native')
      .StyleSheet.flatten(style) ?? {},
  android: (style: unknown) => style,
}))
jest.mock('#/components/Typography', () => ({
  Text: (props: TextProps) => mockText(props),
}))
jest.mock('#/components/Link', () => ({InlineLinkText: () => null}))
jest.mock('#/components/ProfileHoverCard', () => ({
  ProfileHoverCard: () => null,
}))
jest.mock('#/components/RichTextTag', () => {
  const component = () => null
  return {RichTextTag: component, make: component}
})

const lastText = () => mockText.mock.calls.at(-1)![0]

test('keeps emoji suffix and Android text bounds, without rerendering text for irrelevant link props', () => {
  mockText.mockClear()
  const suffix = createElement('suffix')
  const style = {fontSize: 20}
  const onLayout = jest.fn()
  const props = {
    value: '👋',
    style,
    suffix,
    suffixOffset: 5,
    emojiMultiplier: 2,
    onLayout,
  }
  const view = render(createElement(RichText, props))
  const text = lastText()
  expect(text.children).toEqual(['👋', '\u00A0', suffix])
  expect(text.onLayout).toBe(onLayout)
  expect(text).not.toHaveProperty('numberOfLines')
  expect(StyleSheet.flatten(text.style)).toMatchObject({
    fontSize: 40,
    paddingBottom: 5,
    marginBottom: -5,
  })
  view.rerender(
    createElement(RichText, {
      ...props,
      interactiveStyle: {color: 'red'},
      numberOfLines: 3,
    }),
  )
  expect(mockText).toHaveBeenCalledTimes(1)
  view.unmount()
})

test('real SDK facet links, mention validation, and callback identity in the text renderer', () => {
  mockText.mockClear()
  const value = new SDK({
    text: '@alice.example https://example.com #topic',
    facets: [
      {
        index: {byteStart: 0, byteEnd: 14},
        features: [
          {
            $type: 'app.bsky.richtext.facet#mention',
            did: 'did:plc:abcdefghijklmnopqrstuvwx',
          },
        ],
      },
      {
        index: {byteStart: 15, byteEnd: 34},
        features: [
          {$type: 'app.bsky.richtext.facet#link', uri: 'https://example.com'},
        ],
      },
      {
        index: {byteStart: 35, byteEnd: 41},
        features: [{$type: 'app.bsky.richtext.facet#tag', tag: 'topic'}],
      },
    ],
  })
  const onLinkPress = jest.fn(() => false as const)
  const view = render(
    createElement(RichText, {
      value,
      enableTags: true,
      onLinkPress,
      authorHandle: 'a.test',
    }),
  )
  const children = (
    lastText().children as React.ReactNode[]
  )[0] as React.ReactNode[]
  const elems = children.filter(isValidElement)
  expect(elems).toHaveLength(3)
  expect(elems[0].props).toMatchObject({
    did: 'did:plc:abcdefghijklmnopqrstuvwx',
    children: {props: {onPress: onLinkPress}},
  })
  expect(elems[1].props).toMatchObject({
    to: 'https://example.com',
    onPress: onLinkPress,
  })
  expect(elems[2].props).toMatchObject({tag: 'topic', authorHandle: 'a.test'})
  view.rerender(
    createElement(RichText, {
      value,
      enableTags: true,
      disableLinks: true,
      onLinkPress,
    }),
  )
  expect(
    ((lastText().children as React.ReactNode[])[0] as React.ReactNode[]).filter(
      isValidElement,
    ),
  ).toHaveLength(0)
  view.unmount()
})
