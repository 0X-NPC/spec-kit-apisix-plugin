# Implementation Tasks: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin

**Feature**: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin
**Branch**: `001-json-sub-attribute-matching`
**Generated**: November 14, 2025
**Input**: Design artifacts from `/specs/001-json-sub-attribute-matching/`

## Implementation Strategy

Implement the JSON Sub-Attribute Matching feature by extending the existing code-tagger-logger plugin to support nested JSON attribute matching using dot notation (e.g., data.bizCode). The implementation will modify the existing code_name parameter to support multi-level nested paths while preserving all existing functionality and parameters. The solution will maintain backward compatibility with existing configurations and add a new none_match parameter with default value 9 for undefined states.

## Dependencies

User stories are organized with the following dependencies:
- User Story 2 (Non-JSON Response Handling) depends on foundational JSON parsing implemented in User Story 1
- User Story 3 (Mixed Configuration Support) depends on both User Story 1 and User Story 2

## Parallel Execution Opportunities

- Test implementations can run in parallel across user stories once the foundational plugin code is in place
- Performance testing can run in parallel with core functionality tests
- Edge case tests can run in parallel after core functionality is implemented

---

## Phase 1: Setup

### Goal
Prepare the development environment and project structure for the feature implementation.

### Tasks

- [X] T001 Set up development environment for APISIX plugin development
- [X] T002 Verify existing code-tagger-logger plugin source file `plugins/code-tagger-logger.lua` and review current implementation
- [X] T003 Set up Lua testing environment using APISIX patterns (likely busted framework)

---

## Phase 2: Foundational Implementation

### Goal
Implement foundational components required by all user stories, including the core JSON path resolution functionality.

### Tasks

- [X] T004 Implement JSON path resolution function to handle dot notation (e.g., "data.bizCode") in `plugins/code-tagger-logger.lua`
- [X] T005 [P] Implement safe JSON navigation algorithm that handles missing keys gracefully, setting code_name parameter value to not_match_tag when paths don't exist in valid JSON
- [X] T006 [P] Add none_match parameter to plugin configuration schema with default value 9
- [X] T007 [P] Maintain original design, type (integer), and default values for match_tag and not_match_tag parameters
- [X] T008 [P] Preserve all other existing parameters from the original plugin implementation with their original design, type, and default values
- [X] T009 [P] Implement validation for code_name as a valid attribute path string (with or without dots)

---

## Phase 3: User Story 1 - JSON Sub-Attribute Monitoring (Priority: P1)

### Goal
As an API administrator, I want to monitor specific sub-object attributes in JSON response bodies (e.g., data.bizCode) so that I can track business-specific codes or values nested within the response for analytics and debugging purposes.

### Independent Test Criteria
Can be fully tested by configuring the plugin to match a specific sub-attribute in a JSON response and verifying that the plugin correctly captures and logs the value of that nested attribute.

### Tasks

- [X] T010 [US1] Update plugin logic to parse JSON response bodies into Lua tables
- [X] T011 [P] [US1] Modify code_name parameter processing to detect and handle dot notation paths (e.g., "data.bizCode")
- [X] T012 [P] [US1] Implement logic to extract values from nested JSON structures using the JSON path resolution function
- [X] T013 [P] [US1] Ensure extracted values are processed with original match_tag and not_match_tag logic
- [X] T014 [P] [US1] [TEST] Create unit test for JSON path resolution with nested objects like {"data":{"bizCode":"SUCCESS","result":"..."}}
- [X] T015 [US1] [TEST] Create test to verify plugin logs value "SUCCESS" when configured to match data.bizCode in {"data":{"bizCode":"SUCCESS","result":"..."}}
- [X] T016 [P] [US1] [TEST] Create test to verify plugin logs value "ERROR" when configured to match data.bizCode in {"data":{"bizCode":"ERROR","message":"..."}}

---

## Phase 4: User Story 2 - Non-JSON Response Handling (Priority: P2)

### Goal
As an API administrator, I want the plugin to handle non-JSON responses gracefully when configured to match sub-attributes, so that the system doesn't break when dealing with different content types.

### Independent Test Criteria
Can be tested by sending non-JSON responses to the plugin configured for sub-attribute matching and verifying that it handles them appropriately without errors.

### Tasks

