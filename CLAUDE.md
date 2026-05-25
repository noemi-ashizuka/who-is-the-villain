# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
bin/dev                          # Start development server (Puma + asset watchers)
bin/rails db:create db:migrate   # Set up the database
bin/rails db:seed                # Seed with fake users, deeds, and votes (uses Faker + this-person-does-not-exist.com)
bin/rubocop                      # Lint (rubocop-rails-omakase; max line length 120)
bin/brakeman                     # Security static analysis
bin/rails test                   # Run tests
bin/rails test test/path/to/test_file.rb  # Run a single test file
```

## Architecture

**Rails 8.1** app (Ruby 3.3.5) with PostgreSQL. No Node.js — JavaScript is managed via importmap.

### Domain model

- **User** — Devise auth (`database_authenticatable`, `registerable`, `recoverable`, `rememberable`, `validatable`), `acts_as_voter`, has one attached avatar via Active Storage + Cloudinary.
- **Deed** — A confession submitted by a user. `acts_as_votable`. Key fields: `title`, `content`, `public` (boolean), `villain_score` (0–100 integer, or `-1` for flagged), `ai_verdict` (string), `summary`.
- **Message** — Chat turn within a deed's conversation with the AI judge. Fields: `role` ("user"/"assistant"), `content`, `deed_id`.

### AI integration (RubyLLM + GitHub Models)

RubyLLM is configured to hit the **GitHub Models** inference endpoint instead of the official OpenAI API:

```ruby
# config/initializers/ruby_llm.rb
config.openai_api_key  = ENV["GITHUB_TOKEN"]
config.openai_api_base = "https://models.github.ai/inference/"
```

The model used is `gpt-4o`. Two separate AI flows exist:

1. **Deed creation** ([app/controllers/deeds_controller.rb](app/controllers/deeds_controller.rb)): A synchronous call is made on `create`. The AI returns a strictly formatted plain-text response that is parsed line-by-line for `SCORE`, `VERDICT`, and `SUMMARY`.

2. **Chat messages** ([app/controllers/messages_controller.rb](app/controllers/messages_controller.rb)): Each new message rebuilds the full conversation history from the `messages` table and sends it to GPT-4o using `with_schema` (OpenAI structured output). The response JSON has `{ score, messageContent }`. The deed's `villain_score` is updated on every chat turn.

### Voting (acts_as_votable)

Three mutually exclusive vote states — upvote, downvote, flag — are enforced in the controller: each action clears the other two before toggling its own state. Flag uses `vote_scope: 'flag'`; upvote/downvote use the default scope.

### Frontend

Bootstrap 5.3 + Hotwire (Turbo + Stimulus). Turbo Streams handle voting (upvote, downvote, flag, destroy) and message creation without full page reloads. Stimulus controllers live in [app/javascript/controllers/](app/javascript/controllers/).

### Routes & access control

`authenticate_user!` is a `before_action` on `ApplicationController` — every route requires login **except** `pages#home`. The deed show page renders the AI chat panel only for the deed's own author.

### Environment variables

| Variable | Purpose |
|---|---|
| `GITHUB_TOKEN` | GitHub Models API key (used as the OpenAI key via the custom base URL) |
| `CLOUDINARY_URL` | Cloudinary storage for user avatars |
