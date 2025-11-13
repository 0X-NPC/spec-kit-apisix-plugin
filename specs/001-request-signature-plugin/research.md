# Research: APISIX Plugin Development Best Practices

**Feature**: Request Body Signature Plugin
**Date**: 2025-11-12

## 1. Core Technology Stack

- **Decision**: Lua (LuaJIT)
- **Rationale**: This is the standard and required language for developing APISIX plugins. The user explicitly requested to follow the official APISIX implementation style. APISIX is built on OpenResty, which uses LuaJIT for high performance.
- **Alternatives Considered**: None. Lua is the only viable option for native APISIX plugins.

## 2. Development and Testing Framework

- **Decision**: `test-nginx`
- **Rationale**: `test-nginx` is the official and standard framework for testing APISIX and its plugins. It allows for writing declarative test cases in Perl that spin up Nginx/APISIX instances, send real HTTP requests, and assert responses and logs. This provides the highest fidelity for integration testing.
- **Alternatives Considered**:
    - **Busted**: A popular Lua unit testing framework. While useful for testing individual Lua modules in isolation, it cannot test the full request lifecycle within APISIX. It can be used as a supplement for complex business logic, but `test-nginx` is non-negotiable for integration tests.

## 3. Plugin Structure and Lifecycle

- **Decision**: Follow the official APISIX plugin structure.
- **Rationale**: Adhering to the official structure ensures compatibility, maintainability, and consistency with the broader APISIX ecosystem. This includes:
    - A single Lua file named after the plugin (e.g., `request-signature.lua`).
    - A plugin schema definition for configuration validation.
    - Implementation of the `rewrite` phase function, as required by the specification.
    - A `_M.version` and `_M.priority` field.

## 4. Key APISIX APIs for this Plugin

- **`core.request.get_body()`**: To read the original request body.
- **`core.request.set_body()`**: To set the new, rewritten request body.
- **`core.json.decode()` / `core.json.encode()`**: For handling JSON parsing and serialization.
- **`ngx.md5()`**: The standard OpenResty API for calculating the MD5 hash, as required by the signature algorithm.
- **`core.log.error()`**: For logging critical errors, such as invalid configuration or non-JSON bodies.

All "NEEDS CLARIFICATION" items from the initial context have been resolved by referencing the user's request and APISIX best practices.
