# Research: APISIX Plugin Development Best Practices

**Feature**: Signature Body Transformer Plugin
**Date**: 2025-11-13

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
    - A single Lua file named after the plugin (e.g., `signature-body-transformer.lua`).
    - A plugin schema definition for configuration validation.
    - Implementation of the `rewrite` phase function, as required by the specification.
    - A `_M.version` and `_M.priority` field.

## 4. Key APISIX APIs for this Plugin

- **`core.request.get_body()`**: To read the original request body.
- **`ngx.req.set_body_data()`**: To set the new, rewritten request body (official approach for direct request body manipulation).
- **`core.json.decode()` / `core.json.encode()`**: For handling JSON parsing and serialization.
- **`ngx.md5()`**: The standard OpenResty API for calculating the MD5 hash, as required by the signature algorithm.

- **`ngx.var.request_method`**: To check the HTTP request method (for verifying allowed methods).
- **`ngx.req.get_headers()`**: To access request headers, including Content-Type (for verifying JSON content type).
- **`core.log.error()`**: For logging critical errors, such as invalid configuration or non-JSON bodies.

## 5. Plugin Priority and Execution Order

- **Decision**: Set plugin priority to execute after authentication plugins but before upstream routing.
- **Rationale**: The specification requires that the plugin runs only after successful authentication, which means it must have a lower priority number than authentication plugins like `jwt-auth` or `key-auth`. In APISIX, lower priority numbers execute first.
- **Implementation**: The plugin will be configured with a priority value that places it after authentication (typically between auth plugins ~2000-4000 and proxy before 5000).

## 6. Configuration Schema Approach

- **Decision**: Use APISIX schema definition format for plugin configuration validation.
- **Rationale**: This integrates with the APISIX configuration system and provides automatic validation of plugin parameters before the plugin is applied to routes/services.
- **Implementation**: Define the schema in the plugin file using the `schema` field that follows JSON Schema conventions as required by APISIX.

## 7. Error Handling Strategy

- **Decision**: Follow APISIX error handling patterns with appropriate HTTP status codes.
- **Rationale**: Consistency with the broader APISIX ecosystem is important for maintainability and predictability.
- **Implementation**: Return HTTP 400 for client-side errors (like invalid JSON) and HTTP 500 for server-side errors (like invalid plugin configuration). When errors occur, return status and message as `return status, { message = err }`.

## 8. Security Considerations

- **Decision**: Validate all input parameters and sanitize data before processing.
- **Rationale**: Since the plugin modifies request bodies and calculates signatures, it's critical to ensure that all input is properly validated to prevent injection attacks or other security vulnerabilities.
- **Implementation**: Always validate JSON format, filter out potentially dangerous characters/parameters, and ensure secret keys are properly handled.

## 9. Content-Length Header Management

- **Decision**: Update Content-Length header to match the size of the modified request body, preserving chunked encoding when present.
- **Rationale**: After the plugin modifies the request body, the Content-Length header must accurately reflect the new body size to comply with HTTP protocol standards and ensure compatibility with upstream services.
- **Implementation**: Use `ngx.req.set_header()` to update Content-Length after body modification, but skip this if the request uses chunked transfer encoding.

## 10. Performance Considerations

- **Decision**: Optimize for low-latency request processing with minimal memory allocation.
- **Rationale**: The success criteria specify <5ms additional latency at 99th percentile, requiring careful attention to performance.
- **Implementation**: Use efficient string operations and avoid unnecessary memory copies during the signature calculation process. Consider using string buffer approaches for large bodies.

All "NEEDS CLARIFICATION" items from the initial context have been resolved by referencing the user's request and APISIX best practices.