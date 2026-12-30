import {
  type InferInput,
  type InferOutput,
  type Main,
  type ParseOptions,
  type RecordSchema,
  type Schema,
  type TypedObjectSchema,
  type ValidateOptions,
  type ValidationResult,
} from '@atproto/lex'

type TypedSchema = RecordSchema | TypedObjectSchema

export function isType<S extends TypedSchema>(
  schema: Main<S>,
  value: unknown,
): value is InferInput<S>
export function matches<S extends Schema>(
  schema: Main<S>,
  value: unknown,
  options?: ValidateOptions,
): value is InferInput<S>
export function parse<S extends Schema>(
  schema: Main<S>,
  value: unknown,
  options?: ParseOptions,
): InferOutput<S>
export function safeParse<S extends Schema>(
  schema: Main<S>,
  value: unknown,
  options?: ParseOptions,
): ValidationResult<InferOutput<S>>
