---
name: simple-tuples
description: Apply this Rust style conventions when writing or reviewing Rust code.
---

# Overview

Opinionated set of skills for coding style Rust in this Repo.

## Tools


- sg(ast-grep)
- rg(ripgrep)

**Effort High+**:

Do type aware queries:
- rust-analyzer 

**Efforts +High**:

Make custom Rust queries
- dylint

## Prefer tuples over named tuples in case of different types of fields.

If we have two fields of different types, prefer unnamed simple flat tuples over named fields.

### When not to use?

At least 2 types of fields are same.

Instances of field types have order of magnitude different size.

Some fields are references and some are values.

Count of items in tuple is 4+.

#### ❌ Bad

```rust
struct SlabIndex {
    pub market_id: MarketId,
    pub side: Side,
}

impl SlabIndex {
    pub fn new(market_id: MarketId, side: Side) -> Self {
        Self { market_id, side }
    }
}
```

```rust
type SlabIndex = (MarketId, Side);
```

```rust
(SlabIndex, Mode)
```


```rust
  #[serde(flatten)]
  pub slab: SlabIndex,
```


```rust
fn foo_bar(slab: (MarketId, Side))
```

#### ✅ Good

```rust
(MarketId, Side);
```

```rust
#[derive(Serialize)]
//...
  pub market_id: MarketId,
  pub side: Side,
```


```rust
fn foo_bar(market_id: MarketId, side: Side)
```

### Prefer flat tuples over structured tuples

#### ❌ Bad

```rust
((MarketId, Side), Mode)
```

#### ✅ Good

```rust
(MarketId, Side, Mode)
```
