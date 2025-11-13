# Signature Body Transformer Plugin

## Description

The Signature Body Transformer Plugin for APISIX modifies the request body by wrapping the original body, adding configurable static parameters, and calculating a digital signature using MD5. The plugin executes in the rewrite phase of the APISIX request lifecycle and is designed to run only after successful authentication. The plugin also handles Content-Length header updates when the request body is modified, preserving chunked transfer encoding when present.

## Configuration

### Parameters

| Name | Type | Requirement | Default | Description |
|------|------|-------------|---------|-------------|
| `body_attr_name` | string | optional | `body` | The attribute name in the new JSON body where the original request body will be placed. |
| `static_params` | object | optional | `{}` | A key-value map of static parameters (e.g., `appId`, `apiKey`) to be added to the new JSON body. |
| `signature` | object | optional | `{ "enabled": true }` | Configuration for the signature generation. |
| `signature.enabled` | boolean | optional | `true` | Whether to enable or disable signature generation. |
| `signature.secret_key` | string | required if enabled | | The secret key used for the MD5 signature calculation. This is required if `signature.enabled` is `true`. |
| `signature.signature_attr_name` | string | optional | `signature` | The attribute name in the new JSON body where the calculated signature will be placed. |

### Example Configuration

```json
{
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
```

## How It Works

1. After a request passes APISIX authentication, this plugin processes the request body
2. It takes the original request body and wraps it in a new JSON object using the configured `body_attr_name`
3. It adds any static parameters as specified in the configuration
4. If signature generation is enabled, it calculates an MD5 signature based on:
   - All parameters in the new body (except the signature field itself)
   - Sorted alphabetically by key in ascending ASCII order
   - Concatenated in key-value format
   - With the secret key appended
5. The new signed request body is sent to the upstream service
6. The plugin updates the Content-Length header to match the new body size, preserving chunked encoding when present

## Example Transformation

Given an original request body:
```json
{
  "field1": "value1",
  "field2": "value2"
}
```

With plugin configuration:
```json
{
  "body_attr_name": "content",
  "static_params": {
    "appId": "test-app",
    "version": "1.0"
  },
  "signature": {
    "enabled": true,
    "secret_key": "my-secret-key",
    "signature_attr_name": "sign"
  }
}
```

The upstream service receives:
```json
{
  "content": {
    "field1": "value1",
    "field2": "value2"
  },
  "appId": "test-app",
  "version": "1.0",
  "sign": "calculated_signature_hash"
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

## Error Handling

- If the original request body is not valid JSON, the plugin returns HTTP 400 Bad Request
- If the plugin configuration is invalid (e.g., missing a required secret key), the plugin returns HTTP 500 Internal Server Error
- If any parameter required for signature calculation is missing from the original request body, the plugin returns HTTP 400 Bad Request
- When the request uses chunked transfer encoding, the plugin preserves this encoding and does not modify the Content-Length header