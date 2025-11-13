# Quickstart: Signature Body Transformer Plugin

**Feature**: Signature Body Transformer Plugin
**Date**: 2025-11-13

## Overview

The Signature Body Transformer Plugin for APISIX modifies the request body by wrapping the original body, adding configurable static parameters, and calculating a digital signature based on configurable parameters. The plugin executes in the rewrite phase of the APISIX request lifecycle and is designed to run only after successful authentication. The plugin also handles Content-Length header updates when the request body is modified, preserving chunked transfer encoding when present.

## Prerequisites

- APISIX v3.12.0 or higher
- An existing route or service that requires request body signing

## Installation

The plugin is automatically available when using APISIX v3.12+ with the correct plugin file in place.

## Configuration

### Minimal Configuration

```json
{
  "signature": {
    "secret_key": "your-secret-key"
  }
}
```

### Full Configuration

```json
{
  "body_attr_name": "content",
  "static_params": {
    "appId": "your-app-id",
    "version": "1.0"
  },
  "signature": {
    "enabled": true,
    "secret_key": "your-super-secret-key",
    "signature_attr_name": "sign"
  }
}
```

## Usage

### Enabling the Plugin on a Route

```bash
curl -X PUT http://127.0.0.1:9180/apisix/admin/routes/1 \
  -H 'X-API-KEY: edd1c9f034335f1b68b810491c1d4b78f85004e6' \
  -d '{
    "uri": "/your-api/*",
    "plugins": {
      "signature-body-transformer": {
        "body_attr_name": "content",
        "static_params": {
          "appId": "b9a8f7e6d5c4",
          "version": "1.0"
        },
        "signature": {
          "enabled": true,
          "secret_key": "my-super-secret-key",
          "signature_attr_name": "sign"
        }
      }
    },
    "upstream": {
      "type": "roundrobin",
      "nodes": {
        "127.0.0.1:8080": 1
      }
    }
  }'
```

### Testing the Plugin

1. After configuring the plugin on a route, send a test request:

```bash
curl -X POST http://127.0.0.1:9080/your-api/test \
  -H "Content-Type: application/json" \
  -d '{"field1": "value1", "field2": "value2"}'
```

2. The upstream service should receive a request with the modified body:

```json
{
  "content": {
    "field1": "value1",
    "field2": "value2"
  },
  "appId": "b9a8f7e6d5c4",
  "version": "1.0",
  "sign": "calculated_signature_hash"
}
```

## Error Handling

- If the HTTP method is not one of POST, PUT, PATCH, or DELETE, the plugin will return HTTP 405 Method Not Allowed.
- If the Content-Type header does not indicate JSON format, the plugin will return HTTP 400 Bad Request.
- If the original request body is not valid JSON, the plugin will return HTTP 400 Bad Request.
- If the plugin configuration is invalid (e.g., missing a required secret key), the plugin will return HTTP 500 Internal Server Error.
- If any parameter required for signature calculation is missing from the original request body, the plugin will return HTTP 400 Bad Request.
- The plugin does not manually update the Content-Length header after request body modification, relying on APISIX's default behavior.

## Performance

The plugin is optimized for low latency and should add less than 5ms of additional processing time. Monitor your APISIX instance metrics to confirm performance impact in your specific environment.