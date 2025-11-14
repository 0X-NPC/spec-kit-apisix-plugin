# Research Summary: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin

## Objective
Research and document the implementation approach for adding JSON sub-attribute matching capability to the code-tagger-logger plugin, allowing matching of nested attributes using dot notation (e.g., data.bizCode).

## Decision: JSON Path Resolution Implementation
- **Rationale**: The plugin needs to support nested attribute paths like "data.bizCode" to extract values from JSON response bodies.
- **Chosen approach**: Use a recursive JSON path resolution function that traverses the parsed JSON object using the dot-separated path segments.
- **Technical implementation**: 
  - Parse the JSON response body into a Lua table
  - Split the attribute path (e.g., "data.bizCode") by dots
  - Navigate through the table structure following the path
  - Return the value at the final path location or the undefined state value

## Decision: Existing Plugin Extension Strategy
- **Rationale**: Rather than creating a new plugin, we'll enhance the existing code-tagger-logger.lua plugin to maintain consistency and backward compatibility.
- **Chosen approach**: Extend the existing plugin configuration schema to support both top-level and nested attribute paths.
- **Benefits**: 
  - Maintains existing functionality
  - Users can upgrade without changing configurations for existing features
  - Reduces code duplication

## Decision: JSON Path Parsing Algorithm
- **Rationale**: Need a robust algorithm to navigate nested JSON structures when given a path like "data.response.payload.value".
- **Chosen approach**: Implement a safe JSON navigation function that:
  - Splits the path by the dot separator
  - Iteratively accesses nested properties
  - Handles missing keys gracefully by returning the undefined state value
  - Prevents errors when intermediate properties don't exist or aren't tables
- **Alternative considered**: Using an external JSONPath library, but decided against it for simplicity and to avoid additional dependencies

## Decision: Performance Optimization for Deep Nesting
- **Rationale**: The specification requires support for arbitrary depth with performance warnings.
- **Chosen approach**: 
  - Implement simple recursive navigation without artificial depth limits
  - Add optional performance logging when processing deeply nested structures
  - Monitor for potential stack overflow in extremely deep structures (although unlikely in practice)
- **Performance consideration**: Since the operation is just table lookups in Lua, it should be very fast unless structures are exceptionally deep

## Decision: Configuration Schema Extension
- **Rationale**: The plugin configuration needs to support both simple attribute names and nested paths using existing parameters.
- **Chosen approach**:
  - Modify the existing code_name parameter to support nested paths using dot notation
  - Maintain backward compatibility - when no dots exist, behavior is unchanged
  - Add a new parameter none_match to specify the undefined state value (default 9)
  - Keep existing match_tag and not_match_tag parameters completely unchanged (including their design, type as integer, and default values)
  - Preserve all other existing parameters from the original plugin implementation unchanged
  - The value extracted from multi-level attribute path will continue to be compared with match_tag and not_match_tag as before
- **Example**:
  - "status" -> matches top-level "status" field (backward compatible)
  - "data.bizCode" -> matches "bizCode" field inside the "data" object, which then gets compared to match_tag and not_match_tag

## Decision: Error Handling Strategy
- **Rationale**: Need to handle various failure scenarios gracefully while maintaining performance.
- **Chosen approach**:
  - For non-JSON responses: Return the configurable undefined state value (default 9)
  - For malformed JSON: Return the configurable undefined state value
  - For missing paths in valid JSON: Set the code_name parameter value to the not_match_tag parameter value (i.e., marked as mismatch)
  - No errors thrown that would break request processing
  - Add optional debug logging for troubleshooting

## Decision: Performance Measurement Approach
- **Rationale**: Need to ensure the implementation meets the 5ms performance requirement.
- **Chosen approach**:
  - Use APISIX's built-in timing capabilities if available
  - Implement optional performance logging that can be enabled for monitoring
  - Design efficient JSON traversal to minimize processing time
  - Consider caching parsed JSON if the same response is processed multiple times (though unlikely)

## Decision: Testing Strategy
- **Rationale**: Need comprehensive testing to ensure functionality and performance.
- **Chosen approach**:
  - Unit tests for the JSON path resolution function
  - Integration tests with various JSON structures (flat, nested, deeply nested)
  - Performance tests to validate the 5ms requirement
  - Edge case tests (malformed JSON, missing paths, non-JSON responses)
- **Testing framework**: Use existing APISIX plugin testing patterns with busted or similar Lua testing framework