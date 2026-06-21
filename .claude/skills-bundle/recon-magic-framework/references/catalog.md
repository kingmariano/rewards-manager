# Recon Magic Framework — Workflow Execution Catalog

All runnable workflows, grouped. For each, the **flattened phase sequence** is the
exact ordered list of agent prompts (in `references/agent/<name>.md`) and decision
gates to execute. `task:<agent>` → load and run that agent prompt against the target
repo. `decision:<MODE>` → evaluate the gate and branch (STOP/CONTINUE/JUMP).

Model type `PROGRAM` = run a shell/tool command; `CLAUDE_CODE`/`OPENCODE` = run the agent prompt.

## Full pipelines (composite — recommended)

### `compose-scout-setup-properties-coverage` — Scout → Setup → Properties → Coverage Pipeline
_Full end-to-end: scout the codebase → scaffold the fuzzing suite → specify properties → raise coverage._
1. task: `scouting-phase-0` [OPENCODE]
2. decision: READ_FILE (COMPILATION_FAILED.md)
3. task: `Ensure Dependencies Installed` [PROGRAM]
4. task: `scouting-phase-1` [OPENCODE]
5. decision: FILE_EXISTS (magic/contracts-to-scaffold.json)
6. task: `Suppress Lint on Build` [PROGRAM]
7. task: `Build Recon Scaffolding Output` [PROGRAM]
8. task: `Generate Recon Scaffolding` [PROGRAM]
9. task: `Clean Flattened Imports` [PROGRAM]
10. task: `setup-phase-0a` [OPENCODE]
11. decision: FILE_EXISTS (magic/setup-decisions.json)
12. task: `setup-phase-0b` [OPENCODE]
13. task: `Step 0d: Auto-Link Libraries` [PROGRAM]
14. task: `Phase 2: Extract Target Functions` [PROGRAM]
15. task: `setup-phase-1` [OPENCODE]
16. task: `Phase 3: Order Prerequisite Functions` [PROGRAM]
17. task: `setup-phase-2` [OPENCODE]
18. task: `setup-phase-3` [OPENCODE]
19. task: `setup-notes` [OPENCODE]
20. task: `properties-phase-0-v4`
21. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
22. decision: FILE_EXISTS (magic/properties-review-priority.md)
23. decision: FILE_EXISTS (magic/reachability-analysis.md)
24. decision: FILE_EXISTS (magic/setup-wiring-analysis.md)
25. decision: FILE_EXISTS (magic/economic-oracles.md)
26. decision: FILE_EXISTS (magic/dataflow-taint-analysis.md)
27. decision: FILE_EXISTS (magic/function-transitions.json)
28. decision: FILE_CONTAINS (magic/contracts-dependency-list.md)
29. decision: GREP (updateGhosts)
30. task: `properties-phase-1a-v4`
31. decision: FILE_EXISTS (magic/properties-efficient-first-pass.md)
32. task: `4`
33. decision: FILE_CONTAINS (magic/properties-efficient-first-pass.md)
34. task: `properties-phase-2-v4`
35. decision: FILE_EXISTS (magic/properties-efficient-second-pass.md)
36. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
37. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
38. decision: FILE_EXISTS (**/recon/Setup.sol)
39. task: `properties-phase-3a-v4`
40. decision: SHELL (forge build)
41. decision: SHELL (forge test --match-contract CryticToFoundry -vvv 2>&1 | grep -c 'PASS\|FAIL')
42. task: `4`
43. decision: SHELL (forge build)
44. decision: SHELL (forge test --match-contract CryticToFoundry --match-test property_ -v 2>&1 | tee magic/foundry-properties-output.log; exit ${PIPESTATUS[0]})
45. task: `coded-properties`
46. task: `Step 1: Extract Target Functions` [PROGRAM]
47. task: `Step 2: Build Artifacts` [PROGRAM]
48. task: `Step 3: Filter Build Artifacts` [PROGRAM]
49. task: `Step 4: Extract Context with sol-expand` [PROGRAM]
50. decision: FILE_EXISTS (context_output)
51. task: `Step 4c: Retry Extract Context (clean build-info)` [PROGRAM]
52. task: `coverage-phase-0` [OPENCODE]
53. task: `coverage-phase-1` [OPENCODE]
54. task: `Step 7: Generate Non-Reverting Paths` [PROGRAM]
55. task: `setup-phase-1` [OPENCODE]
56. task: `Step 9: Merge Paths and Prerequisites` [PROGRAM]
57. task: `coverage-phase-2` [OPENCODE]
58. task: `Step 11: Run Echidna Programmatically` [PROGRAM]
59. task: `Step 12: Analyze Echidna Output` [PROGRAM]
60. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
61. task: `Step 13b: Increment Echidna Retry Counter` [PROGRAM]
62. decision: JSON_KEY_VALUE (magic/echidna-retry-count.json)
63. task: `fix-compilation-errors` [OPENCODE]
64. decision: FILE_EXISTS (magic/echidna-retry-count.txt)
65. task: `fix-compilation-errors` [OPENCODE]
66. task: `Step 14b: Increment Compilation Retry Counter` [PROGRAM]
67. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count.json)
68. task: `Step 15: Generate Functions to Cover` [PROGRAM]
69. task: `Step 16: Evaluate Coverage` [PROGRAM]
70. task: `Step 17: Score and Sort by Complexity` [PROGRAM]
71. task: `Step 18: Create Latest Coverage Link` [PROGRAM]
72. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
73. task: `coverage-phase-3` [OPENCODE]
74. task: `coverage-phase-4` [OPENCODE]
75. task: `coverage-phase-5` [OPENCODE]
76. task: `Step 23: Run Echidna Programmatically` [PROGRAM]
77. task: `Step 24: Analyze Echidna Output` [PROGRAM]
78. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
79. task: `Step 25b: Increment Echidna Retry Counter` [PROGRAM]
80. decision: JSON_KEY_VALUE (magic/echidna-retry-count-2.json)
81. task: `fix-compilation-errors` [OPENCODE]
82. decision: FILE_EXISTS (magic/echidna-retry-count-2.txt)
83. task: `fix-compilation-errors` [OPENCODE]
84. task: `Step 26b: Increment Compilation Retry Counter` [PROGRAM]
85. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count-2.json)
86. task: `Step 27: Evaluate Coverage` [PROGRAM]
87. task: `Step 28: Score and Sort by Complexity` [PROGRAM]
88. task: `Step 29: Create Latest Coverage Link` [PROGRAM]
89. task: `Step 30: Update Coverage Groups` [PROGRAM]
90. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
91. task: `Step 32: Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]
92. task: `Step 33: Workflow Complete` [PROGRAM]

### `compose-scout-setup-coverage` — Scout → Setup → Coverage Pipeline
_Scout → scaffold suite → raise coverage (skips property authoring)._
1. task: `scouting-phase-0` [OPENCODE]
2. decision: READ_FILE (COMPILATION_FAILED.md)
3. task: `Ensure Dependencies Installed` [PROGRAM]
4. task: `scouting-phase-1` [OPENCODE]
5. decision: FILE_EXISTS (magic/contracts-to-scaffold.json)
6. task: `Suppress Lint on Build` [PROGRAM]
7. task: `Build Recon Scaffolding Output` [PROGRAM]
8. task: `Generate Recon Scaffolding` [PROGRAM]
9. task: `Clean Flattened Imports` [PROGRAM]
10. task: `setup-phase-0a` [OPENCODE]
11. decision: FILE_EXISTS (magic/setup-decisions.json)
12. task: `setup-phase-0b` [OPENCODE]
13. task: `Step 0d: Auto-Link Libraries` [PROGRAM]
14. task: `Phase 2: Extract Target Functions` [PROGRAM]
15. task: `setup-phase-1` [OPENCODE]
16. task: `Phase 3: Order Prerequisite Functions` [PROGRAM]
17. task: `setup-phase-2` [OPENCODE]
18. task: `setup-phase-3` [OPENCODE]
19. task: `setup-notes` [OPENCODE]
20. task: `Step 1: Extract Target Functions` [PROGRAM]
21. task: `Step 2: Build Artifacts` [PROGRAM]
22. task: `Step 3: Filter Build Artifacts` [PROGRAM]
23. task: `Step 4: Extract Context with sol-expand` [PROGRAM]
24. decision: FILE_EXISTS (context_output)
25. task: `Step 4c: Retry Extract Context (clean build-info)` [PROGRAM]
26. task: `coverage-phase-0` [OPENCODE]
27. task: `coverage-phase-1` [OPENCODE]
28. task: `Step 7: Generate Non-Reverting Paths` [PROGRAM]
29. task: `setup-phase-1` [OPENCODE]
30. task: `Step 9: Merge Paths and Prerequisites` [PROGRAM]
31. task: `coverage-phase-2` [OPENCODE]
32. task: `Step 11: Run Echidna Programmatically` [PROGRAM]
33. task: `Step 12: Analyze Echidna Output` [PROGRAM]
34. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
35. task: `Step 13b: Increment Echidna Retry Counter` [PROGRAM]
36. decision: JSON_KEY_VALUE (magic/echidna-retry-count.json)
37. task: `fix-compilation-errors` [OPENCODE]
38. decision: FILE_EXISTS (magic/echidna-retry-count.txt)
39. task: `fix-compilation-errors` [OPENCODE]
40. task: `Step 14b: Increment Compilation Retry Counter` [PROGRAM]
41. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count.json)
42. task: `Step 15: Generate Functions to Cover` [PROGRAM]
43. task: `Step 16: Evaluate Coverage` [PROGRAM]
44. task: `Step 17: Score and Sort by Complexity` [PROGRAM]
45. task: `Step 18: Create Latest Coverage Link` [PROGRAM]
46. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
47. task: `coverage-phase-3` [OPENCODE]
48. task: `coverage-phase-4` [OPENCODE]
49. task: `coverage-phase-5` [OPENCODE]
50. task: `Step 23: Run Echidna Programmatically` [PROGRAM]
51. task: `Step 24: Analyze Echidna Output` [PROGRAM]
52. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
53. task: `Step 25b: Increment Echidna Retry Counter` [PROGRAM]
54. decision: JSON_KEY_VALUE (magic/echidna-retry-count-2.json)
55. task: `fix-compilation-errors` [OPENCODE]
56. decision: FILE_EXISTS (magic/echidna-retry-count-2.txt)
57. task: `fix-compilation-errors` [OPENCODE]
58. task: `Step 26b: Increment Compilation Retry Counter` [PROGRAM]
59. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count-2.json)
60. task: `Step 27: Evaluate Coverage` [PROGRAM]
61. task: `Step 28: Score and Sort by Complexity` [PROGRAM]
62. task: `Step 29: Create Latest Coverage Link` [PROGRAM]
63. task: `Step 30: Update Coverage Groups` [PROGRAM]
64. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
65. task: `Step 32: Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]
66. task: `Step 33: Workflow Complete` [PROGRAM]

