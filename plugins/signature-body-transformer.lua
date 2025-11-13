--
-- 请求代理调用请求体改写插件，支持内部参数签名
--

local core              = require("apisix.core")
local plugin            = require("apisix.plugin")
local ngx               = ngx
local req_set_body_data = ngx.req.set_body_data
local md5               = require("resty.md5")
local str               = require("resty.string")

local tostring          = tostring
local ipairs            = ipairs
local pairs             = pairs
local table_sort        = table.sort
local table_concat      = table.concat

local _M = {
    version = 0.1,
    priority = 2500,  -- Set priority to run after auth plugins (lower than auth, higher than proxy)
    name = "signature-body-transformer",
    schema = {
        type = "object",
        properties = {
            body_attr_name = {
                type = "string",
                default = "body",
                description = "The attribute name in the new JSON body where the original request body will be placed."
            },
            static_params = {
                type = "object",
                default = {},
                description = "A key-value map of static parameters (e.g., appId, apiKey) to be added to the new JSON body."
            },
            signature = {
                type = "object",
                default = {enabled = true},
                properties = {
                    enabled = {
                        type = "boolean",
                        default = true,
                        description = "Whether to enable or disable signature generation."
                    },
                    secret_key = {
                        type = "string",
                        description = "The secret key used for the MD5 signature calculation. This is required if signature.enabled is true."
                    },
                    signature_attr_name = {
                        type = "string",
                        default = "sign",
                        description = "The attribute name in the new JSON body where the calculated signature will be placed."
                    }
                },
                required = {"secret_key"}
            }
        },
    },
    -- metadata is optional
    metadata = {
        priority = 2500
    },
}

-- Check schema function to validate configuration
function _M.check_schema(conf)
    local ok, err = core.schema.check(_M.schema, conf)
    if not ok then
        return false, err
    end

    if conf.signature and conf.signature.enabled ~= false then
        if not conf.signature.secret_key then
            return false, "missing required field 'signature.secret_key' when signature is enabled"
        end
    end

    return true
end

-- Function to calculate signature according to the specification
-- Implements the algorithm: collect parameters, sort alphabetically, concatenate to form "key1value1key2value2...",
-- append secret key, then compute MD5 hash
local function calculate_signature(params, secret_key)
    -- Collect all parameters into a table for sorting
    local sorted_keys = {}
    for k, _ in pairs(params) do
        table.insert(sorted_keys, k)
    end

    -- Sort the keys alphabetically by ASCII order
    table_sort(sorted_keys)

    -- Concatenate key-value pairs in sorted order
    local parts = {}
    for _, key in ipairs(sorted_keys) do
        local value = params[key]
        -- Skip byte streams or empty/null values as per specification
        if value and type(value) == "string" and value ~= "" then
            table.insert(parts, key)
            table.insert(parts, tostring(value))
        end
    end

    -- Concatenate all parts to form "key1value1key2value2..." format
    local concatenated = table_concat(parts)

    -- Append the secret key to the end as per specification
    local to_hash = concatenated .. secret_key

    -- Calculate MD5 hash
    local md5_obj = md5:new()
    md5_obj:update(to_hash)
    local digest = md5_obj:final()
    local signature = str.to_hex(digest)

    return signature
end

-- Main rewrite function implementation
function _M.rewrite(conf, ctx)
    -- Check HTTP method (business rule 0) - only allow POST, PUT, PATCH, DELETE
    local method = ngx.var.request_method
    if method ~= "POST" and method ~= "PUT" and method ~= "PATCH" and method ~= "DELETE" then
        core.log.error("Method not allowed: ", method)
        return 405, { message = "Method " .. method .. " not allowed" }
    end

    -- Check Content-Type header to ensure it's JSON (business rule 0)
    local headers = ngx.req.get_headers()
    local content_type = headers["content-type"] or headers["Content-Type"]
    if not content_type or not string.find(content_type, "application/json", 1, true) then
        core.log.error("Content-Type is not JSON: ", content_type or "undefined")
        return 400, { message = "Content-Type must be application/json" }
    end

    -- Get the original request body
    local body, err = core.request.get_body()
    if not body then
        core.log.error("Failed to get request body: ", err)
        return 400, { message = "Failed to get request body: " .. tostring(err) }
    end

    -- Parse the original request body as JSON
    local success, original_body = pcall(core.json.decode, body)
    if not success or type(original_body) ~= "table" then
        core.log.error("Request body is not valid JSON")
        return 400, { message = "Request body is not valid JSON" }
    end

    -- Initialize the new body with static parameters if they exist
    local new_body = {}
    if conf.static_params then
        for k, v in pairs(conf.static_params) do
            new_body[k] = v
        end
    end

    -- Add the original body to the new body with the configured attribute name
    new_body[conf.body_attr_name or "body"] = original_body

    -- Calculate and add signature if enabled
    if conf.signature and conf.signature.enabled ~= false then
        if not conf.signature.secret_key then
            core.log.error("Signature secret key not provided, but signature is enabled")
            return 400, { message = "Missing required field 'signature.secret_key' when signature is enabled" }
        end

        local signature = calculate_signature(new_body, conf.signature.secret_key)
        new_body[conf.signature.signature_attr_name or "sign"] = signature
    end

    -- Set the new request body
    local new_body_json, err = core.json.encode(new_body)
    if not new_body_json then
        core.log.error("Failed to encode new request body as JSON: ", err)
        return 500, { message = "Failed to encode new request body as JSON" }
    end

    -- core.request.set_body(ctx, new_body_json)
    req_set_body_data(new_body_json)
end

return _M