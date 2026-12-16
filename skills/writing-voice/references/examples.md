# Draft vs. posted

Each pair is a real draft Claude wrote and what the user actually posted or kept. Internal names are replaced with placeholders like `[app]` and `[teammate]`. Read for what changed between the two: what got cut, how the opening changed, where opinion replaced argument.

## PR review replies

### Reviewer asked "Do we gain anything by wrapping this?"

Claude's draft:
> Yes, it's needed as written. sqs-consumer v15 only deletes a message when `handleMessage` returns it (`alwaysAcknowledge` defaults to false), and our handlers return void, so without the wrapper every message would be redelivered. The alternative is setting `alwaysAcknowledge: true` and passing the handler straight through. Happy to switch to that if you think it reads better.

Posted:
> It's needed as written. `sqs-consumer` only deletes a message when handleMessage returns it and our handlers return void, so without the wrapper every message would be redelivered. The alternative is setting `alwaysAcknowledge` to true. I can switch to that if you think it reads better.

Dropped the "Yes,", the parenthetical, the version number and "Happy to".

### Reviewer suggested hashing a long group id to keep concurrency

Claude's draft:
> The fallback should be very unlikely to trigger. Source group IDs are either a provider name or `redox:<sourceId>`, where the producer caps the source ID at 100 characters, so the longest possible source group is 106 characters. In practice Redox source IDs are UUIDs, which gives a 42-character group. The only app in prod right now is [app], and `[app]:` plus even the 106-character worst case is 118 characters, which is under the 128 limit. The fallback also keeps ordering correct and only loses parallelism for that app, so I'd rather not add hashing unless we see the warning case in practice.

Posted:
> We could do that. In reality the fallback is unlikely to trigger and adding hashing for this might be overengineering. In prod the only app is [app].

Conceded first, gave the practical reason, cut all the arithmetic. About a fifth of the length.

### Reviewer suggested caching empty subscription results

Claude's draft:
> Not caching empty results is deliberate. Messages with no subscribers are acked and dropped, so caching an empty result would mean an app that subscribes within the TTL silently misses messages instead of just seeing them a bit late. The load test sources have no subscribers, so they hit the worst case for this, but prod sources normally do have subscribers. On the other two points, the cache key is the provider, message type and Redox source ID, so the number of keys is bounded by real source and type combinations and the eviction scan on a miss stays small. The 60s propagation delay is the trade-off we accepted for the cache, and it can be tuned with `MSGFACADE_SUBSCRIPTION_CACHE_TTL_MS`.

Posted:
> Not caching empty results was deliberate on my part. Messages with no subscribers are acknowledged and dropped, so caching an empty result would mean that an app that subscribes while the emptiness is cached misses messages instead of seeing them late. In practice the map should remain small, and the number of keys is bounded by the sources and is controlled by us. The subscriptions delay also isn't a problem in practice IMO. We aren't changing it frequently and when we do a 60s delay isn't a big deal.

Made it personal ("on my part", "IMO"), replaced the technical justification for the delay with how the team actually works.

### Reviewer said the retry policy contradicts its rationale

Claude's draft ended:
> ...The 503 and connection-error retries come from the shared hm-platform-api client and are the same as on main. Those can still replay a POST, so this narrows duplicates rather than removing them, and downstream apps already need to tolerate duplicates under SQS's at-least-once delivery. I'll reword the code comment and test name so they say that.

Posted ending:
> ...The 503 and connection-error retries come from the shared hm-platform-api client and are the same as on main. I wanted to keep the scope of the change small so didn't mess with them.

Replaced a technical caveat with an honest first-person reason.

### Reviewer flagged that a handler timeout leads to duplicate processing

Claude's draft:
> Agreed, the timeout doesn't abort the handler, so a stuck one can lead to duplicate processing. The timeouts in this PR keep the webhook POST and subscription lookup around two minutes at worst. The remaining gap was `getAccessToken`, which had no timeout, so I've added a 10s per-attempt timeout in hm-platform-api. Fully aborting via `AbortSignal` felt like more than the risk justifies here.

Posted:
> Agreed. The timeouts in this PR keep the webhook post and subscription lookup around two minutes at worst. The remaining gap was getAccessToken, which had no timeout, so I'm going to add a 10s per-attempt timeout in hm-platform-api. Initially was trying to avoid creeping the scope of this change.

"Agreed." on its own, no restating the problem, an admission about scope instead of a justification.

