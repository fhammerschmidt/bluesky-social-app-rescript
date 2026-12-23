// ReScript's JS backend emits namespace imports. Lingui macros require
// named imports, and otherwise remove the namespace without expanding calls.
// Keep this adapter limited to direct calls/tags in emitted ReScript files.
module.exports = function rescriptLinguiMacroImports({types: t}) {
  const source = '@lingui/core/macro'
  const supported = new Set(['t', 'msg', 'defineMessage', 'plural'])
  // A typed ReScript tagged template accepts raw numeric values. Lingui's
  // descriptor macro expects an ordinary TemplateLiteral (and records the
  // numeric expression in its placeholder metadata), so unwrap only the
  // explicitly used global String.raw tag in that macro's message property.
  function unwrapDescriptorMessage(call) {
    const argument = call.get('arguments')[0]
    if (!argument?.isObjectExpression()) return
    for (const property of argument.get('properties')) {
      if (
        !property.isObjectProperty() ||
        property.node.computed ||
        !(
          t.isIdentifier(property.node.key, {name: 'message'}) ||
          t.isStringLiteral(property.node.key, {value: 'message'})
        )
      )
        continue
      const value = property.get('value')
      if (!value.isTaggedTemplateExpression()) continue
      const tag = value.get('tag')
      if (
        !tag.isMemberExpression() ||
        !t.isIdentifier(tag.node.object, {name: 'String'}) ||
        !(
          t.isIdentifier(tag.node.property, {name: 'raw'}) ||
          t.isStringLiteral(tag.node.property, {value: 'raw'})
        )
      )
        continue
      if (
        tag.node.computed ||
        tag.scope.getBinding('String') ||
        !value.node.quasi.quasis.every(
          part => part.value.raw === part.value.cooked,
        )
      ) {
        throw value.buildCodeFrameError(
          'Use unshadowed String.raw with unescaped text in a ReScript Lingui descriptor message.',
        )
      }
      value.replaceWith(t.cloneNode(value.node.quasi, true))
    }
  }
  return {
    name: 'rescript-lingui-macro-imports',
    visitor: {
      Program: {
        enter(program, state) {
          if (!state.filename?.endsWith('.res.js')) return
          let changed = false
          for (const declaration of program.get('body')) {
            if (
              !declaration.isImportDeclaration() ||
              declaration.node.source.value !== source
            ) {
              continue
            }
            const namespace = declaration.node.specifiers.find(specifier =>
              t.isImportNamespaceSpecifier(specifier),
            )
            if (!namespace) continue
            changed = true
            const binding = program.scope.getBinding(namespace.local.name)
            const imports = new Map()
            const descriptorCalls = []
            for (const reference of [...binding.referencePaths]) {
              const member = reference.parentPath
              const use = member.parentPath
              if (
                !member.isMemberExpression() ||
                member.node.object !== reference.node ||
                member.node.computed ||
                !t.isIdentifier(member.node.property) ||
                !supported.has(member.node.property.name) ||
                !(
                  (use.isCallExpression() && use.node.callee === member.node) ||
                  (use.isTaggedTemplateExpression() &&
                    use.node.tag === member.node)
                )
              ) {
                throw reference.buildCodeFrameError(
                  'Use direct supported Lingui macro calls or tags in ReScript.',
                )
              }
              const name = member.node.property.name
              if (
                (name === 'defineMessage' || name === 'msg') &&
                use.isCallExpression()
              ) {
                descriptorCalls.push(use)
              }
              if (!imports.has(name)) {
                imports.set(name, program.scope.generateUidIdentifier(name))
              }
              const identifier = t.cloneNode(imports.get(name))
              identifier.loc = member.node.loc
              member.replaceWith(identifier)
            }
            for (const call of descriptorCalls) unwrapDescriptorMessage(call)
            declaration.node.specifiers = declaration.node.specifiers
              .filter(specifier => specifier !== namespace)
              .concat(
                [...imports].map(([name, local]) =>
                  t.importSpecifier(local, t.identifier(name)),
                ),
              )
          }
          if (changed) program.scope.crawl()
        },
      },
    },
  }
}