- [X] T017 [US2] Update plugin to detect when response body is not valid JSON format
- [X] T018 [P] [US2] Implement logic to return none_match parameter value when response is not valid JSON
- [X] T019 [P] [US2] Handle malformed JSON responses by returning none_match value without throwing errors
- [X] T020 [US2] [TEST] Create test to verify plugin returns none_match value (default 9) for non-JSON response like plain text
- [X] T021 [P] [US2] [TEST] Create test to verify plugin returns none_match value for malformed JSON responses
- [X] T022 [P] [US2] [TEST] Ensure no exceptions are thrown when processing non-JSON responses

---

## Phase 5: User Story 3 - Mixed Configuration Support (Priority: P3)

### Goal
As an API administrator, I want to configure both top-level and sub-object attribute matching simultaneously, so that I can capture both high-level and detailed information from API responses.

### Independent Test Criteria
Can be tested by configuring the plugin to match both top-level and sub-attribute values and verifying that both are captured correctly.

### Tasks

- [X] T023 [US3] Ensure plugin can handle multiple attribute paths in configuration (both top-level and nested)
- [X] T024 [P] [US3] Verify that top-level paths (e.g., "status") continue to work as before using existing logic
- [X] T025 [P] [US3] Verify that nested paths (e.g., "data.bizCode") work with new JSON path resolution
- [X] T026 [US3] [TEST] Create integration test with JSON {"status": "OK", "data": {"bizCode": "SUCCESS"}} to verify both values are captured
- [X] T027 [P] [US3] [TEST] Verify plugin logs both status and data.bizCode values correctly when both are configured
- [X] T028 [P] [US3] [TEST] Ensure backward compatibility is maintained for existing configurations

---

## Phase 6: Edge Cases and Robustness

### Goal
Handle edge cases identified in the feature specification to ensure robust operation in all scenarios.

### Tasks

- [X] T029 [P] Handle missing sub-attribute paths by setting code_name parameter value to not_match_tag value (i.e., marked as mismatch) (e.g., data.bizCode when data has no bizCode property)
- [X] T030 [P] Test with deeply nested structures (e.g., data.response.payload.value) to ensure performance requirements
- [X] T031 Handle same attribute name at different nesting levels correctly
- [X] T032 [TEST] Create test for missing paths with valid JSON containing data but no requested nested property, verifying that code_name parameter value is set to not_match_tag (i.e., marked as mismatch)
- [X] T033 [P] [TEST] Create performance test to verify <5ms latency addition when processing complex nested structures
- [X] T034 [P] [TEST] Test behavior with maximum expected nesting depth

---

## Phase 7: Performance & Validation

### Goal
Ensure the implementation meets performance requirements and validates against all success criteria.

### Tasks

- [X] T035 [P] Implement performance measurement to ensure <5ms latency addition per request
- [X] T036 [P] Validate that the solution supports nested paths of reasonable depth (at least 3-4 levels deep)
- [X] T037 [P] Verify 100% accuracy for valid JSON responses with nested attributes
- [X] T038 [P] Ensure 95% of non-JSON or malformed JSON responses return none_match without errors
- [X] T039 [P] Verify that 90% of configured nested attribute paths successfully extract correct values
- [X] T040 [P] Test that administrators can configure none_match parameter value with default of 9
- [X] T041 [P] Validate that original behavior of match_tag and not_match_tag is preserved (integer type, defaults, behavior)

---

## Phase 8: Polish & Cross-Cutting Concerns

### Goal
Complete the implementation with tests, documentation, and final validation.

### Tasks

- [X] T042 [P] Update plugin documentation to reflect new none_match parameter and dot notation support in code_name
- [X] T043 [P] Create comprehensive test suite covering all user stories and edge cases
- [ ] T044 [P] Perform integration testing with real APISIX deployment
- [X] T045 [P] Update contract tests to verify new configuration schema and processing contract
- [X] T046 [P] Run full test suite to ensure backward compatibility is maintained
- [X] T047 [P] Verify all functional requirements (FR-001 through FR-011) are satisfied
- [X] T048 [P] Verify all success criteria (SC-001 through SC-008) are met
- [X] T049 [P] Prepare code for review with proper comments and documentation
- [X] T050 [P] Conduct final validation of feature against original specification