### `compose-setup-properties-coverage` — Setup → Properties → Coverage Pipeline
_Assumes scouting done: scaffold suite → properties → coverage._
1. task: `setup-phase-0a` [OPENCODE]
2. decision: FILE_EXISTS (magic/setup-decisions.json)
3. task: `setup-phase-0b` [OPENCODE]
4. task: `Step 0d: Auto-Link Libraries` [PROGRAM]
5. task: `Phase 2: Extract Target Functions` [PROGRAM]
6. task: `setup-phase-1` [OPENCODE]
7. task: `Phase 3: Order Prerequisite Functions` [PROGRAM]
8. task: `setup-phase-2` [OPENCODE]
9. task: `setup-phase-3` [OPENCODE]
10. task: `setup-notes` [OPENCODE]
11. task: `properties-phase-0-v4`
12. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
13. decision: FILE_EXISTS (magic/properties-review-priority.md)
14. decision: FILE_EXISTS (magic/reachability-analysis.md)
15. decision: FILE_EXISTS (magic/setup-wiring-analysis.md)
16. decision: FILE_EXISTS (magic/economic-oracles.md)
17. decision: FILE_EXISTS (magic/dataflow-taint-analysis.md)
18. decision: FILE_EXISTS (magic/function-transitions.json)
19. decision: FILE_CONTAINS (magic/contracts-dependency-list.md)
20. decision: GREP (updateGhosts)
21. task: `properties-phase-1a-v4`
22. decision: FILE_EXISTS (magic/properties-efficient-first-pass.md)
23. task: `4`
24. decision: FILE_CONTAINS (magic/properties-efficient-first-pass.md)
25. task: `properties-phase-2-v4`
26. decision: FILE_EXISTS (magic/properties-efficient-second-pass.md)
27. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
28. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
29. decision: FILE_EXISTS (**/recon/Setup.sol)
30. task: `properties-phase-3a-v4`
31. decision: SHELL (forge build)
32. decision: SHELL (forge test --match-contract CryticToFoundry -vvv 2>&1 | grep -c 'PASS\|FAIL')
33. task: `4`
34. decision: SHELL (forge build)
35. decision: SHELL (forge test --match-contract CryticToFoundry --match-test property_ -v 2>&1 | tee magic/foundry-properties-output.log; exit ${PIPESTATUS[0]})
36. task: `coded-properties`
37. task: `Step 1: Extract Target Functions` [PROGRAM]
38. task: `Step 2: Build Artifacts` [PROGRAM]
39. task: `Step 3: Filter Build Artifacts` [PROGRAM]
40. task: `Step 4: Extract Context with sol-expand` [PROGRAM]
41. decision: FILE_EXISTS (context_output)
42. task: `Step 4c: Retry Extract Context (clean build-info)` [PROGRAM]
43. task: `coverage-phase-0` [OPENCODE]
44. task: `coverage-phase-1` [OPENCODE]
45. task: `Step 7: Generate Non-Reverting Paths` [PROGRAM]
46. task: `setup-phase-1` [OPENCODE]
47. task: `Step 9: Merge Paths and Prerequisites` [PROGRAM]
48. task: `coverage-phase-2` [OPENCODE]
49. task: `Step 11: Run Echidna Programmatically` [PROGRAM]
50. task: `Step 12: Analyze Echidna Output` [PROGRAM]
51. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
52. task: `Step 13b: Increment Echidna Retry Counter` [PROGRAM]
53. decision: JSON_KEY_VALUE (magic/echidna-retry-count.json)
54. task: `fix-compilation-errors` [OPENCODE]
55. decision: FILE_EXISTS (magic/echidna-retry-count.txt)
56. task: `fix-compilation-errors` [OPENCODE]
57. task: `Step 14b: Increment Compilation Retry Counter` [PROGRAM]
58. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count.json)
59. task: `Step 15: Generate Functions to Cover` [PROGRAM]
60. task: `Step 16: Evaluate Coverage` [PROGRAM]
61. task: `Step 17: Score and Sort by Complexity` [PROGRAM]
62. task: `Step 18: Create Latest Coverage Link` [PROGRAM]
63. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
64. task: `coverage-phase-3` [OPENCODE]
65. task: `coverage-phase-4` [OPENCODE]
66. task: `coverage-phase-5` [OPENCODE]
67. task: `Step 23: Run Echidna Programmatically` [PROGRAM]
68. task: `Step 24: Analyze Echidna Output` [PROGRAM]
69. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
70. task: `Step 25b: Increment Echidna Retry Counter` [PROGRAM]
71. decision: JSON_KEY_VALUE (magic/echidna-retry-count-2.json)
72. task: `fix-compilation-errors` [OPENCODE]
73. decision: FILE_EXISTS (magic/echidna-retry-count-2.txt)
74. task: `fix-compilation-errors` [OPENCODE]
75. task: `Step 26b: Increment Compilation Retry Counter` [PROGRAM]
76. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count-2.json)
77. task: `Step 27: Evaluate Coverage` [PROGRAM]
78. task: `Step 28: Score and Sort by Complexity` [PROGRAM]
79. task: `Step 29: Create Latest Coverage Link` [PROGRAM]
80. task: `Step 30: Update Coverage Groups` [PROGRAM]
81. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
82. task: `Step 32: Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]
83. task: `Step 33: Workflow Complete` [PROGRAM]

### `compose-setup-coverage` — Setup → Coverage Pipeline
_Scaffold suite → raise coverage._
1. task: `setup-phase-0a` [OPENCODE]
2. decision: FILE_EXISTS (magic/setup-decisions.json)
3. task: `setup-phase-0b` [OPENCODE]
4. task: `Step 0d: Auto-Link Libraries` [PROGRAM]
5. task: `Phase 2: Extract Target Functions` [PROGRAM]
6. task: `setup-phase-1` [OPENCODE]
7. task: `Phase 3: Order Prerequisite Functions` [PROGRAM]
8. task: `setup-phase-2` [OPENCODE]
9. task: `setup-phase-3` [OPENCODE]
10. task: `setup-notes` [OPENCODE]
11. task: `Step 1: Extract Target Functions` [PROGRAM]
12. task: `Step 2: Build Artifacts` [PROGRAM]
13. task: `Step 3: Filter Build Artifacts` [PROGRAM]
14. task: `Step 4: Extract Context with sol-expand` [PROGRAM]
15. decision: FILE_EXISTS (context_output)
16. task: `Step 4c: Retry Extract Context (clean build-info)` [PROGRAM]
17. task: `coverage-phase-0` [OPENCODE]
18. task: `coverage-phase-1` [OPENCODE]
19. task: `Step 7: Generate Non-Reverting Paths` [PROGRAM]
20. task: `setup-phase-1` [OPENCODE]
21. task: `Step 9: Merge Paths and Prerequisites` [PROGRAM]
22. task: `coverage-phase-2` [OPENCODE]
23. task: `Step 11: Run Echidna Programmatically` [PROGRAM]
24. task: `Step 12: Analyze Echidna Output` [PROGRAM]
25. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
26. task: `Step 13b: Increment Echidna Retry Counter` [PROGRAM]
27. decision: JSON_KEY_VALUE (magic/echidna-retry-count.json)
28. task: `fix-compilation-errors` [OPENCODE]
29. decision: FILE_EXISTS (magic/echidna-retry-count.txt)
30. task: `fix-compilation-errors` [OPENCODE]
31. task: `Step 14b: Increment Compilation Retry Counter` [PROGRAM]
32. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count.json)
33. task: `Step 15: Generate Functions to Cover` [PROGRAM]
34. task: `Step 16: Evaluate Coverage` [PROGRAM]
35. task: `Step 17: Score and Sort by Complexity` [PROGRAM]
36. task: `Step 18: Create Latest Coverage Link` [PROGRAM]
37. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
38. task: `coverage-phase-3` [OPENCODE]
39. task: `coverage-phase-4` [OPENCODE]
40. task: `coverage-phase-5` [OPENCODE]
41. task: `Step 23: Run Echidna Programmatically` [PROGRAM]
42. task: `Step 24: Analyze Echidna Output` [PROGRAM]
43. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
44. task: `Step 25b: Increment Echidna Retry Counter` [PROGRAM]
45. decision: JSON_KEY_VALUE (magic/echidna-retry-count-2.json)
46. task: `fix-compilation-errors` [OPENCODE]
47. decision: FILE_EXISTS (magic/echidna-retry-count-2.txt)
48. task: `fix-compilation-errors` [OPENCODE]
49. task: `Step 26b: Increment Compilation Retry Counter` [PROGRAM]
50. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count-2.json)
51. task: `Step 27: Evaluate Coverage` [PROGRAM]
52. task: `Step 28: Score and Sort by Complexity` [PROGRAM]
53. task: `Step 29: Create Latest Coverage Link` [PROGRAM]
54. task: `Step 30: Update Coverage Groups` [PROGRAM]
55. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
56. task: `Step 32: Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]
57. task: `Step 33: Workflow Complete` [PROGRAM]

