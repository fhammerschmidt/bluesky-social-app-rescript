let \"FindContactsFlow" = React.component((
  {state, dispatch, ?onBack, onCancel, ?context}: ContactDiscoveryUi.flowProps,
) => {
  let context = context->Option.getOr(#Standalone)
  React.jsxs(
    React.Context.provider(ContactDiscoveryUi.goBackContext),
    {
      value: onBack,
      children: React.array([
        state.step == "1: phone input"
          ? <ContactDiscoveryUi.PhoneInput state dispatch context onSkip=onCancel />
          : Bindings.ReactElements.falseNode,
        state.step == "2: verify number"
          ? <ContactDiscoveryUi.VerifyNumber state dispatch context onSkip=onCancel />
          : Bindings.ReactElements.falseNode,
        state.step == "3: get contacts"
          ? <ContactDiscoveryUi.GetContacts state dispatch onCancel context />
          : Bindings.ReactElements.falseNode,
        state.step == "4: view matches"
          ? <ContactDiscoveryUi.ViewMatches state dispatch context onNext=onCancel />
          : Bindings.ReactElements.falseNode,
      ]),
    },
  )
})

let make = \"FindContactsFlow"
