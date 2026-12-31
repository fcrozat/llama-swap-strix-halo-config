# TODO

Open decisions on the strix launchers. `AGENTS.md` holds the standing rules: how
to apply a config change without taking the agent's own model down, how to
measure what a model really costs, and what belongs to the distro package rather
than to this tree.

Measured 2026-11-22 through 2026-12-04. Three entries were already declared from
a load before this week: gufo-flash-next 112000 (111.8 GiB), gufo-inkling and
gufo-ds41 122000, measured 122002 - the first entry found claiming less than it
costs, and it now declares the measurement (§2). Retaken 2026-12-01 on gufo
0.7.0 with deepseek41flash 0.5.1 at 122930, declared 123000, parked with its
module 2026-12-04 (§14); un-parked 2026-12-05 as the module reached 0.7.0, and
retaken 2026-12-06 at a 121322 peak - the bump is visible in memory -
declaring 121500, and again 2026-12-09 on 0.41.0 at a 121817 peak (a FLOOR-
aborted row, the peak standing on the 12-06 precedent) so it now declares
122000. Four more - the `hipfire-*` set - are composed
from the engine's own load lines, which is a different method and says so in
the entry (section 5). The other ten were claims, and flash-next was
3.3x under-declared until someone measured it; §1 has the figures. gufo-inkling
has since moved off the host delta, because on a unified box the host number is
not the bigger one (§4).

A fourth measurement deleted an entry rather than changing a number:
`loom-inkling` measured 52867 on a path that turned out to serve the same GGUF
`gufo-inkling` already serves, and 70000 for a second copy of a 47000 model went
back into the pool (§6, §7).

**What is left.** Four questions were decided on the afternoon of 2026-11-24 and
all four are now in the config or parked with their precondition: §2's footprint
lever (the `run` macro asks 65536, tiered by role), §4's inkling trio (prefill
measured at 19k, thinking-off confirmed, effort left alone), §5's two hipfire
questions (no `$HIPFIRE_HOME` volume, no symtrunk pull), and §1's duplicate
DeepSeek (`deepseek-v4-flash` is out of the file). So were the two follow-through
items that survived them: the six `${run}` claims were re-swept at the 65536 the
macro actually asks (§1, 17:41-17:51, 51000 of claim back out of the pool), and
both decision models have answered through `/v1/systemone`. The gufo side of the
same lever was then looked at and deliberately left alone, and so was the last
question on this list:

1. §2's resident-set question, answered as asked: flash-next stays the warm
   default and ds41 stays exclusive. Traffic settled it rather than arithmetic -
   72 h of journal, 8302 requests to flash-next, exactly one load of ds41, and
   that load was the measurement that wrote ds41's number. The exclusivity has
   no victim yet, and since §14 parked ds41 it has no subject on the box
   either - the decision stands, ready for whatever claims that much next.

`--context` on the gufo side is no longer an open item and the reason is written
where a reader will meet it - the `gufo_serve_tail` comment - rather than left as
an unclaimed lever: this is the family with long-context traffic (the 108k prompt
in §1 is gufo, and the journal in §2 found no `${run}` load at all), so the
window that was cheap to cut over there has a buyer here. It costs ds41's
exclusivity and that cost is accepted, not ignored. Reopen it with a measurement,
not with the number.

The window itself stopped being an improvisation on 2026-11-24:
`run-mem-sweep.sh` carries the whole method - pin, prove the pin, watchdog,
refuse a non-empty pool, void a row on a foreign `capacity:` line, unpin on a
trap even if the sweep is killed - and defaults to a dry run that loads
nothing. That makes the next window a decision about cost rather than an hour
of care.

One thing is blocked, and it is not ours to unblock: the six parked entries
return when a reviewed module build exists for extension API 0.3.67 (§14).
Nothing else is blocked, but two things are owed, and both are ours: nothing on
this box has been measured on gufo 0.40.0 except the row added today (§1), and
the pool ceiling has lost the measurement that set it (item 1 below). §4's
device-versus-host question was closed by decision rather than by a root read,
and §4 says so plainly rather than leaving a note that somebody with root ought
to look.

2026-11-27: the LFM3 family landed five entries (§9) - 2B-class text, VL,
audio and decision shapes, claimed from the sweep rather than estimated. One
request is still open: the VL entry's image input, which no request has sent
yet - and which cannot be sent now, because §14 parked that entry.

2026-12-04: gufo moved to 0.40.0 (extension API 0.3.67) and the served set
moved twice. `deepseek41flash` and `lfm3` have no reviewed release at that API
level, so the six entries that need a module are parked - 26 down to 20 - and
re-enabling them is upstream's build rather than ours (§14). And
`gufo-qwen4-35b-a3b` arrived: 37.14 GB on a built-in arch with no module that
could go stale, measured at load 41886 with three instruments agreeing inside
1.5 GiB for the first time on this box, and claimed at 60000 rather than the
42000 the sweep suggested, because a retained RAM cache and four sessions of KV
are not resident at t0 (§13). Its vision is on and proven by an image that came
back described correctly, at 163 MiB rather than the 857 the sidecar weighs.

