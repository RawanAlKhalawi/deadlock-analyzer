# Deadlock Analyzer

Deadlock Analyzer is a Java command-line tool that loads pre-extracted transaction traces, analyzes SQL access and lock-order conflicts with a Z3-backed solver, and generates deadlock reports. It is the analyzer component of the artifact accompanying the paper on predicting database deadlocks in ORM/JPA-based applications.

## Requirements

- Java 17
- Maven 3.9 or later
- Docker, if using the container image

The project uses Maven and packages dependencies into an executable shaded JAR.

## Build and run

Build the executable JAR:

```bash
mvn clean package
```

Run the analyzer against a directory containing JSON trace files:

```bash
java -jar target/deadlock-analyzer-1.0-SNAPSHOT.jar \
  --traces src/test/resources/sample-traces \
  --output reports/example
```

The required options are `--traces` and `--output`. Optional options are:

- `--timeout <seconds>` — Z3 solver timeout; defaults to `30`
- `--format json|html|both` — report format; defaults to `both`
- `--verbose` — enable debug logging
- `--isolation SERIALIZABLE|REPEATABLE_READ|READ_COMMITTED` — isolation level of the deployment; defaults to `SERIALIZABLE` (also read from the `PREDLOCK_ISOLATION` environment variable). Under `REPEATABLE_READ` and `READ_COMMITTED`, plain reads take no locks (InnoDB), so only cycles of writes in opposite orders are reported.
- `--no-insert-filter` — keep cycles whose conflicts are only between two `INSERT`s of new rows on a table that no read of the cycle accesses (dropped by default)

The Docker image is published as:

```text
docker.io/rawanalkhalawi/deadlock-analyzer:latest
```

For example:

```bash
docker run --rm \
  -v "$PWD/src/test/resources/sample-traces:/input:ro" \
  -v "$PWD/reports/example:/output" \
  docker.io/rawanalkhalawi/deadlock-analyzer:latest \
  --traces /input --output /output
```

## Usage example

Each input JSON file must contain a top-level `transactions` array. A transaction contains an `id` and `statements`; statements include fields such as `type`, `rawSql`, `tableNames`, `queryConditions`, and `executionOrder`. The repository includes an example at `src/test/resources/sample-traces/finishOrder-trace.json`.

Running the example above produces output of this form:

```text
Loading traces from: src/test/resources/sample-traces
Loaded 2 transaction(s)
Running deadlock analysis...
Generating reports...
Analysis complete. Found 1 deadlock(s).
Reports saved to: reports/example
  - deadlock-report.json
  - deadlock-report.html
```

The JSON report contains `totalDeadlocksFound` and a `deadlocks` array with the involved transactions, conflict description, cycle, and suggested fix. The HTML report provides the same analysis in a browser-readable format.

## Analysis details

Phase 1 enumerates every elementary transaction cycle of up to
`PREDLOCK_MAX_CYCLE_TX` transactions. The environment variable defaults to `2`.
Phase 2 enumerates every statement-level cycle following each transaction cycle,
so results are complete within that bound and identical across runs.

Transactions with duplicate IDs, such as overloaded methods, are renamed to
`<id>_overload<n>`. The `deadlock-candidates.json` file lists Phase 1 cycles and
Phase 2 cycles with their Phase 3 verdict: `CONFIRMED`,
`REJECTED_NO_HOLD_AND_WAIT`, `REJECTED_Z3_UNSAT`, or
`REJECTED_NO_LOCK_CONFLICT`.

## Paper

This repository accompanies the paper **"PredLock: Static Code Analysis for Detecting Database Deadlocks in CI/CD Pipelines"** (under review).

## AI Assistance

Parts of the code in this repository were developed with the assistance of AI tools (Claude and ChatGPT). All generated code was reviewed, tested, and validated by the authors.
