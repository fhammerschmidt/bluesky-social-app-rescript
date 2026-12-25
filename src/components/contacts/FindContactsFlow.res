let \"FindContactsFlow" = React.component((
  {state, dispatch, ?onBack, onCancel, ?context}: ContactDiscoveryUi.flowProps,
) => {
  let context = context->Option.getOr(#Standalone)
  React.jsxs(
    React.Context.provider(ContactsFlowState.\"FindContactsGoBackContext"),
    {
      value: onBack,
      children: React.array([
        ContactsFlowState.step(state) == "1: phone input"
          ? <ContactDiscoveryUi.PhoneInput state dispatch context onSkip=onCancel />
          : Bindings.ReactElements.falseNode,
        ContactsFlowState.step(state) == "2: verify number"
          ? <ContactDiscoveryUi.VerifyNumber state dispatch context onSkip=onCancel />
          : Bindings.ReactElements.falseNode,
        ContactsFlowState.step(state) == "3: get contacts"
          ? <ContactDiscoveryUi.GetContacts state dispatch onCancel context />
          : Bindings.ReactElements.falseNode,
        ContactsFlowState.step(state) == "4: view matches"
          ? <ContactDiscoveryUi.ViewMatches state dispatch context onNext=onCancel />
          : Bindings.ReactElements.falseNode,
      ]),
    },
  )
})

let make = \"FindContactsFlow"