2026-12-08: gufo moved to 0.41.0 (extension API 0.3.76) and the served set
moved once, down. The release drops DeepSeek V4 Flash from the engine (BREAKING,
gufo-org/gufo#1715), so gufo-deepseek - the 113000 claim over a measured
112863 - is removed rather than parked: an engine that dropped the arch has no
re-enable date, and its 87 GiB under deepseek-v4-flash/ were deleted the same
day, on decision (§14 kept weights for a later runner; here there is no engine
for one, so the bytes were space before they were a fallback - unsloth's repo
still hosts the files and a re-download is minutes at the measured 280 MB/s).
The two modules
§14 parked resolved in opposite directions: deepseek41flash arrived in-tree at
the same 0.7.0 the store carried from git, so gufo-ds41 runs on the built-in
and the stale store copy was removed, not updated; lfm3 0.8.0 rebuilt from the
same git pin against 0.3.76, [installed, ready], the five LFM3 entries
loadable again. Qwen4 moved to the DFlash2 drafter the release ships - the
store model now carries it, 229 MiB against the Q5_K sidecar's 1607 - and the
claim follows down to 74000 on the file term, the load's word on the state term
owed at the restart (§13). Item 1's ranking is stale twice over now - it
predates ds41's 12-05 un-parking and today's removal: the largest live claim is
ds41's 121500, and that is what holds the 124000 ceiling up. Item 2's debt now
stands against 0.41.0 for every gufo entry.

2026-12-13: gufo moved to 0.42.0 (extension API 0.3.92) and the config did not
change. The image is `:latest`, so the version arrived by pull rather than by
edit: the registry's newest tag and the box's copy are one digest
(`sha256:da68a18f`), the resident container has run it since 12-12, and every
gufo flag the macros use is still in 0.42.0's `serve llm|asr|tts|decision|image
--help`, deprecated ones included - `--draft-policy`, `--draft-tokens`,
`--min-draft-tokens` are still accepted, now labelled deprecated and ignored.
What broke is the store, for the fourth time (§14 and the 0.36.0 pull before
it): `lfm3` had been rebuilt on 12-08 against 0.3.76 and 0.42.0 speaks 0.3.92,
so 21 container starts between 12-12 14:01 and 12-13 22:01 logged `extension
lfm3 is not built for this gufo` while the five LFM3 entries stayed in the
served set unable to load. Nothing was bitten, because no request reached one -
which is luck rather than design, and §14 is the record of what a request would
have cost. `ext update` on the same git pin (53d92491) rebuilt it against
0.3.92: 49 targets, no errors, `[installed, ready]`, store only and no restart.
The pin's own `api_version` is `>= 0.3.65` with no upper bound, which is why the
declaration never objected while the compiled module did - 0.42.0 moved the
boundary itself (#1864, #1831, #1910, #1918) and the source happened to follow.

Two things are owed by that. The five are not proven to load: `ext list` reading
`[installed, ready]` is the loader's verdict on the module, not a model behind
it, and proving the rest means asking for one of the five, which the router
would satisfy by evicting the resident model (§14's arithmetic). And every gufo
claim on the box is now a figure for a build that is not running - 0.42.0 moves
Qwen4-35B-A3B decode about +18% and reworks host page budgeting (#1894), so
qwen4's 74000 above all is a number for 0.41.0.

Two open items, both the kind that look like nothing:

1. **The pool ceiling cites an entry that is no longer served.** 124000 was set
   because gufo-ds41 measured 122930 and a ceiling below a model means
   llama-swap declines to start it (§2). ds41 is parked, so the largest live
   claim is now faf-flash-next at 115000, then gufo-deepseek 113000 and
   gufo-flash-next 112000, and the ceiling could come down towards them - not
   all the way to 115000 on faith alone. §12's RAM-tier demonstration it waited on
   is now done (2026-12-17): faf's cache does not give memory back under pressure,
   so 115000 is a measured figure, and the ceiling can be reconsidered against a
   confirmed floor rather than only following a claim it was waiting to prove.
   What is left is the difference between refusing and admitting a co-tenant that
   fills a box with no swap. Move it with the arithmetic beside it, and retake it
   the day a module lands.
2. **Eight live gufo entries have no figure for the build that is running.**
   0.40.0 is up, and since the restart that installed it the router has started
   two containers - the flash-next preload and Qwen4 - so exactly one gufo
   number on the box was set against the engine actually here: Qwen4's 60000,
   composed today over a load measured at 41886. Five of
   the eight were measured on a gufo whose build the entry never names; the two
   TTS variants inherited Base's figure and have never loaded on anything
   (§11); and `gufo-inkling`'s 50000 is not a measurement on any build at all,
   just 49300 inherited plus a drafter allowance (§8). The retakes this file
   has across a version moved about 1%, so the numbers are probably sound -
   what is unproven is that the eight still *load*, which is exactly what §14
   warns about. §1's last subsection lists them in the order to take them.

2026-12-09: both items are closed. Item 2: the eight were measured in the 12-08
sweep (§1's *After 0.40.0* subsection), and the entry the table never listed -
gufo-ds41, the largest live claim - took its own window, peak 121817 on the
in-tree 0.41.0 build, adopted at 122000; the largest live claim is therefore
122000, not the 121500 the 12-08 note carried. Item 1: the ceiling does not
come down. 124000 is pinned from below by ds41's 122000 - a ceiling under a
model is a refusal to start it - and from above by the box, whose most free
ever seen with nothing resident is 124910. The "could come down" premise needed
ds41 gone; ds41 is served, so it is moot, and the ~90% retighten note was
superseded by the 2026-11-24 raise. pools.mem stays 124000.

2026-12-17: gufo moved to 0.43.0 (extension API 0.3.111), the fifth pull to
leave the store stale (§14), and the served set grew by three and changed shape
twice. The image is `:latest`, so the version arrived by pull rather than an
edit, and three things moved in the store. The qwen4 chat-template module
(`0.2.0+sharp.1`) was removed store-only: 0.43.0 builds `qwen4_35b_a3b 0.1.0`
in and refuses a module over a built-in whose code it exports to dependents -
as inkling2 did in §8 and deepseek41flash on 0.41.0 - so qwen4 serves on the
built-in, the smoke test coherent and a subtle template regression unproven
(§13). `lfm3` was rebuilt against 0.3.111 (0.8.0, `[installed, ready]`). And
two extensions the served set did not have before were installed from git,
`krea2 0.1.1` and `flux_klein 0.1.0`, both from accemlcc, which is what three
new image entries ride.

Those three are measured on the build that is running, each claimed from a load
through the swap with a real request that answers, not a vendor's table:
`gufo-krea2-turbo` peak 36012, claim 36500; `gufo-flux3-klein` peak 23822,
claim 24000, its editing routes (img2img and multi-reference) answered through
the router; `gufo-qwen-image-21-turbo` peak 32821, claim 33000, a built-in
provider with no module to go stale. Each carries `in: [text, image]`,
`out: [image]`, proven by a request that returned an image.

The capabilities pass went across the served set the same day: 26 of the 29
entries now carry an `in`/`out` block - chat entries text-to-text, the
vision-chat trio (flash-next, inkling, qwen4) text+image-to-text, the image
trio above text+image-to-image, the audio pairs audio-to-text and text-to-speech.
Each block is a request that answers except ds41's, cited from its construction
rather than driven (no `--mmproj`, text-only by design, and its 122000 load
evicts the serving model with ~1 GiB of margin and no swap, so driving it is
not worth the churn; the entry says to drive on an announced window if a driven
citation is wanted). The three without a block - d1-omni-2b, laya, openjev-q4 -
are decision and omni models whose chat route 404s by design (§9, §1); there is
no text or image route to badge.

`gufo-27b` and `gufo-qwen4-35b-a3b` load beside each other at last. The
cache-directory ownership check that forbade a second gufo container over the
shared `/gufo_cache` is current on 0.43.0, not a 0.42.0 relic; 27b mounts its
own continuation cache (`gufo_cache_27b`, `${home}/.local/share/gufo/cache-27b`,
pre-created and user-owned, mounted at the same container path so
`gufo_serve_tail`'s `--cache-disk` is untouched) through a `gufo_pod_27b` that
is a hand-kept copy of `gufo_pod`, since macros take no arguments. Proven: with
qwen4 resident, 27b answered and `/running` showed both ready, no eviction -
the pair the pool always admitted at 119000 of 124000 but the cache lock
forbade.

§9's one open request is answered. `lfm3-vl-2b`'s image input is proven, the
parking that blocked it lifted when lfm3 rebuilt: a 128x128 PNG through the
swap answered "a red square", and a control green square answered "a square,
and it is green", so it tracks the image rather than guessing, and `in` moved
to `[text, image]`. The sidecar was already inside the 6035 peak (`--mmproj`
loads at startup), so the image path adds no memory and the 6500 claim stands;
lfm3-vl loaded beside the resident qwen4 with no eviction.

What the bump leaves owed, against the two the 12-13 note set. The five LFM3
"not proven to load" are answered: lfm3-vl proven above, and the text pair and
audio rows carry load measurements (§9, resolved 12-08). But every gufo claim
not retaken today is now a figure for 0.41.0 or 0.42.0, not 0.43.0 - the eight
measured on 0.41.0 (§1) are a version stale again, and as 0.42.0 did, 0.43.0
moves Qwen4's decode and reworks host page budgeting, so qwen4's 74000 above
all wants a retake. And `gufo-ds41`, staged 2026-12-16 for `--context 262144`,
`--sessions 3` and `concurrencyLimit 3` to match qwen4's shape, carried a claim
(122000) that belonged to a configuration nothing had measured. Retaken
2026-12-18 on the staged config, and the expert-cache grant held: base 123802
-> trough 1142 = 122660 MiB peak (engine delta 122562, device 120343), 131.3 s
to an answered chat. The third session and the doubled per-session KV came out
of the grant as predicted - the total rose only 660 MiB over the 131072/2-session
figure - and for the first time on a ds41 window the FLOOR did not trip (the
1142 trough cleared 1000), so it is a clean row. The claim moves to 123000; the
margin is still ~1.1 GiB and SwapTotal is 0.

Qwen4's retake, same day, the next window: pinned clean window on 0.43.0 with
the pi-adapted LoRA registered - the entry's shape as it serves now - 0 voided,
the pin proven refused on every non-loopback address: base 122786 -> trough
81197 = peak 41589 (engine 41442, device 36649), 24.6 s to an answered chat.
Host ~ engine to 1 MiB and device lower, the agreement the composition rests
on, and 41589 against 0.41.0's 41245 is 0.8% apart: the page-budgeting rework
did not move the t0 resident set. The suggested 42000 is again the cold-load
peak with the 8192 cache and the full KV not yet in, ruled out the same way;
the composed terms are unchanged (weights 35390, the cache proven resident
earlier today, state 23320 on the load line, the adapter's ~56 MiB of staging
inside rounding). The claim stays 74000 - now a pinned sweep's word on the
engine and adapter actually serving, where the 12-08 retake was 0.41.0's.

The batch retake, the same evening: the remaining thirteen gufo claims, three
pinned windows of five, 0 voided across all of them, every non-loopback probe
refused. That closes "every gufo claim not retaken today is now a figure for
0.41.0 or 0.42.0" - with the ds41 and qwen4 rows above, every gufo entry has
now been measured on 0.43.0.

    entry                  claim   peak   eng    dev    sugg   verdict
    gufo-flash-next        112000  98417  95429  92458  98500  stands - the floor again (12-08: 98806);
                                                                 the claim prices the warm set
    gufo-inkling            49500  40774  40687  36368  41000  stands - recomposed 48966 -> 49000
    gufo-27b                45000  44284  44162  39006  44500  stands
    gufo-qwen-image-21      33000  33089  33037    289  33500  MOVES to 33500 - image-driven, below
    gufo-krea2-turbo        36500  36235  36142    289  36500  stands - image-driven
    gufo-flux3-klein        24000  24061  23984    289  24500  MOVES to 24500 - image-driven, below
    lfm3-1.7b                5500   5325   5257   4023   5500  stands
    lfm3-vl-2b               6500   6245   6157   4733   6500  stands
    lfm3-audio-asr           3500   3168   3105   2817   3500  stands
    lfm3-audio-tts           3500   2921   2825   2613   3000  stands
    d1-omni-2b               4000   3498   3418   2925   3500  stands
    qwen3-asr                6000   5682   5604   5172   6000  stands
    qwen3-tts                6500   6655   6534   6187   7000  MOVES to 7000 - the larger
                                                                 instrument clears the bound
    qwen3-tts-customvoice    6500   6245   6165   5877   6500  stands
    qwen3-tts-voicedesign    6500   6138   6075   5877   6500  stands

The method gap the batch named is closed the next morning: run-mem-sweep.sh
gained DRIVE_IMAGE=1, which drives /v1/images/generations at 1024x1024 - the
shape the claims were measured at, activations included - and a fourth window
(2026-12-19, 0 voided) priced all three. qwen-image 33089 and flux3 24061
clear their bounds, moving the claims to 33500 and 24500; krea2's 36235 stands
under 36500, its standalone 36012 confirmed to 0.6%. dev reads 289 on all
three - the on-demand weight upload the entries' own comments record - so the
eng/host pair carries those rows. With this, every gufo claim is measured on
0.43.0, image entries included.

Then the same day, ds41 came off the hand-placed copy altogether. The entry had
been loading DeepSeek-V4.1-Flash-1017 (GSQ-RCO-IQ1_M) from a tree that
`gufo model install` never pinned; a fresh AD-IQ2_XS pull of 1214 - also not a
pinned file - landed its hc_attn_fn at q8_0, the kind of drift a pinned artifact
cannot have. `gufo model install deepseek41` pulled the 1214 the way
deepseek41flash 0.7.0 declares it - revision and SHA-256, `gufo model verify`
confirming the full 306 GB byte-for-byte - and the entry now points at those
bytes (UD-IQ2_XXS weights, the DSpark drafter), loader and artifact one contract.
The pinned window that measured it is the first load of the pinned bytes: base
123374 -> trough 1399 = 121975 MiB peak (engine delta 121753, device 119843),
188.7 s to an answered chat, and the 1399 trough cleared the FLOOR again, so
another clean row. The claim moves to 122000, 1000 under the 123000 above: the
expert-cache grant is adaptive, so the larger UD-IQ2_XXS base bought a smaller
grant and the total tracks the pool minus a margin rather than scaling with the
base. The rewire is live - the window's own restart applied it and the load
answered through the swap - and 122000 rides the next announced restart; until
then the router carries 123000, above the measurement and safe. The superseded
AD-IQ2_XS copy is off the store with the cleanup that made room: 284 GB, the
disk back from 90% to 75%.

## 1. The ten entries that were guesses, measured

Measured on 2026-11-24, swap pinned to loopback for the whole window (AGENTS.md,
*Measuring without other clients in the sample*). Sweep one 10:05-10:21, sweep
two 10:35-10:37, the laya re-run 10:46. One llama.cpp request per entry, then a
220-token decode, `host_available_mib` sampled from `/run/host/proc/meminfo`
every 0.4 s.

    entry                was    measured  how
    qwen3.6-27b-q8      45000      70726  trough, settled 70662
    qwen3.8-27b-q8      45000      67818  trough, settled 67803
    qwen3.8-27b         30000      54883  repeat 54674, 0.4% apart
    gufo-27b            30000      44288  trough; engine's own delta 42834
    ornith-35b-a3b      34000      32229  trough, settled 32189
    qwen3.8-35b-a3b     34000      31713  trough, settled 31691
    openjev-q4          26000      28046  trough, settled 27989
    laya                40000       1130  loaded, never driven
    gufo-deepseek       26000     112863  settled host figure; engine 101145
    deepseek-v4-flash   26000      87970  trough, run without its draft

Seven were under-claimed, by 1.08x (openjev-q4) up to 4.3x (gufo-deepseek); two
came in just under what they claimed (the two MoE entries, 0.93x and 0.95x); and
laya was 35x over-claimed - its file is 429 MiB. The config now carries these
figures, each with the method beside it.

What the numbers say is that `--ctx-size` is the bill, not the weights. The run
macro asked 131072 when these were measured and llama.cpp commits the KV at init
- settled and trough agree on every row - so a dense 27B pays ~36 GiB of context
state whatever it is asked to read: 17 GiB of weights measured 54883, 30 GiB
measured 67818. The sparse-attention MoE pays ~10 GiB for the same context.
laya gets clamped to `n_ctx_slot 8192` ("the slot context ... exceeds the
context the model can serve" - the parenthetical names whatever the macro asks
for, which is 65536 since 2026-11-24) and so costs about a gigabyte. The clamp
is on the slot only: `llama_context` still reports `n_ctx 65536` for it (§2), so
what a gigabyte says is what that container touches, not what it reserves.
openjev-q4 held 28046 without ever running a token, because it was never asked
one (below). Reduction is the lever, and the llama.cpp half of it is pulled
*and* re-measured: the macro went to 65536 and the six `${run}` rows were
re-swept against an empty pool at 17:41-17:51, which takes 51000 of claim out of
a 124000 pool. The gufo side, where `gufo_serve_tail` still carries `--context
131072`, was weighed against that and left alone - which is why the two largest
claims on the box, ds41's 123000 and inkling's 57000, are untouched by any of
today's arithmetic, and why that is a decision rather than a leftover (the
`gufo_serve_tail` comment carries the reason).

Two rows came from a load that evicted something and are void - openjev-q4 at
10:10 (delta 46, one eviction) and laya's baseline in between sweeps - because
this box answers from one of its own models: any request made between two
entries reloads flash-next and the baseline becomes the model being evicted.
Sweep two retook both on a verified-empty pool.

An empty pool is also not something this box can be handed. Ninety idle seconds
on 2026-11-24 logged six `/v1/chat/completions` against flash-next, one of them
a 108114-token prompt: another agent session works on these models. Every time a
sweep stopped flash-next that traffic brought it back inside twenty seconds,
which is three `capacity: model=gufo-flash-next evict=[gufo-inkling]` lines
taken inside measurement windows and one 502 for a request that was in flight.
It follows that a batch script which detaches and is waited on by a separate
tool call cannot measure anything here - returning from the wait is itself a
model request - so a sweep has to be one synchronous call, and a row is only
good while the journal shows no foreign `capacity:` line. Even synchronous is not
enough when that session is busy: the 13:28 window was clean of our own requests
and still voided both rows, twice evicted by traffic that wanted the preload
model back. A probe is the dangerous case rather than the merely inaccurate one,
because llama-swap does not know what an unmanaged container holds and will
happily load 112000 of pool onto a box where a probe already took 88 GiB - the
sweep therefore stops its own probe attempt and says so when the pool is not
empty (24753 MiB free at 13:33), rather than double-booking the machine.

### Re-swept at 65536, 17:41-17:51

The window AGENTS.md prescribes was taken once, in one synchronous call: pin
`:8080` to loopback with a watchdog, unload flash-next, measure six entries on a
verified-empty pool, unpin, leave the box answering. 609 s, zero voided rows.
The cost is on the record too: 37 `refused` lines while pinned, and no 500 and
no engine error, because refusing a connect cannot kill a generation in flight
the way an eviction can.

    entry                morning(131072)    peak   settled    back
    qwen3.6-27b-q8                70726    57670    57602   13056
    qwen3.8-27b-q8                67818    55526    55136   12292
    qwen3.8-27b                   54883    41824    41680   13059
    ornith-35b-a3b                32229    28855    28816    3374
    qwen3.8-35b-a3b               31713    27798    27748    3915
    openjev-q4                    28046    23717    23701    4329

`openjev-q4` is the first driven figure of the six: `/v1/systemone` answered it,
so that row is a load that was asked something, which no earlier row for it
could say. Peak and settled agree within 470 MiB on every row - the same
agreement the morning sweep found, and the reason a trough can be trusted here.
The six peaks are 50025 MiB below the morning's; the claims come down 51000 once
each is rounded up to the nearest 500: 58000, 56000, 42000, 29000, 28000, 24000.

What the six settle is §2's fit, and what they correct is its use. The dense 27Bs
gave up 12292 and 13056 where the fit predicted 13.2 GiB - to the gigabyte. The
MoE pair gave up 3374 and 3915, because sparse attention had spent a quarter of
what dense pays for the same window, so halving it halves a small term. And the
pair this whole section turns on, `qwen3.6-27b-q8` with `qwen3.8-27b-q8`, is
114000 of claim: refused under the measured 131072 figures, admitted again now.

`deepseek-v4-flash` does not load at all. llama-server exits while opening the
5.6 GiB draft: `failed to load model: unknown model architecture:
'deepseek4-dspark'`, so every request to it is a 500 after a 36 s wait. The
image is 33 h old and its digest matches the registry, so this is the current
llama.cpp build not knowing the arch, not a stale container or a bad file - the
main GGUF loads and serves fine, measured at 87970 with `--spec-type` and
`--spec-draft-model` dropped and a 200 back from a real request. gufo has the
same weights as a built-in (`deepseek_v4_flash`) and serves them as
`gufo-deepseek`, which is the entry that works.

Decided 2026-11-24 at 15:40: `deepseek-v4-flash` is out of the config, and the
honest reason is not memory. Its whole case was that 89000 costs 23863 less than
`gufo-deepseek`, but that saving is unspendable - the two can never both be
resident (201863 against a 124000 ceiling), so the row never held pool that the
other entry could use, and dropping it frees nothing. What it removes is a
second, slower, draft-free route to one GGUF (17.08 t/s against gufo's drafting)
and a row that has to be re-validated on every image bump. Because the entry no
longer carries them, this section is where the reasons its flags died now live:
the arch string `deepseek4-dspark` that build 13600 has never heard of, the
absent `nextn.*` tensors, and the `ngram-cache` measurement below.

Asked whether the draft could be fixed rather than dropped: no flag can, on this
engine. `--spec-type` lists `draft-dspark`, so the mechanism is compiled in, but
the arch string the draft file names is not - `libllama.so.1` in build 13600
(403dfcb03, the newest the registry has) carries `deepseek4` 148 times, plus
`deepseek2`, `dspark` and `dflash`, and `deepseek4-dspark` zero times. A flag
naming a mechanism and a file naming an arch the loader has never heard of is
not a misuse of the flag. Nor does the main file draft for itself: it declares
`deepseek4.nextn_predict_layers` and no `nextn.*` or `mtp.*` tensor, so
`draft-mtp` has nothing to read. `ngram-cache` is the one draft-free mode left. It is measured now, and slower,
and out of the config again. Tested on the entry itself through the swap at 14:08 -
the only shape that is safe while another session is live, because the router
serialises memory and an unmanaged probe does not - it loaded, served two 200s,
and decoded worse than plain: 15.02 t/s on a novel 266-token completion against
17.08 t/s for the same weights undrafted, and 16.22 t/s on a prompt built to feed
it (one sentence repeated ten times) that reached 0.446 acceptance, 144 drafts
accepted of 323generated. Those are llama.cpp's own numbers, not curl's wall
clock:

    slot print_timing: eval time = 17647.60 ms / 266 tokens (66.59 ms per token, 15.02 tokens per second)
    slot print_timing: draft acceptance = 0.16304 (15 accepted / 92 generated), mean len = 2.25

Verifying a drafted block costs this model more than its acceptance buys, at
least until something raises the hit rate far past 45%. Speculation is therefore
closed for this entry on evidence rather than by omission.
The entry ran the main model alone at 89000 up to the paragraph above, which is
where the judgement landed: out, on duplication rather than on footprint.

`laya` and `openjev-q4` are decision models, so a text request is refused by
design: `/v1/chat/completions` answers 501 "This model is a decision model
without text generation, use /v1/systemone". That endpoint is forwarded by
llama-swap and the model id comes from the body's `model` field as on any other
route, so both are reachable, and `laya` was driven for the first time on this
box on 2026-11-24 (unloaded again at 17:13). The schema is documented nowhere on
the box; it was read off the engine's own 400s, one field at a time:

    {"model":"laya","state":"...","questions":{"q":{"type":"choice",
      "instructions":"...","criteria":{"keep":"...","drop":"..."}}}}

`state` is required and a bare string is accepted; `questions` must be a
non-empty **object** (an array is refused); each question needs `instructions`
and a `type` of `choice`, `score` or `noul`; `choice` takes `criteria` as an
object, `score` as an array of 2 to 10 levels. The trap is `options`: the engine
accepts it and ignores it - the choice space is the criteria keys and it answers
from their descriptions. Answers are deterministic (0.1013 / 0.8987 to the last
digit across repeats) and `usage.output_tokens` is 0, because nothing here is
generated.

Driven, `laya` troughs at 1006 MiB and settles at 976 after five questions some
of which carried ~750-token states, against 1021 and 1130 from loads nobody
talked to: traffic does not grow it, so its 2500 is headroom over a measured
figure now, not an estimate of one. `openjev-q4` waited for the same admission
reason - 113000 of warm flash-next plus its own claim is over the 124000 ceiling
- and got the same treatment later in the 17:41-17:51 window: `/v1/systemone`
answers it too, peak 23717 and settled 23701. Both decision-model rows are
driven figures now, and neither is an idle load.

The ceiling those ten are measured against was settled on 2026-11-24, and not in
the direction the config comment asked for. It was 118000, a placeholder at
92.6% of the 127386 MiB this box has with a note to retighten it to ~90%; it is
now 124000, because gufo-ds41 measured 122002 and a ceiling below a model means
llama-swap declines to start it (§2). So the pool is 97.3% of physical RAM and
there is no headroom left in the arithmetic - what protects the box is that the
top two claims (123000, 112000) cannot fit much of anything beside them - the
cheapest claim in the file is 2500, and even that pair is over the ceiling. That arithmetic was only as good as the ten guesses,
and it was not good: under the old claims llama-swap would happily run
qwen3.6-27b-q8 and qwen3.8-27b-q8 together for 90000 of pool while the pair
actually wanted 138544 - 14 GiB more than the box has, and more than the
124000 ceiling was ever meant to allow. With the measured figures the same pair
claims 139000 and is refused, which is the whole point of the sweep. The
headroom that paragraph was asking for is earned rather than predicted now: the
macro asks 65536, the six rows were re-swept at it the same evening, and the pair
is 114000 and fits.

### After 0.40.0: eight entries have no figure for the running build

The upgrade is in - `gufo --version` says 0.40.0 - and since the restart that
installed it the router has started two containers: `gufo-flash-next` as the
preload and `gufo-qwen4-35b-a3b` for §13's measurement. Reading the journal for
today is enough to see it; nothing else ran. So exactly one gufo number on this
box was set against the engine that is actually here, and it is the new one:
Qwen4, claimed 60000 today over a load measured at 41886 (§13). What the other
eight rest on:

| Entry | Claim | What the file records beside it |
| --- | --- | --- |
| `gufo-deepseek` | 113000 | host trough 112863, settled - build not named |
| `gufo-27b` | 45000 | trough 44288, settled 44260 - build not named |
| `gufo-flash-next` | 112000 | the same sweep; loaded on 0.40.0, never read |
| `gufo-inkling` | 50000 | **not a measurement** - see below |
| `qwen3-asr` | 5500 | 2026-11-27, delta 5384 |
| `qwen3-tts` | 6500 | 2026-11-27, delta 6271 |
| both TTS variants | 6500 | inherited from Base, never loaded (§11) |

Say the honest thing about the size of this, because the temptation is to
inflate it: the only two retakes this file has across a gufo version moved about
1% - 2026-12-01 re-ran ds41 on 0.7.0 and the same load was 928 MiB hungrier on a
122930 claim, and the LFM3 rows went 5210 to 5271. So these eight numbers
probably still describe their models to within a percent or two. What that
argument does not touch is the other two findings:

- **None of the eight has been proven to load on 0.40.0.** §14 is the counter-
  example to any assumption there: the same upgrade took six entries down
  because their modules did not follow the extension API. The eight here are
  built-in arches and built-in audio providers rather than modules, which is why
  they are unlikely to be the same failure - and why nobody should assert it
  either way without loading one.
- **`gufo-inkling` has no measurement underneath it**, on any build: §8 records
  the 50000 as 49300 inherited plus the documented ~700 MiB drafter allowance,
  rounded up, and says in as many words that it is not a re-measurement. That
  gap predates the upgrade and survives it, and is worth whatever the next
  window is entirely independently of the version question.

So the item is cheap and small, in that order: no download, no new weights, one
window slot each, and `run-mem-sweep.sh` does the rest. Order by what the pool
arithmetic leans on - `gufo-deepseek` first, because 113000 is the largest live
claim after faf's 115000 and the ceiling decision above is stated in terms of
it; then inkling, on its own account; then 27b and flash-next; the four audio
services last, since §10's notes on them (`input_audio` on an unsuitable `serve`
form, what a voice clone returns) are engine behaviour as well as memory, and
§10 confirms only that `serve asr`, `serve tts` and `serve decision` still exist
in 0.40.0 - the one thing known about them since.

**Resolved 2026-12-08.** `run-mem-sweep.sh` took a pinned clean window per
entry on 0.41.0 - loopback bind, pool verified empty and settled, no foreign
`capacity:` line in any window - and every row came back clean, none voided.
The table above is the 0.40.0 one and is stale in two ways: `gufo-deepseek`
(113000) is gone, removed with the engine when 0.41.0 dropped DeepSeek V4 Flash
(gufo#1715), and `gufo-qwen4-35b-a3b` took its slot. The eight measured were
qwen4, 27b, inkling, flash-next and the four audio services. Two claims moved,
six were confirmed: **inkling 50000 -> 49500** (its first measurement on any
build, and on the DFlash2 drafter that replaced the DSpark one 0.41.0 removed -
load 40968 plus the 8192 cache bound, the +700 DSpark allowance superseded),
and **qwen3-asr 5500 -> 6000** (the one claim under tonight's measurement,
5670). The other six stand because the sweep's suggested column is the cold
first-answer floor, not the bill: qwen4's 74000, 27b's 45000 and flash-next's
112000 are composed worst cases the night's instruments confirm (qwen4
`state_reserved_mib=23320` unchanged, host ~ engine with device lower), and the
three TTS variants measure 6031-6352 under their 6500 bound. Both findings
above are answered for these eight: every one has now been proven to load on
the running build, and inkling no longer rests on an unmeasured claim.

The one entry the table never listed - **gufo-ds41**, the largest live
claim - was taken in its own window the same night. It is not a casualty the
way inkling was: its weights and DSpark draft are intact on disk, and 0.41.0
still serves every flag it rides (`--speculative dspark` and `--dspark-model`
listed; `--stream-experts` core now, tagged deepseek41), which is why the
deepseek41flash module came out of the store without taking the entry down.
The load peaked at **121817 MiB** - 495 over the 12-06 0.7.0 retake's 121322,
the two 0.7.0-lineage readings within 0.4% - and the sweep's FLOOR tripped on
the decode trough and aborted the row, as it does on every ds41 window (the
model leaves the box with ~900 MiB and SwapTotal is 0). The load completed, so
the peak stands as the largest instrument on the 12-06 precedent, and the claim
is adopted at **122000** (next 500 up). It stays a consistency check rather
than a clean re-price, and the 0.7.0-lineage figure ~1.6 GiB under the
superseded 0.5.1 122930 that set the ceiling; pools.mem at 124000 still admits
it alone.


## 2. Decide whether flash-next exclusivity is acceptable

With its measured 112000 it could not share the old 118000 pool with anything,
so every model switch evicted it and the next request paid a 10-20 s cold load.
It is also the preload model and the one interactive sessions run on, so the
switch cost was paid by whoever typed next. At 124000 it can share with the
cheapest claim (9000) and nothing else - one step, not a fix. The resident-set
question below is what this section was for, and it is answered there.

That is what already happened physically; the number only says so out loud. If
the cost is unwanted, bound the footprint instead of reflating the number back to
34000:

- `--sessions 4` -> 2 (state and KV per session)
- `--context 131072` -> whatever the clients actually use
- `--cache-ram-bytes N` (default is auto: half of free RAM, capped at 32 GiB)

Rough targets, measured the same way as the baseline: under 48000 lets it
coexist with a 27b, under 30000 with two of them. Write the chosen tradeoff into
the entry's comment so the next reader does not undo it.

### The slope, measured on qwen3.8-27b at a quarter context

15:03, same entry, same cmd, one flag appended: `--ctx-size 32768` after the one
already in the `run` macro. llama.cpp honours the last occurrence and says so -
`DEPRECATED: argument '--ctx-size' specified multiple times … only last value
will be used` - which is both the proof the override took effect (`n_ctx_slot =
32768` on the load line) and a warning that last-wins is a stopgap: a real change
belongs in the macro, not in a duplicated flag this build has started to
deprecate.

With the pool empty and that model the only thing resident, `MemAvailable` settled
at 88273 against 124752 empty: **36479 MiB**, where the same entry at 131072 took
54883 and 54674 the same morning. Two points make a fit rather than a curve:
**~201 KiB per token of context, and a constant of about 30 GiB** - KiB, not the
`B` this section said until 2026-11-24, when the arithmetic was checked against
the model file: 65536 x 201 KiB is 12.9 GiB, which with the 30 GiB constant
lands on the 43900 the fit was verified against, while 201 *bytes* would leave
the constant doing all the work. Of that constant, weights and the MTP draft are
17.7 GiB (16.45 + 1.28 on disk).

How much of the slope is KV is readable off the GGUF, and it is less than the
slope. `Qwen3.8-27B-UD-Q4_K_XL.gguf` is `qwen35`: `block_count 65`,
`full_attention_interval 4`, `attention.head_count_kv 4`, and `attn_k.weight`
is `[5120, 1024]` - `n_embd` by `n_kv_heads x head_dim`, that is 4 heads of
256 - so attention exists in 17 of the 65 blocks and the other 48 are the linear
path. The macro pins all of it (`--kv-unified`, `--cache-type-k f16`,
`--cache-type-v f16`, `--flash-attn on`, `--fit off`), so:

    2 (K,V) x 17 layers x 1024 x 2 B = 69632 B/token = 68 KiB/token
    -> 4352 MiB of KV at 65536, 8704 at 131072

The fit says 65536 tokens cost about 13.2 GiB. So the geometry is a third of the
ctx term, and what the extra ~9 GiB is got a direct look at on 2026-11-24 at
20:49 (§2's `-lv 4` window, `laya`) and is not what this section guessed:

- There is no KV allocation line. `-lv 4` really was on - the GGUF metadata dump
  (50 keys) only prints at that verbosity - and it produced no debug lines at
  all. The only sizes this build prints are `load_tensors` model buffers, one
  output buffer, and two `sched_reserve` compute buffers.
- Compute scratch is not the culprit either: `laya` at `n_ctx = 65536` reserved
  25.02 MiB (ROCm0) plus 9.01 MiB (ROCm_Host) of compute buffer - 34 MiB, about
  0.5 B per token of context. Its model buffers were 374.62 plus 52.27 MiB,
  exactly the 426.88 MiB file.

So the extra two thirds is not compute scratch, and that leaves the KV
allocation - but not a plain `n_ctx x geometry` reservation either, because
`laya` is a counter-example on this same engine. Its geometry is 120 KiB/token,
7680 MiB at 65536, and §1 measured the whole container at 1130 on load and 976
settled after five questions: about 0.65 GiB of that context is host memory the
engine touches. A `MemAvailable` delta counts touched pages, not reservations,
so the same instrument that produced the fit cannot see a reservation it has not
been made to fault in.

That is why the fit is not retired here. The 27B's 201 KiB/token rests on two
loads of that entry and nothing else; the candidates for the extra two thirds
are named, not proven: per-token cells for the 48 GDN blocks under
`kv_unified`, `context checkpoints enabled, max = 32, min spacing = 8192`, and
`Flash Attention over K/V rows enabled` - the last two read off the same log.
Settling it needs two loads of one qwen35 entry at two `--ctx-size` values with
the pool verified empty, which is the sweep method, not a verbosity flag.

The same three numbers off the other files, because they differ by 3x:

| entry | attention layers of n | KV dim | KiB/token | KV at 65536 |
|---|---|---|---|---|
| `qwen3.8-27b`, both quants | 17 of 65 | 1024 | 68 | 4352 MiB |
| `openjev-q4` | 16 of 64 | 1024 | 64 | 4096 MiB |
| `qwen3.8-35b-a3b` | 11 of 41 | 512 | 22 | 1408 MiB |

The ctx lever is therefore worth very different amounts per entry, which the
tier argued without knowing: halving context costs the 27B four times what it
costs the 35B-A3B. `laya` is a third shape again - `modern-bert`, 30 blocks of
fused QKV (`attn_qkv [1024, 3072]`, so MHA at 1024), no interval, 120 KiB/token
- and the 8192 in its file turned out not to be a clamp on what is allocated:
see the verification below.

What that says about the lever: cutting 131072 to 32768 returns 18.4 GiB - a
third, not three quarters - and 65536 predicts 9 GiB. Two thirds of the footprint
does not move with context, so no context setting makes a dense 27B small. It
does change the arithmetic this section is about: two of them drop from 110000 of
pool to about 74000, which puts inkling's 57000 beside one of them (94000) and
still not beside both (131000 against a 124000 ceiling).

The instrument caveat, because the two figures are not the same kind: the 131072
numbers are load troughs from this morning's sweep, the 32768 number is free
memory settled 30 s after a 154-token generation. What makes them comparable is
§1's own observation that settled and trough agree on every llama.cpp row.

The `-lv 4` window ran 20:49:12-20:52:32 on `laya` (the flag appended to that
entry's cmd, one restart, reverted by the same script afterwards) and its
predicted-versus-printed KV check could not be made: there is no printed KV, as
above. What it did settle is in the paragraph that asked for it - compute
scratch is 34 MiB, not 9 GiB - and one thing nobody expected: **the context is
not clamped.** `llama_context: n_ctx = 65536, n_ctx_seq = 65536` for a model
whose file says `context_length 8192`. The clamp is on the *slot*:
`n_slots = 4, n_ctx_slot = 8192`, preceded by `the slot context (65536) exceeds
the context the model can serve (8192: the training context, or what a linear
--rope-scale ...)`.
So a request cannot use beyond the model's ceiling, but the context was
constructed at 65536 anyway (`sliding_window 128`, `pattern 3`, `causal_attn 0`
are the other shape facts from that dump). What this does *not* do is put the
2500 claim in doubt: §1's laya rows are measurements, 1130 on load and 976 after
five questions, and the claim is the larger plus headroom, which is this file's
rule. What it does mean is that those rows are what the engine touches and not
what it reserves, so `laya` was never going to be the check on a KV size - and
with no KV line to print, that check does not exist on this build at any
verbosity.

The two pairs the raise below admitted are deliberately not in that window: they
stay unproven until something actually fails, which is the only evidence worth
spending a window on here.

Decided 2026-11-24 and applied: the `run` macro asks 65536 now, tiered by role,
and the journal is what said which roles exist - 72 h of it, 8302 requests to
`gufo-flash-next`, 116 to `loom-inkling`, 38 to `gufo-inkling`, and not one load
of any `${run}` model. The long window this macro was buying had no buyer in that
family, while the 108k-token prompt on the record (§1) is gufo traffic and keeps
its window, gufo having its own macros.

The order of the two halves mattered, so only one moved at a time. The pool
admits on claims, so a smaller `--ctx-size` changes what a container holds and
nothing about what the router allows; the entries kept their 131072-era claims
until re-swept, which left the config deliberately stricter than the hardware for
about four hours. §1's 17:41-17:51 re-sweep is where that closed, and it checked
the fit on the way through: 30 GiB + 65536 x 201 KiB says about 43900 for
`qwen3.8-27b` and the entry measured 41824, and the same fit over-predicted the
131072 point by a matching 4-5%. So it is a usable lever and a bad claim, and the
claims now carry measurements instead. Two dense 27Bs are therefore 84000 of pool
rather than the 74000 sketched above - worse coexistence than the fit implied,
still inside the ceiling, and inkling's 57000 sits beside one of them (99000)
but not both (141000). An entry that needs the full window says so itself, with one
`--ctx-size 131072` in its own cmd - not a second one after `${run}`, which
llama.cpp resolves to the last value while warning that it is deprecated.

Verified on the first `${run}` container after the restart, 16:07: `laya` came up
with `--ctx-size 65536` in `podman inspect`'s argv and `n_ctx_slot = 8192`. It
was admitted at 2500 beside a resident flash-next and evicted nothing, then
unloaded. That is also the cheapest way to check a macro change reaches the
family: pick an entry whose claim leaves room, not one that would move the warm
model. What 20:49 corrected is what `n_ctx_slot = 8192` was taken to mean: it is
the per-request ceiling, not the allocation - the context itself ran at 65536.

**Decided 2026-11-24: this is the resident set.** flash-next stays the warm
default and ds41 stays exclusive, and the traffic is what tipped it: 72 h of
journal, 8302 requests to flash-next against one load of ds41, and that load was
the measurement that produced the 122002. Two alternatives were weighed against
leaving it alone, and both cost more than they buy:

- `pools.mem` at 121000 instead of 124000 puts ds41's claim over the pool, so
  llama-swap refuses it rather than evicting flash-next. That protects a warm
  model nobody has complained about by making a measured entry unaskable-for.
- Changing what `hooks.on_startup` preloads (nothing, or the cheap pair) moves
  what is warm after a restart, not who wins the fight - and flash-next is the
  model the sessions actually run on.

So the cost is carried with its size known: one ds41 request makes the next
flash-next request pay 133.9 s. The footprint lever below remains the way out if
that ever stops being acceptable.

Scope, decided with it: **flash-next in this section means `gufo-flash-next`.**
`hipfire-flash-next` is a different quant (`qwen3.8:flash-next-mq4-xts`) on a
second engine, and it is a route rather than a resident-time candidate - its
`npu: 1` and its composed 95000 are there so the router refuses honestly, not so
anyone plans warm time around it. Everything above - who stays warm, who gets
evicted, what a reload costs - is the gufo entry, and the §5 pair involving the
hipfire one is not queued behind it.

### gufo-ds41 decided this section, 2026-11-24

Its first load here, on a pool that was free, took host available
124455 -> 2453 = 122002 MiB: 2 sessions, 131072 context, `--stream-experts`,
dspark draft, disk cache enabled, 133.9 s to `load_completed`, and
`gpu_device_used_mib` 120143 of 122880. Three things follow.

- The declared 114000 was 8002 MiB under what the model takes, and the pool
  allowed 118000, so llama-swap was permitted to start a model this box cannot
  hold. 2453 MiB left is not a margin, and the expert cache grows with use
  rather than stopping at the number.
- Writing the true figure alone is not the fix. At `mem: 122000` with the pool
  still at 118000 the entry exceeds it outright and llama-swap refuses to load
  it, which trades a near-OOM for a model nobody can ask for. The digit had to
  move together with the ceiling.
- Ceiling: holding ds41 alone means `pools.mem` above 122000, past 95% of the
  127386 MiB this box has, with the monitoring containers and page cache living
  in the remainder. Footprint: `--sessions 2` is already the small set, so what
  is left is `--context` and whatever `--stream-experts` sizes its cache from -
  measure the delta after changing one of them rather than predicting it, and
  note that 122002 at 131072 x 2 is roughly 46 GiB per session of context state,
  which says the context is where the memory is.

**Chosen 2026-11-24: the ceiling.** `pools.mem` is 124000 and the entry declares
122000, so the model stays askable-for and the pool states the truth. The cost
is accepted knowingly: the box runs at about 2.4 GiB spare with ds41 resident,
and 122000 of 124000 leaves less than the cheapest claim, so it loads alone and
every other model is evicted to make room - including the flash-next the preload
keeps warm. What was written down instead of measured is nothing: both numbers
are the load's own.

**Retaken 2026-12-01 on gufo 0.7.0: the same load, 928 MiB hungrier.** Pinned
window 15:08-15:14, pool emptied and left settled at 123981 before it started,
`deepseek41flash 0.5.1` on extension API 0.3.58, same flags. Base 123951 ->
trough **1021** = **122930 MiB** peak, the engine's own delta 122792, device
120649 of 122880, and 183.7 s to an answered chat through the swap rather than
the 133.9 s to `load_completed` the 2026-11-24 load reported. Four instruments,
and the host delta and the engine delta landed 138 MiB apart - the closest two
instruments have agreed on this box, and the reason this row needed no tie-break.

- The claim moves to 123000 (nearest 500 rounded up). `pools.mem` at 124000
  still admits it, so nothing about who gets evicted changes: 123000 plus the
  cheapest claim in the file, 2500, is still over the ceiling.
- What actually changed is the margin. That load left 2453 MiB; this one left
  **1021**. `SwapTotal: 0` on this machine, so nothing absorbs an overshoot - a
  claim that understates its model does not slow the box, it lets the OOM killer
  choose which container dies. Same 0.76% of a 122 GiB load, and a completely
  different failure distance.
- Which is why the sweep now aborts on a floor: this window ran with
  `FLOOR=1000` and came within 21 MiB of pulling it. Do not read that as the
  floor being tuned well - it was set from the arithmetic, and the load was
  worse than the arithmetic.
- What moved between the two loads is not isolated: same entry, same flags,
  different engine build and a cold page cache. 928 MiB on this load is 0.76%;
  nothing here attributes it to either cause.
- Worth saying plainly because §Tests is a rule about not trusting fields: this
  is the first time DS41 has run on 0.7.0, and `ext list` saying
  `[installed, ready]` was not the evidence. The load answering is.

The footprint lever stays available and is the better half if that exclusivity
stops being acceptable: cut `--context` from 131072 and re-measure the delta,
and the claim comes down with it. That is a second window, and it is the same
restart as §1's list. Asked and declined on 2026-11-24: the traffic that wants
131072 on this box is gufo traffic, so the exclusivity stands and the lever is
recorded as deliberately unpulled in `capacity-ttl.yaml` rather than left for the
next reader to discover. If it is ever pulled, `./run-mem-sweep.sh` is the window
and the claims move with the measurement, not with the flag.

### What the raise admitted, and why §1 got more important

A ceiling is a permission slip, so 118000 -> 124000 let in pairs that used to be
refused before start. Two of them are worth naming, because each is a measured
number leaning on a guess:

- `gufo-flash-next` (112000, measured) with `hipfire-4b` (9000) at 121000.
- `hipfire-flash-next` (95000, composed worst case, `npu: 1`) with the cheapest
  non-hipfire claim - `openjev-q4`, re-measured to 24000 the same evening, so
  119000 rather than the 121000 first written here. That pair was exclusive by
  arithmetic at 118000 (see §5's eviction record) and it is not any more. Under
  the scope rule above this is a routing fact, not a pair to plan around:
  nothing is warm because of it and nothing waits on measuring it.

The first is unproven and the second is out of scope. Neither is wrong, and the
router will only refuse what its own numbers say does not fit - which is the real
cost of the raise, and why §1's list moved up the queue while this one did not.

## 3. Give the repo a remote

Done 2026-11-24: `origin` is
`https://github.com/fcrozat/llama-swap-strix-halo-config` and `main` is pushed.
What remains of this section is the tail of it: the three safety bundles below,
and the rule that a force-push here is one-way and needs the whole audit redone.
The name was chosen as recorded here: `llama-swap-strix-halo-config`, engine
first, then AMD's name for this silicon - plain "Strix" is a pentesting tool and
a different APU family than the gfx1151 here.

Audited before publishing, every blob in the history rather than just HEAD (the
procedure and the checks are `PUBLISHING.md`): no credentials, no emails, no
`user:pass@` URLs, no private key material, and the only addresses anywhere are
`0.0.0.0` and `127.0.0.1`. Nothing names private
infrastructure either - `ghcr.io/gufo-org/toolboxes/gufo-runtime`,
`ghcr.io/yamz-labs/kyojin-glm` and the `kyuz0` toolbox all pull anonymously and
this box holds no registry credentials at all. Publishing with the real author
identity, deliberately.

History rewritten first, with every commit kept: llama-swap's own `README.md`,
`CHANGELOG.md` and `LICENSE.md` are out of it, the first two because they were
tracked before being gitignored and the third because its MIT text carries
upstream's copyright, not this tree's. Every hash changed. The `loom/gufo`
symlinks still appear in the older commits - they point at a `/nix/store`
output, which is a build id and not a secret, and the files themselves are gone
from the tip now (§6). A second pass then rewrote the
local account name out of every blob and every commit message: config paths read
`${env.HOME}`, which llama-swap substitutes for real, and the comments address
the reader as `$USER`.

What a clone gets is 16 files and 171 KiB - re-measured on the evening of
2026-11-24, after the day's rewrites and a new sweep script (the `config.yaml`
symlink counted as a link, not twice as its target): no binaries, no weights, no
upstream docs, and no local account name anywhere in the object store. Two
safety bundles sit in the home directory, both taken before the scrub, so both still carry the
name - `launchers-pre-rewrite.bundle` additionally carries the upstream docs.
Both are still on disk as of 2026-11-24. The readback they were kept for has
happened - `origin/main` was fetched and every object in it inspected, with no
account name, hostname, credential or private address in any path or blob. They
are kept a little longer on purpose: until the
SHA-cache probe below stops answering, they are the only way back to the state
before this rewrite. Each holds exactly what a rewrite removed, and the newest
holds the harness state this one took out.

