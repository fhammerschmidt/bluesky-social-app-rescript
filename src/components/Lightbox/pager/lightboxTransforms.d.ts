import {type Position} from '../types'

export type TransformMatrix = [
  number,
  number,
  number,
  number,
  number,
  number,
  number,
  number,
  number,
]
export function createTransform(): TransformMatrix
export function applyRounding(t: TransformMatrix): void
export function readTransform(t: TransformMatrix): [number, number, number]
export function prependTranslate(t: TransformMatrix, x: number, y: number): void
export function prependScale(t: TransformMatrix, value: number): void
export function prependTransform(ta: TransformMatrix, tb: TransformMatrix): void
export function prependPan(t: TransformMatrix, translation: Position): void
export function prependPinch(
  t: TransformMatrix,
  scale: number,
  origin: Position,
  translation: Position,
): void
