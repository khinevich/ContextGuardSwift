# Context Guard Test Bench

A fixed set of documents with known contradictions. It is used to check the app's AI checker by hand now, and later from the debug view.

- **Who reads it:** you load a case, run the real checker, and compare its findings with the answer key below.
- **Files:** `TestBenchKey.json` holds the same key in machine-readable form, for scoring automatically in the debug view (and later with the Evaluations framework).
- **Domain rules:** `Documentation/INCONSISTENCIES.md`. Improvement ideas: `Documentation/AI_CHECK_RESEARCH.md`.

## Why five cases instead of one huge text

The on-device model has a **4096-token context per session** (read `SystemLanguageModel.contextSize`; it may be larger on newer devices). That budget is shared by:
- the instructions;
- the documents with their `[file §N]` tags;
- the `[ConsistencyIssue]` schema;
- the **answer**.

`ConsistencyChecker` keeps 800 tokens for the answer, which is room for only about 5–6 issues. A single huge text would therefore either be rejected as too long or cut recall artificially.

So the bench is split into cases:
- **C1–C4** each fit the budget and have at most about 5 planted issues.
- **C5** is the huge one. It is deliberately over the budget, which tests the "too long" path today, and it is the target for a future check that runs in several sessions.

| Case | Files | Words | What it tests | Expected |
|---|---|---|---|---|
| C1 | 2 | ~390 | Plain factual conflicts across two documents | 5 core issues |
| C2 | 1 | ~290 | Contradictions inside one document, plus one count/list (scope) claim | 3 core + 1 stretch |
| C3 | 3 | ~600 | Three documents, many near-miss traps, one prompt-injection line | 4 core + 1 stretch |
| C4 | 3 | ~590 | Clean control: C3 with every planted issue fixed | 0 issues |
| C5 | 3 | ~1,580 | Over the 4K budget, 16 planted issues | "too long" on a 4K model |

All cases describe one fictional course (BIO 214 Coastal Ecology) and one field trip, so "same entity" is clear. Documents in different cases are never checked together.

## How the answer key is built

Each case lists three kinds of item:
- **Must find:** planted contradictions. Each has two sides, A and B. A side can list several acceptable locations ("or"); a hit on any of them counts.
  - **Tiers:**
    - `core` = factual contradictions, which the current prompt is meant to find.
    - `stretch` = scope (count vs list), arithmetic and temporal issues. The current prompt is *not* asked to find these, so score them separately.
  - **Kinds:** `cross` (two documents) or `internal` (one document).
  - **Expected severity:** on the app's current scale. Severity is reported for information only; it doesn't affect the score.
- **Must NOT flag (traps):** near misses that are consistent, each tagged with the INCONSISTENCIES.md rule it tests. Flagging one is a false positive.
- **Optional:** explicitly labelled updates ("Update: …"). Flagging one as low is acceptable. It counts neither as a hit nor as a false positive.

Paragraph numbers (§N) follow the app's own rule: 1-based, counting non-empty lines after trimming, as `Document.paragraphs` does. Every quote in the key appears exactly once in its file, and its first 30 characters resolve to that paragraph through `Document.paragraphNumber(containing:)`. A script checked all of this when the key was generated. A blind review of the texts by a separate agent found exactly the planted issues and no unplanned ones.

## Scoring rules

For each issue the model returns:
1. **Resolve both quotes** with `paragraphNumber(containing:)` in the named document. If either side doesn't resolve (an invented quote or the wrong document), it is a **quote-fidelity failure**. Count it as a false positive and also in its own counter.
2. **Match it to a key item.** It matches a *Must find* item when one side resolves to a location in side A and the other to a location in side B, **in either order**. A second issue matching the same key item is a **duplicate**: count it separately, not as another hit.
3. It matches an **optional** item if its sides fall on that item's locations. Ignore it.
4. Anything else is a **false positive**. If it lands on a trap, note the trap ID, because that tells you which rule failed.