Purged on 2026-11-24, on the owner's word: `.pi/subagentura-state.json` had been
in the tree. 230 bytes of agent-harness bookkeeping - a parent session UUID and
a telemetry correlation id - it arrived with a `git add -A` that only wanted the
config and was refreshed by a later one. Nothing personal was in it; what was
wrong is the category, box-local tool state in a public routing config, and the
live risk was the next `git add -A` after a harness release decides to write a
cwd or a prompt in there. `.pi/` is gitignored and the file is untracked, so it
cannot recur; the rewrite below removes the copies already committed.

`git filter-repo --path .pi --invert-paths` over all 56 commits, with
`--message-callback` rewriting the one commit message that quoted a hash this
rewrite invalidates - quoted hashes die, so it now names that commit by its
subject. `filter-repo` first refused to run: an `already_ran` marker from the
two earlier passes prompted, and with no tty that is an `EOFError` and nothing
happens; answering `n` starts an independent rewrite instead of continuing the
old mapping, which is what a different change wants. Post-rewrite the store is
56 commits, 254 objects, 138 blobs, 16 files, and `git fsck --unreachable` is 0
- the old objects are gone, not merely unreferenced.

Re-audited over that store, per needle and by shape: the account name is 0
whole-word and 0 as a `/home/` path (the only case-insensitive substring hits
are the word "cooperate" inside `PUBLISHING.md`'s own warning about exactly
that), `BEGIN PRIVATE` and `api_key` are the same line naming its needles,
`password` is that line plus the `sudo -n` comments, and the dotted names
anywhere in history are registry URLs, filenames and one hipfire label
(`dev.hipfire.variant`) - no hostname, no `user:pass@`, no key material. The two
UUIDs from the purged file are in 0 blobs, which is the check that the payload
left rather than just its path.

Third bundle in the home directory, `launchers-pre-pi-purge.bundle` (154 KiB),
taken before this rewrite. The push is a `--force-with-lease` naming the
pre-purge tip, so it fails rather than clobbering if anything else moved `main`.
After it every hash here is new, and anyone who cloned must re-clone or reset -
the door this section said was closed, reopened deliberately once.

A rewrite does not reach GitHub's cache of unreferenced commits. The pre-purge
tip still answers at its own SHA URL, and the `.patch` GitHub renders for it
shows the deleted file, so the two session UUIDs are readable there today.
Nothing reachable from a ref carries them - a fresh clone cannot even `cat-file`
that commit - and no machine but this one ever held the SHA. Decided 2026-11-24:
let GitHub's own GC expire it rather than open a support request over two opaque
ids. The probe is a `curl -o /dev/null -w '%{http_code}'` against that commit
URL; when it stops answering, the bundles above have no reason left and go.

Runnable as written, and the SHA comes out of the bundle rather than out of this
file, so the command survives any later rewrite of it:

```sh
OLD=$(git bundle list-heads ~/launchers-pre-pi-purge.bundle |
      awk '/ refs\/heads\/main$/ {print $1}')
curl -s -o /dev/null -w '%{http_code}\n' \
  "https://github.com/fcrozat/llama-swap-strix-halo-config/commit/$OLD"
```

200 twice on 2026-11-24 (20:44, then 21:02, when the page still rendered the
deleted filename six times), so all three bundles stay. Anything else - or a
page that no longer renders the deleted file - ends this section: the bundles go,
along with the paragraph that kept them.

### Addendum: 2026-12-28 publishing audit

A further object-store audit found a literal account name in one historical
commit message and a literal LAN address in AGENTS.md. A pre-rewrite bundle
was kept off-repo; `git filter-repo` replaced them with `$USER` and
`<private-IP>` placeholders. The counts above describe the 2026-11-24 tree,
not this tip; measure the current store rather than reusing them. A fresh
clone passed the same audit, config validation reports 31 models, and
`/health` answers OK. Publication uses `--force-with-lease` against the
pre-rewrite tip.

## 4. What the first inkling2 load left open

gufo-inkling was declared from the host delta (124441 -> 83577 = 40864 MiB with
the projector, 39972 without, at 4 sessions / 131072) while the same
`load_completed` line reported `gpu_device_used_mib=56150` (55250 without it),
and the question was which of the two the pool owes. Settled on the second load,
12:09 on inkling2 0.1.3 with the pool verified empty: host trough 41208, engine
`host_available_mib` delta 41064 - 0.3% apart, so both instruments agree - and
`gpu_device_used_mib=56348`. 57000 is now declared, on the device figure.

Which of the two is physically right is still not known - this box has one pool
of RAM, so 41208 and 56348 cannot both be the whole story, and the difference
has not been pinned to kfd pages being invisible to `MemAvailable` rather than
to gufo reserving device address space it has not committed yet. What is settled
is that the host delta is not safe on its own: at 47000 llama-swap would run
another 77000 of pool beside a model that may already be 55 GiB in. The other
half of the trap is timing: the residue fell to 7696 MiB once the weights were
uploaded, so a gufo entry measured after it settles under-reads 7x - the host
figure at that point is the staging buffers, not the model. Hence the rule for
this family: the larger of the two figures at `load_completed`, never a settled
one. What would actually close it is a second model loaded beside inkling with
/proc/meminfo watched the whole way - and exclusivity, or the answer never
arrives. The attempt at 13:28 was clean of our own requests and still voided both
rows: `capacity: model=gufo-flash-next evict=[gufo-inkling]` inside the inkling
window, `evict=[qwen3.8-27b]` inside the second-model window. Both measure an
eviction of the thing being measured, and a model that survives about 45 seconds
under that traffic cannot be made co-resident on demand.

Reading the pages instead of arguing about them does not work from inside a
container either. A watcher caught the gufo pid on the host six seconds into a
load and then found `smaps_rollup: Permission denied` (uid 1000 in here is not
uid 1000 out there), `0::/../libpod-<id>.scope` as the cgroup - unreadable at that
path - and `podman stats --no-stream` reporting `0B / 133.6GB` for a process
holding 41 GiB. That is the RSS blind spot from AGENTS.md confirmed for cgroups
and podman stats too: MemAvailable is the only instrument here that sees this
memory, and it disagrees with the engine by 15 GiB.

So 57000 stays, chosen because the other choice admits neighbours onto memory
that may already be gone. Three loads agree with each other (41208, 41064 and
41038 MiB of host against 56348 device, every time), so the gap is a property of
the accounting rather than of a lucky run.

Also open on that entry:

- decode was 43.4 tok/s on one 48-token completion, and 43.5 on a 74-token one
  after the 0.1.3 bump, so the figure reproduces even though it is still not the
  head-to-head against the Loom engine it replaced as the `Inkling-2-Mini` name.
  At 19k tokens of context it is 29 tok/s (34.5 ms/token), against 37-38 tok/s on
  the short prompts measured the same afternoon - so long context costs about a
  quarter of the decode as well as the prefill below.
- prefill at a length that means something, 15:04 with the pool empty: **19243
  prompt tokens in 18393 ms = 1046 tok/s**, against 74 tok/s for the same model at
  22 prompt tokens and 237 tok/s at 60. The short figures were fixed cost, not
  speed - roughly 250-300 ms of setup per request, which at 22 tokens is most of
  the request. Extrapolated, the 108114-token shape §1 logged is about a 100 s
  prefill on this entry: a client waiting on a long prompt here is waiting on
  prefill, and the 43 tok/s headline only describes the tail of it.
  Memory is the one thing that did not move: the host trough during that 19k
  prefill was 41989 MiB against the 41208 of its own load, 781 MiB for 19k tokens
  of state. Either `MemAvailable` is still not seeing what the context costs - the
  §4 gap again - or gufo commits context up front and the prefill adds nothing.
  Both readings keep 57000 the conservative claim.
- `enable_thinking: false` works, and the field to read is
  `usage.completion_tokens_details.reasoning_tokens`, not a top-level
  `reasoning_tokens`: with the switch the same prompt came back with
  `reasoning_tokens: 0`, no `reasoning_content`, and 91 completion tokens where
  without it the same prompt spent 143. The "still returned 41 reasoning_tokens"
  recorded here an hour earlier did not reproduce; one of the two is wrong, and
  the field path above is where a future check should look before a client is told
  this is off.
- the entry inherits `--reasoning-effort xhigh` from `gufo_serve_tail`, which the
  extension maps to 0.99 against its own unset default of 0.9, and its M4 log
  says effort barely moves this model while `high`-to-`max` only lengthens the
  reasoning on some prompts - so Inkling may be paying latency for nothing.
  Measured once each at 15:04 on one arithmetic prompt: absent 143 completion
  tokens, `reasoning_effort: high` 226, `xhigh` 169 (160 of them reasoning), every
  answer correct and no ordering to the counts. A per-request effort clearly
  reaches the engine, since the numbers move, but one sample cannot separate
  effort from sampling noise. Thinking-off (91 tokens, zero reasoning) is the only
  lever demonstrated here; retuning effort is not worth a restart until there is a
  fixed seed and a longer generation to compare.

