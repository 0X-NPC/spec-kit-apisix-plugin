# Feature Specification: Signature Body Transformer Plugin

**Feature Branch**: `001-request-signature-plugin`  
**Created**: 2025-11-12  
**Status**: Draft  
**Input**: User description: "开发一个请求体重写插件，插件需要在APISIX认证插件之后执行（注意优先级），在认证通过之后，再根据请求参数进行自定义签名计算，生成签名值并设置到请求体（RequestBody中），具体业务规则是：
0.检查请求METHOD，如果不是POST、PUT、PATCH、DELETE则[405]编码拒绝请求；检查请求Content-Type，如果不是JSON格式，[400]编码拒绝该请求；
1.原始请求体Body内容作为重写后请求体（RequestBody）JSON对象的指定属性（支持自定义配置属性名，比如：body属性）；如果配置成content则原始请求体数据作为content属性值转发到上游接口进行调用；
2.支持配置appId、apiKey等重写到请求Body JSON对象属性的键值对，并且可以配置是否写入对象中；
3.支持配置签名是否生成、支持配置签名密钥、支持配置签名属性名称，如果生成签名则签名值也写入到Body指定属性中；
签名算法：
筛选并排序获取所有请求的业务参数【原始请求体中对象的属性，body中的参数】，不包括字节类型参数，如文件、字节流，不包含值为空的参数，并按照第一个字符的键值 ASCII 码递增排序（字母升序排序），
如果遇到相同字符则按照第二个字符的键值ASCII码递增排序，以此类推。拼接将排序后的参数与其对应值，组合成“参数参数值 ”的格式连接起来，最后将 secret 拼接到末尾，此时生成的字符串为待签名字符串;
例如：如假设业务参数为name, idCard, mobile，并都有相应的值，则待签名字符串为："name张三mobile13290879000idCard330129199511153412secret"
调用签名函数使用各自语言对应MD5进行签名。把生成的签名赋值给签名属性，并加入到新的请求体属性中。

## Clarifications

### Session 2025-11-12
- Q: How should the plugin handle non-JSON request bodies? → A: Reject the request: The plugin should stop processing and return an HTTP 400 Bad Request error if the body is not valid JSON.
- Q: How should the plugin behave if its configuration is invalid? → A: Block the request: If the configuration is invalid, return an HTTP 500 Internal Server Error and log a critical error message.
- Q: How should the plugin handle missing parameters required for signature calculation? → A: Reject the request: If any required parameter for signature calculation is missing, the plugin should stop processing and return an HTTP 400 Bad Request error.

### Session 2025-11-13
- Q: How should the plugin handle requests with non-allowed methods or non-JSON content types? → A: The plugin should check the request METHOD and Content-Type header, rejecting with HTTP 405 for non-allowed methods (only POST, PUT, PATCH, DELETE are allowed) and HTTP 400 for non-JSON content types.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Secure Upstream Service (Priority: P1)

As an API developer, I want to secure an upstream service by adding a custom signature to the request body after APISIX has authenticated the client, so that the upstream service can verify the request's integrity and origin.

**Why this priority**: This is the core functionality of the plugin and the primary reason for its existence.

**Independent Test**: Can be tested by sending a request through APISIX with the plugin enabled and verifying that the upstream service receives a request with a valid signature in the body.

**Acceptance Scenarios**:

1. **Given** a request passes APISIX authentication, **When** the request is processed by the `signature-body-transformer` plugin, **Then** a new signature field is calculated and added to the request body before it is sent to the upstream service.
2. **Given** a request fails APISIX authentication, **When** the request is processed, **Then** the `signature-body-transformer` plugin is not executed, and the request is rejected by the authentication plugin.
3. **Given** the `signature-body-transformer` plugin is enabled on a route, **When** a request matches that route, **Then** the plugin executes with a higher priority than the upstream routing phase but a lower priority than the authentication phase.

### Edge Cases
- If the original request body is not a valid JSON object, the plugin MUST reject the request with an HTTP 400 Bad Request error.
- If the plugin configuration is invalid (e.g., missing a required secret key), the plugin MUST return an HTTP 500 Internal Server Error and log a critical error message.
- If any parameter required for signature calculation is missing from the original request body, the plugin MUST reject the request with an HTTP 400 Bad Request error.
- If the HTTP request method is not one of POST, PUT, PATCH, or DELETE, the plugin MUST reject the request with an HTTP 405 Method Not Allowed error.
- If the Content-Type is not application/json, the plugin MUST reject the request with an HTTP 400 Bad Request error.
- The plugin does not manually update the Content-Length header after request body modification, relying on APISIX's default behavior.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST provide a plugin that can be enabled on a route or service via the APISIX Admin API.
- **FR-002**: The plugin MUST execute in the `rewrite` phase of the APISIX request lifecycle.
- **FR-003**: The plugin's priority MUST be configurable to be lower than authentication plugins (e.g., `jwt-auth`, `key-auth`) to ensure it runs only after successful authentication.
- **FR-004**: The plugin MUST calculate a digital signature based on a configurable set of request elements.
- **FR-005**: The plugin MUST add the calculated signature to the JSON request body into a configurable field name (e.g., `signature`).
- **FR-006**: The plugin MUST wrap the original request body into a new JSON object. The key for the original body content MUST be configurable (e.g., `body`, `content`).
- **FR-007**: The plugin MUST support adding a configurable set of static key-value pairs (e.g., `appId`, `apiKey`) to the new JSON request body.
- **FR-008**: The plugin MUST allow enabling or disabling signature generation via configuration.
- **FR-009**: When signature generation is enabled, the plugin MUST use a configurable secret key for the calculation.
- **FR-010**: The calculated signature MUST be added to the new JSON request body under a configurable attribute name (e.g., `signature`).
- **FR-011**: The signature calculation process MUST follow these steps:
    1.  Collect all key-value pairs from the original JSON request body.
    2.  Filter out any parameters that are byte streams (like files) or have empty/null values.
    3.  Sort the remaining parameters alphabetically by key in ascending ASCII order.
    4.  Concatenate the sorted keys and their corresponding values into a single string (format: `key1value1key2value2...`).
    5.  Append the configured secret key to the end of this string.
    6.  Calculate the MD5 hash of the final string to produce the signature.
- **FR-012**: The plugin MUST verify that the HTTP method is one of POST, PUT, PATCH, or DELETE, and return HTTP 405 error for other methods.
- **FR-013**: The plugin MUST verify that the Content-Type header indicates JSON format (contains "application/json"), and return HTTP 400 error for non-JSON content types.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Upstream services protected by the plugin successfully validate 100% of signatures on legitimate, authenticated requests.
- **SC-002**: The plugin introduces less than 5ms of additional latency to the request processing time at the 99th percentile.
- **SC-003**: Plugin configuration is fully manageable via the APISIX Admin API, allowing dynamic updates without service interruption.