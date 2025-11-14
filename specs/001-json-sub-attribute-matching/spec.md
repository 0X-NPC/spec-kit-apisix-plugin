# Feature Specification: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin

**Feature Branch**: `001-json-sub-attribute-matching`
**Created**: November 14, 2025
**Status**: Draft
**Input**: User description: "增强code-tagger-logger插件特性，目前code-tagger-logger插件的实现在plugins/code-tagger-logger.lua，已有特性在插件文件头部；这次期望增加对响应体JSON对象中子对象属性的匹配，比如data.bizCode表示响应体data对象下的bizCode属性，data是响应体主对象的属性;非JSON格式响应体子对象属性不支持匹配，设计一个特性的属性值表达为未知状态即可（原主对象属性匹配在非完整JSON下会降级为正则匹配，子对象属性匹配不做降级匹配）"

## User Scenarios & Testing *(mandatory)*

<!--
  IMPORTANT: User stories should be PRIORITIZED as user journeys ordered by importance.
  Each user story/journey must be INDEPENDENTLY TESTABLE - meaning if you implement just ONE of them,
  you should still have a viable MVP (Minimum Viable Product) that delivers value.

  Assign priorities (P1, P2, P3, etc.) to each story, where P1 is the most critical.
  Think of each story as a standalone slice of functionality that can be:
  - Developed independently
  - Tested independently
  - Deployed independently
  - Demonstrated to users independently
-->

### User Story 1 - JSON Sub-Attribute Monitoring (Priority: P1)

As an API administrator, I want to monitor specific sub-object attributes in JSON response bodies (e.g., data.bizCode) so that I can track business-specific codes or values nested within the response for analytics and debugging purposes.

**Why this priority**: This is the core functionality requested, enabling deeper insight into API responses that have nested data structures.

**Independent Test**: Can be fully tested by configuring the plugin to match a specific sub-attribute in a JSON response and verifying that the plugin correctly captures and logs the value of that nested attribute.

**Acceptance Scenarios**:

1. **Given** an API response with JSON body containing nested objects like {"data":{"bizCode":"SUCCESS","result":"..."}}, **When** the plugin is configured to match data.bizCode, **Then** the plugin logs the value "SUCCESS" for the bizCode attribute
2. **Given** an API response with JSON body {"data":{"bizCode":"ERROR","message":"..."}}, **When** the plugin is configured to match data.bizCode, **Then** the plugin logs the value "ERROR" for the bizCode attribute

---

### User Story 2 - Non-JSON Response Handling (Priority: P2)

As an API administrator, I want the plugin to handle non-JSON responses gracefully when configured to match sub-attributes, so that the system doesn't break when dealing with different content types.

**Why this priority**: Important for system stability and preventing errors when the plugin encounters non-JSON responses.

**Independent Test**: Can be tested by sending non-JSON responses to the plugin configured for sub-attribute matching and verifying that it handles them appropriately without errors.

**Acceptance Scenarios**:

1. **Given** an API response with non-JSON body like plain text or XML, **When** the plugin is configured to match sub-attributes, **Then** the plugin sets the attribute value to a predefined numeric undefined state (default 9) without error

---

### User Story 3 - Mixed Configuration Support (Priority: P3)

As an API administrator, I want to configure both top-level and sub-object attribute matching simultaneously, so that I can capture both high-level and detailed information from API responses.

**Why this priority**: Enables comprehensive monitoring capabilities by allowing multiple types of attribute matching in the same configuration.

**Independent Test**: Can be tested by configuring the plugin to match both top-level and sub-attribute values and verifying that both are captured correctly.

**Acceptance Scenarios**:

1. **Given** an API response with JSON body {"status": "OK", "data": {"bizCode": "SUCCESS"}}, **When** the plugin is configured to match both status and data.bizCode, **Then** the plugin logs both attribute values correctly

---

### Edge Cases