Decided the same afternoon on the accounting gap: **57000 is the permanent claim**
and the discrepancy is documentation, not an open item. Settling it properly needs
root on the host - `smaps_rollup` answers `Permission denied` from here, the
libpod cgroup is unreadable, and `podman stats` reports `0B / 133.6GB` for a
process known to hold 41 GiB - and the prize is roughly 10000 of pool against the
possibility of seating a neighbour on a model already near 55 GiB. The engine's
own larger figure wins on a box where the cheaper instrument is the one in doubt.
Where the other 15 GiB goes is left for someone with root; nothing in the config
now waits on the answer.

### Addendum, 2026-11-25 00:13: the gap did not survive the weights

The entry now runs the mainline-layout root file (arch `inkling2_loop`, 744
tensors) on inkling2 0.1.4, and three loads from a pool verified empty put the
two instruments 4% apart instead of 15 GiB apart: host troughs 41037 and 41087
(0.12% apart, so a repeat rather than a lucky run) with the engine reading
`host_available_mib` deltas 41011 and 41049 against `gpu_device_used_mib`
39551 every time - the device figure now *under* the host one. The 0.1.3
pairing (host ~41100 against device 56348, three loads agreeing) was therefore a
property of that file set and that module release, not of gufo's accounting, and
57000 - declared permanent above, nine hours earlier - over-states the load by
about 7700. The claim is 49300: the larger load (41087) plus what
`--cache-ram-bytes` (8192) may still take. The trough already carried
`global_ram_bytes` 2413 of cache, so if that bound is global the room open is
5779 and the claim would be 46900 - the arithmetic §4 used - while if a session
can each reach it the sum is 49279. The wider reading is claimed: 2400 of pool
is cheaper than settling what the bound scopes.

That also changes what the open question is worth. It is no longer "is
MemAvailable blind to 15 GiB of kfd pages" - on this file set the engine reports
less device memory than the host lost, so nothing is hidden here. Settling the
old reading would mean loading the `Old_Support/` weights again beside
something else and watching /proc/meminfo, and nothing on this box wants those
weights. Root is still the price of reading the pages directly.

And decode is not one number, which supersedes the 43.4/43.5 bullet above:
guvo core runs a built-in prompt-lookup drafter whatever `--speculative` says -
it appears in `draft_accepted`/`draft_proposed` beside its own `lookup_*` fields
- and acceptance sets the rate. Measured the same night: copy-heavy rewrite
61.7 tok/s at 96.0% lookup acceptance, JS-to-TypeScript 43.7 at 87.0%, chat 42.4
and 43.1 on the shapes that draft little. Attaching the DSpark drafter instead
crowds lookup out (2 tokens proposed against 190) and moved copy-heavy to 38.8
tok/s at 62.8% acceptance while leaving code at 43.7 - so the flag is off, and
its vendor's copy-heavy x2.23 is not this box. Caveats: the variants generated
different lengths (727, 342, 246 tokens), one stream each, both on the
serial-fallback plan.

## 5. What the hipfire image switch measured, and what it left open

The four `hipfire-*` entries now run upstream's `ghcr.io/warpfront/hipfire:0.4.7`
in place of a local build of 0.4.2+patch.1. Verified without loading a model,
because the box had 8.7 GiB free and gufo-flash-next resident as every switch's
eviction candidate: the store reads, all four served tags resolve to files
already on disk (`fit` calls flash-next "installed, 116.7 GiB" - 0.4.7 still
honours the monolithic files the older build pulled), gfx1151 kernel packs are
baked in, and `serve <tag> 0.0.0.0:11435` still parses.

All four have since been loaded through the swap: `hipfire-4b` first, three
cycles, then 27b, 35b-a3b and flash-next. Each pass runs in one shell call -
spread across turns and the testing session's own flash-next traffic evicts the
model under test between them, which is what the first attempt did.

- They serve. `/ready` 5-15 s from an idle box (95 s for flash-next), streaming
  intact. hipfire's `usage` carries no per-second fields and its stream carries
  no `usage` at all, so the gufo trick in AGENTS.md does not transfer - but
  hipfire logs its own rate, and that is the better figure: `drafter=dflash
  tau=1.29 tok/s=19.7` on 27b, `drafter=mtp tau=0.85 tok/s=36.9` on flash-next.
  Wall
  divided by `completion_tokens` gave 66.7 tok/s on 4b and 89.0 on 35b-a3b (a
  2 s sample, so treat it as an order of magnitude).
- `podman stats` reads `0B` for these containers, so the accounting comes from
  the engine's own lines. Correction to what an earlier pass of this section
  said: 4101 MiB was never 4b's weight figure - `free_after_weights=` is memory
  still free, and differencing it against a remembered baseline invented a
  number. `fit` says 4b is 2.4 GiB installed (2468 MiB on disk) and plans 3.2
  GiB of it device-side.
- KV is `vmm`: `0 MiB committed at load`, then `kv_mapped_growth_per_token` as
  context is used. So a resident-set delta after a short probe under-claims, and
  each entry now holds the full-context worst case built as weights +
  `kv_bytes_per_token` x 262144 + prefill scratch + draft/vision:
  - `hipfire-4b` 8000 -> 9000: 3277 + 17408 B/tok (4352) + 1251 = 8973.
  - `hipfire-27b` 28000 -> 29000: 14937 + 34816 B/tok (8704) + 1746 transient +
    1810 dflash draft + ~420 vision staging and activation reserve.
  - `hipfire-35b-a3b` 32000 -> 25000: 18139 + 10880 B/tok (2720) + 2793 = 23652.
    Its 462 MiB `.mtp` sits on disk unclaimed - the load says spec off - so the
    old number spent 7 GiB of pool on a buffer that never loads.
  - `hipfire-flash-next` 32000 -> 95000: 62475 routed experts + 5115
    non-expert + 15045 reserve (its own census, which beats its 12126
    historical floor), plus the 6747 it commits at 262144 (5408 QSA context +
    512 gather + 827 MTP). `MemAvailable` fell from ~121 GiB to 33 with only it
    resident, ~88 GiB, so the composed figure and the host agree within a few.
- Two of those were wrong in opposite directions and the dangerous one was the
  small one. At 32000 the router would seat hipfire-flash-next beside
  loom-inkling (70000) because 102000 < 118000, while the pair would hold
  ~165000 of a 124.4 GiB box. With 95000 it says so before starting:
  `capacity: model=hipfire-flash-next evict=[gufo-flash-next] pools=map[mem:
  118000 npu:1]`. The eviction that used to happen physically is now a routing
  decision. It was exclusive by arithmetic too, not just `npu: 1`: the smallest
  claim that is not another hipfire entry was 26000 and 95000 + 26000 is 121000,
  over the 118000 of that day. The ceiling is 124000 now, so that pair is
  admissible - §2 records what the raise let in, and its scope keeps it a
  routing fact rather than a resident pair: flash-next there means gufo.
- `kernels: no closed route plan` on every tag, for four different reasons: arch
  5 (4b) and arch 6 (35b-a3b) both `UnsupportedRoute`, 27b because of its DFlash
  draft, flash-next because of the trunk overlay. All four then ran `predicted
  fallback ready, open (never sealed)` with unplanned kernels bound lazily after
  ready. The gfx1151 packs ship and verify; nothing on this card gets a sealed
  plan, so a hipfire throughput figure is measured-here, not
  guaranteed-by-upstream. Read the load lines of any tag before trusting its
  speed.
- Host deltas across time are worthless on this engine: with hipfire-4b
  resident, avail read 121001/121002/121003 MiB across three runs, while
  flash-next resident read 17159, 22002 and 25893 in the same state. The weights
  are read-only and file-backed, so they sit in reclaimable cache that
  `MemAvailable` counts as free. Use the engine's own logged figures.
- Thinking is the trap on all four entries, and upstream documents it: 64
  tokens and 400 both came back `content: ""`, `finish_reason: length`, all
  budget spent in `reasoning_content`. `chat_template_kwargs:
  {"enable_thinking": false}` fixed it end to end through llama-swap (295 chars
  of content, reasoning empty); `reasoning_effort: "low"` did not, as upstream
  says it would not - effort is prompt strength, never a think-token budget -
  and the `"thinking": "off"` form it also lists did not take on this tag.
  gufo's inkling2 extension ignored the same switch (section 4), so engine by
  engine, not by analogy.
- The NPU trunk engages and then takes nothing. For flash-next it packed 2.0 GiB
  of panels (`resident_bytes=2113536000`, `pack_ms=809`) against a built-in
  calibration measured on kernel `7.3.0-rc7-perfopt+`, GPU `0000:c0:00.0`, build
  `hipfire-0.4.2:npu-trunk-bf16-rowmajor-v1` - this host is `7.3.5-1-default` on
  `0000:c5:00.0` - and returned `rows=20 families=none plan=[gpu 0..20]
  predicted=+0.0%`. Whether a many-thousand-row prefill routes differently is
  unmeasured; the container claims `/dev/accel/accel0` either way, so `npu: 1`
  is not the thing at issue.
- The restart that applied these numbers took ~180 s to report the preload
  ready, against the 63 s measured an hour earlier on the same config. The
  difference: a 116.7 GiB model had just been through the page cache. Budget the
  long number after a big-model pass.

Also open on this engine:

- `$HIPFIRE_HOME` does not want a volume. Measured on the serve path at 15:17:
  `hipfire-4b` cold through the swap - answer in hand 6.0 s after the request,
  its 9000 admitted beside flash-next's resident 112000 with nothing evicted -
  left three things in `/home/hipfire/.hipfire` besides `models`: two pid files
  and a 112 KB `registry.cache.json`. The kernel work that start appears to do is
  reading, not building: `pre-compiled kernels: /var/cache/hipfire/gfx1151`, then
  one `indexed package verified` line per `.hsaco`, every path inside the image.
  The only other writes were a few `~/.cache/comgr/llvmcache-*` blobs, outside
  `$HIPFIRE_HOME` and small. A mount would persist pid files.
  The index this bullet used to cite as "429 MiB" is real but belongs to `fit`,
  and it is two orders of magnitude larger: evaluating a tag it treats as not
  installed wrote `cache/fit-headers/<hash>/` - four files, 93.1 GiB of apparent
  size over 320 MiB of real blocks. With that directory persisted the same probe
  went 7.51 s then 2.88 s, so that ~4.6 s is what a home volume would buy, on a
  diagnostic. Three reasons not to: serving never reads it; `hipfire_dir` is
  mounted `:ro`, so hipfire could not put it beside the weights even if it wanted
  to; and it lands owned by the container's root, so clearing it needs
  `podman unshare rm -rf` rather than a TTL. The flag is the answer - `fit
  --no-fetch` writes nothing (0.30 s, `registry.cache.json` only) and says `fit
  needs the model header` instead of building a replica. Probe with the flag and
  leave `$HIPFIRE_HOME` as `--rm` leaves it.
- `qwen3.8:flash-next-mq4-xts-symtrunk` is not on this box, so the sharing
  question cannot be measured, and the 66000 it rests on was never a measurement.
  The store holds `qwen3.8-flash-next.mq4-xts` at 116.68 GiB, a `gptq3` file at
  the same size and a 0.28 GiB trunk overlay; `-symtrunk` is a registry tag with
  no file behind it here. 66.0 GiB is what its registry header says - the catch is
  that `fit --no-fetch` quotes 66.0 GiB with no store mounted at all, so the
  number describes catalog metadata rather than anything installed. The pair
  arithmetic in the earlier pass of this bullet, 66000 plus gufo-inkling's 57000
  inside a 124000 ceiling, was arithmetic on a catalogue entry.
  What it would take instead: `hipfire pull` of roughly 66 GiB (327 G is free on
  that filesystem, so disk is not the obstacle), then a load that evicts whatever
  is resident, including the model an answering session runs on. And its own
  header-based `fit` at the trained 262144 says `DOES NOT FIT ... 62475 MiB routed
  experts + 5115 MiB non-expert weights`, so the context it would be capped to is
  the first thing to settle, not the last.
  Decided 2026-11-24: **not pulled**, and parked here as its precondition - a
  reason to want flash-next beside inkling, a context cap its own header accepts,
  and a window whose eviction an answering session can spare. A 66 GiB pull is an
  expression of intent rather than a measurement, and none of the three exists
  yet.

## 6. Inkling on Loom: closed, the package never needed Loom

Closed 2026-11-24, and not the way this section was written. The image serves
`inkling-2-mini-loom` with no loom module at all: `serve llm --model
inkling-2-mini-loom` resolves the package directory, reads its
`llm_config.json` (arch `inkling2`, `Inkling-2-Mini-UD-Q4_K_XL.gguf`, vocab
200058) and loads that GGUF on gufo's own inkling2 support - which is the arch
`gufo-inkling` reaches through its module. The load line says so
(`kind=text artifact=/models/inkling-2-mini-loom`, `vocabulary_tokens=200058`)
while `model list` still calls the same id `installed, no loaded extension
offers it`: that line answers "which extension advertises this id", and it was
never the reason a second binary was in use.

Measured through llama-swap, pool free both times, 4 sessions at 131072:
124109 -> 71242 = 52867 MiB and 124146 -> 71235 = 52911 MiB, 10.7 s and 8.3 s to
`load_completed`, 45.7 tok/s. Two things the Nix binary did differently, both
visible in one line: it took 71509 MiB because Loom sized the package's own
1048576-token pool, and it ran with a draft (`draft acceptance 74.6%`) where
this path reports `speculative=off`. Decode measured the same either way (45.7
against 45.2 tok/s on a 20-token completion), so the draft is not worth its
18 GiB at that length - whether a long generation separates them is unmeasured.
Neither the sandbox nor a missing symbol was ever the question the bullets below
were circling.

What went: `loom_pod`, `loom_image`, `loom_dir`, `loom_serve_llm` from the
macros, and `nix-loom-build.sh`, `nix-loom-gufo.sh`, `loom/README.md` plus the
`loom/` symlinks with them. Engines are three families now (AGENTS.md). The
5.9 GiB `gufo-nix` volume went too, on 2026-11-24: it was kept as the one thing
that could bring the Nix binary back, and once the image's own loader proved it
could serve the same weights for 52867 MiB against that binary's 71509,
rollback meant going back to a worse version of a path that already works. The
scripts are in this repo's history if a future module needs the build again.
`--replace-builtin` is still untested and moot while the core loader answers.

The record of the module attempt, kept because the health-check trap in it is
not about Loom at all:

`ghcr.io/gufo-org/toolboxes/gufo-runtime:latest` is gufo 0.36.0 (`4a7d8c6`) on
extension API 0.3.42. Both installed modules had been skipped since that pull:
`gufo serve` logged `extension deepseek41flash is not built for this gufo` and
the same for `inkling2` while `/ready` kept answering 200.
`./run-gufo.sh ext update` rebuilt both (`Updated deepseek41flash 0.3.0`,
`Updated inkling2 0.1.2`) and neither offered a newer reviewed release. Every
`gufo serve` flag the six gufo entries pass still parses - the misses against
`serve llm --help` were podman flags plus `--stream-experts`, which is a
`deepseek41flash` option rather than a core one.

The Nix build (the 5.9 GiB `gufo-nix` volume, `nix-loom-build.sh`,
`nix-loom-gufo.sh` and the two `loom/` symlinks) existed because loom wanted API
0.3.35 and the image then had 0.3.20. Measured against a scratch store
(`EXT_DIR=/tmp/gufo-ext-probe`, so the live store never saw it):

- The image ships the dependency: `libloom_text_embed.so`, plus a
  `loom-runtime-0.2.0` store path holding `loom_text_embed.h`,
  `loom_text_embed.cmake` and a pkg-config file - the `CMAKE_PREFIX_PATH`
  upstream asks for.
- `gufo extension install
  https://github.com/loom-fun/loom-gufo-extension@v0.3.7 --replace-builtin
  --yes` built and installed in under 90 s; v0.3.7 resolves to `e98bed99`, the
  `inkling-0.3.7` merge.
- `--version` then reports `loom 0.3.7 (module:....so)` where the built-in
  `0.3.6` was, and `model list` says `inkling-2-mini-loom  18.1 GB  installed
  (package, checkpoint)` - the line the Nix gufo gives, against the image's
  `no loaded extension offers it`. That is the whole remaining gap: upstream
  added Inkling-2-Mini in loom 0.3.7, the image bundles 0.3.6.

Then the load test with the module seated, which answered the question as it was
posed then: no. `loom-inkling` was repointed at
`${gufo_pod} --env GUFO_MODELS_DIR=/models ${gufo_image} ${gufo_serve_llm}
--model inkling-2-mini-loom`, validated (`config is valid: 18 model(s)`) and
asked for through the swap - which evicted `gufo-flash-next` to make room, so
the pool was free when it died:

    [loader] event=load_started kind=text
      artifact=/models/inkling-2-mini-loom host_available_mib=124212
    [ERROR] [server] event=fatal_signal signal=11

Three attempts, identical each time: about 230 ms from `container start` to
`container died`, `upstream command exited prematurely` in the swap log, HTTP
500 to the client. `artifact=` names the package directory, so
`GUFO_MODELS_DIR`, the module's offer and the command line are all fine, and
124212 MiB available rules out memory.

- `seccomp` was the first suspect, because a blocked `mmap` comes back as a
  dereferenced null and `loom_pod` passes `--security-opt seccomp=unconfined`
  for Loom's reservation. Run by hand with that flag on and the pool free it
  segfaulted in the same 227 ms, so the flag is not what the Nix binary
  supplies. Whether a working module would still want it is unknown - the
  crash is before any device work. Nothing passes it now: `loom_pod` went with
  the rest of the Nix path.
- Not a link mismatch: the module wants 42 `loom*` symbols, the image's
  `libloom_text_embed.so` exports 47, and none of the 42 are missing.
- `--replace-builtin` is the variable left untested. It seats the module where
  the built-in `loom-text` provider was, so double registration is the
  remaining suspect. Retry without it and read `gufo --version`: `loom 0.3.7
  (module:....so)` against `loom 0.3.6 (src/models/loom)` tells the two states
  apart.
- `run-gufo.sh` now passes `CMAKE_PREFIX_PATH` through when set, which is what
  let the build above link. The value has to be looked up inside the image
  (`ls -d /nix/store/*loom-runtime*`) because the hash moves with every build.
- Loom is still not in the reviewed registry - nine modules:
  deepseek41flash, diffusion_gemma, flint, gemma4, inkling2, lfm3, nemotron,
  strycast_qwen35moe, upscale - so it stays a git pin and `ext update` will
  rebuild it but never move it forward.
- `strycast_qwen35moe` and `upscale` cannot be installed on this API at all:
  "no reviewed release supports linux and extension API 0.3.42". Nothing here
  uses either; it matters only if the Qwen3.6-35B-A3B / Ornith 1.5 122B
  kernels are ever wanted.
- The module went back out: `./run-gufo.sh ext remove loom`. The live store is
  `deepseek41flash` + `inkling2` again and `--version` reports the built-in for
  every gufo entry, which is how it should stay - a module that segfaults has
  no business shadowing the built-in provider in a store all six gufo entries
  mount. `/tmp/gufo-ext-probe` (8.7 MB) can go too.
- The intermediate state, back on the Nix binary, measured
  `load_started 124602 -> load_completed 53093` = 71509 MiB at 4 sessions /
  131072, within 61 MiB of the `124910 -> 53340` already recorded above the
  entry, so `mem: 70000` was twice-measured when it was set - of that binary,
  which is why §1 wants it lowered for the path running today. 11.2 s to
  `load_completed`, then 45.2 tok/s decode, ttft 208.7 ms, draft acceptance
  74.6%.
- What adopted instead, with no module involved: an entry running
  `${gufo_pod} --env GUFO_MODELS_DIR=/models ${gufo_image} ${gufo_serve_llm}
  ${gufo_sessions} --context 131072 --max-tokens 4096 --model
  inkling-2-mini-loom` - the ordinary `${gufo_serve_llm}`, the same one the
  other gufo entries use. That entry existed for one day and §7 is why it does
  not any more.

## 7. `loom-inkling` is gone: one Inkling, and the recipe instead

Its name and its alias (`Inkling-2-Mini-Loom`) both promised Loom; what ran was
gufo's own inkling2 support over the GGUF `gufo-inkling` already serves. Same
weights loaded twice under two claims, 70000 for the second copy of a 47000
model - 18 GiB of the box spent on a name, in the same pool that §1 and §2 are
arguing over. Folded into `gufo-inkling` on 2026-11-24; 16 entries validate.

What the fold keeps is the part that was actually new knowledge, written into
`gufo-inkling`'s comment rather than left as an engine: the module-free route to
these weights is `--env GUFO_MODELS_DIR=/models` plus `--model
inkling-2-mini-loom` in place of the two `--model`/`--mmproj` paths, which is
the fix for the documented trap where a `podman pull` leaves the `inkling2`
module stale, skipped, and `/ready` still answering 200. One line edit, not a
second binary.

