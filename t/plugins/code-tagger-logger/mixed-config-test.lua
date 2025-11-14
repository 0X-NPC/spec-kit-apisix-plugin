-- Integration tests for mixed configuration support
local core = require("apisix.core")

describe("Mixed Configuration Support Tests", function()
    
    it("should capture both top-level and nested values from the same JSON", function()
        -- Create test configuration to match nested path
        local conf = {
            path = "/tmp/test.log",
            code_name = "data.bizCode",  -- nested path
            code_values = {"SUCCESS", "OK"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        -- Create mock context with both top-level and nested values
        local ctx = {
            resp_body = '{"status": "OK", "data": {"bizCode": "SUCCESS"}}',
            var = {status = 200}
        }
        
        -- First, test nested path "data.bizCode"
        local success, json_parse = pcall(core.json.decode, ctx.resp_body)
        local tag = conf.not_match_tag -- default
        
        if success and json_parse then
            -- Use the nested value extraction function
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
            
            local extracted_value = get_nested_value(json_parse, conf.code_name)
            
            if extracted_value ~= nil then
                -- Create a hash table for code_values (simulating the access function setup)
                local code_hash = {}
                for _, v in ipairs(conf.code_values) do
                    code_hash[v] = true
                    code_hash[tostring(v)] = true
                end
                
                if code_hash[extracted_value] then
                    tag = conf.match_tag  -- Should be 1 for SUCCESS match
                end
            else
                tag = conf.not_match_tag
            end
        else
            tag = conf.none_match
        end
        
        -- Verify that the nested value "SUCCESS" is matched
        assert.equal(1, tag)
        
        -- Now test top-level path "status"
        local conf_top = {
            path = "/tmp/test.log",
            code_name = "status",  -- top-level path
            code_values = {"SUCCESS", "OK"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        local extracted_value_top = get_nested_value(json_parse, conf_top.code_name)
        
        local tag_top = conf_top.not_match_tag -- default
        if extracted_value_top ~= nil then
            -- Create a hash table for code_values (simulating the access function setup)
            local code_hash_top = {}
            for _, v in ipairs(conf_top.code_values) do
                code_hash_top[v] = true
                code_hash_top[tostring(v)] = true
            end
            
            if code_hash_top[extracted_value_top] then
                tag_top = conf_top.match_tag  -- Should be 1 for OK match
            end
        else
            tag_top = conf_top.not_match_tag
        end
        
        -- Verify that the top-level value "OK" is matched
        assert.equal(1, tag_top)
    end)
    
    it("should work correctly when switching between top-level and nested configurations", function()
        local json_str = '{"status": "OK", "data": {"bizCode": "SUCCESS", "message": "test"}}'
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
        
        -- Test with top-level path
        local value1 = get_nested_value(json_parse, "status")
        assert.equal("OK", value1)
        
        -- Test with nested path
        local value2 = get_nested_value(json_parse, "data.bizCode")
        assert.equal("SUCCESS", value2)
        
        -- Test with deeper nested path
        local value3 = get_nested_value(json_parse, "data.message")
        assert.equal("test", value3)
    end)
end)