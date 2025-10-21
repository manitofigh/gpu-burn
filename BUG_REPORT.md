# Bug Report: Incorrect Argument Parsing for `-stts` Flag

## Summary
The `-stts` flag parsing in gpu_burn-drv.cpp uses an incorrect string comparison length, causing any command-line argument starting with "-s" to be incorrectly matched as the `-stts` flag.

## Location
**File:** `gpu_burn-drv.cpp`
**Line:** 886

## Buggy Code
```cpp
if (argc >= 2 && strncmp(argv[i], "-stts", 2) == 0) {
    thisParam++;

    if (argv[i + 1]) {
        sigterm_timeout_threshold_secs = std::chrono::seconds(atoi(argv[i + 1]));
        thisParam++;
    }
}
```

## Problem
The code uses `strncmp(argv[i], "-stts", 2)` which only compares the **first 2 characters** of the argument string. Since "-stts" has 5 characters, this is incorrect.

## Impact
Any argument beginning with "-s" will match this condition, including:
- `-s`
- `-something`
- `-service`
- `-st`
- `-status`
- etc.

This means:
1. Invalid flags starting with "-s" are silently accepted
2. The program may consume an unrelated argument as the timeout threshold value
3. Users may experience unexpected behavior without clear error messages

## Example
```bash
# User accidentally types:
./gpu_burn -something 100 60

# Actual behavior:
# "-something" matches the -stts check (starts with "-s")
# Sets timeout threshold to 100 seconds (the next argument)
# Interprets 60 as the run time
# No error is reported to the user
```

## Root Cause
The third parameter to `strncmp` should be `5` (the length of "-stts") or `strlen("-stts")`, not `2`.

## Recommended Fix
Change line 886 from:
```cpp
if (argc >= 2 && strncmp(argv[i], "-stts", 2) == 0) {
```

To:
```cpp
if (argc >= 2 && strncmp(argv[i], "-stts", 5) == 0) {
```

Or for better clarity, use `strcmp` for exact matching:
```cpp
if (argc >= 2 && strcmp(argv[i], "-stts") == 0) {
```

## Additional Notes
While reviewing the code, I also noticed similar issues with other flag parsing:
- Lines 813, 817, 835, 840 use `.find()` which allows substring matching (e.g., `-help` would match `-h`)
- This pattern may warrant a comprehensive review of all argument parsing logic

## Testing
A test script `test_bug.sh` has been created to demonstrate this issue.

## Severity
**Medium** - The bug can cause unexpected behavior and silent failures, but the `-stts` flag is likely not frequently used (it's for configuring timeout thresholds). However, any user attempting to use a flag starting with "-s" could trigger this bug.
