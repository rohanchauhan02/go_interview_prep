#!/usr/bin/env python3
import os

questions = [
    ("Goroutine Leak Detection",
     "Write a program that deliberately creates a goroutine leak (a goroutine that never terminates), then fix it using context cancellation. Explain why the leak happens and how to detect it using runtime.NumGoroutine().",
     "context.WithCancel, select with done channel, runtime.NumGoroutine()"),

    ("Deadlock Scenario",
     "Implement a classic deadlock scenario using two goroutines and two mutexes. Then fix the deadlock by enforcing consistent lock ordering. Demonstrate using Go's race detector (-race flag).",
     "sync.Mutex, lock ordering, -race flag"),

    ("Channel Direction and Pipeline",
     "Build a 3-stage pipeline: generator → square → print, using directional channels (chan<- and <-chan). Each stage runs in its own goroutine. The pipeline must be cancellable via context.",
     "chan<-, <-chan, context.WithCancel, range over channel"),

    ("Select Statement and Timeout",
     "Write a function that queries two mock services concurrently and returns whichever responds first. If neither responds within 2 seconds, return a timeout error. Use select with a time.After case.",
     "select, time.After, goroutines, channels"),

    ("WaitGroup vs ErrGroup",
     "Download 5 URLs concurrently (mock with time.Sleep). First version uses sync.WaitGroup. Second uses golang.org/x/sync/errgroup and stops all goroutines on the first error. Compare both.",
     "sync.WaitGroup, errgroup.WithContext, early cancellation"),

    ("Mutex vs RWMutex Benchmark",
     "Implement a thread-safe cache using sync.Mutex in one version and sync.RWMutex in another. Benchmark both under high-read/low-write scenarios and explain the performance difference.",
     "sync.RWMutex, RLock/RUnlock, testing.B, go test -bench"),

    ("Once Singleton Pattern",
     "Implement a thread-safe singleton database connection using sync.Once. Show what happens with a naive boolean flag. Demonstrate the race condition with the -race flag.",
     "sync.Once, Do(), race condition demo"),

    ("Atomic Operations",
     "Build a high-performance concurrent counter using sync/atomic instead of a mutex. Compare throughput with a mutex-based counter using benchmarks. Use atomic.Int64 (Go 1.19+).",
     "sync/atomic, atomic.Int64, LoadInt64, AddInt64"),

    ("Nil Interface Trap",
     "Demonstrate the classic nil interface trap: a typed nil pointer assigned to an interface is NOT equal to nil. Write a function returning an error interface, show the bug, then fix it.",
     "interface internals (type+value pair), typed nil, explicit nil return"),

    ("Embedding vs Inheritance",
     "Model an Animal → Dog → ServiceDog hierarchy using struct embedding. Show method promotion, overriding promoted methods, and how embedding differs from classical OOP inheritance.",
     "struct embedding, method promotion, interface composition"),

    ("Closures and Variable Capture",
     "Show the classic for-loop goroutine closure bug where all goroutines print the same value. Fix it two ways: (1) pass the variable as a function argument, (2) shadow with a new variable inside the loop.",
     "closure variable capture, goroutine scheduling, loop variable"),

    ("Defer Execution Order and Panic Recovery",
     "Write a function with multiple defers showing LIFO order. Add recover() inside a deferred function to catch a panic and return it as an error. Show defer with named return value modification.",
     "defer LIFO, recover(), named return values, panic propagation"),

    ("Slice Internals and Append Gotchas",
     "Demonstrate how slice header (ptr, len, cap) works. Show the subtle bug where two slices share the same underlying array after slicing causing unexpected mutations. Fix with copy().",
     "reflect.SliceHeader, append, copy, capacity growth"),

    ("Map Concurrency and Sync Map",
     "Show the concurrent map write panic. Fix it first with sync.Mutex, then with sync.Map. Benchmark both. Explain when sync.Map outperforms mutex-protected maps.",
     "sync.Map, Store/Load/Delete/Range, concurrent map panic"),

    ("String Internals and Rune Iteration",
     "Write a function that correctly reverses a UTF-8 string (not byte-by-byte). Count runes vs bytes. Demonstrate the difference between range on a string (yields runes) vs indexing (yields bytes).",
     "[]rune, utf8.RuneCountInString, range string yields runes"),

    ("GOMAXPROCS and Parallelism",
     "Write a program demonstrating the effect of GOMAXPROCS on parallel execution. Run CPU-bound work with GOMAXPROCS=1 vs runtime.NumCPU(). Measure execution time difference.",
     "runtime.GOMAXPROCS, runtime.NumCPU, CPU-bound goroutines"),

    ("Context Propagation",
     "Build a simulated HTTP middleware chain: AuthMiddleware → LogMiddleware → Handler. Pass request-scoped values (userID, requestID) via context.WithValue. Respect cancellation at each layer.",
     "context.WithValue, context.WithTimeout, ctx.Value, ctx.Err()"),

    ("Custom Error Types and Wrapping",
     "Define a custom ValidationError type with a Code field. Wrap it using fmt.Errorf with %w. Use errors.Is and errors.As to unwrap and inspect errors at the call site. Show the error chain.",
     "errors.Is, errors.As, fmt.Errorf %w, Unwrap() method"),

    ("Generics and Type Parameters",
     "Implement a generic Stack[T] with Push, Pop, Peek, IsEmpty methods. Then write a generic Map[T,U] functional transformation. Use type constraints from the constraints package.",
     "type parameters, ~int constraint, comparable, any"),

    ("Reflection and Struct Tag Parser",
     "Write a mini JSON-like serializer using the reflect package that reads struct field tags (json:\"name\") and serializes a struct to map[string]any. Handle nested structs and pointer fields.",
     "reflect.TypeOf, reflect.ValueOf, StructTag.Get, Kind()"),

    ("Memory Escape Analysis",
     "Write two versions of a function — one where the variable escapes to the heap, one that stays on the stack. Use go build -gcflags='-m' to verify. Explain the GC pressure implications.",
     "go build -gcflags='-m', heap vs stack, &local variable"),

    ("Rate Limiter Token Bucket",
     "Implement a thread-safe token bucket rate limiter from scratch. Support Allow() bool and Wait(ctx) error methods. Then solve the same using golang.org/x/time/rate.",
     "time.Ticker, sync.Mutex, rate.Limiter, context timeout"),

    ("Worker Pool Pattern",
     "Build a worker pool with N workers processing jobs from a shared channel. Support graceful shutdown using context cancellation. Track completed and failed job counts atomically.",
     "buffered channel, sync.WaitGroup, atomic counter, context"),

    ("Fan-Out Fan-In Pattern",
     "Implement fan-out/fan-in: one input channel fans out to 5 worker goroutines, results fan back into a single output channel. Ensure proper cleanup when context is cancelled.",
     "fan-out, fan-in, merge channels, sync.WaitGroup"),

    ("Publish-Subscribe Event Bus",
     "Build an in-memory pub/sub event bus supporting Subscribe(topic), Publish(topic, msg), Unsubscribe. Use channels per subscriber. Handle slow subscribers without blocking publishers.",
     "map[string][]chan, sync.RWMutex, non-blocking send, select default"),

    ("LRU Cache with Goroutine Safety",
     "Implement a thread-safe LRU cache with O(1) Get and Put using a doubly linked list + hashmap. Wrap with sync.RWMutex. Write tests including concurrent access tests.",
     "container/list, map[key]*list.Element, sync.Mutex, eviction"),

    ("Trie Data Structure",
     "Implement a Trie (prefix tree) with Insert, Search, StartsWith, and Delete methods. Use it to implement an autocomplete function returning all words with a given prefix.",
     "struct with children map, recursive delete, BFS for autocomplete"),

    ("Binary Search Variants",
     "Implement 4 binary search variants: (1) exact match, (2) first occurrence, (3) last occurrence, (4) search in rotated sorted array. All must run in O(log n).",
     "mid calculation overflow, lo<=hi vs lo<hi, rotation pivot"),

    ("Graph BFS DFS and Cycle Detection",
     "Build a directed graph using adjacency list. Implement BFS, iterative DFS, recursive DFS, cycle detection (visited+recursion stack), and topological sort.",
     "map[int][]int, visited set, DFS stack, Kahn's algorithm"),

    ("Dynamic Programming Coin Change and LCS",
     "Solve: (1) Coin Change – minimum coins for amount, (2) Longest Common Subsequence of two strings. Implement both top-down (memoization) and bottom-up (tabulation) versions.",
     "dp table, memoization map, 2D dp slice, backtracking"),

    ("Stringer and GoStringer Interfaces",
     "Implement fmt.Stringer and fmt.GoStringer on a custom Color type (RGBA fields). Show how fmt.Sprintf %v, %+v, %#v use these interfaces differently.",
     "String() string, GoString() string, fmt verbs %v %+v %#v"),

    ("Custom JSON Marshaling",
     "Define a type wrapping time.Time that marshals to/from Unix timestamp (int64) in JSON. Implement MarshalJSON and UnmarshalJSON. Handle null/zero time edge cases.",
     "json.Marshaler, json.Unmarshaler, json.RawMessage, omitempty"),

    ("HTTP Server with Graceful Shutdown",
     "Build an HTTP server with /health and /process endpoints (simulates long work). Implement graceful shutdown: on SIGINT/SIGTERM stop accepting new requests and wait for in-flight ones.",
     "http.Server.Shutdown, signal.NotifyContext, sync.WaitGroup"),

    ("Middleware Chain",
     "Build a composable HTTP middleware system from scratch (no framework). Implement Logger, Auth, and RateLimit middlewares. Chain using functional pattern: type Middleware func(Handler) Handler.",
     "http.Handler, http.HandlerFunc, adapter pattern, closure chain"),

    ("Interceptor Pattern",
     "Implement a simple RPC dispatcher with unary interceptors (like gRPC UnaryServerInterceptor). Chain multiple interceptors: logging, auth, metrics. Show chaining via recursion/closures.",
     "function types, closure chaining, variadic interceptors"),

    ("Heap and Priority Queue",
     "Implement a min-heap priority queue using container/heap interface (Len, Less, Swap, Push, Pop). Use it to merge K sorted arrays into one sorted array efficiently.",
     "heap.Interface, heap.Init, heap.Push/Pop, K-way merge"),

    ("Sliding Window Problems",
     "Solve three sliding window problems: (1) max sum subarray of size K, (2) longest substring without repeating chars, (3) minimum window substring. All O(n).",
     "two pointers, freq map, window expand/shrink, character counts"),

    ("Goroutine-Safe Singleton Logger",
     "Build a structured logger singleton initialized with sync.Once. Support log levels (DEBUG/INFO/WARN/ERROR), output to stdout and file, include caller info using runtime.Caller.",
     "sync.Once, log.New, runtime.Caller, io.MultiWriter"),

    ("Interface Composition and Adapter Pattern",
     "Define fine-grained interfaces (Reader, Writer, Closer). Compose them into ReadWriteCloser. Implement an Adapter wrapping bytes.Buffer to satisfy ReadWriteCloser. Demonstrate the pattern.",
     "interface embedding, adapter struct, method delegation"),

    ("Type Switch and Type Assertion",
     "Write a polymorphic Evaluate function accepting interface{} using type switch to handle int, float64, string, []int, map[string]int. Show panic from failed type assertion vs comma-ok idiom.",
     "switch v := i.(type), x.(T), x ok := i.(T), comma-ok"),

    ("Recursive Descent Parser",
     "Write a recursive descent parser for arithmetic expressions (+,-,*,/) with operator precedence and parentheses. Input: '3 + 5 * (2 - 1)'. Return the evaluated integer result.",
     "tokenizer, parseExpr/parseTerm/parseFactor, precedence climbing"),

    ("Semaphore using Buffered Channel",
     "Implement a semaphore primitive using a buffered channel to limit concurrent access. Build a connection pool using the semaphore. Test with more goroutines than pool size.",
     "make(chan struct{}, n), acquire=send, release=receive"),

    ("Functional Options Pattern",
     "Implement a Server struct configurable via functional options: WithTimeout, WithMaxConns, WithTLS. Show why this pattern is preferred over large config structs or builder pattern in Go.",
     "type Option func(*Server), variadic opts, sane defaults"),

    ("Compile-Time Interface Check",
     "Show the Go idiom for compile-time interface satisfaction: var _ io.Writer = (*MyWriter)(nil). Implement a type satisfying multiple interfaces and add compile-time checks for each.",
     "blank identifier, var _ Interface = (*Type)(nil)"),

    ("Barrier Pattern with Condition Variable",
     "Implement a reusable barrier that blocks N goroutines until all have reached it, then releases all simultaneously. Implement using sync.WaitGroup first, then using sync.Cond.",
     "sync.Cond, Broadcast(), Wait(), sync.WaitGroup"),

    ("String Builder Performance",
     "Compare 4 string concatenation methods: + operator, fmt.Sprintf, bytes.Buffer, strings.Builder. Benchmark all four. Implement a CSV serializer using strings.Builder with minimal allocations.",
     "strings.Builder, bytes.Buffer, testing.B, -benchmem flag"),

    ("Struct Alignment and Memory Layout",
     "Show how field ordering in structs affects memory size due to alignment padding. Write two versions of the same struct with different field orders. Use unsafe.Sizeof and unsafe.Offsetof to compare.",
     "unsafe.Sizeof, unsafe.Alignof, unsafe.Offsetof, padding"),

    ("Binary Tree Serialization",
     "Implement Serialize (tree→string) and Deserialize (string→tree) for a binary tree using preorder traversal with null markers. Also implement level-order traversal returning [][]int.",
     "preorder, strings.Split, queue for BFS, *TreeNode"),

    ("Two-Phase Commit Simulation",
     "Simulate a distributed two-phase commit with a Coordinator and 3 Participants. Each participant votes Commit or Abort. Coordinator decides based on unanimous votes. Use channels for messaging.",
     "channels as message passing, goroutines as nodes, coordinator pattern"),

    ("Mini ORM with Reflection",
     "Build a minimal ORM using reflection to: (1) generate CREATE TABLE SQL from a struct with db tags, (2) generate INSERT SQL with values, (3) scan sql.Rows into a struct slice. No external packages.",
     "reflect.TypeOf, StructTag.Get(\"db\"), sql.Rows.Scan, variadic args"),
]

base = "/Users/rohanchauhan/go_interview_prep"

for idx, (title, desc, hints) in enumerate(questions, start=1):
    folder_name = f"q{idx:02d}_{title.replace(' ', '_').replace('/', '_')}"
    folder_path = os.path.join(base, folder_name)
    os.makedirs(folder_path, exist_ok=True)

    # Write readme.md
    readme = f"""# Q{idx:02d}: {title}

## Problem Statement
{desc}

## Key Concepts
```
{hints}
```

## Requirements
- Solve the problem in `main.go`
- Include example output in comments
- Add unit tests where applicable

## How to Run
```bash
go run main.go
```
"""
    with open(os.path.join(folder_path, "readme.md"), "w") as f:
        f.write(readme)

    # Write main.go
    main_go = f"""package main

import "fmt"

// Q{idx:02d}: {title}
// Read the full problem statement in readme.md before starting.

func main() {{
\tfmt.Println("Q{idx:02d}: {title} — implement your solution here")
}}
"""
    with open(os.path.join(folder_path, "main.go"), "w") as f:
        f.write(main_go)

    print(f"  ✅  {folder_name}")

print(f"\n🎉  All {len(questions)} question folders created successfully!")
