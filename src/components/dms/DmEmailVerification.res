type instructions = {instructions: array<React.element>}
type verify = (unit => unit, instructions) => unit => unit

@module("#/lib/hooks/useRequireEmailVerification")
external useRequireEmailVerification: unit => verify = "useRequireEmailVerification"
