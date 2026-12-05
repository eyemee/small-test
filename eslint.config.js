// Fails the build if browser JS uses syntax our supported browsers can't parse.
// Target: Safari / iOS 15+ (see TICKET.md). es-x flags ES2018+ features; we then
// re-allow the ones Safari 15 does support, leaving the ones it doesn't as errors.
const esx = require('eslint-plugin-es-x');

module.exports = [
  {
    files: ['public/js/**/*.js'],
    languageOptions: { ecmaVersion: 'latest', sourceType: 'script' },
    plugins: { 'es-x': esx },
    rules: {
      ...esx.configs['flat/restrict-to-es2017'].rules,
      // Supported in Safari 15 — allowed:
      'es-x/no-async-iteration': 'off',
      'es-x/no-rest-spread-properties': 'off',
      'es-x/no-promise-prototype-finally': 'off',
      'es-x/no-regexp-named-capture-groups': 'off',
      'es-x/no-regexp-s-flag': 'off',
      'es-x/no-regexp-unicode-property-escapes': 'off',
      'es-x/no-optional-chaining': 'off',
      'es-x/no-nullish-coalescing-operators': 'off',
      'es-x/no-optional-catch-binding': 'off',
      'es-x/no-bigint': 'off',
      'es-x/no-dynamic-import': 'off',
      'es-x/no-global-this': 'off',
      'es-x/no-promise-all-settled': 'off',
      'es-x/no-promise-any': 'off',
      'es-x/no-string-prototype-matchall': 'off',
      'es-x/no-string-prototype-replaceall': 'off',
      'es-x/no-logical-assignment-operators': 'off',
      'es-x/no-numeric-separators': 'off',
      'es-x/no-array-prototype-flat': 'off',
      'es-x/no-object-fromentries': 'off',
      'es-x/no-string-prototype-trimstart-trimend': 'off',
      'es-x/no-symbol-prototype-description': 'off',
      'es-x/no-json-superset': 'off',
      'es-x/no-export-ns-from': 'off',
      'es-x/no-import-meta': 'off',
      'es-x/no-class-fields': 'off',
      'es-x/no-weakrefs': 'off',
      'es-x/no-error-cause': 'off',
      'es-x/no-array-prototype-at': 'off',
      'es-x/no-string-prototype-at': 'off',
      'es-x/no-object-hasown': 'off',
      'es-x/no-regexp-d-flag': 'off',
      // NOT in Safari < 16.4 — left as errors: no-regexp-lookbehind-assertions,
      // class static blocks, private-in, top-level await, etc.
    },
  },
];
