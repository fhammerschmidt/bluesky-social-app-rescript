import {act, renderHook} from '@testing-library/react-native'

import {useController} from './PostInteractionController'
import {type PostInteractionSettingsDialogProps} from './PostInteractionSettingsDialog'

const mockWritePostgate = jest.fn()
const mockSetThreadgateAllow = jest.fn()
const mockTranslate = (descriptor: {id: string}) => descriptor.id
const mockAnalytics = {logger: {error: jest.fn()}}
const mockToast = jest.fn()
let mockOwner = 'did:plc:owner'
let mockLoading = false

jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('@lingui/react', () => ({useLingui: () => ({_: mockTranslate})}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: mockOwner}}),
}))
jest.mock('#/state/queries/postgate', () => ({
  usePostgateQuery: () => ({data: null, isLoading: mockLoading}),
  useWritePostgateMutation: () => ({mutateAsync: mockWritePostgate}),
}))
jest.mock('#/state/queries/threadgate', () => ({
  useThreadgateViewQuery: () => ({data: null, isLoading: false}),
  useSetThreadgateAllowMutation: () => ({mutateAsync: mockSetThreadgateAllow}),
  threadgateViewToAllowUISetting: () => [{type: 'everybody'}],
}))
jest.mock('#/components/Toast', () => ({show: mockToast}))

it('keeps unsaved edits and only writes the reply rule for the root owner', async () => {
  const close = jest.fn()
  const props: PostInteractionSettingsDialogProps = {
    control: {close, open: jest.fn(), id: 'interaction', ref: {current: null}},
    postUri: 'at://did:plc:author/app.bsky.feed.post/reply',
    rootPostUri: 'at://did:plc:owner/app.bsky.feed.post/root',
  }
  const hook = renderHook(() => useController(props))
  const first = hook.result.current
  hook.rerender(undefined)
  expect(hook.result.current.onSave).toBe(first.onSave)
  expect(hook.result.current.setEditedPostgate).toBe(first.setEditedPostgate)
  expect(hook.result.current.phase).toBe('ready')
  mockLoading = true
  hook.rerender(undefined)
  expect(hook.result.current.phase).toBe('waiting')
  mockLoading = false
  const edit = {...first.postgateValue, embeddingRules: []}
  act(() => {
    hook.result.current.setEditedPostgate(edit)
    hook.result.current.setEditedAllowUISettings([{type: 'nobody'}])
  })
  mockOwner = 'did:plc:other'
  hook.rerender(undefined)
  expect(hook.result.current.postgateValue).toBe(edit)
  await act(async () => hook.result.current.onSave())
  expect(mockWritePostgate).toHaveBeenCalledWith({
    postUri: props.postUri,
    postgate: edit,
  })
  expect(mockSetThreadgateAllow).not.toHaveBeenCalled()
  expect(close).toHaveBeenCalledTimes(1)
  expect(hook.result.current.isSaving).toBe(false)
})
