# Implementation Plan: JSON Sub-Attribute Matching for Code-Tagger-Logger Plugin

**Branch**: `001-json-sub-attribute-matching` | **Date**: November 14, 2025 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-json-sub-attribute-matching/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

Enhance the existing code-tagger-logger plugin to support matching nested JSON attributes using dot notation (e.g., data.bizCode) in API response bodies. The implementation will modify the existing code_name parameter to support multi-level nested paths using dot notation (e.g., "data.bizCode", "response.payload.code"), maintaining backward compatibility for single-level attribute names. The existing match_tag and not_match_tag parameters will maintain their original design, type (integer), and default values. The value extracted from the multi-level attribute path will continue to be compared with these two parameters as before. All other existing parameters from the original plugin implementation will be preserved unchanged. When attributes don't exist or responses aren't valid JSON, the plugin will return a configurable numeric undefined state value using a new none_match parameter with default value of 9. Performance impact is limited to adding no more than 5ms to response time. The solution maintains backward compatibility with existing configurations while enabling more sophisticated response monitoring capabilities.


## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: Lua (LuaJIT 2.1+) - based on existing APISIX plugin architecture
**Primary Dependencies**: APISIX (v3.12+), OpenResty, core APISIX libraries (core.request, core.json, core.log, ngx.md5)
**Storage**: N/A - no persistent storage needed for this plugin
**Testing**: APISIX plugin test framework (likely using busted or similar Lua test framework)
**Target Platform**: Linux server (APISIX gateway environment)
**Project Type**: Single project - APISIX plugin that extends existing functionality
**Performance Goals**: Adding no more than 5ms to response time when processing complex nested JSON structures (per clarification session)
**Constraints**: Must maintain compatibility with existing code-tagger-logger plugin architecture; Modify code_name parameter to support nested paths with dot notation; Add new none_match parameter with default 9; Support arbitrary depth with performance warnings; Standard API security practices apply; Same scalability as existing plugin
**Scale/Scope**: Same as existing code-tagger-logger plugin - leverages existing infrastructure scalability

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Gate 1: Test-First Requirement
- PASS: Plugin functionality will be covered by unit and integration tests per APISIX standards
- VERIFIED: Research completed, testing strategy defined in research.md

### Gate 2: Performance Requirements
- PASS: Specification defines performance target (max 5ms additional latency)
- VERIFIED: Implementation approach in research.md includes performance considerations

### Gate 3: Compatibility Requirements
- PASS: Enhancement maintains backward compatibility with existing plugin
- VERIFIED: Design in data-model.md and contracts maintains existing interfaces

### Gate 4: Security Considerations
- PASS: No special security requirements beyond standard API practices
- VERIFIED: No additional security risks introduced

### Gate 5: Architecture Consistency
- PASS: Enhancement follows existing plugin architecture patterns
- VERIFIED: Project structure aligns with existing APISIX plugin patterns

All gates passed - Phase 1 design complete

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
<!-- For APISIX plugin, the structure is simple with plugin files and tests -->

```text
plugins/
├── code-tagger-logger.lua  # Enhanced plugin with JSON sub-attribute matching

t/
└── plugins/
    └── code-tagger-logger/
        ├── config-test.lua    # Configuration tests
        ├── sub-attribute-test.lua  # New sub-attribute functionality tests
        └── basic-test.lua     # Basic functionality tests
```

**Structure Decision**: The enhancement will be implemented as an extension to the existing code-tagger-logger.lua plugin file. New test files will be added to verify the sub-attribute matching functionality while maintaining existing tests for backward compatibility.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No complexity violations identified. All constitution check gates passed.
