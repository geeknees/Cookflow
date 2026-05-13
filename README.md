# Cookflow

Cookflow is an AI-first cooking assistant inspired by the idea that, with AI, a product is no longer a fixed artifact. It becomes a dynamic bundle of possibilities, continuously co-created with each user through their ingredients, constraints, mood, tools, questions, and decisions.

Cookflowは、「AIにより、プロダクトは固定された成果物ではなく、ユーザーと共創され続ける動的な可能性の束になる」という考えに基づいた料理支援アプリです。材料、制約、気分、道具、調理中の質問や判断を通じて、レシピは静的な検索結果ではなく、ユーザーとともに変化し続けるプロセスになります。

## AI configuration

Development and production use the official OpenAI Ruby SDK by default.
Set `OPENAI_API_KEY` in the server environment before generating recipes.

Optional environment variables:

- `OPENAI_MODEL`: model used for recipe generation and cooking advice. Defaults to `gpt-5.5`.
- `COOKFLOW_AI_PROVIDER=mock`: use deterministic local responses.
- `COOKFLOW_AI_PROVIDER=http_json`: use the generic HTTP JSON provider instead of OpenAI.

Tests always use the mock provider unless a test injects a provider directly.
