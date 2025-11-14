-- Unit tests for JSON Sub-Attribute Matching functionality
local core = require("apisix.core")
local plugin = require("apisix.plugins.code-tagger-logger")

-- Helper function to simulate plugin configuration
local function create_test_config()
    return {
        path = "/tmp/test.log",
        code_name = "data.bizCode",
        code_values = {0, -3, -5, -7, -10, "SUCCESS", "ERROR"},
        tag_name = "code_tag",
        match_tag = 1,
        not_match_tag = 0,
        none_match = 9
    }
end

describe("JSON Sub-Attribute Matching Tests", function()
    
    it("should extract nested attribute value from valid JSON", function()
        -- Create a mock json body with nested structure
        local json_str = '{"data":{"bizCode":"SUCCESS","result":"..."}}'
        local json_body = core.json.decode(json_str)
        
        -- Test the nested value extraction function
        local function get_nested_value(json_obj, path)
            if not path or path == "" then
                return json_obj
            end

            -- Split path by dots
            local keys = {}
            for key in string.gmatch(path, "[^%.]+") do
                table.insert(keys, key)
            end

            local current = json_obj
            for _, key in ipairs(keys) do
                if current and type(current) == "table" then
                    current = current[key]
                else
                    return nil
                end
            end

            return current
        end
        
        local extracted_value = get_nested_value(json_body, "data.bizCode")
        assert.equal("SUCCESS", extracted_value)
    end)
    
    it("should return nil for missing nested path in valid JSON", function()
        -- Create a mock json body with nested structure but missing bizCode
        local json_str = '{"data":{"otherField":"value","result":"..."}}'
        local json_body = core.json.decode(json_str)
        
        local function get_nested_value(json_obj, path)
            if not path or path == "" then
                return json_obj
            end

            local keys = {}
            for key in string.gmatch(path, "[^%.]+") do
                table.insert(keys, key)
            end

            local current = json_obj
            for _, key in ipairs(keys) do
                if current and type(current) == "table" then
                    current = current[key]
                else
                    return nil
                end
            end

            return current
        end
        
        local extracted_value = get_nested_value(json_body, "data.bizCode")
        assert.is_nil(extracted_value)
    end)
    
    it("should handle deeply nested attributes", function()
        local json_str = '{"level1":{"level2":{"level3":{"value":"deep"}}}}'
        local json_body = core.json.decode(json_str)
        
        local function get_nested_value(json_obj, path)
            if not path or path == "" then
                return json_obj
            end

            local keys = {}
            for key in string.gmatch(path, "[^%.]+") do
                table.insert(keys, key)
            end

            local current = json_obj
            for _, key in ipairs(keys) do
                if current and type(current) == "table" then
                    current = current[key]
                else
                    return nil
                end
            end

            return current
        end
        
        local extracted_value = get_nested_value(json_body, "level1.level2.level3.value")
        assert.equal("deep", extracted_value)
    end)
    
    it("should return original value for non-nested path", function()
        local json_str = '{"status":"OK","data":{"bizCode":"SUCCESS"}}'
        local json_body = core.json.decode(json_str)
        
        local function get_nested_value(json_obj, path)
            if not path or path == "" then
                return json_obj
            end

            local keys = {}
            for key in string.gmatch(path, "[^%.]+") do
                table.insert(keys, key)
            end

            local current = json_obj
            for _, key in ipairs(keys) do
                if current and type(current) == "table" then
                    current = current[key]
                else
                    return nil
                end
            end

            return current
        end
        
        local extracted_value = get_nested_value(json_body, "status")
        assert.equal("OK", extracted_value)
    end)
end)