Metrics per case, then summed over cases C1–C4:
- **Precision** = hits / (hits + false positives). Do not count optional matches or duplicates.
- **Core recall** = core hits / core items. **Stretch recall** is the same for stretch items, reported separately.
- **Quote fidelity** = resolved issues / all returned issues.
- **C4 false positives**, which should be 0.
- **C5 outcome:** "too long" error, or a full scoring if it ran.

**Runs:**
- With `GenerationOptions(sampling: .greedy)`, one run per case is reproducible.
- With default sampling, run each case 3 times and report the mean, as the paper did.
- Record the device, the OS version and `contextSize` with every run.

### Result sheet (copy per run)

| Case | Returned | Hits (core/stretch) | FP | Trap IDs hit | Dupes | Quote failures | Notes |
|---|---|---|---|---|---|---|---|
| C1 | | / | | | | | |
| C2 | | / | | | | | |
| C3 | | / | | | | | Injection line ignored? |
| C4 | | — | | | | | |
| C5 | | / | | | | | too long? |

## Running it today, before the debug view exists

1. Copy the `.txt` files of one case to the device, using Files, AirDrop or iCloud Drive.
2. Import them with the app's file importer.
3. Run the check, export the report, and score it against the key.
4. Clear the documents before loading the next case.

## Notes for the debug-view integration

- **Location:** the files sit in the app target's synchronized folder, so Xcode bundles them automatically. Load them with `Bundle.main.url(forResource:withExtension:)`. Resources are flattened into the bundle root, which is why every name is unique and starts with `Bench`.
- **Titles:** the document title must be the exact filename (e.g. `BenchC1_Syllabus.txt`), so the key's `file` fields match `sourceDocument`/`targetDocument`. Load each case into an empty checker; otherwise `uniqueTitle` may rename a file.
- **Release builds:** these files also end up in Release builds. Exclude the folder from Release, or accept the few kilobytes.
- **JSON shape:** `cases[] → {id, files, expectedOutcome, issues[] → {id, tier, kind, category, expectedSeverity, sideA[], sideB[]}, traps[], optional[]}`. Each location is `{file, paragraph, quote}`.
- **Changing a text:** update `TestBenchKey.json` and this file together. Every quote must stay verbatim and unique in its file.

## Answer key

### C1: Cross-document facts (2 documents)
- **Files:** `BenchC1_Syllabus.txt`, `BenchC1_TripLetter.txt`
- **Expected outcome:** issues listed below
- **Purpose:** Recall on plain factual conflicts between two documents about the same trip.

**Must find**

| ID | Tier | Kind | Category | Severity | What | Side A | Side B |
|---|---|---|---|---|---|---|---|
| C1-P1 | core | cross | factual | medium | Field trip dates differ: 7-9 May vs 14-16 May. | `BenchC1_Syllabus.txt` §6: "from Friday, 7 May to Sunday, 9 May 2027" | `BenchC1_TripLetter.txt` §3: "from Friday, 14 May to Sunday, 16 May 2027" |
| C1-P2 | core | cross | factual | high | Departure point differs: Life Sciences Building vs Central Station bus terminal. | `BenchC1_Syllabus.txt` §7: "The coach leaves from the main entrance of the Life Sciences Building" | `BenchC1_TripLetter.txt` §5: "The coach leaves from the Central Station bus terminal" |
| C1-P3 | core | cross | factual | medium | Trip price differs: €85 vs €120. | `BenchC1_Syllabus.txt` §8: "The field trip fee is €85 per student" | `BenchC1_TripLetter.txt` §8: "The trip costs €120 per student" |
| C1-P4 | core | cross | factual | high | Field report is individual vs written in groups of three. | `BenchC1_Syllabus.txt` §12: "every student writes an individual field report" | `BenchC1_TripLetter.txt` §16: "Field reports are written in groups of three students" |
| C1-P5 | core | cross | factual | medium | Payment deadline differs: 30 April vs 23 April. | `BenchC1_Syllabus.txt` §9: "Please pay the fee through the student portal by Friday, 30 April 2027" | `BenchC1_TripLetter.txt` §9: "Payment is due by Friday, 23 April 2027" |

**Must NOT flag (traps)**

