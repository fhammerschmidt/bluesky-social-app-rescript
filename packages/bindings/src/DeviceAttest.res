// Existing native device attestation package. The signup screen only warms
// the Android Play Integrity API; it does not request an attestation here.
@module("react-native-device-attest") @scope("default")
external warmupIntegrity: float => promise<unit> = "warmupIntegrity"
