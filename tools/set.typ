// sets.typ - A simple set implementation using dict keys
// A "set" is represented as a dict where keys are string representations
// of items and values are the items themselves.

// Create a set from variadic arguments
#let make-set(..items) = {
  let d = (:)
  for item in items.pos() {
    d.insert(str(item), item)
  }
  d
}

// Create a set from an array
#let set-from-array(arr) = {
  let d = (:)
  for item in arr {
    d.insert(str(item), item)
  }
  d
}

// Check if element is in the set
#let set-has(s, item) = str(item) in s

// Add element to set (returns new set)
#let set-add(s, item) = {
  let new = s
  new.insert(str(item), item)
  new
}

// Remove element from set (returns new set)
#let set-remove(s, item) = {
  let new = s
  if str(item) in new {
    new.remove(str(item))
  }
  new
}

// Union of two sets
#let set-union(a, b) = {
  let new = a
  for (k, v) in b {
    new.insert(k, v)
  }
  new
}

// Intersection of two sets
#let set-intersection(a, b) = {
  let new = (:)
  for (k, v) in a {
    if k in b {
      new.insert(k, v)
    }
  }
  new
}

// Difference (elements in a but not in b)
#let set-difference(a, b) = {
  let new = (:)
  for (k, v) in a {
    if k not in b {
      new.insert(k, v)
    }
  }
  new
}

// Symmetric difference (elements in exactly one set)
#let set-symmetric-difference(a, b) = {
  set-union(set-difference(a, b), set-difference(b, a))
}

// Check if a is subset of b
#let set-is-subset(a, b) = {
  for k in a.keys() {
    if k not in b {
      return false
    }
  }
  true
}

// Check if a is superset of b
#let set-is-superset(a, b) = set-is-subset(b, a)

// Check if two sets are equal
#let set-equals(a, b) = set-is-subset(a, b) and set-is-subset(b, a)

// Check if two sets are disjoint
#let set-is-disjoint(a, b) = {
  for k in a.keys() {
    if k in b {
      return false
    }
  }
  true
}

// Get size of set
#let set-len(s) = s.len()

// Check if set is empty
#let set-is-empty(s) = s.len() == 0

// Convert set to array
#let set-to-array(s) = s.values()

// Map over set values (returns array, since results may not be unique)
#let set-map(s, f) = s.values().map(f)

// Filter set (returns new set)
#let set-filter(s, f) = {
  let new = (:)
  for (k, v) in s {
    if f(v) {
      new.insert(k, v)
    }
  }
  new
}

// Print set as string
#let set-to-str(s) = {
  let vals = s.values().map(str)
  "{" + vals.join(", ") + "}"
}