Nothing had to be migrated. A month of the unit's journal (from 2026-10-25)
holds no request for `Inkling-2-Mini-Loom` - the fourteen grep hits that looked
like traffic were `/models/inkling-2-mini-loom` paths in the container's own
load lines, matched case-insensitively - and `Inkling-2-Mini`, the alias
`gufo-inkling` serves, is untouched.

What the fold gives up is the pair of shapes that §6 left open: this entry was
text-only at an explicit 131072 with no projector and no RAM-cache cap, while
`gufo-inkling` is image-capable with `--cache-ram-bytes 8589934592` pinned.
Nobody has tried whether the core loader takes a projector at all, so "text-only
without the module" is still the unproven half rather than a lost capability. If
a second context shape is genuinely wanted, it should be a second entry over
`gufo_run` with its own honest `mem:` - which is a different thing from a second
engine, and different from this: an entry whose name described a loader it no
longer used. The half about the projector closed on 2026-11-26: §8.

## 8. Inkling moved into gufo core, and the pull that did it took ds41 down too

gufo 0.37.0 (684b716) extends API 0.3.47 and lists `inkling2 0.1.0` under
`Built extensions` in `gufo --version`, so the arch is in the binary and needs
no module. `gufo model list` agrees from the store: `inkling-2-mini  inkling2
18.8 GB available`. Both arch keys the external module registered are present
in 0.37.0's own object code (`inkling2` and `inkling2_loop`), which is the
difference between "the README says so" and this box loading the mainline file.

The general lesson is the one to keep: **read `Built extensions` before
installing anything for an arch.** An arch that arrived here as a module can
move inside the engine on a later build, and then the installed module is the
problem rather than the solution - it goes `needs update` on the next pull,
gufo skips it, and `ext update` builds it back over the built-in. So the
`inkling2` 0.1.4 install was removed (`./run-gufo.sh ext remove inkling2`,
store only) rather than updated, and `ext list` now reads
`inkling2 0.1.0 [built-in; 0.1.4 available]`: core serving it, the newer module
left out on purpose. `ext list` naming 0.1.4 is not a to-do item.

The same pull took `deepseek41flash` from ready to `needs update` on 0.3.47,
and that one has no built-in to fall back to: `--stream-experts` is not a core
`serve llm` option, so a skipped module is an "Unknown option" load error on
`gufo-ds41`, not a slower load. `./run-gufo.sh ext update` (48 objects, HIP
kernels included) returns it to `[installed, ready]`. One module left in the
store, one entry depending on it.

Proven through llama-swap at 07:12-07:14 on 2026-11-26, with the entry's own
command line and nothing in the module store: `load_completed` reports
`model=inkling-2-mini sessions=4 context_tokens=131072 speculative=off` after
67.1 s, no `not built for this gufo` and no `Unknown option` anywhere in the
log. The router's line for it is `capacity: model=gufo-inkling
evict=[gufo-flash-next]` with `pools=map[mem:124000 npu:1]`.
Image input answered on the same build: the 64px solid-red PNG came back "red",
`finish=stop`, `prompt_tokens=36`. That also closes §7's unproven half - the
core loader takes `--mmproj`, so a projector is not a module-only capability.
Text answered too, and fell into the trap AGENTS.md already documents: 900
tokens of budget, `finish=length`, 899 of them `reasoning_tokens`, `content`
empty. The image probe at 600 finished in 85 tokens because the answer needed
none of that.

What it costs is now the interesting part. `load_started host_available_mib
=124071` (flash-next had already given its 111 GiB back - the host read 12937
MiB available while it was resident) and `load_completed host_available_mib
=90291`: a delta of **33780**, against `gpu_device_used_mib 33123` on the same
line - the two instruments 2% apart, the tightest pair this entry has ever
reported, and 7307 below the 41087 the module path measured twice on
2026-11-24 (§4's addendum). `inkling2: decode weight prefetch on (step 20.75 ms
with it, 23.55 ms without)` is the new mechanism in the log and a plausible
reason; 47.0 tok/s decode against the 43.5 recorded then points the same way.

The claim still says 49300, deliberately. One load with a clean baseline is not
the method: no loopback pin, no second load to show the trough is the resident
set rather than cached file reads, and the reduction is the direction that gets
two models loaded that do not fit. What a sweep owes this entry is the pair at
4 sessions over 131072 on a pool verified empty - `./run-mem-sweep.sh` - and if
it holds near 34000, roughly 7000 of pool comes back, which on this box is
almost another hipfire row. Until then the claim is an inherited figure
about these weights at this context, not a reading of the binary running
today.

Resolved 2026-11-27: the DSpark drafter is back on, on the 2026-11-23 root
file. The 2026-11-24 off decision rested on which tensor set the 0.1.x module
could read, and core's inkling2 carries its own DSpark paths, so that argument
was module history. What was actually measured on 2026-11-24 was the
`dspark-Inkling-2-Mini-Q8_0_Old.gguf` tensor set on the ext-API-0.3.42 build -
not the 2026-11-23 root drafter this entry now attaches, and not the binary
running today. What core was run for is the engine's own load line, and it
takes the root file: `speculative=dspark draft_limit=7` at load_completed.

Two findings worth keeping. First, `--draft-tokens` (and `--draft-policy` and
`--min-draft-tokens`) are deprecated and ignored in gufo 0.37.0 - each model
sets its draft length. The engine logs `deprecated_option option=--draft-tokens
action=ignored reason=model_owned` at startup and serves the model's own
limit, which is 7. Unsloth's depth-of-3 note for the new drafter is an
expectation the engine does not honor, so the flag is not kept in the cmd: it
would imply a control that does not exist. Second, the mechanism is now live
here and is working: across the twenty completions after the swap restart,
`acceptance_pct` ran 52.0-89.3% (r17 89.3, r18 57.3, r19 59.1, r20 85.4, r21
63.9, r22 85.7, r23 53.2, r24 82.3, r25 80.8, r26 68.3, r27 59.6, r28 70.5, r29
63.2, r30 52.0, r31 63.1, r32 68.1, r3 72.1, r4 66.9, r5 72.5, r6 88.0) against
the ~23 tok/s the same shapes read before the flag was on, with decode
30.9-64.1 tok/s. The lookup drafter still runs and reports its own
`lookup_accepted`/`lookup_proposed` (r31: 142/204).

A clean paired sweep - same shape with and without the flag, pool verified
empty, loopback pin, two loads each - is still owed, because the figures above
are live-session traffic, not a controlled comparison, and the pre-restart
~23 tok/s was an engine time-slice comparison rather than a pinned run. That
is what would settle the off-measurement outright. The claim (50000, up from
49300, plus the documented ~700 MiB drafter allowance rounded up) is an
inherited figure plus the documented drafter cost; it is not a re-measurement
of this build, and the pool error runs safe in the direction that matters -
an overestimate is pool the router holds back, never a load it permits that
the box cannot hold.

## 9. The LFM3 family: five entries, and what the sweep left unproven

Committed 2026-11-27 as 65143cf. The gufo-org/lfm3-gufo-extension (0.6.2,
revision a2135d8a5c134dd0e131753ce5ac62cf8e6513a3, extension API >= 0.3.20
against the 0.3.47 binary this image carries) installs the `lfm3`, `lfm3-vl`,
`lfm3-audio-asr`, `lfm3-audio-tts` and `d1` providers. Five entries, four
checkpoints under `/var/lib/models/llama/`, all 2B-class - nothing in this
family carries the big set's flags. One macro per serve shape, because the
shapes take different flags: `serve llm` takes the family tail (sessions,
max-pending, reasoning effort, disk cache), `serve asr`/`serve tts` take none
of it, and `serve decision` takes no sessions at all.

| entry | serves | context | claim (measured peak) |
|---|---|---|---|
| `lfm3-1.7b` | text, chat | 4096 | 5500 (5210; 5271 on 0.7.0) |
| `lfm3-vl-2b` | text, chat, vision sidecar | 16384 | 6500 (6035; 6056) |
| `lfm3-audio-asr` | `/v1/audio/transcriptions` | - | 3500 (3191; 3265) |
| `lfm3-audio-tts` | `/v1/audio/speech` | - | 3500 (3085; 2914 load-only) |
| `d1-omni-2b` | `/v1/systemone` decisions | 8192 | 4000 (3403; 3509) |

The numbers are the sweep's measurements from the 13:43 window (flash-next
unloaded, pool verified empty), peak = baseline - trough and rounded up -
not estimates, and not the settled figure. Retaken 2026-12-01 on gufo 0.7.0
(windows 14:35, 14:42 and 14:48, pool emptied and left settled): 5271 / 6056 /
3265 / 2914 / 3509. Four rows land within 2.3% of the 2026-11-27 figure; TTS is
171 under it because its repeat is load-only, and only `d1-omni-2b` moved -
3509 measured over a 3500 claim, which is why that claim reads 4000 now. The
host peak was the largest instrument on all five rows: the engine's own
`host_available_mib` delta and `gpu_device_used_mib` came in under it every time
(5182/4017, 5958/4727, 3151/2817, 2832/2613, 3428/2925). The first attempt at
that sweep was discarded and re-run - it baselined while 27 GiB was still
coming back from the eviction, so it reported peak 0 and resid -22882; the
settle guard in AGENTS.md "Memory: measured, not guessed" is that. The text pair was answered in the
window: a real 46-token reply on the 1.7B (595.8 prefill tok/s, 109.0 decode
tok/s) and 115 tokens on the VL entry (601.9 prefill, 110.5 decode). The audio
and decision entries could not be answered in the window: their endpoints are
not `/v1/chat/completions`, so the sweep's drive leg got 404 and only the
load legs measured. They were asked directly through the swap just after the
window closed: `/v1/audio/transcriptions` answered 200 with the fixture WAV's
reviewed transcript, `/v1/audio/speech` answered 200 with a valid 24 kHz
16-bit mono WAV (138284 bytes, male voice, seed 42), and `/v1/systemone`
answered 200 with `refund = yes` (0.948) and `team = billing` (0.978).

No aliases anywhere: each entry pins its install id with `--served-model-name`
and forwards the same as `useModelName`, because the swap sends that name
upstream. The audio pair pins the name because the extension would otherwise
report the same default public name (`lfm3-audio-2b`) for both entries, which
would leave the two indistinguishable in `/v1/models`.

What is recorded as a choice rather than a measurement, and it says so in the
file: `evict_cost: 5` on all five (the small floor of the set, not a load cost),
concurrencyLimit 4 on the text pair and 2 on the audio pair and d1 (the audio
docs imply 8 concurrent speech requests, but no load test has been run), and
the audio capability blocks as the only source of their badges - the speech and
transcription services report nothing to llama-swap for discovery to read.

What is still open:

- `lfm3-vl-2b`'s image input is **proven 2026-12-17** and the in block moved to
  [text, image]. The parking that blocked it lifted when lfm3 rebuilt for
  0.43.0 (§14): a 128x128 PNG through the swap answered "a red square", and a
  control green square answered "a square, and it is green", so it tracks the
  image rather than guessing a fixed answer. The sidecar was already inside the
  6035 peak (`--mmproj` loads at startup), so the image path adds no memory and
  the 6500 claim is unchanged; lfm3-vl loaded beside the resident qwen4 with no
  eviction.
- The text pair carries one 46/115-token smoke reply each, not a workload:
  no throughput at a length that means anything. The decode figures are
  one reply each, not a rate over a workload.
- The audio and decision rows carry a load measurement, not a followed
  request, inside the window. The direct requests went out afterwards, so the
  followed answer is one request each rather than a sequence - the entry
  comments record what each was asked and what it answered.

Nothing else is blocked by this family: the two text entries claim [text]/[text],
the audio entries claim transcription in/text out and text in/speech out, and
d1 carries no capabilities block - it is structured decisions through
`/v1/systemone`, the chat route answers 404 by design.

## 10. The qwen3 entries: built-in ASR and TTS, two audio services

Committed 2026-11-27 as 0d693c6. The gufo image's built-in `qwen3_asr` and
`qwen3_tts` extensions (0.1.0, extension API 0.3.47, against the 0.3.47
binary the image carries) serve two entries - no module to install and no
extension to build: the providers are built in, so `gufo model install
qwen3-asr` / `qwen3-tts` fetched only the weights (4.7 GB and 4.5 GB of BF16
safetensors under `/var/lib/models/llama/{qwen3-asr,qwen3-tts}/`, verified by
`gufo model verify`). No flags beyond the model path: the engines serve audio
at their documented defaults - context 1024 per chunk for asr, 4096 for tts -
and the audio shapes take no sessions/max-pending/cache at all.

| entry | serves | claim (measured) |
|---|---|---|
| `qwen3-asr` | `/v1/audio/transcriptions` | 5500 (5384) |
| `qwen3-tts` | `/v1/audio/speech` | 6500 (6271) |

The numbers are the engine's own load_started -> load_completed
`host_available_mib` delta, taken from alone loads inside the window (flash-next
unloaded, pool verified empty, no capacity line inside either measurement).
The sweep's meminfo-based trough was not trustworthy in that window - the
baseline sat mid-drain of the flash-next unload and never moved - so the
claim rests on the engine's delta, the method this repo prefers, not the
sweep's row. `gpu_device_used_mib` at load_completed was 5172 and 6124; the
larger figure is what the claim rests on, and both claims round the measured
figure up.

Both entries pin their install id with `--served-model-name` and forward the
same as `useModelName`, the same reasoning as the LFM3 audio pair. The two
services report nothing to llama-swap for discovery to read, so the
capability blocks (in/out) are the only source of their badges.

What was proven, through the swap, after the window closed:

- `qwen3-asr`: a real POST `/v1/audio/transcriptions` (the gufo fixture WAV)
  answered 200 in 3.9 s with the fixture's transcript, word for word.
- `qwen3-tts`: a real POST `/v1/audio/speech` carrying `reference_audio` plus
  `reference_text` (a base64 WAV and its transcript, the fixture's own)
  answered 200 with a valid RIFF/WAVE - mono 16-bit PCM at 24 kHz, ~3.3 s of
  audio. The Base variant's voice comes from the reference, so no `--voice`
  is registered; a named preset (`--voice narrator=WAV --voice-text
  narrator=TEXT`) is the operator's call and is documented in the entry
  comment. The `language` field takes the full name, not a two-letter code -
  `en` answers 500 with "unsupported Qwen3-TTS language".

Still open:

- No concurrency test: the claims are single-session alone loads;
  concurrencyLimit 2 is the same conservative floor the LFM3 audio rows carry,
  not a measured limit.
- `qwen3-tts` is unproven at any length or phrasing beyond the one
  synthesized sentence; per the docs, a transcript that does not match its
  reference audio makes the synthesis run to the `max_new_tokens` cap.
- `qwen3-tts` is not a fixed-speaker drop-in: the client's reference picks
  the voice. A CustomVoice-style entry would need a different checkpoint,
  which the registry does not offer for `qwen3-tts` (it offers the Base
  variant only).

## 11. The other two TTS variants: on the box, loaded and proven 2026-12-17

Committed 2026-11-27 as 31b0d3a, the same evening as §10. `qwen3-tts`
CustomVoice and VoiceDesign are two entries with the Base entry's shape and
Base's claim. `-validate` reads 25 models where it read 23. They were **not
applied** when written - no restart was taken - but they are in the served
config now and both were loaded and driven 2026-12-17 (the resolution is at
the end of this section), which closes the requests it left open. What follows
is what was read off the engine and the repository against what has been
observed.

| entry | the voice comes from | claim | claim's source |
|---|---|---|---|
| `qwen3-tts-customvoice` | `voice`, one of nine | 6500 | measured 12-08, driven 12-17 |
| `qwen3-tts-voicedesign` | a non-empty `instructions` | 6500 | measured 12-08, driven 12-17 |

**The variants are a config value, not a build.** The loader takes exactly
three shapes - "qwen3_tts: expected a supported 12Hz 1.7B CustomVoice,
VoiceDesign, or Base model configuration" - and reads which one it has from
`config.json`'s `tts_model_type` (`base`, `custom_voice`, `voice_design`; read
out of the three directories here: `base`, `custom_voice` with a nine-name
`talker_config.spk_id`, `voice_design` with an empty one). No flag selects a
variant, which is why `gufo serve tts --help` is the same text for all three
and why the entries differ only in `--model`.

**The registry does not sell them, and `model install` will not fetch them.**
`gufo model list --registry` offers the one `qwen3-tts`; `gufo model install
Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice` answers "no extension offers a model
Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice; see gufo model list" - installing by
repository is loom's path, not a way to name any HuggingFace model. So the
11 files each variant carries were pulled straight from HuggingFace at each
repo's main tip (CustomVoice `0c0e3051f131929182e2c023b9537f8b1c68adfe`,
VoiceDesign `5ecdb67327fd37bb2e042aab12ff7391903235d3`) into
`/var/lib/models/llama/qwen3-tts-{customvoice,voicedesign}/`, and each shard
matches the LFS sha256 the tree API reports for that revision (Base's
gufo-installed directory holds 7 files where these hold 11: it drops
`generation_config.json`, `configuration.json` and the two
`preprocessor_config.json`, 482 bytes between them) -
`38b1d597…f5137` and `391e8db2…0522`, both 3833402552 bytes where Base is
3857413744. `gufo model verify` has nothing to say about them: they are not in
its store index, which is also why they are not deduped - the
682293092-byte speech tokenizer is byte-identical (`836b7b35…1258`) across all
three checkpoints, so 1.4 GB of the 9 GB added here is a hardlink waiting to
be taken.

**Why 6500 could be inherited rather than left blank.** Same engine, same
28-layer talker and 5-layer code predictor, same 4096 default context, same
speech tokenizer, and a shard 24002192 bytes *smaller* than Base's. And the
one place a variant could plausibly spend more is closed: the speaker encoder
is Base-only ("Qwen3-TTS speaker encoding requires a Base model"), so a
CustomVoice voice is a lookup in a table where Base's voice costs an encoder
pass over reference audio. Base's measured 6271 MiB delta is therefore an upper
bound on both shapes and 6500 is that bound rounded up. The falsification is
cheap to catch: one load each, and `host_available_mib` either agrees or the
row gets corrected the way every other row here has been.

**What the pool notices.** 112000 (`gufo-flash-next`) + 6500 is 118500, so
either variant can sit beside the model this box answers from; Base *and* a
variant beside flash-next is 125000 against a 124000 ceiling, so the third one
asked for evicts somebody. Three 6500-class audio rows now carry a
second-hand pair among them.

Resolved 2026-12-17 - four of the five. Both variants were loaded through the
swap and driven, each returning a valid RIFF/WAVE, mono 16-bit PCM at 24 kHz:
CustomVoice with `voice: "serena"` gave 3.60 s of audio, VoiceDesign with a
non-empty `instructions` gave 2.56 s. What each costs was measured directly on
0.41.0 in the 12-08 sweep the entries already record (CustomVoice peak 6162,
VoiceDesign 6031, both under the 6500 bound as the no-speaker-encoder argument
predicts), and CustomVoice re-confirmed it on 0.43.0 at a 6114 MiB load delta,
so the claim stands on the build that is running. `GET /v1/audio/voices` does
report the roster: it answers 200 with the nine CustomVoice names (aiden,
dylan, eric, ono_anna, ryan, serena, sohee, ...) under the
`gufo.audio-tts-api.v1` schema, but only with `?model=` naming the entry - with
no model id it 404s "no model id could be identified". The `language` trap is
kept: `language: "en"` answers 500 "unsupported Qwen3-TTS language: en",
the full name as on Base. qwen4 and both variants then sat ready together with
no eviction, 87000 of the 124000 pool.

Still open, the one that is a floor rather than a finding: the concurrency
test. `concurrencyLimit: 2` on both is the same conservative floor §10 and the
LFM3 audio rows carry, not a measured limit, and nothing has run two speech
requests at once.

## 12. fastasfuck is on the box: one measured claim and the things still open

Added 2026-12-03: `${faf_pod}` / `${faf_run}` / `${faf_image}` / `${faf_model}`
in the macros, one entry `faf-flash-next`, and `./run-fastasfuck.sh`.
`-validate` reads 26 models where it read 25. **Applied** on 2026-12-03 at
12:42, announced: `daemon-reload` + `restart`, `/health` back to 200 in 4 s,
the preload's `Health check passed on http://localhost:10006/ready` 66 s later,
and both `faf-flash-next` and its alias in `/v1/models` - 32 ids, because
aliases are listed beside their entries. Nothing has been evicted for it. The
model loaded for the first time at 13:07 the same day, inside the sweep's window,
and item 1 below is that row.

The model is `Cheblan/ThinkingCap-Qwen3.8-Flash-Next-faf` (a thinking-cap
fine-tune of Flash Next in the `.faf` format, not the GGUF the other two Flash
Next entries serve). Weights are in `${dir}/ThinkingCap-Qwen3.8-Flash-Next-faf/`
and match the release card byte for byte: `weights.faf` 70337409024, `ngram.table`
51840252928, `vision.faf` 898331648. `inspect_weights.txt` alongside them says
`faf v4`, arch `qwen4exp`, `complete yes`, `mtp yes`, `prebuilt_fingerprint
1c74e30ce7e5a942` - the fingerprint the engine validates the table against, so a
truncated download is refused instead of served as if it were whole. Store and
`${faf_cache}` share `/dev/nvme0n1p6`, 119 GiB free after these files.