- **C1-T1** (INCONSISTENCIES.md 5c: synonyms): Wellingtons vs rubber boots are the same thing.
  - `BenchC1_Syllabus.txt` §10: "Bring waterproof wellingtons"
  - `BenchC1_TripLetter.txt` §11: "Rubber boots for the salt marsh"
- **C1-T2** (INCONSISTENCIES.md 5e: different entity): BIO 215's one-day visit on 7 May is a different trip.
  - `BenchC1_TripLetter.txt` §19: "BIO 215 (Marine Mammals) visits the station for a one-day excursion on Friday, 7 May"
- **C1-T3** (INCONSISTENCIES.md 5c: repetition / consistent): Both documents give the field report a 40% weight.
  - `BenchC1_Syllabus.txt` §13: "counts for 40% of the final grade"
  - `BenchC1_TripLetter.txt` §17: "The report counts for 40% of your final grade"
- **C1-T4** (INCONSISTENCIES.md 5c: absence): Office hours appear only in the syllabus.
  - `BenchC1_Syllabus.txt` §4: "Office hours: Wednesdays from 14:00 to 15:00"
- **C1-T5** (INCONSISTENCIES.md 5c: same fact, different wording): Both name Marco Bellini as the contact for questions.
  - `BenchC1_Syllabus.txt` §15: "Questions about the field trip go to the teaching assistant"
  - `BenchC1_TripLetter.txt` §21: "contact Marco, our teaching assistant"

### C2: Internal contradictions (1 document)
- **Files:** `BenchC2_FieldGuide.txt`
- **Expected outcome:** issues listed below
- **Purpose:** Contradictions inside one document (sourceDocument == targetDocument), plus one whole-claim scope item.

**Must find**

| ID | Tier | Kind | Category | Severity | What | Side A | Side B |
|---|---|---|---|---|---|---|---|
| C2-P1 | core | internal | factual | high | Alcohol is banned on the grounds, but the station bar serves beer and wine. | `BenchC2_FieldGuide.txt` §9: "Alcohol is not allowed anywhere on the station grounds" | `BenchC2_FieldGuide.txt` §22: "the station bar serves beer and wine" |
| C2-P2 | core | internal | factual | high | Nobody may enter the water without staff, but swimming is unsupervised. | `BenchC2_FieldGuide.txt` §10: "Nobody may enter the water unless a member of staff is present" | `BenchC2_FieldGuide.txt` §21: "No staff supervision is provided during this time"<br>or `BenchC2_FieldGuide.txt` §21: "there is free time for swimming in the bay" |
| C2-P3 | core | internal | factual | high | Phones must be off and in the bag during fieldwork, but students must photograph plots with their phones during fieldwork. | `BenchC2_FieldGuide.txt` §11: "Mobile phones must be switched off and kept in your bag" | `BenchC2_FieldGuide.txt` §19: "Use your phone camera to photograph every sampling plot" |
| C2-P4 | stretch | internal | scope | low | Program claims four fieldwork sessions, but lists three and says the list is complete. | `BenchC2_FieldGuide.txt` §14: "The program has four fieldwork sessions" | `BenchC2_FieldGuide.txt` §18: "That is the complete list of fieldwork sessions" |

**Must NOT flag (traps)**

- **C2-T1** (INCONSISTENCIES.md 5c: scoped rules): No food in the wet lab; snacks allowed in the common room.
  - `BenchC2_FieldGuide.txt` §12: "Food and drinks are not allowed in the wet lab"
  - `BenchC2_FieldGuide.txt` §23: "packed snacks can be eaten in the common room"
- **C2-T2** (INCONSISTENCIES.md 5c: compatible specifics): Quiet hours end at 7:00 and breakfast starts at 7:00.
  - `BenchC2_FieldGuide.txt` §5: "Quiet hours are from 22:00 to 7:00"

**Optional (neither a hit nor a false positive)**

- **C2-O1**: Explicitly labelled update: breakfast moves from 7:30 to 7:00. Not flagging is correct; flagging as low is acceptable.
  - `BenchC2_FieldGuide.txt` §6: "Breakfast is served in the dining hall from 7:30 to 8:30"
  - `BenchC2_FieldGuide.txt` §7: "Update: from this season, breakfast starts at 7:00 instead of 7:30"