### `compose-coverage-properties` — Coverage + Properties Pipeline
_Run coverage improvement and property specification together._
1. task: `properties-phase-0-v4`
2. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
3. decision: FILE_EXISTS (magic/properties-review-priority.md)
4. decision: FILE_EXISTS (magic/reachability-analysis.md)
5. decision: FILE_EXISTS (magic/setup-wiring-analysis.md)
6. decision: FILE_EXISTS (magic/economic-oracles.md)
7. decision: FILE_EXISTS (magic/dataflow-taint-analysis.md)
8. decision: FILE_EXISTS (magic/function-transitions.json)
9. decision: FILE_CONTAINS (magic/contracts-dependency-list.md)
10. decision: GREP (updateGhosts)
11. task: `properties-phase-1a-v4`
12. decision: FILE_EXISTS (magic/properties-efficient-first-pass.md)
13. task: `4`
14. decision: FILE_CONTAINS (magic/properties-efficient-first-pass.md)
15. task: `properties-phase-2-v4`
16. decision: FILE_EXISTS (magic/properties-efficient-second-pass.md)
17. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
18. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
19. decision: FILE_EXISTS (**/recon/Setup.sol)
20. task: `properties-phase-3a-v4`
21. decision: SHELL (forge build)
22. decision: SHELL (forge test --match-contract CryticToFoundry -vvv 2>&1 | grep -c 'PASS\|FAIL')
23. task: `4`
24. decision: SHELL (forge build)
25. decision: SHELL (forge test --match-contract CryticToFoundry --match-test property_ -v 2>&1 | tee magic/foundry-properties-output.log; exit ${PIPESTATUS[0]})
26. task: `coded-properties`
27. task: `Step 1: Extract Target Functions` [PROGRAM]
28. task: `Step 2: Build Artifacts` [PROGRAM]
29. task: `Step 3: Filter Build Artifacts` [PROGRAM]
30. task: `Step 4: Extract Context with sol-expand` [PROGRAM]
31. decision: FILE_EXISTS (context_output)
32. task: `Step 4c: Retry Extract Context (clean build-info)` [PROGRAM]
33. task: `coverage-phase-0` [OPENCODE]
34. task: `coverage-phase-1` [OPENCODE]
35. task: `Step 7: Generate Non-Reverting Paths` [PROGRAM]
36. task: `setup-phase-1` [OPENCODE]
37. task: `Step 9: Merge Paths and Prerequisites` [PROGRAM]
38. task: `coverage-phase-2` [OPENCODE]
39. task: `Step 11: Run Echidna Programmatically` [PROGRAM]
40. task: `Step 12: Analyze Echidna Output` [PROGRAM]
41. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
42. task: `Step 13b: Increment Echidna Retry Counter` [PROGRAM]
43. decision: JSON_KEY_VALUE (magic/echidna-retry-count.json)
44. task: `fix-compilation-errors` [OPENCODE]
45. decision: FILE_EXISTS (magic/echidna-retry-count.txt)
46. task: `fix-compilation-errors` [OPENCODE]
47. task: `Step 14b: Increment Compilation Retry Counter` [PROGRAM]
48. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count.json)
49. task: `Step 15: Generate Functions to Cover` [PROGRAM]
50. task: `Step 16: Evaluate Coverage` [PROGRAM]
51. task: `Step 17: Score and Sort by Complexity` [PROGRAM]
52. task: `Step 18: Create Latest Coverage Link` [PROGRAM]
53. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
54. task: `coverage-phase-3` [OPENCODE]
55. task: `coverage-phase-4` [OPENCODE]
56. task: `coverage-phase-5` [OPENCODE]
57. task: `Step 23: Run Echidna Programmatically` [PROGRAM]
58. task: `Step 24: Analyze Echidna Output` [PROGRAM]
59. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
60. task: `Step 25b: Increment Echidna Retry Counter` [PROGRAM]
61. decision: JSON_KEY_VALUE (magic/echidna-retry-count-2.json)
62. task: `fix-compilation-errors` [OPENCODE]
63. decision: FILE_EXISTS (magic/echidna-retry-count-2.txt)
64. task: `fix-compilation-errors` [OPENCODE]
65. task: `Step 26b: Increment Compilation Retry Counter` [PROGRAM]
66. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count-2.json)
67. task: `Step 27: Evaluate Coverage` [PROGRAM]
68. task: `Step 28: Score and Sort by Complexity` [PROGRAM]
69. task: `Step 29: Create Latest Coverage Link` [PROGRAM]
70. task: `Step 30: Update Coverage Groups` [PROGRAM]
71. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
72. task: `Step 32: Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]
73. task: `Step 33: Workflow Complete` [PROGRAM]

### `compose-scout-setup-v2` — Scout V2 → Setup V2 Pipeline
_Newer pipeline: Scout V2 → Setup V2._
1. task: `scout-v2-phase-0` [OPENCODE]
2. decision: FILE_EXISTS (magic/deployment-classification.json)
3. task: `scout-v2-phase-1` [OPENCODE]
4. decision: FILE_EXISTS (magic/contracts-to-scaffold.json)
5. task: `scout-v2-phase-2` [OPENCODE]
6. decision: FILE_EXISTS (magic/setup-config-spec.json)
7. task: `Scouting V2 Complete` [PROGRAM]
8. task: `setup-v2-phase-0` [OPENCODE]
9. decision: READ_FILE (COMPILATION_FAILED.md)
10. task: `Ensure Dependencies Installed` [PROGRAM]
11. task: `Suppress Lint on Build` [PROGRAM]
12. task: `Validate Mock Names` [PROGRAM]
13. task: `Build Recon Scaffolding Output` [PROGRAM]
14. task: `Generate Recon Scaffolding` [PROGRAM]
15. task: `Clean Flattened Imports` [PROGRAM]
16. task: `setup-v2-phase-1` [OPENCODE]
17. task: `setup-v2-phase-2` [OPENCODE]
18. task: `Fix Import Collisions` [OPENCODE]
19. task: `setup-v2-phase-3` [OPENCODE]
20. task: `Auto-Link Libraries` [PROGRAM]
21. task: `Extract Target Functions` [PROGRAM]
22. task: `setup-v2-phase-5` [OPENCODE]
23. task: `Order Prerequisite Functions` [PROGRAM]
24. task: `setup-v2-phase-6` [OPENCODE]
25. task: `setup-v2-phase-7` [OPENCODE]
26. task: `Final Echidna Validation` [PROGRAM]
27. task: `Setup V2 Completion Summary` [OPENCODE]

## Audit

### `audit` — Audit Workflow
_Naive security audit: scoping/prep → (critical-stop gate) → issue generation._
1. task: `audit-naive-phase-0`
2. decision: READ_FILE (CRITICAL_STOP.md)
3. task: `audit-naive-phase-1`

## Scouting (recon a new codebase)

### `workflow-fuzzing-scouting` — Fuzzing Scouting Workflow
_Scout a codebase to plan the fuzzing suite (target functions, actors, assets)._
1. task: `scouting-phase-0` [OPENCODE]
2. decision: READ_FILE (COMPILATION_FAILED.md)
3. task: `Ensure Dependencies Installed` [PROGRAM]
4. task: `scouting-phase-1` [OPENCODE]
5. decision: FILE_EXISTS (magic/contracts-to-scaffold.json)
6. task: `Suppress Lint on Build` [PROGRAM]
7. task: `Build Recon Scaffolding Output` [PROGRAM]
8. task: `Generate Recon Scaffolding` [PROGRAM]
9. task: `Clean Flattened Imports` [PROGRAM]

### `workflow-fuzzing-scouting-v2` — Fuzzing Scouting V2 Workflow
_Scout V2 — streamlined scouting._
1. task: `scout-v2-phase-0` [OPENCODE]
2. decision: FILE_EXISTS (magic/deployment-classification.json)
3. task: `scout-v2-phase-1` [OPENCODE]
4. decision: FILE_EXISTS (magic/contracts-to-scaffold.json)
5. task: `scout-v2-phase-2` [OPENCODE]
6. decision: FILE_EXISTS (magic/setup-config-spec.json)
7. task: `Scouting V2 Complete` [PROGRAM]

## Fuzzing setup (scaffold the suite)

### `workflow-fuzzing-setup` — Fuzzing Setup Workflow
_Scaffold a Chimera/Echidna/Medusa suite (Setup.sol, TargetFunctions, handlers)._
1. task: `setup-phase-0a` [OPENCODE]
2. decision: FILE_EXISTS (magic/setup-decisions.json)
3. task: `setup-phase-0b` [OPENCODE]
4. task: `Step 0d: Auto-Link Libraries` [PROGRAM]
5. task: `Phase 2: Extract Target Functions` [PROGRAM]
6. task: `setup-phase-1` [OPENCODE]
7. task: `Phase 3: Order Prerequisite Functions` [PROGRAM]
8. task: `setup-phase-2` [OPENCODE]
9. task: `setup-phase-3` [OPENCODE]
10. task: `setup-notes` [OPENCODE]

### `workflow-fuzzing-setup-v2` — Fuzzing Setup V2 Workflow
_Setup V2 — incl. Foundry/Hardhat compilation migration._
1. task: `setup-v2-phase-0` [OPENCODE]
2. decision: READ_FILE (COMPILATION_FAILED.md)
3. task: `Ensure Dependencies Installed` [PROGRAM]
4. task: `Suppress Lint on Build` [PROGRAM]
5. task: `Validate Mock Names` [PROGRAM]
6. task: `Build Recon Scaffolding Output` [PROGRAM]
7. task: `Generate Recon Scaffolding` [PROGRAM]
8. task: `Clean Flattened Imports` [PROGRAM]
9. task: `setup-v2-phase-1` [OPENCODE]
10. task: `setup-v2-phase-2` [OPENCODE]
11. task: `Fix Import Collisions` [OPENCODE]
12. task: `setup-v2-phase-3` [OPENCODE]
13. task: `Auto-Link Libraries` [PROGRAM]
14. task: `Extract Target Functions` [PROGRAM]
15. task: `setup-v2-phase-5` [OPENCODE]
16. task: `Order Prerequisite Functions` [PROGRAM]
17. task: `setup-v2-phase-6` [OPENCODE]
18. task: `setup-v2-phase-7` [OPENCODE]
19. task: `Final Echidna Validation` [PROGRAM]
20. task: `Setup V2 Completion Summary` [OPENCODE]

## Properties (specify invariants)

### `workflow-properties-efficient-v4.0-claude` — Efficient Properties Specification Workflow v4.1
_Efficient property specification v4.1 (Claude-tuned)._
1. task: `properties-phase-0-v4`
2. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
3. decision: FILE_EXISTS (magic/properties-review-priority.md)
4. decision: FILE_EXISTS (magic/reachability-analysis.md)
5. decision: FILE_EXISTS (magic/setup-wiring-analysis.md)
6. decision: FILE_EXISTS (magic/economic-oracles.md)
7. decision: FILE_EXISTS (magic/dataflow-taint-analysis.md)
8. decision: FILE_EXISTS (magic/function-transitions.json)
9. decision: FILE_CONTAINS (magic/contracts-dependency-list.md)
10. decision: GREP (updateGhosts)
11. task: `properties-phase-1a-v4`
12. decision: FILE_EXISTS (magic/properties-efficient-first-pass.md)
13. task: `4`
14. decision: FILE_CONTAINS (magic/properties-efficient-first-pass.md)
15. task: `properties-phase-2-v4`
16. decision: FILE_EXISTS (magic/properties-efficient-second-pass.md)
17. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
18. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
19. decision: FILE_EXISTS (**/recon/Setup.sol)
20. task: `properties-phase-3a-v4`
21. decision: SHELL (forge build)
22. decision: SHELL (forge test --match-contract CryticToFoundry -vvv 2>&1 | grep -c 'PASS\|FAIL')
23. task: `4`
24. decision: SHELL (forge build)
25. decision: SHELL (forge test --match-contract CryticToFoundry --match-test property_ -v 2>&1 | tee magic/foundry-properties-output.log; exit ${PIPESTATUS[0]})
26. task: `coded-properties`

### `workflow-properties-efficient-v4.0` — Efficient Properties Specification Workflow v4.1
_Efficient property specification v4.1._
1. task: `properties-v4-phase-0` [OPENCODE]
2. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
3. decision: FILE_EXISTS (magic/properties-review-priority.md)
4. decision: FILE_EXISTS (magic/reachability-analysis.md)
5. decision: FILE_EXISTS (magic/setup-wiring-analysis.md)
6. decision: FILE_EXISTS (magic/economic-oracles.md)
7. decision: FILE_EXISTS (magic/dataflow-taint-analysis.md)
8. decision: FILE_EXISTS (magic/function-transitions.json)
9. decision: FILE_CONTAINS (magic/contracts-dependency-list.md)
10. decision: GREP (updateGhosts)
11. task: `properties-v4-phase-1a` [OPENCODE]
12. decision: FILE_EXISTS (magic/properties-efficient-first-pass.md)
13. task: `properties-v4-phase-1b` [OPENCODE]
14. decision: FILE_CONTAINS (magic/properties-efficient-first-pass.md)
15. task: `properties-v4-phase-2` [OPENCODE]
16. decision: FILE_EXISTS (magic/properties-efficient-second-pass.md)
17. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
18. decision: FILE_CONTAINS (magic/properties-efficient-second-pass.md)
19. decision: FILE_EXISTS (**/recon/Setup.sol)
20. task: `properties-v4-phase-3a` [OPENCODE]
21. decision: SHELL (forge build)
22. decision: SHELL (forge test --match-contract CryticToFoundry -vvv 2>&1 | grep -c 'PASS\|FAIL')
23. task: `properties-v4-phase-3b` [OPENCODE]
24. decision: SHELL (forge build)
25. decision: SHELL (forge test --match-contract CryticToFoundry --match-test property_ -v 2>&1 | tee magic/foundry-properties-output.log; exit ${PIPESTATUS[0]})
26. task: `coded-properties` [OPENCODE]

### `workflow-properties-full-opus` — Properties Specification Workflow
_Full property specification (Opus)._
1. task: `properties-phase-0`
2. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
3. decision: FILE_EXISTS (magic/properties-review-priority.md)
4. task: `properties-phase-1`
5. decision: FILE_EXISTS (magic/properties-first-pass.md)
6. task: `properties-phase-2`
7. decision: FILE_EXISTS (magic/properties-second-pass.md)
8. decision: FILE_EXISTS (**/recon/Setup.sol)
9. task: `properties-phase-3`

### `workflow-properties-full` — Properties Specification Workflow
_Full property specification._
1. task: `properties-phase-0` [OPENCODE]
2. decision: FILE_EXISTS (magic/contracts-dependency-list.md)
3. decision: FILE_EXISTS (magic/properties-review-priority.md)
4. task: `properties-phase-1` [OPENCODE]
5. decision: FILE_EXISTS (magic/properties-first-pass.md)
6. task: `properties-phase-2` [OPENCODE]
7. decision: FILE_EXISTS (magic/properties-second-pass.md)
8. decision: FILE_EXISTS (**/recon/Setup.sol)
9. task: `properties-phase-3` [OPENCODE]

### `workflow-properties-partial-from-setup` — Properties Specification Workflow
_Property specification continuing from an existing setup._
1. decision: FILE_EXISTS (**/recon/Setup.sol)
2. task: `properties-phase-3` [OPENCODE]

## Coverage (raise line coverage via clamping)

### `workflow-fuzzing-coverage` — Fuzzing Coverage Workflow
_Full coverage campaign: meaningful values → clamped handlers → lcov iteration (36 phases)._
1. task: `Step 1: Extract Target Functions` [PROGRAM]
2. task: `Step 2: Build Artifacts` [PROGRAM]
3. task: `Step 3: Filter Build Artifacts` [PROGRAM]
4. task: `Step 4: Extract Context with sol-expand` [PROGRAM]
5. decision: FILE_EXISTS (context_output)
6. task: `Step 4c: Retry Extract Context (clean build-info)` [PROGRAM]
7. task: `coverage-phase-0` [OPENCODE]
8. task: `coverage-phase-1` [OPENCODE]
9. task: `Step 7: Generate Non-Reverting Paths` [PROGRAM]
10. task: `setup-phase-1` [OPENCODE]
11. task: `Step 9: Merge Paths and Prerequisites` [PROGRAM]
12. task: `coverage-phase-2` [OPENCODE]
13. task: `Step 11: Run Echidna Programmatically` [PROGRAM]
14. task: `Step 12: Analyze Echidna Output` [PROGRAM]
15. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
16. task: `Step 13b: Increment Echidna Retry Counter` [PROGRAM]
17. decision: JSON_KEY_VALUE (magic/echidna-retry-count.json)
18. task: `fix-compilation-errors` [OPENCODE]
19. decision: FILE_EXISTS (magic/echidna-retry-count.txt)
20. task: `fix-compilation-errors` [OPENCODE]
21. task: `Step 14b: Increment Compilation Retry Counter` [PROGRAM]
22. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count.json)
23. task: `Step 15: Generate Functions to Cover` [PROGRAM]
24. task: `Step 16: Evaluate Coverage` [PROGRAM]
25. task: `Step 17: Score and Sort by Complexity` [PROGRAM]
26. task: `Step 18: Create Latest Coverage Link` [PROGRAM]
27. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
28. task: `coverage-phase-3` [OPENCODE]
29. task: `coverage-phase-4` [OPENCODE]
30. task: `coverage-phase-5` [OPENCODE]
31. task: `Step 23: Run Echidna Programmatically` [PROGRAM]
32. task: `Step 24: Analyze Echidna Output` [PROGRAM]
33. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)
34. task: `Step 25b: Increment Echidna Retry Counter` [PROGRAM]
35. decision: JSON_KEY_VALUE (magic/echidna-retry-count-2.json)
36. task: `fix-compilation-errors` [OPENCODE]
37. decision: FILE_EXISTS (magic/echidna-retry-count-2.txt)
38. task: `fix-compilation-errors` [OPENCODE]
39. task: `Step 26b: Increment Compilation Retry Counter` [PROGRAM]
40. decision: JSON_KEY_VALUE (magic/echidna-compile-retry-count-2.json)
41. task: `Step 27: Evaluate Coverage` [PROGRAM]
42. task: `Step 28: Score and Sort by Complexity` [PROGRAM]
43. task: `Step 29: Create Latest Coverage Link` [PROGRAM]
44. task: `Step 30: Update Coverage Groups` [PROGRAM]
45. decision: JSON_KEY_VALUE (magic/functions-missing-covg-latest.json)
46. task: `Step 32: Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]
47. task: `Step 33: Workflow Complete` [PROGRAM]

