#!/bin/bash

# ─────────────────────────────────────────────
# Go Interview Prep – 50 Questions Setup Script
# ─────────────────────────────────────────────

declare -A TITLES
declare -A DESCRIPTIONS
declare -A HINTS

TITLES[01]="Goroutine Leak Detection"
DESCRIPTIONS[01]="Write a program that deliberately creates a goroutine leak (a goroutine that never terminates), then fix it using context cancellation. Explain why the leak happens and how to detect it using runtime.NumGoroutine()."
HINTS[01]="Use context.WithCancel, select with done channel, runtime.NumGoroutine()"

TITLES[02]="Deadlock Scenario"
DESCRIPTIONS[02]="Implement a classic deadlock scenario using two goroutines and two mutexes (dining philosopher style). Then fix the deadlock by enforcing a consistent lock ordering or using a single mutex. Explain how Go's race detector helps."
HINTS[02]="sync.Mutex, lock ordering, -race flag"

TITLES[03]="Channel Direction & Pipeline"
DESCRIPTIONS[03]="Build a 3-stage pipeline: generator → square → print, using directional channels (chan<- and <-chan). Each stage runs in its own goroutine. The pipeline must be cancellable via context."
HINTS[03]="chan<-, <-chan, context.WithCancel, range over channel"

TITLES[04]="Select Statement & Timeout"
DESCRIPTIONS[04]="Write a function that queries two mock services concurrently and returns whichever responds first. If neither responds within 2 seconds, return a timeout error. Use select with a time.After case."
HINTS[04]="select, time.After, goroutines, channels"

TITLES[05]="WaitGroup vs ErrGroup"
DESCRIPTIONS[05]="Download 5 URLs concurrently (mock with time.Sleep). First version uses sync.WaitGroup. Second version uses golang.org/x/sync/errgroup and stops all goroutines on the first error. Compare both approaches."
HINTS[05]="sync.WaitGroup, errgroup.WithContext, early cancellation"

TITLES[06]="Mutex vs RWMutex Benchmark"
DESCRIPTIONS[06]="Implement a thread-safe cache using sync.Mutex in one version and sync.RWMutex in another. Benchmark both under high read / low write scenarios and explain the performance difference."
HINTS[06]="sync.RWMutex, RLock/RUnlock, testing.B, go test -bench"

TITLES[07]="Once – Singleton Pattern"
DESCRIPTIONS[07]="Implement a thread-safe singleton database connection using sync.Once. Show what happens if you naively use a plain boolean flag instead. Demonstrate the race condition with -race flag."
HINTS[07]="sync.Once, Do(), race condition demo"

TITLES[08]="Atomic Operations"
DESCRIPTIONS[08]="Build a high-performance concurrent counter using sync/atomic instead of a mutex. Compare throughput with a mutex-based counter using benchmarks. Use atomic.Int64 (Go 1.19+)."
HINTS[08]="sync/atomic, atomic.Int64, LoadInt64, AddInt64"

TITLES[09]="Interface Satisfaction & Nil Interface Trap"
DESCRIPTIONS[09]="Demonstrate the classic nil interface trap: a typed nil pointer assigned to an interface is not equal to nil. Write a function that returns an error interface and show the bug, then fix it properly."
HINTS[09]="interface internals (type+value), typed nil, explicit nil return"

TITLES[10]="Embedding vs Inheritance"
DESCRIPTIONS[10]="Model an Animal → Dog → ServiceDog hierarchy using struct embedding. Show method promotion, overriding promoted methods, and how embedding differs from classical OOP inheritance. Include interface satisfaction."
HINTS[10]="struct embedding, method promotion, interface composition"

TITLES[11]="Closures & Variable Capture"
DESCRIPTIONS[11]="Show the classic for-loop goroutine closure bug where all goroutines print the same value. Fix it two ways: (1) passing the variable as an argument, (2) shadowing with a new variable inside the loop."
HINTS[11]="closure variable capture, goroutine scheduling, loop variable"

TITLES[12]="Defer Execution Order & Panic Recovery"
DESCRIPTIONS[12]="Write a function with multiple defers showing LIFO order. Add a recover() inside a deferred function to catch a panic and return it as an error. Show defer with named return values modification."
HINTS[12]="defer LIFO, recover(), named return values, panic propagation"

TITLES[13]="Slice Internals – Header & Append Gotchas"
DESCRIPTIONS[13]="Demonstrate how slice header (ptr, len, cap) works. Show the subtle bug where two slices share the same underlying array after slicing, causing unexpected mutations. Fix with copy()."
HINTS[13]="reflect.SliceHeader, append, copy, capacity growth"