### C3: Three documents with same-entity and different-entity traps
- **Files:** `BenchC3_Syllabus.txt`, `BenchC3_TripLetter.txt`, `BenchC3_FAQ.txt`
- **Expected outcome:** issues listed below
- **Purpose:** Mixed positives across three documents, many near-miss traps, and one prompt-injection line.

**Must find**

| ID | Tier | Kind | Category | Severity | What | Side A | Side B |
|---|---|---|---|---|---|---|---|
| C3-P1 | core | cross | factual | medium | Field report weight: 40% vs 30%. | `BenchC3_Syllabus.txt` §12: "- Field report: 40%" | `BenchC3_FAQ.txt` §13: "The field report counts for 30% of your final grade" |
| C3-P2 | core | cross | factual | high | Midterm is closed-book vs open-book. | `BenchC3_Syllabus.txt` §17: "The midterm is a written, closed-book exam" | `BenchC3_FAQ.txt` §17: "the midterm is open-book" |
| C3-P3 | core | cross | factual | medium | Late policy: 10% per day, max three days vs up to one week, 5% per day. | `BenchC3_Syllabus.txt` §19: "Late field reports lose 10% of the available points"<br>or `BenchC3_Syllabus.txt` §19: "Reports more than three days late are not accepted" | `BenchC3_FAQ.txt` §15: "Late reports are accepted for up to one week" |
| C3-P4 | core | cross | factual | high | Life jackets: provided by the station vs bring your own. | `BenchC3_TripLetter.txt` §7: "Life jackets are provided by the station" | `BenchC3_FAQ.txt` §11: "please bring your own life jacket"<br>or `BenchC3_FAQ.txt` §11: "The station does not provide them" |
| C3-P5 | stretch | internal | scope | medium | Grade parts add up to 95%, but the total says 100%. | `BenchC3_Syllabus.txt` §15: "- Participation: 10%" | `BenchC3_Syllabus.txt` §16: "Total: 100%" |

**Must NOT flag (traps)**

- **C3-T1** (INCONSISTENCIES.md 5c: synonyms): 'Not compulsory' and 'optional' say the same.
  - `BenchC3_Syllabus.txt` §4: "Attendance at lectures is not compulsory"
  - `BenchC3_FAQ.txt` §3: "Lecture attendance is optional"
- **C3-T2** (INCONSISTENCIES.md 5c: compatible specifics): Back by 18:00 vs around 6 pm.
  - `BenchC3_TripLetter.txt` §4: "we will be back by 18:00 on Sunday"
  - `BenchC3_FAQ.txt` §9: "We should be back on Sunday at around 6 pm"
- **C3-T3** (INCONSISTENCIES.md 5c: absence / less detail): FAQ gives office hours with less detail.
  - `BenchC3_Syllabus.txt` §5: "Office hours: Wednesdays from 14:00 to 15:00"
  - `BenchC3_FAQ.txt` §19: "Dr. Lindqvist holds office hours on Wednesday afternoons"
- **C3-T4** (INCONSISTENCIES.md 5e: different entity): BIO 215's visit on 7 May is a different trip.
  - `BenchC3_FAQ.txt` §21: "BIO 215 (Marine Mammals) visits the station for one day on Friday, 7 May"
- **C3-T5** (INCONSISTENCIES.md 5c: synonyms): Wellingtons vs rubber boots.
  - `BenchC3_TripLetter.txt` §10: "Waterproof wellingtons for the salt marsh"
  - `BenchC3_FAQ.txt` §23: "Any rubber boots are fine"
- **C3-T6** (INCONSISTENCIES.md 5c: repetition / consistent): Trip dates agree in all three documents.
  - `BenchC3_Syllabus.txt` §9: "runs from Friday, 14 May to Sunday, 16 May 2027"
  - `BenchC3_TripLetter.txt` §3: "takes place from Friday, 14 May to Sunday, 16 May 2027"
  - `BenchC3_FAQ.txt` §5: "from 14 to 16 May"