### `workflow-fuzzing-coverage-short` — Fuzzing Coverage Workflow
_Short coverage pass._
1. task: `Step 12: Analyze Echidna Output` [PROGRAM]
2. decision: JSON_KEY_VALUE (magic/echidna-error-analysis.json)

## Fuzz execution

### `workflow-compile-and-fuzz` — Compile and Fuzz Workflow
_Compile then run the fuzzer._
1. task: `Review and Fix Compilation`
2. task: `Run Echidna Fuzzing` [PROGRAM]

### `workflow-fuzz-only` — Fuzz Only Workflow
_Run the fuzzer only._
1. task: `Dispatch Fuzzing Job` [DISPATCH_FUZZING_JOB]

### `workflow-echidna-example` — New Workflow
_Minimal single-step Echidna example._
1. task: `Run Echidna for 1 hour` [PROGRAM]

## Examples & control-flow demos

### `workflow-jump-example` — Jump Example Workflow
_Demo: JUMP_TO_STEP control flow._
1. task: `Step 1: Create files` [PROGRAM]
2. decision: READ_FILE (skip.txt)
3. task: `Step 3: Intermediate work A` [PROGRAM]
4. task: `Step 4: Intermediate work B` [PROGRAM]
5. task: `Step 5: Final work` [PROGRAM]