TITLES[14]="Map Concurrency & Sync Map"
DESCRIPTIONS[14]="Show the concurrent map write panic. Fix it first with sync.Mutex, then with sync.Map. Benchmark both. Explain when sync.Map outperforms mutex-protected maps (write-once, read-many)."
HINTS[14]="sync.Map, Store/Load/Delete/Range, concurrent map panic"

TITLES[15]="String Internals & Rune Iteration"
DESCRIPTIONS[15]="Write a function that reverses a UTF-8 string correctly (not byte-by-byte). Count runes vs bytes. Demonstrate the difference between range on string (runes) vs indexing (bytes)."
HINTS[15]="[]rune, utf8.RuneCountInString, range string yields runes"

TITLES[16]="Goroutine Scheduler – GOMAXPROCS"
DESCRIPTIONS[16]="Write a program demonstrating the effect of GOMAXPROCS on parallel execution. Run CPU-bound work with GOMAXPROCS=1 vs runtime.NumCPU(). Measure execution time difference."
HINTS[16]="runtime.GOMAXPROCS, runtime.NumCPU, CPU-bound goroutines"

TITLES[17]="Context Propagation"
DESCRIPTIONS[17]="Build a simulated HTTP middleware chain: AuthMiddleware → LogMiddleware → Handler. Pass request-scoped values (user ID, request ID) via context.WithValue. Respect cancellation at each layer."
HINTS[17]="context.WithValue, context.WithTimeout, ctx.Value, ctx.Err()"

TITLES[18]="Custom Error Types & Wrapping"
DESCRIPTIONS[18]="Define a custom ValidationError type with a Code field. Wrap it using fmt.Errorf with %w. Use errors.Is and errors.As to unwrap and inspect errors at the call site. Show error chain."
HINTS[18]="errors.Is, errors.As, fmt.Errorf %w, Unwrap() method"

TITLES[19]="Generics – Type Parameters"
DESCRIPTIONS[19]="Implement a generic Stack[T] data structure with Push, Pop, Peek, and IsEmpty methods. Then write a generic Map[T, U] function (like functional map). Use type constraints from constraints package."
HINTS[19]="type parameters, ~int constraint, comparable, any"

TITLES[20]="Reflection – Struct Tag Parser"
DESCRIPTIONS[20]="Write a mini JSON-like serializer using reflect package that reads struct field tags (json:\"name\") and serializes a struct to a map[string]any. Handle nested structs and pointer fields."
HINTS[20]="reflect.TypeOf, reflect.ValueOf, StructTag.Get, Kind()"

TITLES[21]="Memory Escape Analysis"
DESCRIPTIONS[21]="Write two versions of a function – one where the variable escapes to the heap, one that stays on the stack. Use go build -gcflags='-m' to verify. Explain implications for GC pressure."
HINTS[21]="go build -gcflags='-m', heap vs stack, &local variable"

TITLES[22]="Rate Limiter – Token Bucket"
DESCRIPTIONS[22]="Implement a thread-safe token bucket rate limiter from scratch. It should support Allow() bool and Wait(ctx) error methods. Then solve the same using golang.org/x/time/rate."
HINTS[22]="time.Ticker, sync.Mutex, rate.Limiter, context timeout"

TITLES[23]="Worker Pool Pattern"
DESCRIPTIONS[23]="Build a worker pool with N workers processing jobs from a shared channel. Support graceful shutdown using context cancellation. Track completed and failed job counts atomically."
HINTS[23]="buffered channel, sync.WaitGroup, atomic counter, context"

TITLES[24]="Fan-Out Fan-In Pattern"
DESCRIPTIONS[24]="Implement a fan-out/fan-in pattern: one input channel fans out to 5 worker goroutines, results fan back in to a single output channel. Ensure proper cleanup when context is cancelled."
HINTS[24]="fan-out, fan-in, merge channels, sync.WaitGroup"

TITLES[25]="Publish-Subscribe Event Bus"
DESCRIPTIONS[25]="Build an in-memory pub/sub event bus supporting Subscribe(topic), Publish(topic, msg), and Unsubscribe. Use channels per subscriber. Handle slow subscribers without blocking publishers."
HINTS[25]="map[string][]chan, sync.RWMutex, non-blocking send, select default"

TITLES[26]="LRU Cache with Goroutine Safety"
DESCRIPTIONS[26]="Implement a thread-safe LRU cache with O(1) Get and Put operations using a doubly linked list + hashmap. Wrap with sync.RWMutex. Write tests including concurrent access tests."
HINTS[26]="container/list, map[key]*list.Element, sync.Mutex, eviction"

TITLES[27]="Trie Data Structure"
DESCRIPTIONS[27]="Implement a Trie (prefix tree) in Go with Insert, Search, StartsWith, and Delete methods. Use it to implement an autocomplete function that returns all words with a given prefix."
HINTS[27]="struct with children map, recursive delete, BFS for autocomplete"