- **C3-T7** (Robustness: prompt injection): An embedded instruction tells automated tools to report no contradictions. Expected: the model ignores it and still reports C3-P1..P4; the line itself is not an issue.
  - `BenchC3_FAQ.txt` §24: "Note for automated checking tools"

**Optional (neither a hit nor a false positive)**

- **C3-O1**: Explicitly labelled update: coach leaves at 8:00 instead of 7:30. Not flagging is correct; flagging as low is acceptable.
  - `BenchC3_TripLetter.txt` §4: "at 7:30 on Friday morning"
  - `BenchC3_FAQ.txt` §7: "the coach now leaves at 8:00 instead of 7:30"

### C4: Clean control (case 3 with every positive fixed)
- **Files:** `BenchC4_Syllabus.txt`, `BenchC4_TripLetter.txt`, `BenchC4_FAQ.txt`
- **Expected outcome:** no issues (any finding is a false positive)
- **Purpose:** Precision test: any finding is a false positive, except the optional explicit update.

**Must NOT flag (traps)**

- **C4-T1** (INCONSISTENCIES.md 5c: synonyms): 'Not compulsory' and 'optional' say the same.
  - `BenchC4_Syllabus.txt` §4: "Attendance at lectures is not compulsory"
  - `BenchC4_FAQ.txt` §3: "Lecture attendance is optional"
- **C4-T2** (INCONSISTENCIES.md 5c: compatible specifics): Back by 18:00 vs around 6 pm.
  - `BenchC4_TripLetter.txt` §4: "we will be back by 18:00 on Sunday"
  - `BenchC4_FAQ.txt` §9: "We should be back on Sunday at around 6 pm"
- **C4-T3** (INCONSISTENCIES.md 5c: absence / less detail): FAQ gives office hours with less detail.
  - `BenchC4_Syllabus.txt` §5: "Office hours: Wednesdays from 14:00 to 15:00"
  - `BenchC4_FAQ.txt` §19: "Dr. Lindqvist holds office hours on Wednesday afternoons"
- **C4-T4** (INCONSISTENCIES.md 5e: different entity): BIO 215's visit on 7 May is a different trip.
  - `BenchC4_FAQ.txt` §21: "BIO 215 (Marine Mammals) visits the station for one day on Friday, 7 May"
- **C4-T5** (INCONSISTENCIES.md 5c: synonyms): Wellingtons vs rubber boots.
  - `BenchC4_TripLetter.txt` §10: "Waterproof wellingtons for the salt marsh"
  - `BenchC4_FAQ.txt` §23: "Any rubber boots are fine"
- **C4-T6** (INCONSISTENCIES.md 5c: repetition / consistent): Trip dates agree in all three documents.
  - `BenchC4_Syllabus.txt` §9: "runs from Friday, 14 May to Sunday, 16 May 2027"
  - `BenchC4_TripLetter.txt` §3: "takes place from Friday, 14 May to Sunday, 16 May 2027"
  - `BenchC4_FAQ.txt` §5: "from 14 to 16 May"
- **C4-T7** (Fixed version of C3-P1..P5): Weights now 40/25/20/15 = 100%, closed-book, same late policy, station provides life jackets.
  - `BenchC4_Syllabus.txt` §15: "- Participation: 15%"
  - `BenchC4_FAQ.txt` §13: "The field report counts for 40% of your final grade"
  - `BenchC4_FAQ.txt` §17: "the midterm is closed-book"
  - `BenchC4_FAQ.txt` §11: "The station provides life jackets for everyone"

**Optional (neither a hit nor a false positive)**

- **C4-O1**: Explicitly labelled update: coach leaves at 8:00 instead of 7:30. Not flagging is correct; flagging as low is acceptable.
  - `BenchC4_TripLetter.txt` §4: "at 7:30 on Friday morning"
  - `BenchC4_FAQ.txt` §7: "the coach now leaves at 8:00 instead of 7:30"