### Short replies the user wrote without a draft

> You still need to intentionally trigger a long-running test. I think it's fine to use a runner for this once in a while.

> the new token timeout I added limits the impact, and de-duplicating is a bigger change to the shared client

> This is an independent fix because previously the large payloads were overwriting each other in S3. I think it should stay whether we have the fifo group change on or off.

> Addressed

> Done

## Testing Approach (Jira)

### First draft (rejected)

Claude used a template with bold headers: **What changed**, **Scope or AC changes**, **How to verify**, **Automated tests**, each with several bullets, commands indented inside a bullet. The user's reply: "I want it short, make it formatted like [teammate] has done in his recent tickets. Don't use any fancy headers and formatting, just simple."

### What ended up in the field

> From the repo root on main, start the services with `pnpm svc:dev api fhir-messaging-facade`. In a second terminal, post the following three Redox messages. They have no `Meta.EventType`, so the facade sends them straight to the source dead letter queue, where their group id can be read:
>
> ```shell
> ...commands...
> ```
>
> You should get three `201` responses and the group ids `redox:SRC-A`, `redox:SRC-B` and `redox`. If you restart the services with `MSGFACADE_REDOX_SOURCE_GROUPING_ENABLED=false` and repeat, all three will come back as `redox`.
>
> With the services still running, run the added throughput test. On the corporate network, set `NODE_EXTRA_CA_CERTS` to the Zscaler certificate first so k6 can download its AWS library:
>
> ```shell
> export NODE_EXTRA_CA_CERTS=/usr/local/share/ca-certificates/zscaler.crt # This is the location on my machine so ymmv
> ```
>
> Then run the test:
>
> ```shell
> pnpm test:load:docker -e MSGFACADE_LOAD_SOURCES=10 -i 300 -u 20 fhir-messaging-facade-throughput.js
> ```
>
> The checks should pass and `msgfacade_remaining_depth` should be 0.

Compared with Claude's prose draft, the user cut "up-to-date", "That is how cert, staging and prod behave until their flags are turned on", and "the drain rate should be far above the roughly 1 msg/s of the old code", and added a practical setup step with a personal aside.

### When testing wasn't possible

Claude went through several drafts of a long explanation with a terraform dependency graph proof. The first got "simplify the fuck out of this comment dear god. Get to the point." What the user finally put in the field:

> Due to the EMU migration, I can't run terraform init for our local Keycloak because I can't pull the modules. Once I have access there should be a way to prove the fix works via the Terraform dependency graph. For now, we can just observe and see if the race happens again in CI

First person, honest about the limitation, says what to watch for, three sentences.

## Self-evaluation

### Feedback on a Claude draft

Claude's draft paragraph was about 130 words, cited six ticket numbers, and mentioned a service being disabled in production. The user's reply: "no ticket numbers. Shorter. no mention of audit consumer disabling." Earlier, on another section: "don't use the throughput example. It is too recent."

Revised version that was accepted:
> I followed through on longer pieces of work from start to finish. I took the Audit Consumer from a new service through to a controlled rollout, and I completed the AWS SDK v3 migration across all Node services. When setbacks came up, I stayed focused until they were resolved. Unit test timeouts kept coming back, so after fixing the immediate causes I made a broader improvement to test speed that stopped them recurring. I took ownership of security findings in the services I work on, removing vulnerable routes and stopping sensitive data from being written to logs.

### The user's own writing (before proofreading)

> I met this objective by sunsetting the audit events service in favor of the audit consumer. This will save about $20,000 in AWS costs next year. This also allowed us to reduce our dependency on SQL databases and HAPI FHIR.

> One of my main focuses this year was how the team could employ AI to improve our processes. This was successful as despite having only 2 developers, we increased our output year-over-year and the quality of output has improved.

Plain declarative sentences, a concrete number where there is one, no adjectives doing the selling.

## How the user writes prompts

Not something to copy into posted text (prompts are quicker and looser), but it shows the same instincts: imperative, no pleasantries, lowercase starts, the request and its constraint in one line.

> examine PR 1224. Rewrite the pr desc. Make it accurate and explain the substantive changes introduced and any decisions that were made during the process. Use simple technical english and keep it minimal and short. Use simple formatting.

> create a jira ticket for this fix. Fill out the description but keep it minimal.

> give me an updated reply. Make it short

> Also before this, give another pass to remove extraneous comments from the changes. I like minimal comment
