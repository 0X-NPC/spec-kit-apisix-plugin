# Quickstart: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin

## Overview
This enhancement to the code-tagger-logger plugin enables matching of nested JSON attributes using dot notation (e.g., `data.bizCode`) in API response bodies, in addition to existing top-level attribute matching.

## Configuration

### Basic Usage
To configure the plugin with nested attribute matching:

```json
{
  "code_name": "data.bizCode",
  "match_tag": "SUCCESS",
  "not_match_tag": "FAILED",
  "none_match": 9
}
```

### Configuration Parameters
- `code_name` (required): Attribute name/path to match, supporting dot notation for nested access
  - Top-level: `"status"` matches the `status` field at the root of the JSON
  - Nested: `"data.bizCode"` matches the `bizCode` field inside the `data` object
- `match_tag` (required): Integer value to match for positive identification (maintains original type, default and behavior)
- `not_match_tag` (required): Integer value to match for negative identification (maintains original type, default and behavior)
- `none_match` (optional): Numeric value to return when path doesn't exist or response is not JSON (default: 9)
- Other existing parameters: All other parameters from the original plugin implementation are preserved with their original types, defaults and behaviors

## Implementation Steps

### 1. Update Plugin Logic
Modify the existing `code-tagger-logger.lua` plugin to:

1. Parse the JSON response body
2. Process the `code_name` parameter:
   - If it contains dots, treat as nested path using dot notation
   - If it doesn't contain dots, treat as top-level path (existing behavior)
3. Extract values using appropriate method
4. Return `none_match` value for missing paths or non-JSON responses

### 2. JSON Path Resolution Function
Modify the existing attribute extraction function to handle nested paths:

```lua
-- Example implementation approach
local function get_nested_value(json_obj, path)
  local keys = split(path, "%.")  -- Split path by dots
  local current = json_obj

  for _, key in ipairs(keys) do
    if current and type(current) == "table" then
      current = current[key]
    else
      return configuration.none_match  -- Path doesn't exist, return none_match value
    end
  end

  return current or configuration.none_match
end
```

### 3. Update Processing Logic
- Check if response is valid JSON before processing
- Use the `code_name` parameter to determine the value to extract (single-level or nested)
- Compare the extracted value with `match_tag` and `not_match_tag` using the same logic as the original implementation
- If the code_name path doesn't exist in the JSON, set the code_name parameter value to the `not_match_tag` parameter value (i.e., marked as mismatch)
- If the response isn't valid JSON, return the `none_match` value
- Maintain all existing functionality, default values, and behavior for match_tag and not_match_tag parameters

## Testing

### Unit Tests
- Test JSON path resolution with various nesting levels
- Test with non-JSON responses
- Test with malformed JSON
- Test with missing paths in valid JSON
- Test performance to ensure <5ms latency addition

### Integration Tests
- Test with real API responses containing nested structures
- Verify backward compatibility with existing configurations
- Test with the maximum expected nesting depth

## Performance Considerations
- The implementation should add no more than 5ms to response time
- For deeply nested structures, consider performance implications
- Monitor performance when processing complex JSON responses

## Migration
- Existing configurations will continue to work unchanged
- Users can gradually add nested attribute paths to their configurations
- No breaking changes to existing functionality