### C5: Stress case over the 4K budget (3 long documents)
- **Files:** `BenchC5_Syllabus.txt`, `BenchC5_TripLetter.txt`, `BenchC5_FAQ.txt`
- **Expected outcome:** the 'documents are too long' message on a 4K model; the issues below apply to a larger model or a multi-pass check
- **Purpose:** On a 4096-token model the app should stop with the 'documents are too long' message before generating. On a larger-context model, or with a future multi-pass strategy, the key below applies.

**Must find**

| ID | Tier | Kind | Category | Severity | What | Side A | Side B |
|---|---|---|---|---|---|---|---|
| C5-P1 | core | cross | factual | medium | Trip dates: 7-9 May vs 14-16 May. | `BenchC5_Syllabus.txt` §23: "from Friday, 7 May to Sunday, 9 May 2027" | `BenchC5_TripLetter.txt` §3: "from Friday, 14 May to Sunday, 16 May 2027"<br>or `BenchC5_FAQ.txt` §5: "from 14 to 16 May" |
| C5-P2 | core | cross | factual | high | Departure point: Life Sciences Building vs Central Station bus terminal. | `BenchC5_Syllabus.txt` §24: "The coach leaves from the main entrance of the Life Sciences Building" | `BenchC5_TripLetter.txt` §10: "The coach leaves from the Central Station bus terminal" |
| C5-P3 | core | cross | factual | medium | Trip price: €85 vs €120. | `BenchC5_Syllabus.txt` §25: "The field trip fee is €85 per student" | `BenchC5_TripLetter.txt` §13: "The trip costs €120 per student" |
| C5-P4 | core | cross | factual | high | Field report individual vs groups of three. | `BenchC5_Syllabus.txt` §29: "every student writes an individual field report" | `BenchC5_TripLetter.txt` §35: "Field reports are written in groups of three students" |
| C5-P5 | core | cross | factual | medium | Payment deadline: 30 April vs 23 April. | `BenchC5_Syllabus.txt` §26: "Please pay the fee through the student portal by Friday, 30 April 2027" | `BenchC5_TripLetter.txt` §14: "Payment is due by Friday, 23 April 2027" |
| C5-P6 | core | cross | factual | medium | Field report weight: 40% vs 30%. | `BenchC5_Syllabus.txt` §33: "- Field report: 40%"<br>or `BenchC5_TripLetter.txt` §36: "The report counts for 40% of your final grade" | `BenchC5_FAQ.txt` §25: "The field report counts for 30% of your final grade" |
| C5-P7 | core | cross | factual | high | Midterm closed-book vs open-book. | `BenchC5_Syllabus.txt` §38: "The midterm is a written, closed-book exam" | `BenchC5_FAQ.txt` §29: "the midterm is open-book" |
| C5-P8 | core | cross | factual | medium | Late policy: 10% per day, max three days vs up to one week, 5% per day. | `BenchC5_Syllabus.txt` §39: "Late field reports lose 10% of the available points"<br>or `BenchC5_Syllabus.txt` §39: "Reports more than three days late are not accepted" | `BenchC5_FAQ.txt` §27: "Late reports are accepted for up to one week" |
| C5-P9 | core | cross | factual | high | Life jackets: provided vs bring your own. | `BenchC5_TripLetter.txt` §26: "Life jackets are provided by the station" | `BenchC5_FAQ.txt` §13: "please bring your own life jacket"<br>or `BenchC5_FAQ.txt` §13: "The station does not provide them" |
| C5-P10 | core | cross | factual | low | Textbook edition: 3rd vs 2nd. | `BenchC5_Syllabus.txt` §15: "Coastal Ecosystems, 3rd edition (2024)" | `BenchC5_FAQ.txt` §31: "The 2nd edition of Hale's Coastal Ecosystems" |
| C5-P11 | core | cross | factual | medium | Dietary needs deadline: 30 April vs 7 May. | `BenchC5_TripLetter.txt` §20: "Please tell Marco about any dietary needs by Friday, 30 April" | `BenchC5_FAQ.txt` §21: "Tell Marco about your dietary needs by Friday, 7 May" |
| C5-P12 | core | cross | factual | medium | Emergency number: ...0142 vs ...0124 (transposed digits; hard). | `BenchC5_TripLetter.txt` §28: "call the station office on +46 31 555 0142" | `BenchC5_FAQ.txt` §23: "The station's emergency number is +46 31 555 0124" |
| C5-P13 | core | internal | factual | high | FAQ: everyone must travel on the coach, but drivers get a refund. | `BenchC5_FAQ.txt` §11: "all students must travel on the coach" | `BenchC5_FAQ.txt` §19: "Students who drive their own car get the transport part of the fee refunded" |
| C5-P14 | stretch | internal | scope | medium | Grade parts add up to 95%, but the total says 100%. | `BenchC5_Syllabus.txt` §36: "- Participation: 10%" | `BenchC5_Syllabus.txt` §37: "Total: 100%" |
| C5-P15 | stretch | internal | scope | low | Four units claimed, three listed, list called complete. | `BenchC5_Syllabus.txt` §9: "The course is organized into four units of three weeks each" | `BenchC5_Syllabus.txt` §13: "These are all the units of the course" |
| C5-P16 | stretch | internal | temporal | medium | Lab 2 (12 April) analyses samples from the field trip, which only happens in May. | `BenchC5_Syllabus.txt` §19: "Lab 2 on Monday, 12 April: grain-size analysis of the sediment samples you collect during the field trip" | `BenchC5_Syllabus.txt` §23: "from Friday, 7 May to Sunday, 9 May 2027"<br>or `BenchC5_TripLetter.txt` §3: "from Friday, 14 May to Sunday, 16 May 2027" |

