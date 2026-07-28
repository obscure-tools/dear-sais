<img src=".github/banner.png" alt="dear-sais — suffix arrays in O(n)" width="100%">

[![swift](https://img.shields.io/badge/swift-6.0-E9E7DF?style=flat-square&labelColor=1B1A17&color=15662F)](https://swift.org)
[![platforms](https://img.shields.io/badge/platforms-macOS%20·%20iOS%20·%20tvOS%20·%20watchOS%20·%20visionOS%20·%20Linux-E9E7DF?style=flat-square&labelColor=1B1A17&color=15662F)](#compatibility)
[![release](https://img.shields.io/github/v/tag/obscure-tools/dear-sais?style=flat-square&label=release&labelColor=1B1A17&color=15662F)](https://github.com/obscure-tools/dear-sais/releases)
[![tests](https://img.shields.io/github/actions/workflow/status/obscure-tools/dear-sais/tests.yml?branch=main&style=flat-square&label=tests&labelColor=1B1A17&color=15662F)](https://github.com/obscure-tools/dear-sais/actions/workflows/tests.yml)
[![license](https://img.shields.io/badge/license-MIT--0-E9E7DF?style=flat-square&labelColor=1B1A17&color=15662F)](LICENSE)

Suffix arrays in **O(n)**, via SA-IS — from text or from bytes.

> part of [**dear**](https://github.com/obscure-tools/dear) — small Swift
> libraries from [obscure tools](https://obscuretools.com).

## install

```swift
.package(url: "https://github.com/obscure-tools/dear-sais.git", from: "1.0.0")
```

```swift
.product(name: "DearSAIS", package: "dear-sais")
```

## use

```swift
import DearSAIS

SuffixArray.from(string: "banana")            // [5, 3, 1, 0, 4, 2]
SuffixArray.from(Array("banana".utf8))        // [5, 3, 1, 0, 4, 2]
```

The result is the starting index of every suffix, in sorted order. For
`banana`, suffix 5 is `a`, suffix 3 is `ana`, suffix 1 is `anana`, and so on.

Because the suffixes are sorted, every occurrence of a needle occupies one
contiguous run of the array, so substring search becomes a binary search:

```swift
let haystack = Array("banana".utf8)
let needle = Array("ana".utf8)
let sa = SuffixArray.from(haystack)

var lo = 0, hi = sa.count
while lo < hi {
    let mid = (lo + hi) / 2
    if haystack[sa[mid]...].lexicographicallyPrecedes(needle) { lo = mid + 1 } else { hi = mid }
}

let matches = sa[lo...].prefix { haystack[$0...].starts(with: needle) }
Array(matches).sorted()   // [1, 3]
```

## how it works

SA-IS classifies each suffix as **S** (smaller than its successor) or **L**
(larger), sorts only the left-most S suffixes, and induces the position of
everything else from those — recursing on a reduced problem that is at most half
the size. Total cost is linear.

The naive alternative sorts all n suffixes against each other at O(n × log n),
with each comparison itself potentially O(n).

Ported to idiomatic Swift from
[Chromium's zucchini](https://github.com/chromium/chromium/blob/7c222671e7164bd6b726ef1d8d6e73403ad72559/components/zucchini/suffix_array.h#L35).

## why it exists

Suffix arrays underpin binary diffing. This one was written for a bsdiff-style
patcher that ships low-footprint over-the-air updates to the dictionaries in
[an electronic dictionary app](https://apps.apple.com/en/app/id1598891664).

## performance

Roughly a millisecond for 5 KiB of random bytes on an M1 Pro — enough to say
the constant factor is small, not enough to quote to two decimal places. Measure
on your own data and hardware:

```sh
swift test --filter Performance -Xswiftc -O
```

The `-O` is not optional. Debug builds of this code are slower by an order of
magnitude and tell you nothing.

## compatibility

Swift 6 · macOS 10.15+ · iOS 15+ · tvOS 15+ · watchOS 8+ · visionOS 1+ · Linux

## contributing

Open an issue before a pull request — see [CONTRIBUTING.md](CONTRIBUTING.md).

## license

[MIT-0](LICENSE) — MIT with the attribution clause removed. Use it, ship it, no
credit required.