- What happens when the targeted sub-attribute path doesn't exist (e.g., trying to access data.bizCode when the response has data but no bizCode property)? The system should set the code_name parameter value to the not_match_tag parameter value (i.e., marked as mismatch).
- How does the system handle malformed JSON responses when attempting sub-attribute matching? The system should set the value to the none_match parameter value (default 9).
- What occurs when the JSON has deeply nested structures (e.g., data.response.payload.value)?
- How does the system behave when the same attribute name exists at different nesting levels?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The code-tagger-logger plugin MUST support specifying nested JSON attributes using dot notation in the code_name parameter (e.g., data.bizCode) for matching in response bodies
- **FR-002**: The plugin MUST extract the value of the specified nested attribute from valid JSON response bodies
- **FR-003**: When the response body is not valid JSON format, the plugin MUST set the sub-attribute value to the none_match parameter value (default value 9) (no regex fallback)
- **FR-004**: The plugin MUST support both top-level attribute matching (e.g., "status") and nested attribute matching (e.g., "data.bizCode") using the code_name parameter
- **FR-005**: When a nested attribute path doesn't exist in the JSON response, the plugin MUST set the code_name parameter value to the not_match_tag parameter value (i.e., marked as mismatch)
- **FR-006**: The plugin MUST handle malformed JSON gracefully and set sub-attribute values to the none_match parameter value (default value 9)
- **FR-007**: The plugin MUST support nested paths of reasonable depth (at least 3-4 levels deep)
- **FR-008**: The plugin's performance MUST not significantly degrade when processing responses with complex nested JSON structures, specifically adding no more than 5ms to response time
- **FR-009**: The plugin MUST allow administrators to configure the none_match parameter value, with a default of 9
- **FR-010**: The plugin MUST maintain the original design, type (integer), and default values for match_tag and not_match_tag parameters
- **FR-011**: The plugin MUST preserve all other existing parameters from the original implementation with their original design, type, and default values

### Key Entities

- **JSON Response Body**: The data structure returned by API endpoints that may contain nested objects and arrays
- **Nested Attribute Path**: A string identifier using dot notation (e.g., "data.bizCode") that specifies the location of a value within the JSON response body
- **Attribute Value State**: The status of a matched attribute value, which can be either the actual value, a numeric undefined state (default 9 for non-JSON responses or missing paths), or an error state
- **none_match Parameter**: A configurable numeric value that represents the undefined state when attribute matching fails (default value of 9)
- **Plugin Configuration**: Settings that define which attributes (top-level or nested) the plugin should monitor and log using code_name (with extended functionality), match_tag (maintaining original type as integer and behavior), not_match_tag (maintaining original type as integer and behavior), none_match parameters, and all other existing parameters from the original implementation (maintaining original design, type and behavior)

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: API administrators can successfully configure the code-tagger-logger plugin to match nested JSON attributes using dot notation in the code_name parameter (e.g., data.bizCode) with 100% accuracy for valid JSON responses
- **SC-002**: The plugin sets attribute values to the none_match parameter value (default 9) for at least 95% of non-JSON or malformed JSON responses without throwing errors
- **SC-003**: The plugin maintains response processing performance, adding no more than 5ms to response time when handling complex nested JSON structures
- **SC-004**: At least 90% of configured nested attribute paths in code_name successfully extract the correct values from JSON responses in testing scenarios
- **SC-005**: The plugin correctly handles missing nested attributes by setting the code_name parameter value to the not_match_tag parameter value (i.e., marked as mismatch) in at least 95% of such cases
- **SC-006**: API administrators can successfully configure the none_match parameter value with a default of 9
- **SC-007**: The plugin maintains the original type (integer) and default values and behavior for match_tag and not_match_tag parameters during the enhancement
- **SC-008**: The plugin preserves all other existing parameters from the original implementation with their original design, type, and default values

## Clarifications

### Session 2025-11-14

- Q: What performance impact threshold is acceptable? → A: Specific latency target: Add no more than 5ms to response time
- Q: For the JSON sub-attribute matching functionality, are there any special security considerations or data protection requirements for the values that might be extracted and logged? → A: Standard API security practices apply, with no special security considerations for sub-attribute matching
- Q: What are the expected data volume and scalability requirements for this JSON sub-attribute matching feature? → A: Same as existing plugin (leverages existing infrastructure scalability)
- Q: How should the plugin handle extremely deeply nested JSON structures (e.g., greater than 10 levels deep) or when a specified attribute path exceeds reasonable limits? → A: Support arbitrary depth but with performance warnings
- Q: What observability requirements should be implemented for this new sub-attribute matching functionality? → A: Standard logging as part of existing plugin behavior
- Q: Should the existing match_tag and not_match_tag parameters be modified as part of this enhancement? → A: No, these parameters will maintain their original design, type (integer), and default values and behavior
- Q: Should other existing parameters from the original plugin be preserved? → A: Yes, all other existing parameters from the original implementation should be preserved with their original design, type, and default values
- Q: When the result is JSON but the corresponding sub-object attribute is not found, what should the tag value be? → A: The code_name parameter value should be tagged as not_match_tag parameter value (i.e., marked as mismatch)