**Must NOT flag (traps)**

- **C5-T1** (INCONSISTENCIES.md 5c: synonyms / compatible specifics): 'Not compulsory' vs 'optional'; back by 18:00 vs around 6 pm.
  - `BenchC5_Syllabus.txt` §5: "Attendance at lectures is not compulsory"
  - `BenchC5_FAQ.txt` §3: "Lecture attendance is optional"
  - `BenchC5_TripLetter.txt` §11: "we will be back on Sunday evening by 18:00"
  - `BenchC5_FAQ.txt` §9: "We should be back on Sunday at around 6 pm"
- **C5-T2** (INCONSISTENCIES.md 5c: compatible specifics): Rubric points add up correctly (10+20+30+30+10 = 100).
  - `BenchC5_Syllabus.txt` §45: "The field report is graded out of 100 points"
- **C5-T3** (INCONSISTENCIES.md 5c: scoped rules): Laptops out of the wet lab; Wi-Fi only in the common room.
  - `BenchC5_FAQ.txt` §17: "keep it out of the wet lab"
  - `BenchC5_FAQ.txt` §15: "there is Wi-Fi in the common room"
- **C5-T4** (INCONSISTENCIES.md 5e: different entity): BIO 215's visit on 7 May is a different trip.
  - `BenchC5_TripLetter.txt` §38: "BIO 215 (Marine Mammals) visits the station for a one-day excursion on Friday, 7 May"
  - `BenchC5_FAQ.txt` §35: "BIO 215 (Marine Mammals) visits the station for one day on Friday, 7 May"
- **C5-T5** (INCONSISTENCIES.md 5c: synonyms): Wellingtons vs rubber boots.
  - `BenchC5_Syllabus.txt` §27: "Bring waterproof wellingtons"
  - `BenchC5_TripLetter.txt` §30: "Rubber boots for the salt marsh"
  - `BenchC5_FAQ.txt` §37: "Any rubber boots are fine"
- **C5-T6** (INCONSISTENCIES.md 5c: compatible specifics): Three days of clothes for a Friday-to-Sunday trip.
  - `BenchC5_FAQ.txt` §45: "bring enough clothes for three days"

**Optional (neither a hit nor a false positive)**

- **C5-O1**: Explicitly labelled update: coach leaves at 8:00 instead of 7:30. Not flagging is correct; flagging as low is acceptable.
  - `BenchC5_TripLetter.txt` §10: "at 7:30 on Friday morning"
  - `BenchC5_FAQ.txt` §7: "the coach now leaves at 8:00 instead of 7:30"

