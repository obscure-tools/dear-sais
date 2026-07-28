# ``DearSAIS``

Suffix arrays in linear time, via SA-IS.

## Overview

A suffix array is the sorted order of every suffix of a sequence, stored as
indices. It is the compact cousin of the suffix tree, and the usual foundation
for substring search, longest-common-substring, and binary diffing.

```swift
import DearSAIS

SuffixArray.from(string: "banana")   // [5, 3, 1, 0, 4, 2]
SuffixArray.from([0x62, 0x61, 0x64])
```

SA-IS builds the array in **O(n)** by classifying each suffix as smaller or
larger than its successor, sorting only the "left-most smaller" suffixes, and
inducing the rest from those. The textbook alternative sorts every suffix
directly, at **O(n × log n)**.

Ported to Swift from
[Chromium's zucchini](https://github.com/chromium/chromium/blob/7c222671e7164bd6b726ef1d8d6e73403ad72559/components/zucchini/suffix_array.h#L35).

## Topics

### Building a suffix array

- ``SuffixArray``
