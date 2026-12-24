type Archive = { id: string, KiB: number }
type Inventory = { aKiB: number, bKiB: number, archives: Archive[] }

// The index is a bit mask of the archives selected from this half.
function sizes(items: Archive[]) {
  const sums = new Float64Array(2 ** items.length)
  items.forEach(({ KiB }, i) => {
    const bit = 2 ** i
    for (let j = 0; j < bit; j++) sums[bit + j] = sums[j] + KiB
  })
  return sums
}

export function plan({ aKiB, bKiB, archives }: Inventory) {
  const valid = (n: number) => Number.isSafeInteger(n) && n > 0
  if (!valid(aKiB) || !valid(bKiB) || !Array.isArray(archives) ||
      !archives.length || archives.length > 42) {
    throw new Error('Expected two positive drive budgets in KiB and 1 to 42 archives')
  }
  const ids = new Set<string>()
  let total = 0
  for (const { id, KiB } of archives) {
    if (typeof id !== 'string' || !id.trim() || ids.has(id) || !valid(KiB)) {
      throw new Error('Give each archive a unique label and a positive integer size in KiB')
    }
    ids.add(id)
    total += KiB
  }
  if (!valid(total)) throw new Error('Archive total exceeds the safe integer range')
  if (total - bKiB > aKiB || archives.some(x => x.KiB > Math.max(aKiB, bKiB))) return { fits: false }
  if (total <= aKiB) return { fits: true, a: [...ids], b: [] }
  if (total <= bKiB) return { fits: true, a: [], b: [...ids] }

  // A must take at least total - bKiB. Search two half-lists of subset
  // sizes so 42 archives need two lists of 2^21 values, not 2^42 plans.
  const mid = Math.floor(archives.length / 2)
  const left = sizes(archives.slice(0, mid))
  const right = sizes(archives.slice(mid))
  const sorted = right.slice().sort()
  for (let i = 0; i < left.length; i++) {
    const minimum = total - bKiB - left[i]
    let lo = 0, hi = sorted.length
    while (lo < hi) {
      const m = Math.floor((lo + hi) / 2)
      if (sorted[m] < minimum) lo = m + 1
      else hi = m
    }
    if (lo === sorted.length || left[i] + sorted[lo] > aKiB) continue

    const j = right.indexOf(sorted[lo])
    const a: string[] = [], b: string[] = []
    archives.forEach(({ id }, n) => {
      const onA = n < mid ? i & (2 ** n) : j & (2 ** (n - mid))
      if (onA) a.push(id)
      else b.push(id)
    })
    return { fits: true, a, b }
  }
  return { fits: false }
}
