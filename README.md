# Cookflow

## AI configuration

Development and production use the official OpenAI Ruby SDK by default.
Set `OPENAI_API_KEY` in the server environment before generating recipes.

Optional environment variables:

- `OPENAI_MODEL`: model used for recipe generation and cooking advice. Defaults to `gpt-5.5`.
- `COOKFLOW_AI_PROVIDER=mock`: use deterministic local responses.
- `COOKFLOW_AI_PROVIDER=http_json`: use the generic HTTP JSON provider instead of OpenAI.

Tests always use the mock provider unless a test injects a provider directly.