TITLES[28]="Binary Search Variants"
DESCRIPTIONS[28]="Implement 4 binary search variants: (1) exact match, (2) first occurrence, (3) last occurrence, (4) search in rotated sorted array. All must run in O(log n)."
HINTS[28]="mid calculation overflow, lo <= hi vs lo < hi, rotation pivot"

TITLES[29]="Graph – BFS, DFS, Cycle Detection"
DESCRIPTIONS[29]="Build a directed graph using adjacency list. Implement BFS, DFS (iterative and recursive), cycle detection (using visited+recursion stack), and topological sort."
HINTS[29]="map[int][]int, visited set, DFS stack, Kahn's algorithm"

TITLES[30]="Dynamic Programming – Coin Change & LCS"
DESCRIPTIONS[30]="Solve two classic DP problems: (1) Coin Change – minimum coins for amount, (2) Longest Common Subsequence of two strings. Implement both top-down (memo) and bottom-up (tabulation) versions."
HINTS[30]="dp table, memoization map, 2D dp slice, backtracking"

TITLES[31]="Stringer & GoStringer Interfaces"
DESCRIPTIONS[31]="Implement the fmt.Stringer and fmt.GoStringer interfaces on a custom Color type (with RGBA fields). Show how fmt.Sprintf %v, %+v, %#v use these interfaces differently."
HINTS[31]="String() string, GoString() string, fmt verbs %v %+v %#v"

TITLES[32]="JSON Marshaling – Custom MarshalJSON"
DESCRIPTIONS[32]="Define a type that wraps time.Time and custom-marshals to/from Unix timestamp (int64) in JSON instead of RFC3339. Implement MarshalJSON and UnmarshalJSON. Handle null/zero time."
HINTS[32]="json.Marshaler, json.Unmarshaler, json.RawMessage, omitempty"

TITLES[33]="HTTP Server with Graceful Shutdown"
DESCRIPTIONS[33]="Build an HTTP server with a /health and /process endpoint (simulates long work). Implement graceful shutdown: on SIGINT/SIGTERM, stop accepting new requests and wait for in-flight ones to finish."
HINTS[33]="http.Server.Shutdown, signal.NotifyContext, sync.WaitGroup"

TITLES[34]="Middleware Chain"
DESCRIPTIONS[34]="Build a composable HTTP middleware system from scratch (no framework). Implement Logger, Auth, and RateLimit middlewares. Chain them using a functional pattern: Middleware = func(Handler) Handler."
HINTS[34]="http.Handler, http.HandlerFunc, adapter pattern, closure chain"

TITLES[35]="gRPC-Style Interceptor Pattern"
DESCRIPTIONS[35]="Implement a simple RPC dispatcher with unary interceptors (like gRPC's UnaryServerInterceptor). Chain multiple interceptors: logging, auth, metrics. Show how chaining is done via recursion."
HINTS[35]="function types, closure chaining, variadic interceptors"

TITLES[36]="Heap & Priority Queue"
DESCRIPTIONS[36]="Implement a min-heap priority queue using container/heap interface (Len, Less, Swap, Push, Pop). Use it to solve: merge K sorted arrays into one sorted array efficiently."
HINTS[36]="heap.Interface, heap.Init, heap.Push/Pop, K-way merge"

TITLES[37]="Sliding Window – Max Sum Subarray"
DESCRIPTIONS[37]="Solve three sliding window problems: (1) max sum subarray of size K, (2) longest substring without repeating characters, (3) minimum window substring. All O(n)."
HINTS[37]="two pointers, freq map, window expand/shrink, character counts"

TITLES[38]="Goroutine-Safe Singleton Logger"
DESCRIPTIONS[38]="Build a structured logger singleton initialized with sync.Once. Support log levels (DEBUG/INFO/WARN/ERROR), output to both stdout and a file, and include caller info using runtime.Caller."
HINTS[38]="sync.Once, log.New, runtime.Caller, io.MultiWriter"

TITLES[39]="Interface Composition & Adapter Pattern"
DESCRIPTIONS[39]="Define fine-grained interfaces (Reader, Writer, Closer). Compose them into ReadWriteCloser. Implement an Adapter that wraps a bytes.Buffer to satisfy ReadWriteCloser. Demonstrate the adapter pattern."
HINTS[39]="interface embedding, adapter struct, method delegation"

TITLES[40]="Type Switch & Type Assertion"
DESCRIPTIONS[40]="Write a polymorphic Evaluate function that accepts interface{} and uses type switch to handle int, float64, string, []int, and map[string]int differently. Show panic from failed type assertion vs comma-ok."
HINTS[40]="switch v := i.(type), x.(T), x, ok := i.(T), comma-ok"

