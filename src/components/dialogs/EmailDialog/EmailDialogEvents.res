let events = EventEmitter3.make()
let emitEmailVerified = () => EventEmitter3.emitEmpty(events, "emailVerified")->ignore

let useOnEmailVerified = callback => React.useEffect1(() => {
    // Each account-state observer can emit this transition; subscribers fire once.
    EventEmitter3.onceEmpty(events, "emailVerified", callback)->ignore
    Some(() => EventEmitter3.off(events, "emailVerified", callback))
  }, [callback])