### `workflow-skip` — Jump Example Workflow
_Demo: skipping steps._
1. task: `Step 1: Create files` [PROGRAM]
2. decision: READ_FILE (skip.txt)
3. task: `Step 3: Intermediate work A` [PROGRAM]
4. task: `Step 4: Intermediate work B` [PROGRAM]
5. task: `Step 5: Final work` [PROGRAM]

### `workflow` — Jump Example Workflow
_Demo workflow._
1. decision: USE_MODEL
2. task: `Step 3: Intermediate work A` [PROGRAM]
3. task: `Step 4: Intermediate work B` [PROGRAM]

### `workflow-loop` — Counter Workflow
_Demo: looping with a counter + REPEAT_PREVIOUS_STEP._
1. task: `Run the Counter` [PROGRAM]
2. decision: READ_FILE (Counter.md)

### `workflow-sample` — New Workflow
_Sample/template workflow._
1. task: `hello` [PROGRAM]
2. task: `hello` [OPENCODE]

### `workflow_stop` — Debug Workflow
_Demo: STOP action._
1. decision: FILE_EXISTS (CRITICAL_STOP.md)
2. task: `audit-naive-phase-1`

### `test-composition` — Test Workflow Composition
_Test: workflow composition._
1. task: `Parent Step 1: Setup` [PROGRAM]
2. task: `Sub Step 1: Echo Hello` [PROGRAM]
3. task: `Sub Step 2: Echo World` [PROGRAM]
4. task: `Parent Step 2: Cleanup` [PROGRAM]

### `test-composition-sub` — Test Sub-Workflow
_Test: sub-workflow._
1. task: `Sub Step 1: Echo Hello` [PROGRAM]
2. task: `Sub Step 2: Echo World` [PROGRAM]

### `test_digest_workflow` — Test READ_FILE_WITH_MODEL_DIGEST
_Test: READ_FILE_WITH_MODEL_DIGEST decision mode._
1. decision: READ_FILE_WITH_MODEL_DIGEST (test_digest.txt)
2. task: `Final step` [PROGRAM]

### `test_missing_file_workflow` — Test Missing File Handling
_Test: missing-file handling._
1. decision: READ_FILE_WITH_MODEL_DIGEST (this_file_does_not_exist.txt)
2. task: `This should run` [PROGRAM]

## Shared (not runnable standalone)

### `workflow-gates` — Shared Workflow Gates
_Shared preconditions/gates referenced by other workflows; has no steps of its own._
- (no steps)
