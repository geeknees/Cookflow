# Process Recipe MVP Plan

## Outline

Build the Rails MVP as a small monolith with recipe requests, generated recipe candidates, cooking sessions, chat messages, completion rating, and a replaceable AI provider interface. Keep the UI Rails-view based, mobile-first, and Japanese-labeled.

## Impacted Files

- `config/routes.rb`
- `app/models/*`
- `app/controllers/*`
- `app/services/*`
- `app/views/*`
- `app/assets/stylesheets/application.css`
- `db/migrate/*`
- `test/models/*`
- `test/services/*`
- `test/integration/*`
- `test/fixtures/*`

## Steps

1. Add tests for model validation, recipe JSON parsing, and primary user flows.
2. Add migrations and models for recipe requests, generated recipes, cooking sessions, and cooking messages.
3. Add the AI recipe generator service with a validated JSON parser and replaceable provider classes.
4. Add controllers/routes/views for home, generated candidates, recipe detail, cooking chat, completion, and history.
5. Add mobile-first styling.
6. Run targeted tests, migrate the test database, then run the full test suite.
