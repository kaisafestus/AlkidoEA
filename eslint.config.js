export default [
  {
    ignores: [
      'dist/**',
      'node_modules/**',
      'Experts/**',
      'Include/**',
      '**/*.ex5',
      '**/*.mq5',
      '**/*.mqh',
    ],
  },
  {
    files: ['src/**/*.{ts,tsx}'],
    rules: {
      'no-unused-vars': 'off',
      'no-undef': 'off',
    },
  },
];
