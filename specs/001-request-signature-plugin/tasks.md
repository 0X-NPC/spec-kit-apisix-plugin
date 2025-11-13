---
description: "Task list for implementing the Request Body Signature Plugin"
---

# Tasks: Request Body Signature Plugin

**Input**: Design documents from `/specs/001-request-signature-plugin/`
**Prerequisites**: spec.md, plan.md, data-model.md, research.md

**Tests**: Integration tests using `test-nginx` are included as they are standard practice for APISIX plugin development and ensure stability, a core constitutional principle.

**Organization**: Tasks are grouped by phase. Since there is only one user story, the implementation is focused on delivering that core functionality as the MVP.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1)
- Include exact file paths in descriptions

## Path Conventions

- **Plugin source**: `plugins/`
- **Tests**: `t/plugins/`

---

## Phase 1: Setup (Plugin Boilerplate)

**Purpose**: Create the basic file structure for the new plugin.

- [ ] T001 [P] Create the plugin source file `plugins/request-signature.lua`.
- [ ] T002 [P] Create the integration test file `t/plugins/test-request-signature.t`.

---

## Phase 2: Foundational (Schema and Configuration)

**Purpose**: Implement the plugin's configuration schema and validation logic.

- [ ] T003 Define the plugin schema in `plugins/request-signature.lua` according to `data-model.md`.
- [ ] T004 Implement the `_M.check_schema()` function to validate the plugin configuration in `plugins/request-signature.lua`.
- [ ] T005 Add basic plugin metadata (`_M.version`, `_M.priority`, `_M.name`) in `plugins/request-signature.lua`.

---

## Phase 3: User Story 1 - Secure Upstream Service (Priority: P1) 🎯 MVP

**Goal**: Implement the core logic to rewrite the request body and add a signature.

**Independent Test**: A `test-nginx` case can be run to send a request and verify the upstream receives the rewritten and signed body.

### Implementation for User Story 1

- [ ] T006 [US1] Implement the `rewrite` function skeleton in `plugins/request-signature.lua`.
- [ ] T007 [US1] Add logic to read the original request body using `core.request.get_body()` in `plugins/request-signature.lua`.
- [ ] T008 [US1] Implement error handling for non-JSON request bodies, returning an HTTP 400 error as per the spec in `plugins/request-signature.lua`.
- [ ] T009 [US1] Implement the signature calculation logic as a local function within `plugins/request-signature.lua`, including parameter filtering, sorting, concatenation, and MD5 hashing.
- [ ] T010 [US1] Implement the logic to construct the new JSON request body, wrapping the original body and adding static parameters and the calculated signature in `plugins/request-signature.lua`.
- [ ] T011 [US1] Add logic to set the new request body using `core.request.set_body()` in `plugins/request-signature.lua`.
- [ ] T012 [US1] Implement error handling for invalid plugin configuration (e.g., missing secret key), returning an HTTP 500 error in `plugins/request-signature.lua`.

### Tests for User Story 1

> **NOTE: These tests should be written to verify the implementation of the core logic.**

- [ ] T013 [P] [US1] Write a `test-nginx` test case in `t/plugins/test-request-signature.t` to verify a successful request is rewritten and signed correctly.
- [ ] T014 [P] [US1] Write a `test-nginx` test case in `t/plugins/test-request-signature.t` to verify a request with a non-JSON body is rejected with a 400 error.
- [ ] T015 [P] [US1] Write a `test-nginx` test case in `t/plugins/test-request-signature.t` to verify that a route with invalid plugin configuration returns a 500 error.
- [ ] T016 [P] [US1] Write a `test-nginx` test case in `t/plugins/test-request-signature.t` to verify the signature disable option works as expected.

---

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Final cleanup and documentation.

- [ ] T017 [P] Add code comments to complex sections of the signature algorithm in `plugins/request-signature.lua`.
- [ ] T018 [P] Create or update the plugin's documentation in the `docs/` directory.

---

## Dependencies & Execution Order

- **Phase 1 (Setup)** must be completed before all other phases.
- **Phase 2 (Foundational)** depends on Phase 1.
- **Phase 3 (User Story 1)** depends on Phase 2. The implementation tasks (T006-T012) should be completed before the testing tasks (T013-T016).
- **Phase 4 (Polish)** can be done after Phase 3 is complete.

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1.  Complete Phase 1: Setup.
2.  Complete Phase 2: Foundational.
3.  Complete Phase 3: User Story 1 (Implementation and Tests).
4.  **STOP and VALIDATE**: Run the `test-nginx` suite to ensure all acceptance criteria and edge cases are met.
5.  Complete Phase 4: Polish.
