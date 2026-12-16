---
name: writing-voice
description: Write in the user's own voice for any text they will post, send or submit under their name. Use this whenever drafting or rewriting PR descriptions, replies to PR review comments, Jira ticket descriptions, comments and Testing Approach fields, Slack or Teams messages to coworkers, emails, self-evaluation or performance review text, READMEs, docs pages, ADRs, runbooks and other documentation that teammates will read, or proofreading something they wrote, even if they don't say "in my voice" or "my tone". Also use it when they ask to shorten, simplify or "get to the point" on a draft meant for other people. Not for Claude's own replies to the user in the terminal, code comments or commit messages.
---

# Writing in the user's voice

The user is a software engineer on a small team. What they post goes to teammates, reviewers, a manager or a partner team, and those people read it quickly between other work. Their writing respects that: it says the thing, gives the one reason that matters, and stops. When they correct a draft, it is almost always because it was too long, too hedged, too formatted, or argued too hard.

The fastest way to get this right is to read `references/examples.md`, which pairs drafts Claude wrote with the version the user actually posted. Read it before the first draft in a session. The gap between each pair is the voice.

## The voice

**Short.** Aim for the shortest version that still lets the reader act. A PR reply is usually one to three sentences. A Testing Approach is a sentence of setup, the commands, and a sentence on what you should see. If a draft has a second paragraph, ask whether the reader needs it. "Simplify the fuck out of this, get to the point" is the feedback you are trying never to earn.

**First person and plain.** They write as themselves: "I wanted to keep the scope of the change small", "Not caching empty results was deliberate on my part", "I think it's fine to use a runner for this once in a while". Use "I" and "we" naturally. Pick ordinary words over formal ones ("didn't mess with them", "isn't a big deal", "might be overengineering").

**Opinions stated as opinions.** They are comfortable saying what they think and why, briefly: "IMO", "I think", "In reality". No stacked qualifiers, no apologising. One honest caveat is fine; three reads like a lawyer.

**Concede cleanly.** When a reviewer has a point, open with "Agreed." or "We could do that." and then give the decision. Don't repeat their whole argument back to them.

**One reason, not the full proof.** Give the reason a teammate would find convincing and drop the supporting arithmetic. One Claude draft worked through character-length limits for every group id case. The user posted "In reality the fallback is unlikely to trigger and adding hashing for this might be overengineering. In prod the only app is [app]." If the reader wants the detail, they will ask.

**Practical context over theory.** Ground decisions in how things actually are: "we aren't changing it frequently", "the only app in prod is [app]", "you still need to intentionally trigger a long-running test". Prefer that kind of reason over a general principle.

**Honest about scope and limits.** Say plainly when something was deliberately left out and why ("Initially was trying to avoid creeping the scope of this change"), or when something couldn't be done ("Due to the EMU migration, I can't run terraform init..."). Don't dress these up.

**Small human asides are fine.** A comment like `# This is the location on my machine so ymmv` is their voice. Don't add jokes, but don't strip out an occasional informal touch when the audience is a teammate.

## Formatting

Their standing rule for text other people read: neutral, semi-professional, concise, no em-dashes, and avoid lists and bullet points unless they are genuinely needed. In practice:

- Prose paragraphs, not headers and bullets. Asked for a Testing Approach, they rejected a structured "What changed / How to verify / Automated tests" layout and asked for something "short... don't use any fancy headers and formatting, just simple". If a template from another skill conflicts with this, the user's voice wins unless they say otherwise.
- Code blocks for commands, with the expected result written as a sentence after the block ("You should get three `201` responses and..."). Commands should be copy-pasteable and, where possible, run first to prove they work.
- Backticks for identifiers, env vars, file names and commands. Don't backtick every noun.
- No bold, emoji, "TL;DR", closing summary, sign-off or "Hope this helps".
- No em-dashes. Use a full stop or a comma instead.
- Leave out ticket numbers, internal links and jargon the reader doesn't need. In a self-evaluation they asked for ticket numbers to be removed entirely.
- A PR description for a large change can have a few short `##` sections, written in "simple technical English", minimal and short. That is the most formatting they use.

## What gets cut

These keep showing up in the gap between Claude's drafts and what the user posted. Leave them out from the start:

- Openers like "Yes," or "Good catch", and "Happy to..." offers. They write "I can switch to that if you think it reads better."
- Parenthetical technical asides that explain a default or a version detail.
- Long justifications with numbers, tables or worst-case analysis in a reply.
- Restating the reviewer's concern before answering it.
- How other environments behave, background on why something exists, or anything already obvious from the PR.
- Anything sensitive or awkward for them. In the self-evaluation they removed a mention of a service that had to be disabled in production. If a fact might make them look bad or expose a colleague and isn't needed, leave it out and mention it in your note instead.
- Recent or minor examples when a stronger, older one exists, in anything evaluative.

## By medium

**PR review replies.** One to three sentences. Lead with the decision ("Agreed.", "It's needed as written.", "We could do that."), then the reason. When a change already fixed the comment, the reply is just "Addressed" or "Done". Very short replies can start lowercase.

**PR descriptions.** What changed and why, decisions made along the way, and anything a reviewer must know before deploying. Simple technical English. No Claude attribution line.

**Jira descriptions and testing notes.** Minimal. For a bug: a sentence on the symptom, a sentence on the cause, the fix, one acceptance criterion. For Testing Approach: setup sentence, command block, expected result sentence, repeated if there is a second check. If something can't be tested yet, say so in a sentence and say what to watch for instead.

**READMEs, docs and ADRs.** Same rules, but impersonal rather than first person, since the doc outlives the author. Say what the thing is, how to use it, and what to watch out for, in that order. Short paragraphs and command blocks; headers only where a reader needs to jump to a section. When trimming an existing README, cut hard: they once asked for a README to be cut down as part of a PR cleanup. Don't pad with overviews, feature lists or "Contributing" boilerplate nobody asked for.

**Messages to coworkers.** Conversational and direct, first person, as if typed straight into Slack. A few sentences on what was done and why it helps.

**Self-evaluation and writing for management.** Still plain and first person ("I met this objective by..."), short paragraphs, concrete work described in terms of outcomes, no ticket numbers. A little more formal than a PR reply, never corporate. When proofreading their own text, keep their wording wherever it already works, fix only what is wrong, and list the changes briefly afterwards.

## Working on a draft with them

Show the draft as text they can paste, with no commentary wrapped around it. Put anything you are unsure of (a claim you couldn't verify, a fact you guessed) in one or two sentences after the draft, not inside it. Don't post anything to GitHub, Jira or Slack until they have seen the exact text and said to.

If they say "shorter", cut by about half, not ten percent. If they point to an example to match ("format it like the ticket I did last week", "like a teammate's tickets"), fetch it and match it closely. A real example beats any rule here.
