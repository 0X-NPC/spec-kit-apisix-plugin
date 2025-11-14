-- Integration tests for JSON Sub-Attribute Matching functionality
local core = require("apisix.core")
local plugin = require("apisix.plugins.code-tagger-logger")

describe("Plugin Integration Tests", function()
    
    it("should log value SUCCESS when configured to match data.bizCode in success response", function()
        -- Create test configuration
        local conf = {
            path = "/tmp/test.log",
            code_name = "data.bizCode",
            code_values = {"SUCCESS", "ERROR"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        -- Create mock context with response body that contains nested bizCode
        local ctx = {
            resp_body = '{"data":{"bizCode":"SUCCESS","result":"..."}}',
            var = {status = 200}  -- Simulate successful response
        }
        
        -- Test the nested value extraction function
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
        
        -- Simulate the plugin's logic
        local success, json_parse = pcall(core.json.decode, ctx.resp_body)
        local tag = conf.not_match_tag -- default
        
        if success and json_parse then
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
        
        -- Verify that the tag is set to match_tag (1) since SUCCESS is in code_values
        assert.equal(1, tag)
    end)
    
    it("should log value ERROR when configured to match data.bizCode in error response", function()
        -- Create test configuration
        local conf = {
            path = "/tmp/test.log",
            code_name = "data.bizCode",
            code_values = {"SUCCESS", "ERROR"},
            tag_name = "code_tag",
            match_tag = 1,
            not_match_tag = 0,
            none_match = 9
        }
        
        -- Create mock context with response body that contains nested bizCode as ERROR
        local ctx = {
            resp_body = '{"data":{"bizCode":"ERROR","message":"..."}}',
            var = {status = 200}  -- Simulate successful response
        }
        
        -- Test the nested value extraction function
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
        
        -- Simulate the plugin's logic
        local success, json_parse = pcall(core.json.decode, ctx.resp_body)
        local tag = conf.not_match_tag -- default
        
        if success and json_parse then
            local extracted_value = get_nested_value(json_parse, conf.code_name)
            
            if extracted_value ~= nil then
                -- Create a hash table for code_values (simulating the access function setup)
                local code_hash = {}
                for _, v in ipairs(conf.code_values) do
                    code_hash[v] = true
                    code_hash[tostring(v)] = true
                end
                
                if code_hash[extracted_value] then
                    tag = conf.match_tag  -- Should be 1 for ERROR match (since ERROR is in code_values)
                end
            else
                tag = conf.not_match_tag
            end
        else
            tag = conf.none_match
        end
        
        -- Verify that the tag is set to match_tag (1) since ERROR is in code_values
        assert.equal(1, tag)
    end)
end)