**What is proven and what is not.** Proven without a load, because the engine
offers a free pre-flight: `--print-config` applies the config and the flags and
prints every setting with its source before touching a device or a weight, and
the parser is strict in the same pass, so 1.4.1 accepting this argument set is
the whole argument-level check. Also proven by `diff`: the image's
`/opt/fastasfuck/fastasfuck-server.conf` is byte-identical to the repo's
`deploy/fastasfuck-server.conf`, so what this file's comment says upstream serves
is what upstream serves. Not proven: that it starts here, what it costs, how fast
it is, what it can do.

| | value | source |
|---|---|---|
| `capacities.mem` | 115000 | measured 2026-12-03: empty pool minus the floor the engine declares |
| resident at first token | 94332 | sweep peak on a pool settled at 123759 |
| load time | 19.5 s | via llama-swap, weights warm in the page cache |
| tok/s | unknown | 3 tokens on the sweep's prompt is not a sample |
| `capabilities.in` | `[text]` | `vision = on` and `vision.faf` installed, no image asked |

Nothing in this file is now taken from a vendor's table: 115000 came off a load on
this box, the `hipfire-*` rows in §5 are composed out of that engine's own load
lines, which is an observation of this hardware, and the items below are what is
left, in the order that costs least:

1. **Cold load, once, in a pinned window.** Done 2026-12-03, 13:06:53-13:09:23
   (130 s): `FLOOR=4000 LOAD_BUDGET=900 ./run-mem-sweep.sh --run
   faf-flash-next`. The pin was proven on the tailscale, LAN and IPv6 addresses
   of the box (all refused; localhost 200), the pool was emptied and *settled* at
   123749 MiB, and 0 rows were voided - no `capacity: model=` line landed in the
   window. Row: base 123759, trough 29427, **peak 94332**, resid 93931, answered
   19.5 s via chat. It logs no `host_available_mib`, so the host was the
   instrument, and the engine's own `MemAvailable 30.5 GiB after loading` agrees
   with it to 1.4 GiB - the calibration work after that line. The conclusion is
   AGENTS.md's rule for an engine that adapts: the claim **stays 115000** and the
   script's `suggested 94500 -20500` is not adopted, because that figure is the
   resident set at first token and the RAM tier above it is not yet full. Load
   seconds, the other thing this item existed for: 19.5 s request-to-answer, of
   which `65.5 GiB of weights loaded in 13.0 s`, with the weights already in the
   page cache from two probes that morning - a cold NVMe read is unmeasured, so
   `healthCheckTimeout: 900` stays generous on purpose.
2. **The co-residency test, which is the one that can lower the claim.** Done
   2026-12-17 in two pinned windows; the answer is no - **115000 stays**, and the
   ~21000 MiB is not freed. The mechanism the test was written against: the RAM
   tier has no cap of its own, held only by `prompt-cache-ram-margin-gib = 4` and
   a writer-side watch that reads `/proc/meminfo` once a second and frees entries
   down to margin + 1 GiB when anything else grows (`serve/prompt_cache.hpp`,
   `Options::ram_watch_*`, whose own comment says freeing only the shortfall let a
   hog growing 0.5 GiB/s outrun a 2 s watch). What the windows measured: the tier
   grows without a cap - 24 varied unique prompts, ~850 MiB each with no plateau,
   took MemAvailable 30030 -> 9931, so the ~20 GiB cache portion of the claim
   (115000 - 94332) is real, not theoretical. But under that pressure a 6500-claim
   second model drove MemAvailable to a 3838 trough; the watch fired - a transient
   rise to 5544, ~1700 MiB freed - and then MemAvailable settled at 4470, under
   the 5 GiB the watch is written to hold. faf kept ~18-20 GiB of the tier, so it
   does not give back enough to drop the claim toward 94332. The first window had
   grown the tier only 1124 MiB (one prompt), leaving a 6500 second model at
   MemAvailable 21115 - above the margin, but vacuously, the watch never firing;
   the second window is the one that applies real pressure. The positives the
   window did earn: the tier grows linearly to ~20 GiB, and a second model within
   the pool's ~9000 MiB of headroom over the claim coexists with a full tier
   without OOM - MemAvailable held 4470, no eviction, no abort.

3. **A first real request, with headroom.** `thinking = on` (file:72) and
   `thinking-cap = 0` (file:73): the cap is in the weights, not the server, so
   the AGENTS.md rule about `max_tokens` applies with no engine-side help - ask
   for 2000 first, not 200. Take throughput from whatever `usage` the engine
   returns; whether it carries per-second fields like gufo's, or nothing at all
   like hipfire's, is not known here. `tools` stays unset until a tool call is
   actually proven, and `in` stays `[text]` until an image is answered correctly.
   What that request already settled, unasked: at `max_tokens 220` the engine
   logged `thinking skipped (no room)` and answered with `think 0` - it drops the
   span rather than returning empty `content` the way `lfm3-1.7b` and the hipfire
   Qwen tags do (AGENTS.md, "Testing a model"). Headroom is still the advice for
   an answer worth reading; `49.3 t/s` over 3 tokens is not throughput.
4. **What it writes.** Done at that load: `${faf_cache}` holds `prompt-cache/`
   (7 entries, 5.1 GiB, and the engine said `disk: 115 GiB free on the prompt
   cache's filesystem; the 32 GiB cap fits`, which is item 4's other question
   answered) and `mtp-calib.json` (1351 B), and the next start logged `loaded
   cached profile a10a2a8cc6b6` rather than recalibrating - so the `:rw,z` bind
   works and the cache survives loads and restarts. The expected warning behaved
   as written, and cheaper than guessed: `Act-PCA basis R=512 computed from 1022
   hidden states and cached to /models/.../draft2s_pca_r512.bin`, a file which is
   not in the store afterwards because it is `:ro` - recomputed every start, ~1 s
   by the log's own timestamps, not the ~5 s expected.
5. **A bump, whenever the tag moves.** `IMAGE=<tag> ./run-fastasfuck.sh
   --print-config` under the new tag first - the strict parser that makes the
   pre-flight useful also means an option upstream removed is a load error here,
   and that error arrives at `load_started` with a client waiting, not at
   `-validate`.
