import {type Action, type State} from '#/components/contacts/contactsFlowState'

type ContactStep = (props: {
  flowState: State
  flowDispatch: React.ActionDispatch<[Action]>
}) => React.ReactNode
const web = jest.requireActual<{
  make: ContactStep
  StepFindContacts: ContactStep
}>('../StepFindContacts.web.res.js')
const webIntro = jest.requireActual<{
  make: () => React.ReactNode
  StepFindContactsIntro: () => React.ReactNode
}>('../StepFindContactsIntro.web.res.js')

test('web contact step keeps the original unsupported-platform exception', () => {
  expect(web.make).toBe(web.StepFindContacts)
  expect(() =>
    web.make({flowState: {step: '1: phone input'}, flowDispatch: jest.fn()}),
  ).toThrow(new Error('StepFindContacts is not available on web'))
})

test('web contact introduction keeps the original unsupported-platform exception', () => {
  expect(webIntro.make).toBe(webIntro.StepFindContactsIntro)
  expect(() => webIntro.make()).toThrow(
    new Error('StepFindContactsIntro is not available on web'),
  )
})
