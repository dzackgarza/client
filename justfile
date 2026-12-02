
[private]
default:
    @just --list

[private]
test-commit:
    yarn checkformatting
    yarn lint
    yarn typecheck

[private]
test-push: test-commit
    yarn test

[private]
test-ci: test-push
    yarn build

[private]
_test-editor:
    yarn test --grep AnnotationEditor-test

[private]
_test-save-errors:
    yarn test --grep 'fetch-test|AnnotationEditor-test'

[private]
_test-annotation-quote:
    yarn test --grep AnnotationQuote-test

[private]
_install-test-browser:
    yarn playwright install chromium

[private]
_build:
    yarn build
