# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is the **Robot Framework** source repository — a generic open-source automation framework for acceptance testing, ATDD, and RPA. The project is a Python framework (minimum Python 3.8) currently at version 7.5.dev1.

The `test-cases/` directory contains sample test suites (`test-baidu/`, `test-weibo/`) built with this framework for demonstration/development use.

## Common Commands

### Setup
```bash
pip install -r requirements-dev.txt
```

### Format & Lint
```bash
invoke format                  # runs ruff → black → isort on src/, atest/, utest/
invoke format -t src           # format src/ only
```

### Run Tests
```bash
# Unit tests (Python unittest)
python utest/run.py                         # all unit tests
python utest/path/to/test_file.py           # single unit test file

# Acceptance tests (Robot Framework testing itself)
python atest/run.py                                      # all acceptance tests
python atest/run.py atest/robot/path/to/tests.robot     # single acceptance test
python atest/run.py --exclude no-ci                      # exclude tagged tests

# Sample test cases in this repo (use full python3 path on macOS with Xcode Python)
PYTHON=/Applications/Xcode.app/Contents/Developer/Library/Frameworks/Python3.framework/Versions/3.9/bin/python3
cd test-cases/test-weibo && $PYTHON -m robot --outputdir results $(find . -name "*.robot")
cd test-cases/test-baidu && $PYTHON -m robot --outputdir results $(find . -name "*.robot")
cd test-cases/test-shang-xue-ban && $PYTHON -m robot --outputdir results test-banxue-admin-login.robot
open test-cases/test-shang-xue-ban/results/report.html  # view HTML report (macOS)
```

### Other Tasks
```bash
invoke --list                        # list all available invoke tasks
invoke library-docs BuiltIn          # generate standard library docs
invoke set-version 7.5.0             # update version across files
invoke clean                         # clean build artifacts
```

## Architecture

### Core Execution Pipeline (`src/robot/`)

The framework executes in five phases, each handled by a distinct subsystem:

1. **Parsing** (`parsing/`) — Reads `.robot`/`.resource`/`.tsv` files and builds an AST
2. **Building** (`running/builder/`) — Loads libraries and resources, constructs an executable `TestSuite`
3. **Running** (`running/`) — Executes tests; key files: `bodyrunner.py`, `suiterunner.py`, `context.py`
4. **Result** (`result/`) — Collects pass/fail data into result model objects
5. **Reporting** (`output/`, `reporting/`) — Generates `output.xml`, `log.html`, `report.html`

Entry point: `src/robot/run.py` → `robot.run.run_cli`

### Key Design Patterns

- **Visitor pattern** (`model/visitor.py`) — traverse and transform AST nodes; used extensively for both the parsing AST and the result model
- **Builder pattern** (`running/builder/`) — constructs complex executable suite objects from parsed data
- **Dynamic keyword discovery** (`libraries/`) — library classes are inspected at import time; methods become keywords via `running/handlers.py`
- **Unified importer** (`running/importer.py`) — manages all library and resource file imports with caching

### Public API (`api/`)

`robot.api` exposes the stable programmatic interface. `deco.py` has the `@keyword` decorator; `interfaces.py` defines listener and visitor interfaces for external tools.

### Testing Philosophy

The framework tests itself ("dogfooding"):
- `atest/testdata/` — `.robot` files that *are being tested*
- `atest/robot/` — acceptance tests that *run* the testdata and verify results
- `utest/` — Python unittest for lower-level units; test files must be named `test_*.py`

### Standard Libraries (`libraries/`)

12 built-in libraries. `BuiltIn.py` (196 KB) is the core and most complex. When modifying a library, run its corresponding acceptance tests in `atest/robot/standard_libraries/`.

## Code Conventions

- Line length: 88 chars (black), enforced by `invoke format`
- Imports sorted by isort; use `# fmt: skip` to suppress formatting on a specific line
- All public API must have type annotations using string form for Python 3.8 compatibility (`"list[str]"` not `list[str]`)
- CLI entry points: `robot` → `robot.run.run_cli`, `rebot` → `robot.rebot.rebot_cli`, `libdoc` → `robot.libdoc.libdoc_cli`