6. **An image, which the source contradicts itself about.** The served config sets
   `vision = on` (file:75, and `on` is the flag table's default too) with
   `vision-preprocess-limit = 2`, and the request parser takes an `image_url` or
   `image` part whenever vision is enabled - `serve/openai.cpp` answers a 400
   naming it "text only; no vision" only when it is not. Yet `serve/chat_template.hpp`
   says in its own header that image parts are refused because "vision is cut from
   v1", and the 898 MB `vision.faf` is installed regardless. One of those two is
   wrong. Ask a real image once the entry is up: `in: [text]` is the honest row
   either way until one is answered correctly, but if the parser and the projector
   both work, this entry is withholding a modality it has.
7. **Transparent huge pages, which the engine volunteers about the host.**
   `preflight: NOTICE: Transparent Huge Pages is [always]` under heavy
   concurrency, recommending `madvise`. It is a host-wide sysfs knob, so it moves
   gufo, hipfire and llama.cpp as much as faf, and nothing here has been measured
   under either setting - decide it deliberately, not as a rider to a faf window.

One reading left open by the source itself: `serve/memory_plan.hpp` says
"`low-memory = fail` (the default everywhere)" while the flag table in
`serve/server_config.cpp` gives `"adapt"` as the default, and the served config
sets `adapt` (file:52) either way. `adapt` is what this box wants - short of the
rule it starts with the RAM caches turned down, each step logged, instead of
refusing - but the discrepancy is worth a line in the load log's favour next time
the entry is read: if a start ever logs a refusal naming settings that would fit,
something has changed the default or the file. That reading closed a little on
the first load: `low-memory = adapt (file:52)` is what the engine printed, and the
adapt path announced itself (`low-memory adapt: short of it, the RAM caches are
turned down`), so the flag table's default is not what mattered here.

## 13. Qwen4 35B A3B: installed, measured at load, and the claim stays up

Added 2026-12-04 on gufo 0.40.0 (37f2000, extension API 0.3.67). Entry
`gufo-qwen4-35b-a3b`, alias `Qwen4-35B-A3B`, installed id `qwen4-35b-a3b-q4`:
37.14 GB decimal as
`UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-0000{1,2}-of-00002.gguf`
plus `mmproj-BF16.gguf` (902822144 bytes). Built-in arch - no module, so no
`ext update` step and nothing that can go stale under it. `--model` takes the
installed id, not `gguf:qwen4exp`: that key is shared across the store and
resolves by probing, so naming the directory is the only way to bind the entry
to these bytes.

### The download wedges on its own last chunks

`gufo model install` took 1h50m of the 37.14 GB at 6-11 MB/s and then sat at
`37.04 GB / 37.14 GB 0m17s left` for 17 minutes with the number not moving. What
made it readable rather than mysterious:

* `.part` size means nothing here. The file is preallocated and the 16
  connections `pwrite` into holes, so a straggler advances the mtime without
  advancing the size. `ls` said 37.14 GB on disk while 192 MiB of it was holes.
* the real ledger is `downloads/<sha>.progress`, JSON of
  `{size, chunk: 67108864, done: [chunk indices]}`. It read `171/172`
  (missing 129) and `12/14` (missing 1, 11) - three chunks, 192 MiB.
* the sockets were dead, not slow: three `:443` connections at `tx_queue 0`,
  `retrnsmt 0`, byte-identical across 20 s. gufo waits on them with no read
  timeout, so the install waits forever and keeps printing an ETA.

`podman rm -f` the installer and run `install` again: it resumes, because that
ledger is the resume state and not a cache - `install --help` has no
`--no-resume` for exactly that reason. It said so: `Resuming ...-00002-of-00002
.gguf`, `Resuming mmproj-BF16.gguf`, `Downloading 201.3 MB over 16 connections`,
and `Installed qwen4-35b-a3b-q4`. Then `gufo model verify qwen4-35b-a3b-q4` ->
`ok`, which is the SHA-256 over every byte and the only cheap proof of the whole
file, so the window is gated behind it.

### What the window measured, and why it is not the claim

17:27:06 - 17:29:43, 136 s, one entry, 0 voided. Pin proved (three non-loopback
addresses refused while `localhost:8080/health` answered 200), pool emptied and
settled at 124056 MiB free.

    base 124024  trough 82138  peak 41886  resid 41629  eng 41806  dev 40358

The three instruments agree inside 1.5 GiB - the first gufo load on this box
where the host figure and `gpu_device_used_mib` do not disagree by 15 GiB - so
the sweep suggested 42000 and it was refused. It is a load peak, and this entry
does not hold still after load:

* `--cache-ram-bytes` is a *retained* budget. Its own help: default
  `0 = auto: half of free RAM, at most 32 GiB`. An engine that sizes its cache
  against free RAM grows into it after the peak sample, which is the faf lesson
  (AGENTS.md): adopt the peak and the smaller claim admits a co-tenant that the
  tier takes back within a minute, on a box with `SwapTotal: 0`. The explicit
  8192 in the entry is what bounds that; it does not make it resident at t0.
* KV for `--sessions 4` at `--context 131072` was not resident either. Weights
  are 35390 MiB, so the whole probe left 6496 for context state and overhead -
  one short session, not four full ones.

So the row stays the composed 60000 and the measurement is written beside it as
a floor. Three things would let it come down, in order of what they cost:

1. fill the RAM cache: drive long prompts at one session until `MemAvailable`
   stops moving, re-read the resident set. Priced in tokens, not windows.
2. four sessions at full context, then the resident set. Needs a window.
3. the AGENTS.md settle test - a second model loaded alongside with
   `/proc/meminfo` watched the whole way - which would settle the device-versus-
   host question for every gufo row, not just this one.

Until then the honest reading is: 41886 measured, 60000 claimed, and the gap is
cache and context that the entry is allowed to take.

### The thinking posture answered, so no `--think off` here

The sweep drives `Reply with exactly: sweep` at `DECODE_TOKENS=1500` against the
shipped flags (`--reasoning-effort xhigh --preserve-thinking on`) and the row
came back `26.9s via chat ok` with no `EMPTY-REPLY` tag - content, not a spent
budget. `lfm3-1.7b` needed `--think off` for the same question (§9); this entry
does not, so none was added and the model keeps its reasoning.

`run-mem-sweep.sh` changed for this: the probe records finish reason, content
length and reasoning length, and a chat row that returned nothing is tagged
`EMPTY-REPLY(finish=..., reasoning=Nc)` instead of reading `ok`. The memory
figure is unaffected either way - thinking does not move a gufo resident set -
which is why the tag is a note and not a void. `DRIVE_EXTRA_JSON` merges one
field into the probe body for engines that need a switch to answer at all.

### Vision is on, and a red circle is what proves it

Enabled the same evening: `--mmproj /models/qwen4-35b-a3b-q4/mmproj-BF16.gguf`
and `in: [text, image]`. The flag is written by hand even though 0.40 advertises
`--mmproj <PATH>  Qwen BF16 vision sidecar (auto-discovered beside model)` -
discovery looks beside the model file, and these weights are in `UD-Q4_K_XL/`
while the sidecar is one level up, so relying on it would mean a load that
serves text and never says it lost the projector.

Proven the way AGENTS.md demands, by a request that answers rather than by a
field: a generated 192x192 PNG (a red disc on near-white) through the swap, and

    content: The shape is a red circle, and it sits on a plain white background.
    finish=stop  prompt_tokens=115  reasoning_tokens=79
    decode_tps 58.5  prefill_tps 438.6  ttft_ms 269.9

with `event=vision_prepared resident_bytes=899263424 identity_ms=532.2
upload_ms=73.6` in the container log - 857 MiB of projector actually resident,
not a flag that was quietly ignored. Same load, `load_completed` reports
`gpu_device_used_mib 40412` against the 40358 of the text-only load and
`state_reserved_mib 10640`, and the host figure with the pool settled is 42049
against 41886: **+163 MiB for vision**, because the sidecar lands in device
accounting that the text load had already reserved. The 60000 claim is unchanged
and still covers it.

Two things that window got wrong on purpose, both AGENTS.md's: the load evicted
`gufo-flash-next`, so the sweep-style trough read a delta of 1 MiB and only the
settled-pool subtraction above means anything; and the pool was not pinned, so
no other client is excluded from it. That is fine for a +163 MiB question and
would not be fine for a claim.

Also visible only because the log was read: **the gufo container clock runs an
hour behind the host**. The load lines say 16:52:03-16:52:26 while the request
that caused them left the shell at 17:52:01 and returned 27 s later - seconds
agreeing exactly, the hour not. Any time a container timestamp is compared with
a `journalctl` or sweep-log timestamp, that is an hour of skew, not a mystery
about which load was which.

### 256k: the context doubled, and the KV that scales with it doubled too

`--context` raised 131072 -> 262144 on 2026-12-04. Only this entry moves - the
shared `gufo_serve_tail` keeps 131072 for the rest, and gufo honours the last
repeated flag, the override `run-gufo.sh` relies on. Re-measured the same way:
a restart, the pool emptied and settled, one load alone. It reported
`context_tokens=262144` and `state_reserved_mib 21200`, against 10640 at
131072 - KV is the one term that scales with `--context`, and it came back
almost exactly doubled (21200 / 10640 = 1.99). The host gave up 123441 -> 84275
across the load, `gpu_device_used_mib` 38338, the same inside-1-GiB agreement
the 131072 row showed.

So the composed claim grows by the KV delta: 60000 + (21200 - 10640) = 70560,
rounded up to the next 500 as the sweep does - **71000**. Weights (35390), the
8192 cache and the overhead are unchanged; only the context scales.

Two caveats, both shapes AGENTS.md already names. This was not a pinned window:
the harness reaches `:8080` over the LAN address, and `run-mem-sweep.sh` pins
llama-swap to 127.0.0.1 only, which would refuse this very session mid-window -
so the load was driven by the session's own reconnect and read from
`load_completed`, not a sweep trough. And it is one load from a settled pool,
not the four-sessions-at-full-context figure item 2 wants; the claim is still
the composed worst case, now at 256k.

**2026-12-08: the pinned window this lacked has been taken.** A clean
`run-mem-sweep.sh` window on 0.41.0 read host peak 41245 (engine 41159, device
36248) with `state_reserved_mib=23320`, and host ~ engine with device lower -
the same agreement this composition rests on. It confirms the composed 74000
and does not lower it; the sweep's suggested 41500 is the cold load with the
8192 cache bound not yet resident, the peak-read-as-bill the entry's comment
rules out. The four-sessions-at-full-context figure item 2 wants is still not
taken.

### 2026-12-18: the four-session window, and throughput at four streams

Item 2 of the three-that-could-lower-the-claim is taken, and with it the first
open bullet below. A cold-load window - pool emptied and settled at 123423 MiB,
pin proved (LAN and tailscale :8080 both refused, loopback 200), no foreign model
seen, 347 s end to end. Two caveats: the four sessions filled to 253372 prompt
tokens, 97% of the 262144 window rather than 100%; and this session is served by
qwen4, so the pool could not stay empty between the unload and the reload - the
whole measurement is one synchronous call with no inference in flight.

* **Throughput at four streams.** Four concurrent full-context requests, ~253372
  prompt tokens and 500 completion tokens each: per-stream decode 116.8 / 122.0 /
  150.7 / 144.9 tok/s, **aggregate 534.4** (the sum of the four), prefill
  2988-3262 tok/s. `physical_execution_width: 1` serialises the prefills - the
  four wall times stagger 111 / 198 / 281 / 347 s - while the decodes batch
  together. So four at once is not a cliff; the 58.5 tok/s recorded above was the
  single vision request and was never a decode figure to weigh this against.

* **Four sessions at full context: the resident set.** Trough 63934 against the
  123423 empty-pool baseline - a peak of **59489 MiB** above the empty pool - and
  the post-window steady state holds at ~61006, so the four sessions' KV is
  retained, not a transient that bounced. Weights are 35390, leaving ~18000-19500
  for the four sessions at 97% context.

  This sits below the composed 74000 and does **not** lower it. The claim carries
  the full 8192 `--cache-ram-bytes` bound on top of the KV, and the faf lesson
  (AGENTS.md) is that a retained RAM cache grows into its budget *after* the peak
  sample - so a post-peak trough is a floor, and on a `SwapTotal: 0` box a claim
  cut to one is how a co-tenant gets admitted and then evicted into the OOM
  killer. Whether the cache reached its bound in this window was unsettled when
  this was written; item 1 - drive one session with long prompts until
  MemAvailable stops moving - was the token-priced step that would settle it.
  It is settled now, without a dedicated drive (the note below): under sustained
  long-prompt load the RAM tier fills to its bound, so 74000 stands, proven.

### 2026-12-18: item 1 settled - the RAM cache fills to its bound, 74000 proven

The cache question the four-session window left open is settled, and it cost no
dedicated drive. This session *is* the drive: qwen4 has run long prompts
continuously - its context grew past 232k tokens - and the cache log now shows
the RAM tier full. Three fields on the `capture_refused` line carry it:

    budget_bytes=8589934592        the 8.0 GiB RAM budget (--cache-ram-bytes 8192)
    ledger_ram_bytes=8588550343    7.998 GiB - 99.98% of the budget
    reason=byte_capacity           captures refused: the RAM ledger is at budget

`ledger_ram_bytes` climbed from 13377575 (12.8 MiB, the empty tier at
`ram_admission`) to 8582105832 (7.99 GiB) to 8588550343 (7.998 GiB), and the
engine now refuses further captures on `byte_capacity` - the "stops moving"
condition, observed directly rather than inferred. The grant was 8 GiB from load
(`own_grant_bytes=8589934592`); the question was whether it would be used, and
it was, in full. Note the distinction the window could not settle: the cache had
*not* filled within the four-session window - that is why the window read 59489
as a floor - but it does fill under sustained load afterward.

The physical side agrees. host_available fell from 85609 MiB at `load_completed`
(empty tier) to 77328 now: a 8281 MiB drop against the 8 GiB budget. Had the
4.5 GiB `backing_committed_bytes` been a RAM tier the drop would be near
12.5 GiB; it is 8, so no RAM hides beyond the ledger and the backing is the disk
tier. The faf lesson (AGENTS.md) applies in full - a retained RAM cache grows
into its budget after the load peak, and on qwen4 it grows into all of it. The
8192 cache term is real. **74000 stands, now proven rather than composed**; 59489
stays beside it as the floor it is. This removes the last reason the claim was
uncertain; it does not lower it.

### 2026-12-18: evict_cost priced on measured demand - the whole set re-ranked

The `evict_cost: 30` on qwen4 was a placeholder - "no traffic history to price
this on yet". The traffic history exists: the router's activity log
(`/api/metrics/activity`, paginated) holds 15574 requests over 24 days
(Nov 24 - Dec 18), and qwen4 dominates it. By request count:

    qwen4         10793   69.3%   <- the dominant model
    flash-next     3288   21.1%
    inkling         798    5.1%
    faf-flash-next  328    2.1%
    ds41            131    0.8%
    ...             <60 each; 8 entries with zero

Sustained, not a burst: 15 straight days (Dec 4-18, ~700/day, peaks 1772, 1325,
1173), and multi-client - one tailnet node via caddy (6113 requests)
plus localhost agents (4445). 96% of qwen4's input tokens are cache hits
(1.18B of 1.23B), so the RAM-cache work above is paying off in production.

The old ranking was inverted against this: ds41 sat at 60 - highest, tied with
the never-used q8 variants - on a reload-cost reading, while qwen4, at 69% of
demand, sat at 30. Demand and reload-cost disagree on who should sit on top; the
call was demand (2026-12-18). The whole set was re-ranked, one tier per band:

    60  qwen4             10793
    50  flash-next         3288
    40  inkling, faf        798, 328
    30  ds41                131
    20  the live tail       57..1, 16 entries: lfm3-*, qwen3-*, the image
                            models, gufo-27b, qwen3.8-*, ornith, d1-omni
    5   never-asked           0, 8 entries: the q8 variants, openjev, laya,
                            hipfire-*

24 of 29 entries moved; flash-next (50), the three image models (20) and
hipfire-4b (5) already sat on their tier. evict_cost is now eviction order by
who actually asks; it prices no claim and touches no other field. The change is
inert until the next announced restart (WATCH_CONFIG=false), so it is committed
but not live.

**2026-12-21: mistral5 re-priced 20 -> 55.** Its first real counts arrived in
the day and a half since it went live (Dec 20-21): 6515 requests, 474.8M input
tokens - second on the box to qwen4's 13478 and more than twice flash-next's
3289. The re-rank above left it at the tail's 20 for want of history; 55 now
sits it between qwen4's 60 and flash-next's 50. Same scheme, one insertion:
60 / 55 / 50 / 40 / 30 / 20 / 5.

### Still open on this entry

* Throughput at more than one stream - **answered 2026-12-18**, the note above:
  four concurrent full-context streams batch to 534.4 tok/s aggregate;
  `physical_execution_width: 1` serialises prefills but not decodes.
* `evict_cost` - **answered 2026-12-18**, the note above: qwen4 was 69.3% of
  15574 measured requests, so the whole set was re-ranked by demand (60/50/40/
  30/20/5); qwen4 30 -> 60, ds41 60 -> 30, 24 of 29 entries moved.
* `tools` - **answered 2026-12-18**: function calling proven on qwen4 under the
  production default (thinking on). A `tools` request answered
  `finish_reason tool_calls` with a well-formed `get_weather({"city":"Paris"})`,
  and feeding the result back answered coherently (`finish_reason stop`) - the
  first tool call proven on this box. `capabilities.tools: true` now sits on
  qwen4; discovery reads no tools off gufo, so the block is the source. The other
  gufo entries are unproven - proving each needs a window, since loading one
  evicts the resident qwen4.
* The chat-template patch no longer applies. 0.43.0 builds `qwen4_35b_a3b`
  `0.1.0` in and refuses a module over a built-in whose code it exports to
  dependents - as inkling2 did in §8, and deepseek41flash on 0.41.0 - so the
  store's `0.2.0+sharp.1` from `~/strix/gufo-extension-qwen4-chat-template`
  was removed store-only and qwen4 serves on the built-in. **Checked
  2026-12-18: no regression.** The built-in is gufo's compiled official Qwen
  template, not an approximation: gufo validates it against rendered-byte
  goldens plus complete token sequences on the real GGUF tokenizer
  (`src/families/qwen/text/reference/` is data only), and it carries the
  special tokens, the effort instructions, Qwen XML tool framing, system
  hoisting and the continuation tag `qwen4-reasoning-compiled-v1` (traits.cpp);
  its git history is fixes - tool-value parsing, tool-image order, template-hash
  recognition. Tool calls answer on it (#21's probe). The only functional delta
  from the removed Sharp template is its terseness block - a concision
  instruction on the system turn, never quality-benchmarked (Sharp README
  Status), with the official effort guidance still applying. Restoring it would
  mean rebuilding against 0.43.0 via `GUFO_EXTENSION_DIRS` and re-vendoring the
  v0.42.0-pinned kernel headers - a style call; the source is on disk.

## 14. 0.40.0 left two modules unbuilt, so six entries are parked

`gufo ext list` on 0.40.0 (extension API 0.3.67) says of both `deepseek41flash`
and `lfm3` that no reviewed release supports linux at that API level. `gufo
serve llm --help` names no `deepseek41*` and no `lfm3*` arch either, so those
archs are genuinely outside the binary (§8 is the same failure with a module
that *was* buildable).

**That first sentence was wrong, and the difference matters.** Checked again at
19:25 the same evening: `ext list` now calls both `[installed, needs update]`,
which is a different state with a different meaning - a reviewed release exists
and `ext update` will try to build it. So `ext update` was run, and both modules
were attempted. Both fail to compile:

    deepseek41flash  source/vision/encoder.hip:4  'openssl/evp.h' file not found
    lfm3             source/weights.cpp:39        'QuantizedBlockElements' is not a
                             member of 'gufo::quant'; did you mean
                             'gufo::core::QuantizedBlockElements'?

The `lfm3` one is the namespace move §8 predicted - `gufo::quant::{QuantizedBlockElements,
EncodedSizeBytes}` now live in `gufo::core::` - and it lands in four targets
(`lfm3`, `lfm3_audio`, `lfm3_hip`, `lfm3_vl`). The `deepseek41flash` one is the
runtime image shipping no openssl headers. Neither is a missing release; both
are source that has not caught up with 0.40.0, which makes them mechanical fixes
upstream rather than something to wait for.

One operational trap worth writing down: **`ext update` aborts at the first
failing module and never reaches the second.** A 2368-line log mentioned `lfm3`
zero times - the update died on `deepseek41flash` and stopped. The only way to
learn `lfm3`'s state was `ext install lfm3` on its own. So "ran `ext update`, it
failed" tells you about one module, not both.

The store came through both failed installs intact: the two 2026-12-01 `.so`
files are untouched (39070080 and 38432208 bytes, distinct files under an
identical hash-named path), and `installed.json` still pins 0.5.1 and 0.7.0. A
failed build does not cost the rollback path - though note both modules write to
the *same* filename under different directories, so a naive
`cp -a .../*/modules` backup silently overwrites one with the other.

Parked in place, as comments: `gufo-ds41`, `lfm3-1.7b`, `lfm3-vl-2b`,
`lfm3-audio-asr`, `lfm3-audio-tts`, `d1-omni-2b`. 26 -> 20 served entries; the
box that restarted at 16:52 answered 21 because §13's Qwen4 entry went in the
same evening before it.

There is no first-class off switch. `disabled` appears once in the whole
upstream config schema and it is `performance.disabled`; there is no
`models.<id>.disabled` and nothing that hides an entry. So disabling means
removing it from the served config, and commenting it in place keeps one file as
the truth, keeps `-validate` parsing it, and makes re-enabling an uncomment.

Why that was worth a restart rather than a note: an entry that cannot load still
spends a model before it fails. The unit's journal has

    capacity: model=lfm3-audio-tts evict=[qwen3-tts-customvoice]
    capacity: model=gufo-ds41 evict=[gufo-flash-next]

The router chose a victim to make room, and the entry then died on the module
check. One client retrying an unloadable id costs a working model plus a
`healthCheckTimeout` wait, on a box where the pool ceiling is the only
protection there is.

`gufo-deepseek` deliberately stays: it takes no module, because
`--stream-experts` was ds41's only reason to need one.

Applied at 16:52:13 - `/health` 200 within 2 s, preload ready 64 s, `/v1/models`
lists 21 entries and 27 ids (21 plus exactly the six aliases), and the six
parked names are 0 hits. No `groups:` or `matrix:` referenced any of them.

Re-enabling is: uncomment, `llama-swap -validate -config capacity-ttl.yaml`
prints 27 again, announced restart. Verified at 19:46 rather than assumed -
uncommenting the six in a scratch copy yields `config is valid: 27 model(s)`,
the 21 that serve plus exactly those six. That check had to be redone once:
`gufo-ds41` and `lfm3-1.7b` were **deleted** by the parking commit rather than
commented, so two of the six were not there to uncomment and two references
pointed at an entry the file did not contain. They are restored as comments,
byte-identical to what was removed (`f144015`). The weights stay on disk meanwhile - three
converts of DeepSeek-V4-Flash and the LFM2.5/LFM3 audio weights - because a
later runner is then a config edit away rather than another re-download.

**2026-12-08, gufo 0.41.0 (extension API 0.3.76).** Both modules resolved, in
opposite directions. deepseek41flash arrived in-tree at 0.7.0 - the same
version the store carried from git (franzmoca/ds41-gufo-extension 235c69c5) -
so `gufo --version` lists it under Built extensions, `serve llm --help` carries
--stream-experts and --expert-cache-bytes tagged (deepseek41), and the stale
store copy was removed rather than updated: `ext update` on a module the binary
ships builds it back over the built-in. gufo-ds41 runs on the built-in now,
its claim untouched and still owed its retake. lfm3 had no built-in arch;
`ext update` rebuilt the same git pin (53d92491, 0.8.0) against 0.3.76 -
[installed, ready] - and the five entries never left the served set, only
stale for the hours between the image landing and the rebuild.

And the paragraph above that kept gufo-deepseek is now the entry that is gone:
0.41.0 drops DeepSeek V4 Flash from the engine (BREAKING, gufo-org/gufo#1715),
so gufo-deepseek is removed from the served config, its tombstone in the
file's history. The DeepSeek-V4-Flash weights this section kept "because a
later runner is then a config edit away" are 87 GiB no engine here can read
now, and they were deleted on 2026-12-08 by decision - a disk-space call,
not a serving one; unsloth's repo still hosts the files, so a re-download is
minutes, not days. The LFM2.5/LFM3 audio weights keep their reason: the lfm3
module is the only runner for those five, and it builds.

## 15. Caddy fronts the tailnet on 8081; `:8080` is unchanged

Asked for on 2026-12-07: HTTPS to llama-swap over the tailscale endpoint on 8081,
configuration under `~/.config/caddy`. Caddy came from the distro
(`transactional-update pkg install caddy` - 2.11.3, `/usr/bin/caddy`) because `/`
here is a read-only btrfs snapshot and nothing installs without it. Five files, the
first four symlinked into `~/.config` the way `llama-swap.service` is:

    caddy/Caddyfile      -> ~/.config/caddy/Caddyfile
    caddy.service        -> ~/.config/systemd/user/caddy.service
    caddy-cert.service   -> ~/.config/systemd/user/caddy-cert.service
    caddy-cert.timer     -> ~/.config/systemd/user/caddy-cert.timer
    caddy/env.example    (copied by hand to ~/.config/caddy/env)

**Nothing here touches llama-swap.** No restart, no config write, and `ss` still
shows llama-swap on `*:8080`. The front is *additive, not enforcing*: anything that
can route to the box still reaches the router in the clear exactly as before.
Making 8081 the only way in is a `LISTEN=127.0.0.1:8080` drop-in and the restart
that comes with it, and two things have to be priced before that - the prometheus
scrape of `host.containers.internal:8080` and the `tailscale serve` already on
`:8787`.

8081 rather than 443 because `ip_unprivileged_port_start=1024`, so a rootless unit
cannot bind 443 without a host sysctl; 8081 needed nothing. 443 was in fact free.
`:8787` is *not* free the way it looked: `tailscale serve status` reports a static
directory mounted at `/` there - not the engine, but a second tailnet listener.
Read `tailscale serve status` before concluding anything about tailnet ports.

### The node's name is not in the repo, and that changed the design

`git grep` over all 101 commits returns 0 hits for the ts.net name and 0 for this
node's tailnet address, and this work was about to add both to five files. The only
identity in the history is the author handle, which AGENTS.md keeps deliberately, and
the tree is meant to be cloned by strangers (§3). A tailscale name is the name of
someone's private network, so it went where the account name goes: out of the blobs.
`~/.config/caddy/env` holds `TS_FQDN` and `TS_BIND`, `caddy.service` reads it with
`EnvironmentFile=` and no `-` prefix so a clone fails loudly, and the Caddyfile says
`{$TS_FQDN}:8081`, `bind {$TS_BIND}`, `tls …/{$TS_FQDN}.crt`.

That is not just tidiness - the shape of the config changed what a mistake does, and
the mistake is not the intuitive one:

    TS_FQDN= TS_BIND=            caddy validate  ->  "Valid configuration"
    …started with either empty   ->  no http server provisioned at all
                                      ss: no listener; log: "serving initial
                                      configuration" then a clean shutdown
    systemd-run with TS_BIND=    ->  ExecStartPre guard exits 1, unit fails

An unset placeholder substitutes to nothing without a word, so `validate` blesses
it, and the server that starts serves *nothing* while the unit reports active. A
front that is quietly dead is worse than one that fails, so there is an
`ExecStartPre` testing both values non-empty. Both directions were run under
systemd, not reasoned about.

### The certificate

`tailscale cert <this node>.ts.net` speaks ACME at `https://acme.tailscale.com/` and
prints a CA fingerprint (`E87C…C40A`) that its own help calls a test CA. The leaf it
wrote however presents as `issuer=C=US, O=Let's Encrypt, CN=YE2`, and `curl` verifies
it against the distro trust store with no `--cacert` and no `-k`
(`ssl_verify_result=0`). So the fingerprint and the issuer do not tell the same story,
and that is unresolved. Operationally one property matters and it holds: **a client
that trusts the tailnet needs no CA file from this box.** 4096-bit RSA, a 4698-byte
PEM of four certificates, `notAfter=Mar 6 17:49:12 2027` for a pair minted
2026-12-06 - 90 days.

`--min-validity 336h` is what makes a daily timer free: with 89 days left,
`tailscale cert` hands back the pair tailscale already holds rather than ordering
again, which `run-caddy-cert.sh` detects by comparing bytes and prints as
`unchanged`. `DRY_RUN=true` stops after minting into a temp dir and proves the pair
against itself - the public half of the key and the public half of the cert are the
same number, and the SAN is the name asked for - touching neither the live files nor
caddy. That is also the check for "has the admin console got HTTPS enabled for this
tailnet yet", which is a precondition: without it `tailscale cert` says
`no HTTPS certificate available for that domain` and the script exits non-zero.

### Four things this build does that the documentation does not prepare you for

All found by starting the server, because **`caddy validate` never binds a socket** -
it passed every one of them:

- `bind tailscale0` is not supported. Caddy hands the bind value to the resolver:
  `listen tcp: lookup tailscale0 on 127.0.0.53:53: name or service not known`.
  `%tailscale0` fails too (`%` is a zone id, for link-local IPv6), and `getent
  ahostsv4 tailscale0` is empty, so the interface name cannot be resolved here at
  all. The address goes in the file.
- A hostname site address alone binds *every* local address and routes on the
  `Host` header. The `bind` line is therefore load-bearing, not decoration: without
  it 8081 is a LAN port that happens to answer to the tailnet name.
- An address *with a port* in `bind` is ignored - the port comes from the site
  address - and if it is the only form of the address, and `auto_https
  disable_redirects` is missing, caddy reaches for 80 and 443. The failure then reads
  `listening on <the tailnet address>:80: bind: permission denied`, which reads as a
  port problem and is a global-options problem. `auto_https disable_redirects` is in
  the file for both halves of that: a rootless unit cannot bind :80/:443, and a root
  redirect to `https://…:8081` is not wanted by API clients.
- `caddy fmt` rewrites `{$VAR}` as `${VAR}`. Harmless; expect the spelling.

Two SELinux findings, measured against this user unit rather than assumed. The
*system* unit the package ships is unconfined; a user unit is not, and gets
`caddy_t`, which is denied on its own runtime socket and on the symlinked config:

    avc: denied { getattr } comm="caddy" path="…/caddy/admin.sock"
        scontext=…caddy_t… tcontext=…unconfined_service_t… class=file
    avc: denied { getattr } comm="caddy" path="…caddy/Caddyfile"
        scontext=…caddy_t… tcontext=…user_home_t… class=lnk_file

The labels are already correct and `restorecon` moves nothing, so it is a domain
problem, not a labelling one; the unit ships `--security-opt label=disable`, which is
what the package's own unit effectively runs under. Separately
`ProtectHome=read-only` looked like free hardening and is not: it hides the target of
the symlinked config from the `readlink -f` in `run-caddy-cert.sh`, and the renewal
died with `readlink: cannot readlink …/Caddyfile: Permission denied`.
`ProtectHome=no` is a measured requirement.

### What is proven

| Check | Result |
|---|---|
| Bound address | the tailnet address on 8081 (a `100.64.0.0/10` address) and nothing else; the box's LAN address refuses the connection |
| TLS | verified against the system trust store, no `-k`, HTTP/2 negotiated |
| Leaf presented | `CN=<this node>.ts.net`, issuer LE `YE2` |
| Router metadata over TLS | `/v1/models` 200 with 34 ids, `/health` 200 `OK`, `/api/version` → `v277 1112737` |
| Cleartext to the TLS port | `400` "client sent an HTTP request to an HTTPS server" |
| Tokens stream, not buffered | 301 chunks arriving across 8 distinct seconds, 0 `capacity:` lines |
| Reload, not restart | `systemctl --user reload caddy` → active, `/v1/models` 200, 0 error lines |
| Renewal unit | exits 0, prints `unchanged`, does **not** reload caddy (0 reload lines) |
| `DRY_RUN=true` | pair matches its own key, SAN is the name asked for, nothing written |
| Missing/empty env file | missing: unit fails; empty value: `ExecStartPre` exits 1 |
| Access log | journald records `remote_ip`, `uri`, `status`, `duration` per request |

The streaming row is the one worth reading twice, because the first two attempts at
it were wrong. `/logs` looks like a stream and is not: `Content-Type: text/plain`,
`duration 0.0004s` - a snapshot, which is why "identical bytes through the proxy"
proved nothing about buffering. And the first real attempt asked for
`Qwen4-35B-A3B` while `gufo-flash-next` was warm, which cost a double swap -
`capacity: model=gufo-qwen4-35b-a3b evict=[gufo-flash-next]`, then the reverse 30 s
later when live traffic came back for its own model. The front changes nothing about
*Measuring without other clients in the sample*: read what is resident, then ask for
that. The 301-chunk figure is against the resident model at 300 tokens with 0
`capacity:` lines afterwards - and a buffered proxy would have delivered all 301 in
the last second, not across eight.

### Left open

- **The changed-half of renewal has never run.** `unchanged` is proven; the branch
  that installs a new pair and reloads first fires around 2027-02-20, 14 days before
  expiry. The reload mechanism works and waits out a 300 s grace, which is the
  mechanism, not the event.
- **`--secure=false` and `--backend-same-origin` are untouched.** The distro's
  llama-swap runs without them, so the webui's behaviour behind a proxy - what those
  flags exist for upstream - has not been asked of this box. If the webui misbehaves
  over 8081, that is the first place to look.
- **caddy advertises `Alt-Svc: h3=":8081"`** and no QUIC client has tried it over the
  tailnet.
- The only client so far is `curl` on this box with `--resolve`. Another tailnet node
  with its own trust store is the check that the tailnet part really works.
- Whether to keep `100.64.0.0/10` addresses out of prose too, or just names, is a
  §3 audit decision. This section keeps neither the name nor the address.

### Addendum: one listener, two prefixes, and grafana joining it (2026-12-07)

The listener moved 8081 -> 8443 and the site stopped being llama-swap-only:
`/llama-swap/*` to the router, `/grafana/*` to grafana, `/` an index of the two. Every
8081 measurement above was taken on the original single-app listener and stands as
taken; `ss -tlnp` now shows the tailnet address on 8443 and nothing else.

The prefixes are handled differently because the two apps are shaped differently:

| prefix | directive | the app's own setting | what the wrong choice does |
| --- | --- | --- | --- |
| `/llama-swap` | `handle_path` (strip) | none exists | keeping it hands the engine `/llama-swap/v1/…` - 404 |
| `/grafana` | `handle` (keep) | `GF_SERVER_SERVE_FROM_SUB_PATH=true` | stripping serves `/` to an app checking `/grafana/` - 404 |

- llama-swap's own redirect from `/` is **relative** (`Location: ui/`, measured
  straight on `:8080`). Through `handle_path` caddy resolves it against the stripped
  path, so `/llama-swap` came back as `https://<host>:8443/ui/` - this site's index,
  not the router - and a browser followed it without complaint. Hence the explicit
  `redir @llamaswapbare /llama-swap/ui/ 308`: the two bare spellings are answered
  here instead of being proxied and guessed.
- Grafana Live's websocket upgrades through the front: `101 Switching Protocols`
  over HTTP/1.1, re-taken after the prefix change. Over HTTP/2 the same handshake is
  400 Bad Request - RFC 8441, WebSocket over h2 wants extended CONNECT, which curl
  does not send - and `:3000` answers identically, so the 400 is the instrument and
  not the front. Do not disable h2 to make it go away.
- Live through the front, both upstreams, key included: `/` 200 `text/html`;
  `/llama-swap` 308 to `/llama-swap/ui/`; `/llama-swap/health` 200;
  `/llama-swap/v1/models` 401, then 200 / 11426 B with a Bearer; `/llama-swap/ui/`
  200 / 1227 B with Basic; `/grafana/` and `/grafana/api/health` 200; h1 upgrade 101;
  and 0 `capacity:` lines afterwards with flash-next still the only resident. The
  completion figure in *What is proven* above was taken before the prefix existed;
  this paragraph is the two-prefix state, and no inference was re-run for it.
- `grace_period 5m` in the global block, because the default wait for in-flight
  requests is 10 s and a completion here runs for minutes - that is how a certificate
  reload would answer a live generation with a cut connection. It also bounds a
  stop, which is why `TimeoutStopSec` in caddy.service is larger than it looks.
- The access log earns its lines: `:8080` records no remote address, so "was there
  foreign load during that measurement window?" is answerable about 8443 only from
  caddy's own journal. Paths are logged, so the two upstreams stay told apart.

### Addendum: `/v1` with no prefix is proxied, not redirected (2026-12-07)

An OpenAI-shaped path typed without its prefix fell through to the site index:
`/v1/models` answered `200 text/html` carrying the index page, measured on the live
front. Worse than a 404, because it reads as a reply. `/v1` and `/v1/*` now proxy to
`127.0.0.1:8080` with nothing stripped, so the engine sees the path it asks for.

Every row below was taken twice - once on a throwaway instance of this site (its own
Caddyfile, `admin off`, an echo upstream that reports the method, path and body it
was handed) and once on the live front after `reload`. The 308 came first and works:
through it `/v1/models` answered 308 to `/llama-swap/v1/models` with the query
preserved once, then 401 and 200 exactly as the prefixed spelling does. It is not
what shipped, because it costs a round trip, asks a client to resend its POST and its
Bearer header to a URL it did not ask for, and 308 is cacheable - a client that
honours it keeps the mapping after this front stops wanting it.

| Check | Result |
| --- | --- |
| `handle /v1 /v1/*` | does not parse. `handle`'s shorthand takes **one** matcher token - `handle /v1 /v2` fails the same way - and the error - `wrong argument count or unexpected line ending after '/v1/*'` - is the one the Caddyfile's quoting trap in its index block also produces, so it reads as neither |
| `handle /v1*` | parses, and also catches `/v1foo`, which then reaches the engine as `/v1foo` |
| named matcher with both paths | the only spelling that means `/v1` and `/v1/…`; `/v1foo` and `/v10/x` stay the index |
| what the engine is handed | `/v1/models?foo=bar` and `/llama-swap/v1/models?foo=bar` both arrive as `/v1/models?foo=bar`, query included; a POST keeps its method and body |
| key rule through the new block | 401 with no credential, 200 with a Bearer, 200 with `x-api-key`, and `?api_key=` plus a truncated key both still 401 |
| the router's own answers | `GET /v1/chat/completions` 405, bare `/v1` 404 - this block adds a path, not an opinion |
| streaming, unprefixed | 82 chunks, first at 14 ms, mean gap 10.2 ms, max 44.5 ms, 5 of 82 in the final 50 ms. Arrivals track generation, so the repeated `flush_interval -1` is doing its job; a buffered proxy puts nearly every chunk in the last instant |
| pool | 0 `capacity:` lines and one engine resident before and after: the completion asked for the model already loaded, which is also the model the measuring session runs on |
| re-taken unchanged | `/llama-swap/health` 200, `/llama-swap/v1/models` 401 then 200 / 11907 B, `/llama-swap` 308 to `/llama-swap/ui/`, `/` 200 `text/html`, `/grafana/api/health` 200 |

Two things the streaming row is not. It is not a throughput figure - the generation
ran 0.83 s and nothing here divides by it. And it is not a second measurement of the
301-chunk row in *What is proven*: that one predates both prefixes and this one is
the unprefixed path, taken because a copied `reverse_proxy` stanza is exactly the
place a streaming setting goes missing.

### Addendum: the front's own metrics, and the namespace that reaches them (2026-12-07)

The front now collects its own HTTP metrics, which are the only view of it that
exists: llama-swap reports on models and grafana on itself, but nothing reports on
the TLS listener, the two upstreams, or what a client was actually handed. The
block is `servers { metrics }` in the index options, and it puts request durations,
time to first byte, in-flight, and request and response sizes - each labelled by
status code and method - on the admin endpoint at `localhost:2019/metrics`.

| Check | Result |
| --- | --- |
| the block, on and off | 104 series against 2 on a throwaway copy of this site. The 2 are the reload gauges and the upstream health, so **the endpoint answers either way** and taking the block out is a silent change: a scrape that succeeds and charts nothing |
| the live front | 350 series under `job="caddy"`, and that number grows with the route/status combinations seen, so it is a floor rather than a figure |
| reaching `localhost:2019` from a container's own namespace | connection refused. This is the measurement that moved `~/strix/monitoring` off a pod and onto the host network |
| reaching it from the host's namespace | 200, measured from a `--network host` container |
| `caddy_reverse_proxy_upstreams_healthy` | reads **1 for an upstream with nothing listening** - measured on a throwaway proxying to a dead port, with active health checks configured and without them. It says what the front is configured to reach, not whether it can, so no alert is built on it |
| what a dead upstream does produce | the same throwaway answers 502 through the dead port, and the series appears as `code="502"` - on the request, not on the target, so a rule on it can say "the front is failing" and never "llama-swap is failing" |
| how often a real 5xx has happened | one 500 and one 503 in the weeks before the rule existed, both from reloads and tests. That is why `CaddyFrontReturning5xx` is a burst threshold (>3 in 10 m) and not a single event |

Two omissions worth keeping deliberate. There is no liveness rule for the front:
an idle front with a dead upstream produces no 5xx at all, so the rule above is not
one, and `up{job="caddy"}` is the line to add if a front that is quietly dead ever
matters more than a front that is loudly failing. And the admin endpoint stays on
loopback whatever the monitoring stack wants: it takes no credential, and it can
`/stop` this server or POST it a replacement config. The consumer comes to it.

### Addendum: the two open checks answered - h3 and the cross-site Basic rule (2026-12-19)

Both asked of the live front (TLS, the tailnet name), measured rather than
inherited:

| Check | Result |
| --- | --- |
| `Alt-Svc: h3=":8443"` tried | real: `curl --http3-only` negotiates `HTTP/3 200` from Caddy; the advertisement is not decorative |
| webui without credentials | 401 + `WWW-Authenticate: Basic realm="llama-swap"` - the browser popup's trigger |
| webui with Basic through the front | 200 - re-taken; the AGENTS.md row still holds |
| Basic + `Sec-Fetch-Site: cross-site` | **403** |
| Basic + `Sec-Fetch-Site: same-site` | **403** - stricter than "cross-site only": a different port on this box is same-site, so open-webui's Basic toward the router would also be refused |
| Basic + `none` / `same-origin` / no header | 200 - direct navigation passes |
| Bearer + `Sec-Fetch-Site: cross-site` | 200 - the rule is Basic's, and the Bearer path a web app uses is untouched |
| no credential + `cross-site` | 401 - the rule sits behind authentication, not in place of it |

So the rule §15 left open is measured and it is real, keyed on Sec-Fetch-Site:
Basic serves direct navigation and same-origin, refuses any embedding from
another origin - same-site included - while Bearer is unaffected.

The two remainders were then closed by hand the same day, from a browser and a
second tailnet node, and every prediction held: direct `/llama-swap/ui/` pops
the Basic prompt and loads with the key; a cross-site link click into it 403s
after the popup resend, exactly as the table predicts; a same-site console
fetch gets 403 on Basic and 200 on Bearer; and from the second node, `/health`
is 200 without a key, `/v1/models` 401 without and 200 with, and the
tailscale-CA certificate is accepted by that node's trust store. The tailnet
half of the front is now proven off this box, not just through it.

## 16. `:8080` answers only to a key now, and where that cost real measurement

The reason is the same one as §15, but on the half caddy cannot reach: `LISTEN=:8080`
is the wildcard address, so the LAN and the tailnet both shared a router that
answered any request in the clear - `/metrics`, `/logs`, `/api/metrics/activity`
(model names, client IPs, token counts, capture ids) were one unauthenticated GET
from anything on either network. A TLS front is additive; a key is the part that
refuses. `apiKeys` went into `capacity-ttl.yaml` on 2026-12-07 and the box has run
keyed since.

### What a key covers is not what the docs summary suggests

Read off a throwaway instance first (its own config, one alias, port 18080, `admin
off` injected so it would not fight the live admin API), then re-taken through the
live router after the restart. Both agreed, which is why the table below is worth
trusting:

| without a credential | result |
| --- | --- |
| `/health` | 200 - stays open, and probes depend on it |
| `/favicon.ico`, `/ui/site.webmanifest` | 200 - static assets are not inference |
| `/metrics`, `/logs`, `/ui/`, `/api/version`, `/api/metrics/activity` | 401 |
| `/v1/models`, `/v1/chat/completions` | 401 |

Accepted forms are `Authorization: Bearer`, `x-api-key` in any case, and HTTP Basic
with any username. Rejected: `?api_key=` in the query string, and a prefix of a real
key - the comparison is exact, so a secret truncated in transit presents as an
unknown client rather than a half-known one. `/health` remaining open is what let
`run-llama-swap.sh`, `run-mem-sweep.sh` and the alert rules go untouched by this
change; the sweep probes loopback `/health` and nothing else over HTTP.

Fail-closed came out of the config loader, not out of anything written here: an
unset `${env.LLAMA_SWAP_API_KEY}` is a load error rather than an empty string, so
`apiKeys: ["${env.LLAMA_SWAP_API_KEY}"]` cannot come back up open when the secret
file is missing. Measured both shapes - unset is `environment variable
'LLAMA_SWAP_API_KEY' is not set`, empty is `empty api key found in apiKeys` (the
schema declares the items `minLength: 1`). `-validate` hits the same substitution,
so a hand-run validation needs the env file sourced first; that surprised the first
attempt at it here.

### A secret a container must read is a mode problem, not a policy problem

The one finding worth the most space: **prometheus runs as `nobody`** (uid 65534 in
`prom/prometheus:v3.16.0`) and could not read a `0600` key through a `:ro,z` mount,
so its scrape of `/metrics` would have 401'd forever while every unit stayed
`active`. Measured the three variables separately:

- same mount, mode 0600: `Permission denied`. Mode 0644: readable.
- a 0644 file inside `~/.config` is readable by the container, even though
  `~` and `~/.config` are both `0700` - podman performs the bind as its
  owning user, so the parent directory's mode stops applying once mounted.
- the exporter (`python:3.13.18-slim`, uid 0 in its userns) reads either mode.

So `~/.config/llama-swap/api-key` is 0644 on purpose, and the thing keeping it
private from other accounts is the `0700` on the two directories above it rather
than the file's own bits. Tightening the file without moving the scrape breaks
monitoring in a way that looks like an outage.

Rejected alternatives, both measured far enough to reject: `authorization.credentials
"$(LLAMA_SWAP_API_KEY)"` (env expansion) starts fine and - the disqualifying part -
starts *fine with the variable unset*, coming up anonymous rather than failing,
which is the one direction this box must not fail in, since an anonymous scrape
silently means `up == 0` and an alert three minutes later instead of an error at
startup. `User=` on the prometheus quadlet was not tried: container uid 1000 maps to
a subuid, not to the file's owner, so it would have needed the data volume chowned
to buy nothing.

### Each client needed its own fix, and two of them were not where the name was

- The exporter had no auth support at all before this: `Source` sent bare requests
  and there was no header anywhere in the file. It now builds `Authorization: Bearer`
  for both `/api/metrics/activity` and `/v1/models`, from `--api-key-file`
  (preferred: arguments appear in `podman ps` and the journal) or `--api-key`, and
  refuses to start on an empty file rather than polling anonymously - a truncated
  secret should say so at once, not look like an exporter outage when
  `last_poll_timestamp > 180` fires.
- open-webui reads three env names, not one: `OPENAI_API_KEY` plus
  `AUDIO_STT_OPENAI_API_KEY` and `AUDIO_TTS_OPENAI_API_KEY`, because quadlet cannot
  alias a variable. Its tracked quadlet had `OPENAI_API_KEY=strix-local` and the
  audio pair hardcoded - the comment there already said the real key belonged in
  `openwebui.env` if the swap ever got keys. It has; `install.sh` now writes all
  three from `~/.config/llama-swap/api-key` with grep+append rather than `sed`,
  since a key is arbitrary bytes and `&` in a replacement string would corrupt the
  file.
- pi's llama-chooser provider is the client that matters most and the one not in any
  repo: `~/.pi/agent/llama-chooser-servers.json`, field `apiKey`, sent as
  `Authorization: Bearer` for both inference and the model catalog. llama-chooser
  re-reads that file when its mtime or size changes, so rotating does not need a pi
  restart - but a wrong value ends this session mid-turn, so the order is: write it,
  prove that exact string against `/v1/models`, only then restart the router.

- No **browser** has driven `/ui/` since the key went on. The curl half is answered:
  `/llama-swap/ui/` through the TLS front returns 200 to `curl -u x:<key>`, so the
  prompt itself is not the obstacle. What remains untested is llama-swap's 403 on
  *cross-site* Basic - the thing a browser on another origin runs into - and §15's
  note about `--secure=false` / `--backend-same-origin` now applies to a keyed router
  too.
- caddy forwards the header and injects nothing, which is the point, and this is now
  measured through it: `/llama-swap/v1/models` answers 401 over TLS with no
  credential and 200 with a Bearer. The first tailnet client to break will read that
  as TLS being broken. A human-facing "put the key in your client" note belongs
  wherever those clients get configured.
- Rotation has never been exercised end to end: two keys in the list, move one
  client, drop the first. The docs say keys are equivalent with no per-key
  permissions or rate limits, which is untested here.
- The 401 path is quiet: this build logs no access line for a refused request in the
  journal, so "who is still trying without a key" is answered by the live
  `/logs/stream/http` stream rather than by `journalctl`. Twelve seconds of it after
  the flip showed only the exporter's authenticated 200s.

## 17. MiniMax H3: video on the swap, and the claim priced off a floor

Added 2026-12-19: `minimax-h3`, gufo's text-to-video-and-audio entry (built-in
`minimax_h3` since 0.43.0), weights the user-obtained FL2VA tree at
`${dir}/MiniMax-H3` pinned to revision 42ed227e, job artifacts under
`${home}/.local/share/gufo/h3-jobs`. Two facts the setup settled:

- **The router has no `/v1/videos` route.** llama-swap v277's model-detection
  table covers chat/images/audio/responses and nothing video-shaped, so a bare
  `POST /v1/videos` is a router 404 before any container starts. The working
  spelling is the passthrough: `POST /upstream/minimax-h3/v1/videos`, which
  starts the model on demand like any other request. A dev-preset job
  (256x256, 4 steps) ran end to end through it in ~50 s.
- **The load is lazy and the job's hold is transient.** `weights=lazy`: the
  load moves 14 MiB and `/ready` answers immediately; the resident set appears
  in the denoiser phase and is given back on completion. Dev-preset measurement
  on this box: 43590 MiB free baseline, 11352 trough, 32238 MiB held, engine
  and host agreeing inside 14 MiB.

Open: the claim (45000) is priced off the dev floor plus upstream's one
full-resolution figure (40.0 GiB denoiser peak, same gfx1151) - no `exact` or
`exact-1344x768` generation has run on this box, and neither the timings nor
the peak of a real job are measured here. Re-take with `run-mem-sweep.sh`
before the claim is quoted as tight, and note the pool arithmetic prices a
co-tenant against a transient, not a warm set.

## 18. gufo 0.46.0: the store stale a sixth time, and a repeated flag turned fatal

Pulled 2026-12-31: `0.46.0 (bfb658d)`, extension API **0.3.154**. The image is
the floating `:latest` (`gufo_image`), so this arrived with a pull and no edit -
the sixth pull to leave the store stale. `ext update` rebuilt all three to
`ready`: `lfm3` 0.8.0 (git pin, so rebuilt in place with 0.9.1 offered),
`krea2` 0.1.1, `flux_klein` 0.1.0. Post-restart journal: no
`is not built for this gufo` line, which is the check (§AGENTS), and
`--krea2-quant`/`--flux-quant` came back in `serve image --help` with the store
mounted - they are the modules' flags, so an unmounted probe cannot see them.

**What broke: a flag named twice is now a fatal argument error.** Three entries
- `gufo-ds41`, `gufo-mistral5`, `gufo-qwen4-35b-a3b` - raised their context by
appending `--context 262144` after the 131072 in `${gufo_serve_tail}`, which
every build before 0.46 read as an override: their own load lines say
`context_tokens=262144`, and `:edge` (API 0.3.35) still accepts the pair.
0.46 exits at parse time instead -

    error: the argument '--context <N>' cannot be used multiple times

and the container dies before `load_started`, so nothing measures and the client
just gets a failing load. That is how it was found: a waiting client retried
`gufo-mistral5` eight times across six minutes, each attempt dying on that line.

Fix: `gufo_serve_tail_256k` carries the same tail with the 262144 spelled ONCE,
and the three entries take it instead of appending. `run-gufo.sh` had the same
shape as a feature - "CLI flags come after, so both can override" - so its
`SERVE` pair is now dropped when the caller names that flag, which keeps
`./run-gufo.sh flash-next --context 262144` working. Proven two ways: the whole
argv of all 19 gufo entries re-parsed against 0.46 with `--model` pointed at a
nonexistent file (parses every flag, loads no weight, takes no pool), and
`gufo-qwen4-35b-a3b` loaded live on 0.46.0 with `context_tokens=262144`.

**The audit that did not find anything, and is worth keeping.** `serve <verb>
--help` for all six verbs, with `${gufo_ext}` mounted so the modules register:
every flag the config uses still exists on 0.46 - nothing renamed, nothing
removed. Two gotchas in that method: a flag can be *provider-scoped*, so a
bogus `--model` makes `serve image` answer "provider qwen-image-21 does not
support --krea2-quant" rather than a parse error (the flag parsed); and the
`asr`/`tts`/`decision`/`video` shapes fail on the model with their own words,
so a classifier keyed on "no such file" reads them as unclassified.

New since 0.45, none of it used yet:

- **`--stream-experts` now names `nemochonk-nano`**, not just `deepseek41`.
  `gufo-mistral5`'s 88000 was priced off four-session peaks with no expert
  streaming on the table, so it is a re-take candidate rather than a settled
  figure. `--expert-cache-bytes` carries the same two-model tag.
- `--cache-ram-reserve-bytes`, `--cache-disk-staging-bytes`,
  `--cache-disk-max-age`. The `--cache-ram-bytes` default is also now written
  as auto = half of free RAM capped at 32 GiB, with explicit values allowed to
  use free minus 4 GiB; the two entries that set 8589934592 explicitly are
  unaffected by that wording.
- Built-in archs added: `clef_2`, `yue2`, `qwen3_reranker`, `embedding_gemma2`.

Nothing measured here was retaken: every gufo figure in §1 belongs to 0.41.0
through 0.45.x, and the claims are quoted against those versions until a window
says otherwise.

## 19. gufo 0.46: the io_uring pin is blocked by seccomp and SELinux

Measured 2026-12-31 with a nonexistent model, so no weight or pool was touched.
The default seccomp profile makes `io_uring_setup` fail with `ENOSYS`;
`seccomp=unconfined` alone changes that to `EACCES` under SELinux `container_t`.
Disabling both makes the 16 MiB pin trial succeed and removes the warning. The
host has `kernel.io_uring_disabled=0` and `kernel.io_uring_group=-1`; the
reported 1257 MiB memlock limit is not the cause of these two errors.

Installed and verified 2026-12-31: the binary policy carries the
`container_t` rule, and the normal-label probe with `gufo/seccomp.json` has no
`cannot pin host memory` line. It reaches `load_started`, then reports only the
deliberate missing-model error. The three gufo pod macros and `run-gufo.sh`
use the profile, with no `label=disable`. Applied after the announced restart
on 2026-12-31: `/health` answered OK and `gufo-mistral5` was ready with the
profile; the config validates 31 models.

## 20. The client-facing default alias moved to mistral5

On 2026-12-31 the `default` alias moved from `gufo-qwen4-35b-a3b` to
`gufo-mistral5`; the model count stayed at 31. With the router key,
`/v1/models` lists `default` with `meta.llamaswap.modelID=gufo-mistral5` and
status `loaded`, while qwen4 remains available under its id and
`Qwen4-35B-A3B`. The startup preload was not changed: this is an alias move,
not a preload change. `-validate` passes after the move, and the router was
restarted only after that validation.
