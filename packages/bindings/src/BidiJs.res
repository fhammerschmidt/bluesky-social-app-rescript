type t

@module("bidi-js")
external create: unit => t = "default"

@send
external getBidiCharTypeName: (t, string) => string = "getBidiCharTypeName"
