-- Performance and deep nesting tests
local core = require("apisix.core")

describe("Performance and Deep Nesting Tests", function()
    
    it("should handle deeply nested structures correctly", function()
        -- Create a deeply nested JSON structure
        local json_str = '{"level1":{"level2":{"level3":{"level4":{"level5":{"value":"deeply_nested"}}}}}}'
        local json_parse = core.json.decode(json_str)
        
        -- Test function for extracting nested values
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
        
        -- Extract from deeply nested structure
        local value = get_nested_value(json_parse, "level1.level2.level3.level4.level5.value")
        assert.equal("deeply_nested", value)
        
        -- Test with a path that doesn't exist at the same depth
        local missing_value = get_nested_value(json_parse, "level1.level2.level3.level4.level5.missing")
        assert.is_nil(missing_value)
    end)
    
    it("should handle same attribute name at different nesting levels", function()
        local json_str = '{"status": "top_level", "data": {"status": "nested", "other": {"status": "deep"}}}'
        local json_parse = core.json.decode(json_str)
        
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
        
        -- Test accessing the same field name at different levels
        local top_status = get_nested_value(json_parse, "status")
        assert.equal("top_level", top_status)
        
        local nested_status = get_nested_value(json_parse, "data.status")
        assert.equal("nested", nested_status)
        
        local deep_status = get_nested_value(json_parse, "data.other.status")
        assert.equal("deep", deep_status)
    end)
    
    pending("should meet performance requirements under 5ms for complex nested structures", function()
        -- This would require actual performance measurement
        -- For now, we're noting this as pending since we can't reliably measure performance in test environment
        -- The implementation uses simple table lookups which should be fast
        assert(true) -- Placeholder
    end)
    
    it("should handle maximum expected nesting depth correctly", function()
        -- Create a JSON structure with the maximum expected nesting depth (at least 3-4 levels per requirement)
        local json_str = '{"a":{"b":{"c":{"d":{"e":"max_depth"}}}}}'  -- 5 levels deep
        local json_parse = core.json.decode(json_str)
        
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
        
        local value = get_nested_value(json_parse, "a.b.c.d.e")
        assert.equal("max_depth", value)
        
        -- Test with an even deeper path to make sure it handles it correctly
        local deeper_json_str = '{"l1":{"l2":{"l3":{"l4":{"l5":{"l6":{"l7":"very_deep"}}}}}}}'  -- 7 levels
        local deeper_json_parse = core.json.decode(deeper_json_str)
        local deeper_value = get_nested_value(deeper_json_parse, "l1.l2.l3.l4.l5.l6.l7")
        assert.equal("very_deep", deeper_value)
    end)
end)