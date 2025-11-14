# Data Model: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin

## Entities

### JSON Response Body
- **Description**: The data structure returned by API endpoints that may contain nested objects and arrays
- **Type**: String (raw response) → Lua table (parsed JSON) 
- **Relationships**: Contains nested objects and arrays from which attributes are extracted

### Nested Attribute Path
- **Description**: A string identifier using dot notation (e.g., "data.bizCode") that specifies the location of a value within the JSON response body
- **Type**: String with format: `identifier(.identifier)*`
- **Validation**: Must follow dot notation rules for JSON path addressing
- **Relationships**: Points to a specific value within a JSON Response Body

### Attribute Value State
- **Description**: The status of a matched attribute value, which can be either the actual value, a numeric undefined state (default 9 for non-JSON responses or missing paths), or an error state
- **Type**: String | Number | nil
- **Relationships**: Result of matching a Nested Attribute Path against a JSON Response Body

### Undefined State Value
- **Description**: A configurable numeric value that represents the undefined state when attribute matching fails (default value of 9)
- **Type**: Number
- **Default**: 9
- **Validation**: Must be a numeric value
- **Relationships**: Used as fallback value in Attribute Value State when matching fails

### Plugin Configuration
- **Description**: Settings that define which attributes (top-level or nested) the plugin should monitor and log, including matching conditions and the undefined state value
- **Fields**:
  - `code_name`: String (attribute name/path to match, supporting dot notation for nested paths)
  - `match_tag`: Integer (value to match for positive identification, maintaining original type, default and behavior)
  - `not_match_tag`: Integer (value to match for negative identification, maintaining original type, default and behavior)
  - `none_match`: Number (configurable undefined state value, default 9)
  - Other existing parameters from the original plugin: Maintaining original design, type, and behavior
- **Validation**:
  - `code_name` must be a valid attribute path string (with or without dots)
  - `match_tag` and `not_match_tag` must be integers (maintaining original type)
  - `none_match` must be a number
  - All other existing parameters maintain their original validation rules
- **Relationships**: Contains Nested Attribute Path and undefined state value

## Relationships

```
Plugin Configuration 1 -> * Nested Attribute Path
Nested Attribute Path 1 -> 1 JSON Response Body (during matching)
JSON Response Body 1 -> * Attribute Value State (one per path matched)
Attribute Value State 1 -> 1 Undefined State Value (fallback reference)
```

## State Transitions

### Attribute Value State
- **Valid JSON with path exists**: Raw value from JSON structure
- **Valid JSON but path doesn't exist**: Set to not_match_tag parameter value (i.e., marked as mismatch)
- **Non-JSON response**: Undefined State Value
- **Malformed JSON**: Undefined State Value