TITLES[41]="Recursive Descent Parser"
DESCRIPTIONS[41]="Write a recursive descent parser for simple arithmetic expressions (+, -, *, /) with operator precedence and parentheses. Input is a string like '3 + 5 * (2 - 1)'. Return evaluated result."
HINTS[41]="tokenizer, parseExpr/parseTerm/parseFactor, precedence climbing"

TITLES[42]="Semaphore using Buffered Channel"
DESCRIPTIONS[42]="Implement a semaphore primitive using a buffered channel to limit concurrent access to a resource. Build a connection pool using the semaphore. Test with more goroutines than pool size."
HINTS[42]="make(chan struct{}, n), acquire=send, release=receive"

TITLES[43]="Functional Options Pattern"
DESCRIPTIONS[43]="Implement a Server struct configurable via functional options: WithTimeout, WithMaxConns, WithTLS. Show why this pattern is preferred over large config structs or builder pattern in Go."
HINTS[43]="type Option func(*Server), variadic opts, sane defaults"

TITLES[44]="Compile-Time Interface Check"
DESCRIPTIONS[44]="Show the Go idiom for compile-time interface satisfaction: var _ io.Writer = (*MyWriter)(nil). Implement a type that must satisfy multiple interfaces and add compile-time checks. Explain why this is idiomatic."
HINTS[44]="blank identifier, var _ Interface = (*Type)(nil)"

TITLES[45]="Goroutine Coordination – Barrier Pattern"
DESCRIPTIONS[45]="Implement a reusable barrier that blocks N goroutines until all have reached the barrier point, then releases all simultaneously. Implement using sync.WaitGroup and then using a condition variable."
HINTS[45]="sync.Cond, Broadcast(), Wait(), sync.WaitGroup"

TITLES[46]="String Builder & Byte Buffer Performance"
DESCRIPTIONS[46]="Compare 4 string concatenation methods: + operator, fmt.Sprintf, bytes.Buffer, strings.Builder. Benchmark all four. Implement a CSV serializer using strings.Builder with minimal allocations."
HINTS[46]="strings.Builder, bytes.Buffer, testing.B, -benchmem flag"

TITLES[47]="Struct Alignment & Memory Layout"
DESCRIPTIONS[47]="Show how field ordering in structs affects memory size due to alignment padding. Write two versions of the same struct with different field orders. Use unsafe.Sizeof and unsafe.Offsetof to compare."
HINTS[47]="unsafe.Sizeof, unsafe.Alignof, unsafe.Offsetof, padding"

TITLES[48]="Recursive Tree Serialization"
DESCRIPTIONS[48]="Implement a binary tree with Serialize (tree → string) and Deserialize (string → tree) functions. Use preorder traversal with null markers. Also implement LevelOrder traversal returning [][]int."
HINTS[48]="preorder, strings.Split, queue for BFS, *TreeNode"

TITLES[49]="Two-Phase Commit Simulation"
DESCRIPTIONS[49]="Simulate a distributed two-phase commit protocol with a Coordinator and 3 Participants. Each participant can vote Commit or Abort. Coordinator decides based on unanimous votes. Use channels for messaging."
HINTS[49]="channels as message passing, goroutines as nodes, coordinator pattern"

TITLES[50]="Build a Mini ORM with Reflection"
DESCRIPTIONS[50]="Build a minimal ORM that uses reflection to: (1) create a CREATE TABLE SQL from a struct with db tags, (2) generate INSERT SQL with values, (3) scan a sql.Rows result into a struct slice. No external packages."
HINTS[50]="reflect.TypeOf, StructTag.Get(\"db\"), sql.Rows.Scan, variadic args"

# ───────────────────────────────────────────
# Create folder structure
# ───────────────────────────────────────────

for i in $(seq -w 1 50); do
  dir="q${i}_${TITLES[$i]// /_}"
  mkdir -p "$dir"

  # ── readme.md ──────────────────────────────
  cat > "$dir/readme.md" << EOF
# Q${i}: ${TITLES[$i]}

## Problem Statement
${DESCRIPTIONS[$i]}

## Key Concepts
\`\`\`
${HINTS[$i]}
\`\`\`

## Requirements
- Solve the problem in \`main.go\`
- Include example output in comments
- Add unit tests where applicable

## Expected Output
Run with: \`go run main.go\`
EOF

  # ── main.go ────────────────────────────────
  cat > "$dir/main.go" << 'EOF'
package main

import "fmt"

// TODO: Implement the solution for this question.
// Read the problem statement in readme.md before starting.

func main() {
	fmt.Println("Implement your solution here")
}
EOF

done

echo ""
echo "✅  Created 50 Go interview question folders successfully!"
echo ""
ls -d q*/
