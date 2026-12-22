type timeoutId
@val external setTimeout: (unit => unit, float) => timeoutId = "setTimeout"
@val external clearTimeout: timeoutId => unit = "clearTimeout"
